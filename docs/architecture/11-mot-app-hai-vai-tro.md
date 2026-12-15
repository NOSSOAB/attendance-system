# 11. Một ứng dụng, hai vai trò

[Mục lục](README.md) · [10. Cấu trúc phần mềm](10-cong-nghe-su-dung.md)

**Sau đăng nhập, ai được dùng chức năng nào?**

```mermaid
flowchart TD
  A["Mở ứng dụng"] --> B{"Còn phiên đăng nhập hợp lệ?"}
  B -->|Có| P["Portal"]
  B -->|Không| C["Chọn trường, vai trò và đăng nhập"]
  C --> D{"API xác thực và vai trò khớp?"}
  D -->|Không| C
  D -->|Có| P
  P -->|Sinh viên| S["Lịch học, điểm danh, gửi đơn và lịch sử"]
  P -->|Giảng viên| G["Lịch dạy, quản lý phiên, duyệt đơn và thống kê"]
  S --> X["Đăng xuất hoặc hết phiên"]
  G --> X
  X --> C
```

Sinh viên và giảng viên cài cùng một APK. Vai trò chọn trên màn hình đăng nhập giúp xác định loại tài khoản. Vai trò API trả về quyết định giao diện. Máy chủ kiểm tra quyền mỗi lần truy cập dữ liệu.

Ứng dụng tải các dữ liệu chính trước. Khi thông báo, đơn hoặc thống kê chưa tải được, người dùng có thể thử lại trong khi vẫn truy cập phần đã tải.

[Mục lục](README.md) · [10. Cấu trúc phần mềm](10-cong-nghe-su-dung.md)
