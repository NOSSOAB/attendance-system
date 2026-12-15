# 02. Hai cách xử lý khuôn mặt

[Mục lục](README.md) · [01. Kiến trúc tổng thể](01-kien-truc-tong-the.md) · [03. Luồng điểm danh sinh viên](03-luong-diem-danh-sinh-vien.md)

**Vì sao chuyển xử lý ảnh xuống điện thoại?**

```mermaid
flowchart TB
  subgraph old["Luồng cũ, tùy chọn"]
    A["Ảnh từ camera"] --> B["API và dịch vụ Python Face Auth"]
    B --> C["ArcFace trên máy chủ"]
  end
  subgraph current["Luồng mobile-first đang dùng"]
    D["Khung hình trên Android"] --> E["MediaPipe và SFace"]
    E --> F["Vector, số đo thử thách và chữ ký"]
    F --> G["NestJS đối chiếu mẫu"]
  end
  C --> H["API xét điều kiện điểm danh"]
  G --> H
```

Khi nhiều người cùng điểm danh, mỗi điện thoại xử lý khung hình của chính mình. Máy chủ tiếp nhận kết quả gọn hơn và vẫn chịu trách nhiệm đối chiếu danh tính, kiểm tra phiên và ghi dữ liệu.

Cấu hình mobile-first không cần dịch vụ Python xử lý từng khung hình. Số worker Python của luồng cũ không cho biết sức chứa của luồng này. Cần đo riêng trên thiết bị và mạng thực tế.

[Mục lục](README.md) · [01. Kiến trúc tổng thể](01-kien-truc-tong-the.md) · [03. Luồng điểm danh sinh viên](03-luong-diem-danh-sinh-vien.md)
