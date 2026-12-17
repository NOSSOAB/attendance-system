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
  par Xác minh mặt
    A->>A: Mở camera ngay
    A->>B: Xin phiên xác minh khuôn mặt
    B-->>A: Thử thách và mã dùng một lần
    A->>A: Đo động tác và trích xuất vector
    A->>B: Gửi vector và bằng chứng đã ký
  and Tín hiệu bổ sung
    A->>A: Quét BLE và lấy GPS trong lúc xác minh
  end
  alt Xác minh đạt
    B-->>A: Xác nhận phiên khuôn mặt
    A->>A: Chốt một lần các tín hiệu đã có, không chờ
    A->>B: Gửi mã phiên, mã xác minh và trạng thái BLE, GPS
    B->>D: Kiểm tra lại phiên và lưu kết quả
    B-->>A: Trạng thái điểm danh
    A-->>SV: Hiển thị kết quả
  else Xác minh chưa đạt
    B-->>A: Trả lý do để thử lại
  end
```

Ứng dụng chỉ báo đã ghi nhận khi API trả về **present** hoặc **late**. Thiếu BLE hoặc GPS vẫn có thể điểm danh. Giảng viên thấy trạng thái từng tín hiệu tại thời điểm gửi. Ứng dụng bỏ qua kết quả cảm biến đến sau đó.

Khi mất phản hồi sau khi gửi, bản tích hợp tra cứu lịch sử theo mã phiên. Nếu chưa xác nhận được, người dùng cần kiểm tra lại lịch sử khi có mạng.

[Mục lục](README.md) · [02. Hai cách xử lý khuôn mặt](02-kien-truc-cu-va-moi.md) · [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md)
