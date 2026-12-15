# 10. Cấu trúc phần mềm

[Mục lục](README.md) · [09. Triển khai trên laptop](09-trien-khai-he-thong.md) · [11. Một ứng dụng, hai vai trò](11-mot-app-hai-vai-tro.md)

**Mỗi lớp trong mã chịu trách nhiệm gì?**

```mermaid
flowchart TD
  subgraph Mobile["Flutter"]
    V["Màn hình theo vai trò"] --> C["StudentController hoặc LecturerController"]
    C --> A["Các dịch vụ API"]
    V --> F["AttendanceFlow"]
    F --> H["Camera, BLE và GPS"]
    F --> A
    A --> T["AppHttpClient"]
  end
  subgraph Host["NestJS"]
    T -->|HTTPS| G["Xác thực JWT và vai trò"]
    G --> R["Controller nhận yêu cầu"]
    R --> S["Service xử lý nghiệp vụ"]
    S --> P["Prisma chọn cơ sở dữ liệu"]
  end
  P --> D[("PostgreSQL")]
```

Flutter tổ chức theo tính năng. Controller quản lý trạng thái giao diện, dịch vụ API chuyển yêu cầu và AppHttpClient xử lý thời gian chờ cùng phiên hết hạn. AttendanceFlow điều phối thao tác thiết bị khi điểm danh.

Backend là một ứng dụng NestJS chia thành các module. Controller nhận yêu cầu và chuyển cho service thực thi quy tắc nghiệp vụ. Các module cùng chạy trong một tiến trình. Prisma quản lý truy vấn và giao dịch.

[Mục lục](README.md) · [09. Triển khai trên laptop](09-trien-khai-he-thong.md) · [11. Một ứng dụng, hai vai trò](11-mot-app-hai-vai-tro.md)
