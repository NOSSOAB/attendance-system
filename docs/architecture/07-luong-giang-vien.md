# 07. Luồng giảng viên

[Mục lục](README.md) · [06. Xử lý yêu cầu tại máy chủ](06-hoat-dong-may-chu-ec2.md) · [08. Cơ sở dữ liệu](08-co-so-du-lieu.md)

**Giảng viên mở phiên, theo dõi và chốt lớp ra sao?**

```mermaid
sequenceDiagram
  actor GV as Giảng viên
  participant A as Ứng dụng
  participant B as NestJS
  participant D as PostgreSQL
  GV->>A: Chọn lớp phụ trách và mở phiên
  A->>B: Yêu cầu tạo phiên theo lịch
  B->>D: Kiểm tra quyền và tạo phiên
  B-->>A: Mã phiên và giờ đóng
  loop Khi đang xem màn hình điểm danh
    A->>B: Tải lại danh sách lớp
    B-->>A: Trạng thái từng sinh viên
  end
  opt Điểm danh bù khi phiên mở
    GV->>A: Chọn sinh viên và lý do
    A->>B: Gửi bản sửa kèm phiên bản dữ liệu
    B->>D: Kiểm tra xung đột và giữ phiên mở
  end
  GV->>A: Chốt phiên
  A->>B: Yêu cầu đóng
  B->>D: Ghi vắng cho người còn thiếu và đóng phiên
  B-->>A: Trả danh sách đã chốt
```

Ứng dụng đề xuất phiên 15 phút và tải lại chi tiết lớp mỗi 15 giây khi màn hình điểm danh đang hiển thị. Trạng thái có thể cập nhật chậm một nhịp. Nếu dữ liệu đã thay đổi khi giảng viên sửa, API báo xung đột để tải lại.

## Xử lý đơn xin nghỉ hoặc đến muộn

```mermaid
flowchart LR
  A["Sinh viên chọn buổi và gửi lý do"] --> B["API kiểm tra lịch học và đơn trùng"]
  B --> C["Giảng viên phụ trách xem đơn"]
  C --> D{"Quyết định"}
  D -->|Duyệt| E["Lưu quyết định và thông báo"]
  D -->|Từ chối| E
  E --> F["Sinh viên xem kết quả"]
```

Mỗi đơn chỉ được xử lý một lần. Duyệt đơn không tự chuyển trạng thái điểm danh thành có mặt.

[Mục lục](README.md) · [06. Xử lý yêu cầu tại máy chủ](06-hoat-dong-may-chu-ec2.md) · [08. Cơ sở dữ liệu](08-co-so-du-lieu.md)
