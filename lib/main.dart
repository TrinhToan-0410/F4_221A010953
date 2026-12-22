import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'F4_221A010953',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0468D7)),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      // Màn hình đầu tiên của app (tương đương Activity có intent-filter LAUNCHER)
      home: const ContactListPage(),
      // Named routes: khai báo sẵn "địa chỉ" của các màn hình dùng lại nhiều nơi
      routes: {AboutPage.routeName: (context) => const AboutPage()},
    );
  }
}

/// Model dữ liệu. Dùng `final` + copyWith để đối tượng bất biến (immutable),
/// tránh việc màn hình con lỡ sửa trực tiếp dữ liệu của màn hình cha.
class Contact {
  final String hoTen;
  final String dienThoai;
  final String email;
  const Contact({
    required this.hoTen,
    required this.dienThoai,
    this.email = '',
  });
  Contact copyWith({String? hoTen, String? dienThoai, String? email}) =>
      Contact(
        hoTen: hoTen ?? this.hoTen,
        dienThoai: dienThoai ?? this.dienThoai,
        email: email ?? this.email,
      );
}

/// Kết quả mà màn hình Chi tiết trả về cho màn hình Danh sách.
enum DetailAction { updated, deleted }

class DetailResult {
  final DetailAction action;
  final Contact? contact; // null khi action = deleted
  const DetailResult(this.action, [this.contact]);
}

// ===================================================================
// MÀN HÌNH 1 – DANH SÁCH
// ===================================================================
class ContactListPage extends StatefulWidget {
  const ContactListPage({super.key});

  @override
  State<ContactListPage> createState() => _ContactListPageState();
}

class _ContactListPageState extends State<ContactListPage> {
  final List<Contact> _danhBa = [
    const Contact(
      hoTen: 'Nguyễn Văn A',
      dienThoai: '0901234567',
      email: 'a@vhu.edu.vn',
    ),
    const Contact(
      hoTen: 'Trần Thị B',
      dienThoai: '0912345678',
      email: 'b@vhu.edu.vn',
    ),
    const Contact(hoTen: 'Lê Văn C', dienThoai: '0987654321'),
  ];

  /// Mở màn hình chi tiết và CHỜ kết quả trả về.
  /// `await` ở đây tương đương registerForActivityResult bên Android.
  Future<void> _moChiTiet(int viTri) async {
    final result = await Navigator.push<DetailResult>(
      context,
      MaterialPageRoute(
        builder: (context) => ContactDetailPage(contact: _danhBa[viTri]),
      ),
    );
    if (result == null) return; // người dùng bấm Back, không có kết quả
    if (!mounted) return; // widget đã bị gỡ trong lúc chờ → dừng lại
    setState(() {
      if (result.action == DetailAction.deleted) {
        _danhBa.removeAt(viTri);
      } else if (result.contact != null) {
        _danhBa[viTri] = result.contact!;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.action == DetailAction.deleted ? 'Đã xóa' : 'Đã cập nhật',
        ),
      ),
    );
  }

