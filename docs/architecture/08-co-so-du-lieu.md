# 08. Cơ sở dữ liệu

[Mục lục](README.md) · [07. Luồng giảng viên](07-luong-giang-vien.md) · [09. Triển khai trên laptop](09-trien-khai-he-thong.md)

**Lớp học, lịch, phiên và bản ghi liên hệ thế nào?**

```mermaid
erDiagram
  Course ||--o{ CourseOffering : offers
  CourseOffering ||--o{ CourseOfferingEnrollment : contains
  Student ||--o{ CourseOfferingEnrollment : joins
  CourseOffering |o--o{ Schedule : schedules
  Lecturer ||--o{ ScheduleLecturer : teaches
  Schedule ||--o{ ScheduleLecturer : assigns
  Schedule ||--o{ AttendanceSession : opens
  AttendanceSession ||--o{ AttendanceRecord : contains
  Student ||--o{ AttendanceRecord : receives
  Schedule ||--o{ LeaveRequest : concerns
  Student ||--o{ LeaveRequest : submits
  Student ||--o{ StudentNotification : receives
```

Sơ đồ rút gọn các quan hệ nghiệp vụ. Một học phần có thể có nhiều lớp mở. Sinh viên đăng ký lớp qua CourseOfferingEnrollment. Lịch cũ chưa gắn lớp học phần có thể dùng lớp quản lý. ScheduleLecturer hỗ trợ nhiều giảng viên cùng phụ trách.

| Bảng | Tổ hợp duy nhất |
| --- | --- |
| AttendanceSession | Lịch và ngày học |
| AttendanceRecord | Phiên và sinh viên |
| LeaveRequest | Sinh viên, lịch và ngày học |

## Phân chia dữ liệu

```mermaid
flowchart TB
  N["NestJS và Prisma"] --> C[("Trung tâm: trường và xác minh mặt")]
  N --> H["HUCE"]
  N --> T["HUST"]
  H --> HS[("Sinh viên HUCE")]
  H --> HL[("Giảng viên HUCE")]
  T --> TS[("Sinh viên HUST")]
  T --> TL[("Giảng viên HUST")]
```

Cấu hình laptop có năm cơ sở dữ liệu trong một PostgreSQL. Dữ liệu lịch, phiên, điểm danh và đơn nằm ở cơ sở dữ liệu sinh viên theo trường. API giảng viên truy cập dữ liệu lớp theo phạm vi được phân công.

[Mục lục](README.md) · [07. Luồng giảng viên](07-luong-giang-vien.md) · [09. Triển khai trên laptop](09-trien-khai-he-thong.md)
