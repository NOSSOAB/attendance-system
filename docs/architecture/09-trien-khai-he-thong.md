# 09. Triển khai trên laptop

[Mục lục](README.md) · [08. Cơ sở dữ liệu](08-co-so-du-lieu.md) · [10. Cấu trúc phần mềm](10-cong-nghe-su-dung.md)

**Điện thoại dùng 4G kết nối tới laptop thế nào?**

```mermaid
flowchart TB
  A["Điện thoại qua Wi-Fi hoặc 4G"] -->|HTTPS| F["Tên miền Tailscale Funnel"]
  subgraph PC["Laptop Windows"]
    T["Tailscale"] -->|127.0.0.1:3008| N["Node.js chạy NestJS"]
    N --> P["Prisma"]
    P -->|127.0.0.1:55440| D[("PostgreSQL 16 trong Docker")]
  end
  F --> T
  E["ESP32-C6 trong phòng"] -->|BLE cự ly gần| A
```

APK gọi địa chỉ HTTPS của Funnel. Điện thoại có thể dùng mạng khác laptop và không cần tham gia mạng Tailscale riêng. Funnel công khai điểm truy cập HTTPS nên API vẫn xác thực và phân quyền từng yêu cầu.

Địa chỉ 127.0.0.1 trong sơ đồ thuộc laptop. API chạy trực tiếp bằng Node.js. Docker ánh xạ cổng 55440 của laptop tới cổng 5432 của PostgreSQL. Máy phải thức, có mạng và các dịch vụ phải hoạt động để nhận yêu cầu.

**Theo dõi vận hành.** Đường dẫn /health kiểm tra tiến trình. Đường dẫn /ready kiểm tra khả năng phục vụ cùng kết nối cơ sở dữ liệu. EC2 và Caddy thuộc phương án triển khai trước đây.

[Mục lục](README.md) · [08. Cơ sở dữ liệu](08-co-so-du-lieu.md) · [10. Cấu trúc phần mềm](10-cong-nghe-su-dung.md)
