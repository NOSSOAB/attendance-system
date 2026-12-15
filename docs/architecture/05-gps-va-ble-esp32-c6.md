# 05. Vị trí và thiết bị phòng học

[Mục lục](README.md) · [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md) · [06. Xử lý yêu cầu tại máy chủ](06-hoat-dong-may-chu-ec2.md)

**BLE và GPS cung cấp bằng chứng gì?**

```mermaid
flowchart TB
  B["ESP32-C6 phát token"] --> A["Android quét BLE"]
  A --> C["Token, RSSI và thời điểm quét"]
  G["GPS trên điện thoại"] --> H["Tọa độ, sai số và thời điểm đo"]
  C --> V["API kiểm tra token và phòng của phiên"]
  H --> W["API kiểm tra độ mới và sai số"]
  V --> K{"Đủ bằng chứng?"}
  W --> K
  K -->|Có| X["Xét xác minh mặt và trạng thái phiên"]
  K -->|Thiếu hoặc sai| Y["Dừng hoặc đánh dấu cần kiểm tra"]
```

Với ESP32-C6, máy chủ kiểm tra tính xác thực của token bằng AES-GCM và đối chiếu thiết bị với phòng đã đăng ký. Điện thoại cần bật Bluetooth và cấp quyền liên quan.

API chấp nhận mẫu GPS có thời điểm lệch tối đa 2 phút so với giờ máy chủ và sai số báo cáo tối đa 100 m. Đây là tiêu chí chất lượng phép đo. Nó không chứng minh sinh viên đang cách phòng dưới 100 m.

[Mục lục](README.md) · [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md) · [06. Xử lý yêu cầu tại máy chủ](06-hoat-dong-may-chu-ec2.md)
