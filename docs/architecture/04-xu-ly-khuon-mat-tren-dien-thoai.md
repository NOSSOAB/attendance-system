# 04. Xác minh khuôn mặt

[Mục lục](README.md) · [03. Luồng điểm danh sinh viên](03-luong-diem-danh-sinh-vien.md) · [05. Vị trí và thiết bị phòng học](05-gps-va-ble-esp32-c6.md)

**Điện thoại xử lý gì và API kiểm tra gì?**

```mermaid
sequenceDiagram
  participant A as Android
  participant B as NestJS
  participant D as CSDL trung tâm
  A->>B: Xin thử thách cho phiên điểm danh
  B->>D: Lưu MobileFaceSession
  B-->>A: Mã phiên, nonce và thứ tự động tác
  A->>A: MediaPipe đo biểu cảm và chuyển động
  A->>A: SFace tạo vector khuôn mặt
  A->>A: Ký dữ liệu bằng khóa thiết bị
  A->>B: Nộp vector, bằng chứng và chữ ký
  B->>D: Đọc mẫu và thông tin khóa thiết bị
  B->>B: Kiểm tra phiên, chữ ký và thử thách
  B->>B: So sánh độ tương đồng với ngưỡng
  B-->>A: Kết quả xác minh
```

API hiện yêu cầu ba loại động tác theo thứ tự ngẫu nhiên gồm chớp mắt, cười và quay đầu. Bốn hướng trái, phải, lên, xuống chưa được tách thành bốn yêu cầu độc lập.

## Chuẩn bị mẫu trước buổi học

```mermaid
flowchart LR
  A["Ảnh hồ sơ"] --> B["Tạo mẫu SFace"]
  B --> C["Gắn mẫu với định danh theo trường"]
  C --> D[("MobileFaceIdentity")]
```

API truy xuất mẫu theo người đang đăng nhập. Xác minh mặt thành công là một điều kiện để điểm danh. Máy chủ còn kiểm tra quyền tham dự, thời hạn phiên và điểm danh trùng. BLE và GPS chỉ bổ sung thông tin để giảng viên đối chiếu.

[Mục lục](README.md) · [03. Luồng điểm danh sinh viên](03-luong-diem-danh-sinh-vien.md) · [05. Vị trí và thiết bị phòng học](05-gps-va-ble-esp32-c6.md)
