# Ứng dụng Android cho sinh viên và giảng viên

Cả hai vai trò dùng chung một APK. Sau khi đăng nhập, ứng dụng mở giao diện theo vai trò mà API trả về.

## Cài đặt

```powershell
flutter pub get
```

## Chạy ứng dụng

```powershell
flutter run
```

Có thể đặt địa chỉ API khi chạy:

```powershell
flutter run --dart-define=API_BASE_URL=https://<máy-chủ>
```

Trước khi build Android từ bản clone mới, chạy
`python scripts/prepare_mobile_models.py`. Script sao chép Face Landmarker đã có
trong repo và tải SFace từ OpenCV Zoo, rồi kiểm tra SHA-256 của cả hai. Các file
model nằm trong Android assets và không được đưa vào Git.

## Tạo APK để cài trên điện thoại

### Bản xem FE độc lập

Chạy `./scripts/build_fe_demo_apk.ps1` để tạo APK demo tại
`dist/smartattendance-ui-demo-v1.0.13-arm64-profile.apk`. Bản này có
Application ID riêng (`com.smartattendance.frontend.demo`), tự điền tài khoản
mẫu ở màn đăng nhập, dùng dữ liệu giả trong bộ nhớ và không gọi API hay database.
Chọn sinh viên hoặc giảng viên để xem các màn hình; điểm danh khuôn mặt và mở/
đóng phiên chỉ là mô phỏng. Dữ liệu mẫu được đặt lại khi tắt ứng dụng.

Bản demo không dùng camera, GPS hoặc BLE thật và không ghi nhận điểm danh thật.
Muốn kiểm tra trên emulator x64, dùng `./scripts/build_fe_demo_apk.ps1 -EmulatorX64`.

Bản cài thật tiếp tục dùng lệnh bên dưới.

Bản profile/release không dùng địa chỉ emulator. Script kiểm tra `/health`
trước khi build và luôn bật đúng luồng nhận diện trên máy:

```powershell
$env:FLUTTER_ROOT = 'C:\duong-dan\flutter'
.\scripts\build_mobile_apk.ps1 -ApiBaseUrl 'https://ten-may-chu-cua-ban' -Profile
```

APK thử nghiệm bản 1.0.13 (build 14) xuất ra
`dist/smartattendance-v1.0.13-arm64-profile-ble-c6.apk` tại thư mục gốc dự án.
Đây là bản profile ký bằng Android Debug, chỉ để cài thử. Khi cần bản phát hành
và đã có keystore, bỏ `-Profile`; script sẽ tạo
`dist/smartattendance-mobile-first-v1.0.13-arm64-release.apk`.
Application ID `com.smartattendance.mobile.v2` và tên hiển thị
`Smart Attendance 2` cho phép cài song song với bản
`com.smartattendance.mobile`; mỗi bản có phiên đăng nhập và khóa Android
Keystore riêng. Nếu thiếu `API_BASE_URL`, ứng dụng production sẽ báo lỗi cấu
hình thay vì âm thầm gọi `10.0.2.2`.
