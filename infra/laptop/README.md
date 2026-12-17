# Vận hành API trên laptop

## Build và kiểm thử

Chạy bài 100 video từ thư mục gốc dự án bằng PowerShell 7. Hai file `references.json` và `probes.json` phải có trong thư mục dữ liệu kiểm thử.

```powershell
.\dist\face-load-100\run-local.ps1 -VideoVerificationWave `
  -FixtureDir '.\dist\face-video-qa\100-video-6-workers-mac-dinh' `
  -VerifyReadinessFailure
```

Bài test tạo một bản JavaScript riêng. Khi đủ 100 tài khoản mở phiên và 100 video có kết quả, nó lưu báo cáo và mã SHA-256 trong `apps/backend/.temp/laptop-artifacts`. Cờ `-VerifyReadinessFailure` dừng PostgreSQL kiểm thử để đối chiếu `/health` trả `200` và `/ready` trả `503`.

Lệnh `.\dist\laptop-preview.ps1 -Action Start` chọn bản build đã kiểm thử và kiểm tra lại SHA-256 trước khi mở API. Dùng `-BackendArtifactId` với lệnh kiểm thử để chạy lại trên một bản build đã có.

## Theo dõi qua Tailscale

`/health` kiểm tra tiến trình API. `/ready` kiểm tra kết nối PostgreSQL trung tâm và các database trường đã cấu hình. Tác vụ `SmartAttendance-EndpointMonitor` gọi `/ready` qua đường Tailscale mỗi 5 phút khi tài khoản Windows đăng nhập. Trạng thái và lịch sử đổi trạng thái nằm trong `%LOCALAPPDATA%\SmartAttendanceLaptopPreview\monitor`.

Chạy `.\infra\laptop\install-endpoint-monitor.ps1` để đăng ký lại tác vụ. Script `check-endpoint.ps1` nhận `-Endpoint` để kiểm tra một URL `/ready` từ máy Windows khác. Phép đo từ laptop chạy được khi laptop còn hoạt động.
