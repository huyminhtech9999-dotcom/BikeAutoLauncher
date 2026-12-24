# BikeAutoLauncher — Tài liệu Kỹ thuật & Hướng dẫn Vivo Y11

Launcher xe máy Android Native Kotlin siêu nhẹ, tối ưu riêng cho **Vivo Y11 (`vivo 1906`, Android 11 / API 30, Funtouch OS 11.5, Snapdragon 439, RAM 3GB, eMMC)**.

## 1. Cấu trúc thư mục trên PC

```text
D:\Projects\BikeAutoLauncher\
├── src\                      # Mã nguồn Android Gradle (Kotlin + XML ConstraintLayout)
├── apk\app-debug.apk         # File APK debug mới nhất sau khi build (v3.4.0)
├── scripts\                  # Script PowerShell ADB Wi-Fi, cấp quyền, debloat & rollback
│   ├── adb-config.ps1        # Hàm dùng chung (resolve adb, PHONE_IP/ADB_PORT, verify target)
│   ├── connect-wifi.ps1      # Ghép nối / kết nối ADB Wi-Fi
│   ├── check-adb.ps1         # Kiểm tra IP:port, pin/nhiệt độ, quyền & Home mặc định
│   ├── grant-permissions.ps1 # Cấp WRITE_SECURE_SETTINGS, WRITE_SETTINGS & Location
│   ├── install-wifi.ps1      # Build (tùy chọn), cài đặt & tự cấp quyền qua Wi-Fi
│   ├── reconnect-wifi.ps1    # Reconnect hoặc tự quét cổng mDNS sau reboot
│   ├── debloat.ps1           # Tắt animation toàn máy, giới hạn nền & debloat an toàn (Dry-Run mặc định)
│   ├── debloat-vivo-y11.ps1  # Script debloat gói Vivo truyền thống
│   └── rollback-debloat.ps1  # Bật lại package, animation & khôi phục Home gốc
└── docs\
    ├── README.md
    └── vivo-y11-packages.md  # Danh sách package thực tế đọc từ Vivo Y11
```

## 2. Kiến trúc & Tính năng v3.4.0

- **SDK & Hardware**: `compileSdk = 34`, `minSdk = 28`, **`targetSdk = 28`** *(chủ đích để gọi trực tiếp `WifiManager.setWifiEnabled()` trên Android 11)*, bật `android:hardwareAccelerated="true"` ở cả `Application` và `MainActivity`.
- **Chế độ Siêu Nhẹ (Ultra-Low RAM Mode — `RamOptimizerHelper.kt`)**:
  - Tắt hoàn toàn animation chuyển Activity (`windowAnimations = 0`, `overridePendingTransition(0, 0)`) và bỏ cấp phát `RippleDrawable` khi bật **Ultra-Low RAM**.
  - Giãn chu kỳ polling RAM/kết nối từ `3s` → `30s` khi ở tab YouTube/TikTok; tạm ngưng hoàn toàn khi mở rộng Hub `100%` hoặc video fullscreen. Đồng hồ chỉ cập nhật theo phút (`ACTION_TIME_TICK`).
  - Tối ưu WebView cực sâu: `clearHistory()`, `clearCache(false)`, `freeMemory()` khi chuyển tab / rời app; `saveFormData = false`; **tắt geolocation** ngoài tab Google Maps; ẩn ảnh avatar/preview bình luận nặng trên YouTube và hạ mức chất lượng mặc định xuống **`<= 480p`** (khi tắt Ultra-Low RAM là `<= 720p`).
  - **Boost RAM khi mở app / nút Dọn RAM**: gọi `ActivityManager.killBackgroundProcesses()` (giữ an toàn launcher, GMS, Maps, VietMap, Shizuku), dọn `cacheDir` (giữ nguyên `custom_wallpaper.jpg`) và nếu Shizuku đang chạy sẽ chạy thêm `am kill-all` + `cmd package trim-caches 128M`.
  - Tùy chọn **Tắt hình nền Bitmap**: bỏ giải mã ảnh nền, dùng nền màu đặc `#090D12` tiết kiệm tối đa RAM.
- **Cột trái — Interactive Hub (`HubWindowHelper.kt` + `AdBlockHelper.kt`)**:
  - Tab pill **Google Maps | YouTube | TikTok** (1 `WebView` duy nhất, Desktop Chrome UA cho YouTube/TikTok, Fit-to-Frame, AdBlock whitelist an toàn, Fullscreen kép & Auto-Recovery với `t=`).
- **Cột phải — System Status Hub (`SystemStatusHelper.kt` + `ToggleControlHelper.kt`)**:
  - Đồng hồ, ngày/tháng, `% pin`, sạc, nhiệt độ `°C`, toggle trực tiếp **Wi-Fi / 4G / BT / GPS** (qua `targetSdk=28`, `WRITE_SECURE_SETTINGS`, `BluetoothAdapter`, Shizuku), RAM trống/tổng, Độ sáng, Âm lượng, **Dọn RAM | Ứng dụng | Cài đặt UI**.

## 3. Script ADB Wi-Fi & Tối ưu hệ thống Vivo Y11

```powershell
$env:PHONE_IP = "192.168.1.182"
$env:ADB_PORT = "37977"   # mặc định 5555 nếu không đặt

.\scripts\check-adb.ps1
.\scripts\install-wifi.ps1 -Build -Launch
.\scripts\grant-permissions.ps1

# Tắt animation hệ thống toàn máy (0x) + giới hạn cached process = 6 (an toàn)
.\scripts\debloat.ps1 -DisableAnimations -LimitBackground

# Xem trước hoặc thực thi debloat package Vivo (tự tạo backup)
.\scripts\debloat.ps1
.\scripts\debloat.ps1 -Apply -DisableAnimations -LimitBackground

# Hoàn tác toàn bộ (package + animation + Home gốc Vivo)
.\scripts\rollback-debloat.ps1 -RestoreAnimations -RestoreLauncher
```

## 4. Checklist hoàn tất trên Vivo Y11 (Funtouch OS 11.5)

1. **Location, `WRITE_SETTINGS` (Độ sáng), `WRITE_SECURE_SETTINGS` (GPS)**: tự động cấp qua `install-wifi.ps1` / `grant-permissions.ps1`.
2. **Pin (Không hạn chế nền)**: *Cài đặt → Pin → Tiêu thụ năng lượng nền cao → `BikeAutoLauncher`* và bật **Tự khởi chạy (Autostart)**.
3. **Shizuku (toggle 4G & Boost RAM `am kill-all`)**: cài **Shizuku**, khởi động bằng *Gỡ lỗi không dây*; chạm **4G** → chọn **Cho phép**.
4. **Đặt làm Home mặc định**: *Cài đặt → Ứng dụng & quyền → Quản lý quyền → Ứng dụng mặc định → Màn hình chính → `BikeAutoLauncher`*. (Thoát về gốc Vivo: **Ứng dụng → Thoát về hệ thống**.)
