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
  V --> K["Lưu trạng thái cùng kết quả điểm danh"]
  W --> K
  U["Tín hiệu chưa có hoặc không khả dụng"] --> K
  K --> Y["Giảng viên xem trạng thái từng tín hiệu"]
```

Điện thoại mở camera ngay và thu BLE, GPS trong lúc xác minh. Khi có kết quả khuôn mặt, ứng dụng chốt thông tin một lần. Nếu chưa thu được dữ liệu, ứng dụng gửi tình trạng của cảm biến và không gửi bổ sung.

Máy chủ kiểm tra token ESP32-C6 bằng AES-GCM, đối chiếu phòng rồi lưu trạng thái. GPS được đánh dấu cũ khi thời điểm đo lệch quá 2 phút, hoặc sai số lớn khi sai số báo cáo vượt 100 m. Sai số thể hiện chất lượng phép đo, không cho biết khoảng cách đến phòng.

Thiếu hoặc sai tín hiệu chỉ tạo cảnh báo trên danh sách của giảng viên. Sinh viên đã xác minh mặt hợp lệ vẫn được ghi nhận nếu đủ điều kiện về phiên và quyền tham dự. Hệ thống hiện chưa phân cụm vị trí GPS.

[Mục lục](README.md) · [04. Xác minh khuôn mặt](04-xu-ly-khuon-mat-tren-dien-thoai.md) · [06. Xử lý yêu cầu tại máy chủ](06-hoat-dong-may-chu-ec2.md)
