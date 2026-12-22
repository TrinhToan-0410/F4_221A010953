# Lab F4 – Điều hướng danh bạ

**Trịnh Thanh Toàn – MSSV 221A010953 – Lớp INT421104**

Danh bạ mini có danh sách, chi tiết, màn hình thêm/sửa và trang giới thiệu. NC1 thêm tìm theo tên hoặc số điện thoại và trả liên hệ đã chọn. NC2 dùng Hero nối ảnh đại diện của danh sách và chi tiết.

| Lab A5 | Lab F4 |
|---|---|
| startActivity và Intent | Navigator.push và MaterialPageRoute |
| Intent extras | Tham số constructor |
| Activity Result API | await Navigator.push và Navigator.pop với kết quả |
| finish và Back | Navigator.pop, PopScope kiểm soát thoát |
| Khai báo Activity | Named route cho trang giới thiệu |

| Thao tác | Kết quả dự kiến |
|---|---|
| Mở liên hệ | Chi tiết nhận đúng tên và số, ảnh đại diện chuyển động |
| Thêm và lưu | Danh sách thêm liên hệ |
| Sửa và lưu | Danh sách nhận dữ liệu đã sửa |
| Bấm Back khi chưa lưu | Hiện hộp thoại xác nhận |
| Chọn ở lại | Nội dung đang sửa vẫn còn |
| Xóa từ trang chi tiết | Danh sách bỏ liên hệ |
| Tìm theo số rồi chọn | Mở đúng chi tiết |

Kết quả trả về có thể là null khi người dùng quay lại. Sau khi chờ kết quả, kiểm tra mounted trước khi dùng trạng thái hoặc context. Chờ kiểm thử thực tế để điền kết quả, chụp ảnh không dính chuột và quay demo.
