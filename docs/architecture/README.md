# SmartAttendance · Sơ đồ kiến trúc và luồng sử dụng

SmartAttendance dùng một ứng dụng Android cho sinh viên và giảng viên. Điện thoại xử lý hình ảnh. API NestJS trên laptop kiểm tra danh tính, phiên học và dữ liệu vị trí trước khi ghi điểm danh vào PostgreSQL.

> **Phạm vi ngày 15/12/2026.** Sơ đồ mô tả bản tích hợp P0 trên laptop. Một số thay đổi về giao diện, đơn xin phép và xử lý mất mạng còn ở máy phát triển. Mã trên nhánh main chưa bao gồm toàn bộ bản tích hợp.

```mermaid
flowchart LR
  G["Giảng viên"] -->|Mở phiên| A["Một ứng dụng Flutter"]
  S["Sinh viên"] -->|Điểm danh| A
  E["ESP32-C6"] -->|BLE| A
  A -->|HTTPS| T["Tailscale Funnel"]
  T --> N["NestJS trên laptop"]
  N --> D[("PostgreSQL")]
```

## Lộ trình thuyết trình

1. Bắt đầu từ [01. Kiến trúc tổng thể](01-kien-truc-tong-the.md) và [11. Một ứng dụng, hai vai trò](11-mot-app-hai-vai-tro.md).
2. Theo dõi giảng viên mở phiên ở [07. Luồng giảng viên](07-luong-giang-vien.md), sau đó xem [03. Luồng điểm danh sinh viên](03-luong-diem-danh-sinh-vien.md).
3. Giải thích cách xác minh bằng [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md) và [05. Vị trí và thiết bị phòng học](05-gps-va-ble-esp32-c6.md).
4. Kết thúc với [06. Xử lý yêu cầu tại máy chủ](06-hoat-dong-may-chu-ec2.md), [08. Cơ sở dữ liệu](08-co-so-du-lieu.md) và [09. Triển khai trên laptop](09-trien-khai-he-thong.md).

## Tra cứu từng sơ đồ

| Chuyên đề | Câu hỏi |
| --- | --- |
| [01. Kiến trúc tổng thể](01-kien-truc-tong-the.md) | Điện thoại, thiết bị phòng học và máy chủ trao đổi gì? |
| [02. Hai cách xử lý khuôn mặt](02-kien-truc-cu-va-moi.md) | Vì sao chuyển xử lý ảnh xuống điện thoại? |
| [03. Luồng điểm danh sinh viên](03-luong-diem-danh-sinh-vien.md) | Từ đăng nhập đến xem kết quả diễn ra thế nào? |
| [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md) | Điện thoại xử lý gì và API kiểm tra gì? |
| [05. Vị trí và thiết bị phòng học](05-gps-va-ble-esp32-c6.md) | BLE và GPS cung cấp bằng chứng gì? |
| [06. Xử lý yêu cầu tại máy chủ](06-hoat-dong-may-chu-ec2.md) | Nếu hai yêu cầu đến cùng lúc thì sao? |
| [07. Luồng giảng viên](07-luong-giang-vien.md) | Giảng viên mở phiên, theo dõi và chốt lớp ra sao? |
| [08. Cơ sở dữ liệu](08-co-so-du-lieu.md) | Lớp học, lịch, phiên và bản ghi liên hệ thế nào? |
| [09. Triển khai trên laptop](09-trien-khai-he-thong.md) | Điện thoại dùng 4G kết nối tới laptop thế nào? |
| [10. Cấu trúc phần mềm](10-cong-nghe-su-dung.md) | Mỗi lớp trong mã chịu trách nhiệm gì? |
| [11. Một ứng dụng, hai vai trò](11-mot-app-hai-vai-tro.md) | Sau đăng nhập, ai được dùng chức năng nào? |

## Phạm vi và bằng chứng

Kiểm thử API dùng PostgreSQL riêng đã đi qua đăng nhập hai vai trò, mở phiên, gửi điểm danh, xem kết quả phía giảng viên và đóng phiên. Khi gửi lại cùng yêu cầu trước và sau lúc đóng, lịch sử chỉ có một bản ghi. Bài kiểm thử này mô phỏng kết quả khuôn mặt và GPS, đồng thời tắt yêu cầu BLE trong môi trường kiểm thử.

**Chưa xác nhận** toàn bộ chuỗi camera, BLE và GPS trên điện thoại thật hoặc 100 điện thoại đồng thời. [Báo cáo thử nghiệm tháng 10](../ATTENDANCE_REVIEW_2026-10-13.md) mô tả cấu hình trước đây.

[Ứng dụng](../../apps/frontend_student/) · [Backend](../../apps/backend/) · [Cấu trúc dữ liệu](../../apps/backend/prisma/schema.prisma) · [Firmware](../../firmware/esp32-c6/) · [Trang chính](../../README.md)