  Future<void> _timLienHe() async {
    final chosen = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (_) => ContactSearchPage(contacts: List.unmodifiable(_danhBa)),
      ),
    );
    if (chosen == null || !mounted) return;
    final index = _danhBa.indexOf(chosen);
    if (index >= 0) await _moChiTiet(index);
  }

  Future<void> _themMoi() async {
    final moi = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (context) => const ContactEditPage()),
    );
    if (moi == null || !mounted) return;
    setState(() => _danhBa.add(moi));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh bạ mini'),
        actions: [
          IconButton(
            tooltip: 'Tìm liên hệ',
            onPressed: _timLienHe,
            icon: const Icon(Icons.search),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            // pushNamed: đi tới route đã khai báo sẵn, không cần nhắc tên class
            onPressed: () => Navigator.pushNamed(context, AboutPage.routeName),
          ),
        ],
      ),
      body: _danhBa.isEmpty
          ? const Center(child: Text('Danh bạ trống'))
          : ListView(
              children: [
                for (int i = 0; i < _danhBa.length; i++)
                  ListTile(
                    leading: ContactAvatar(contact: _danhBa[i]),
                    title: Text(_danhBa[i].hoTen),
                    subtitle: Text(_danhBa[i].dienThoai),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _moChiTiet(i),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _themMoi,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ===================================================================
// MÀN HÌNH 2 – CHI TIẾT
// ===================================================================
class ContactDetailPage extends StatelessWidget {
  /// Truyền dữ liệu sang màn hình con bằng tham số của constructor
  final Contact contact;
  const ContactDetailPage({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(contact.hoTen)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: ContactAvatar(contact: contact)),
            _dong(Icons.person, 'Họ tên', contact.hoTen),
            _dong(Icons.phone, 'Điện thoại', contact.dienThoai),
            _dong(
              Icons.email,
              'Email',
              contact.email.isEmpty ? '(chưa có)' : contact.email,
            ),
            const Spacer(),
            FilledButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('Sửa'),
              onPressed: () async {
                final sua = await Navigator.push<Contact>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ContactEditPage(banDau: contact),
                  ),
                );
                if (sua == null || !context.mounted) return;
                Navigator.pop(context, DetailResult(DetailAction.updated, sua));
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: const Text('Xóa'),
              onPressed: () => Navigator.pop(
                context,
                const DetailResult(DetailAction.deleted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dong(IconData icon, String nhan, String giaTri) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(nhan, style: const TextStyle(fontSize: 13, color: Colors.grey)),
    subtitle: Text(
      giaTri,
      style: const TextStyle(fontSize: 17, color: Colors.black87),
    ),
  );
}

// ===================================================================
// MÀN HÌNH 3 – THÊM / SỬA
// ===================================================================
class ContactEditPage extends StatefulWidget {
  final Contact? banDau;
  const ContactEditPage({super.key, this.banDau});

  @override
  State<ContactEditPage> createState() => _ContactEditPageState();
}

class _ContactEditPageState extends State<ContactEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ten;
  late final TextEditingController _sdt;
  late final TextEditingController _email;
  bool _daSua = false;

  @override
  void initState() {
    super.initState();
    _ten = TextEditingController(text: widget.banDau?.hoTen ?? '');
    _sdt = TextEditingController(text: widget.banDau?.dienThoai ?? '');
    _email = TextEditingController(text: widget.banDau?.email ?? '');
  }

  @override
  void dispose() {
    _ten.dispose();
    _sdt.dispose();
    _email.dispose();
    super.dispose();
  }

  void _luu() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Contact(
        hoTen: _ten.text.trim(),
        dienThoai: _sdt.text.trim(),
        email: _email.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_daSua,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final thoat = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Bỏ thay đổi?'),
            content: const Text('Dữ liệu bạn vừa nhập sẽ không được lưu.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Ở lại'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Thoát'),
              ),
            ],
          ),
        );
        if (thoat == true && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.banDau == null ? 'Thêm liên hệ' : 'Sửa liên hệ'),
        ),
        body: Form(
          key: _formKey,
          onChanged: () => setState(() => _daSua = true),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _ten,
                decoration: const InputDecoration(labelText: 'Họ và tên'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Không được để trống'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sdt,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                validator: (v) =>
                    (v == null ||
                        !RegExp(
                          r'^\+?[0-9]{9,15}$',
                        ).hasMatch(v.trim().replaceAll(RegExp(r'[\s()-]'), '')))
                    ? 'Số điện thoại không hợp lệ'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (không bắt buộc)',
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _luu, child: const Text('Lưu')),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================================================================
// MÀN HÌNH PHỤ – dùng named route
// ===================================================================
class AboutPage extends StatelessWidget {
  static const routeName = '/about';
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giới thiệu')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Lab F4 – Điều hướng đa màn hình\nTrịnh Thanh Toàn – 221A010953',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}

class ContactAvatar extends StatelessWidget {
  const ContactAvatar({super.key, required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) => Hero(
    tag: contact,
    child: CircleAvatar(
      child: Text(contact.hoTen.isEmpty ? '?' : contact.hoTen.characters.first),
    ),
  );
}

class ContactSearchPage extends StatefulWidget {
  const ContactSearchPage({super.key, required this.contacts});

  final List<Contact> contacts;

  @override
  State<ContactSearchPage> createState() => _ContactSearchPageState();
}

class _ContactSearchPageState extends State<ContactSearchPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final matches = widget.contacts
        .where(
          (contact) =>
              contact.hoTen.toLowerCase().contains(query) ||
              contact.dienThoai.contains(query),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm liên hệ')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Tên hoặc số điện thoại',
              ),
              onChanged: (value) =>
                  setState(() => query = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: matches.isEmpty
                ? const Center(child: Text('Không tìm thấy liên hệ'))
                : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final contact = matches[index];
                      return ListTile(
                        title: Text(contact.hoTen),
                        subtitle: Text(contact.dienThoai),
                        onTap: () => Navigator.pop(context, contact),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
