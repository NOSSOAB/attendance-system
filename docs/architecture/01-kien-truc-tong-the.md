# 01. Kiến trúc tổng thể

[Mục lục](README.md) · [02. Hai cách xử lý khuôn mặt](02-kien-truc-cu-va-moi.md)

**Điện thoại, thiết bị phòng học và máy chủ trao đổi gì?**

```mermaid
flowchart TB
  U["Sinh viên và giảng viên"] --> F["Một ứng dụng Flutter trên Android"]
  F --> S["Giao diện sinh viên"]
  F --> G["Giao diện giảng viên"]
  E["ESP32-C6 trong phòng"] -->|BLE| S
  S --> M["Camera, MediaPipe, SFace và GPS"]
  M -->|Kết quả xác minh và dữ liệu vị trí| T["HTTPS qua Tailscale Funnel"]
  G -->|Quản lý lớp và phiên| T
  T --> N["NestJS trên laptop"]
  N --> P["Prisma"]
  P --> D[("PostgreSQL trong Docker")]
  classDef app fill:#dbeafe,stroke:#2563eb,color:#172554
  classDef host fill:#dcfce7,stroke:#15803d,color:#14532d
  class F,S,G,M app
  class N,P,D host
```

Điện thoại trích xuất vector khuôn mặt. API đối chiếu vector với mẫu của tài khoản và quyết định có ghi nhận điểm danh hay không. Giảng viên theo dõi kết quả qua cùng API.

Mũi tên biểu diễn luồng dữ liệu chính. Ứng dụng cũng gọi API để đăng nhập, tải lịch và xin thử thách khuôn mặt. ESP32-C6 phát tín hiệu tại phòng học.

[Mục lục](README.md) · [02. Hai cách xử lý khuôn mặt](02-kien-truc-cu-va-moi.md)
