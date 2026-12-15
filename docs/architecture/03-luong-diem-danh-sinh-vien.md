# 03. Luồng điểm danh sinh viên

[Mục lục](README.md) · [02. Hai cách xử lý khuôn mặt](02-kien-truc-cu-va-moi.md) · [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md)

**Từ đăng nhập đến xem kết quả diễn ra thế nào?**

```mermaid
sequenceDiagram
  actor SV as Sinh viên
  participant A as Ứng dụng
  participant B as NestJS
  participant D as PostgreSQL
  SV->>A: Chọn trường và đăng nhập
  A->>B: Xác thực tài khoản
  B-->>A: JWT và vai trò sinh viên
  A->>B: Lấy lịch học
  B-->>A: Buổi học và trạng thái phiên
  SV->>A: Chọn phiên đang mở
  A->>A: Quét BLE của phòng
  A->>B: Xin phiên xác minh khuôn mặt
  B-->>A: Thử thách và mã dùng một lần
  A->>A: Đo động tác và trích xuất vector
  A->>B: Gửi vector và bằng chứng đã ký
  alt Xác minh đạt
    B-->>A: Xác nhận phiên khuôn mặt
    A->>A: Lấy GPS
    A->>B: Gửi mã phiên, BLE, GPS và mã xác minh
    B->>D: Kiểm tra lại phiên và lưu kết quả
    B-->>A: Trạng thái điểm danh
    A-->>SV: Hiển thị kết quả
  else Xác minh chưa đạt
    B-->>A: Trả lý do để thử lại
  end
```

Ứng dụng chỉ báo đã ghi nhận khi API trả về **present** hoặc **late**. Nếu không tìm thấy thiết bị phòng học khi bắt buộc BLE, app dừng trước bước xác minh.

Khi mất phản hồi sau khi gửi, bản tích hợp tra cứu lịch sử theo mã phiên. Nếu chưa xác nhận được, người dùng cần kiểm tra lại lịch sử khi có mạng.

[Mục lục](README.md) · [02. Hai cách xử lý khuôn mặt](02-kien-truc-cu-va-moi.md) · [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md)
