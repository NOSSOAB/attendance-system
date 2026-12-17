# 06. Xử lý yêu cầu tại máy chủ

[Mục lục](README.md) · [05. Vị trí và thiết bị phòng học](05-gps-va-ble-esp32-c6.md) · [07. Luồng giảng viên](07-luong-giang-vien.md)

**Nếu hai yêu cầu đến cùng lúc thì sao?**

```mermaid
flowchart TD
  A["Nhận yêu cầu điểm danh"] --> B["Kiểm tra JWT, quyền học và mã phiên"]
  B --> C{"Đã ghi cùng lần xác minh?"}
  C -->|Có| D["Trả lại kết quả đã lưu"]
  C -->|Chưa| E{"Phiên còn mở?"}
  E -->|Không| F["Từ chối yêu cầu mới"]
  E -->|Có| G["Kiểm tra xác minh mặt và ghi chú trạng thái BLE, GPS"]
  G --> H["Bắt đầu giao dịch và khóa phiên"]
  H --> I{"Đọc lại phiên và bản ghi"}
  I -->|Đã đóng| F
  I -->|Đã ghi| J["Trả kết quả cũ hoặc báo trùng"]
  I -->|Cho phép ghi| K["Lưu kết quả và thông báo liên quan"]
  K --> L["Hoàn tất giao dịch và trả kết quả"]
```

Sinh viên ghi điểm danh và giảng viên chốt phiên dùng chung cơ chế khóa. Nếu phiên đóng trước lúc ghi, API từ chối lượt mới. Khóa duy nhất trên cặp mã phiên và mã sinh viên giới hạn mỗi người một bản ghi trong phiên.

Sơ đồ mô tả đường xử lý chính khi người dùng có quyền. Yêu cầu sai quyền hoặc thiếu dữ liệu bắt buộc bị từ chối sớm.

[Mục lục](README.md) · [05. Vị trí và thiết bị phòng học](05-gps-va-ble-esp32-c6.md) · [07. Luồng giảng viên](07-luong-giang-vien.md)
