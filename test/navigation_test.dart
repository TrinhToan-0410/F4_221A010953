import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:f4_danhba/main.dart';

void main() {
  testWidgets('Không lưu số điện thoại chỉ có chữ', (t) async {
    await t.pumpWidget(const MyApp());
    await t.tap(find.byType(FloatingActionButton));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).at(0), 'Lien he moi');
    await t.enterText(find.byType(TextFormField).at(1), 'abcdefghi');
    await t.tap(find.text('Lưu'));
    await t.pumpAndSettle();
    expect(find.text('Số điện thoại không hợp lệ'), findsOneWidget);
    expect(find.byType(ContactEditPage), findsOneWidget);
  });
  testWidgets('Thêm, tìm, sửa và xóa liên hệ', (t) async {
    await t.pumpWidget(const MyApp());
    await t.tap(find.byType(FloatingActionButton));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).at(0), 'Lien he test');
    await t.enterText(find.byType(TextFormField).at(1), '0909999999');
    await t.tap(find.text('Lưu'));
    await t.pumpAndSettle();
    expect(find.text('Lien he test'), findsOneWidget);
    await t.tap(find.byTooltip('Tìm liên hệ'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '0909999999');
    await t.pumpAndSettle();
    await t.tap(find.text('Lien he test'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sửa'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Ten da sua');
    await t.tap(find.text('Lưu'));
    await t.pumpAndSettle();
    expect(find.text('Ten da sua'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    await t.tap(find.text('Ten da sua'));
    await t.pumpAndSettle();
    await t.tap(find.text('Xóa'));
    await t.pumpAndSettle();
    expect(find.text('Ten da sua'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('Rời form chưa lưu và ở lại', (t) async {
    await t.pumpWidget(const MyApp());
    await t.tap(find.byType(FloatingActionButton));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Chua luu');
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await t.tap(find.text('Ở lại'));
    await t.pumpAndSettle();
    expect(find.text('Chua luu'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Thoát'));
    await t.pumpAndSettle();
    expect(find.byType(ContactListPage), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
