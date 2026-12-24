# 🏍️ BikeAutoLauncher v3.4.0

**Màn hình điều khiển xe máy siêu nhẹ dành cho điện thoại Android cũ hoặc cấu hình thấp**  
*(Ultra-lightweight motorcycle dashboard launcher for older and low-spec Android phones)*

---

## 🇻🇳 PHẦN 1: TIẾNG VIỆT

### 1. Vì sao làm dự án này?
Nhiều điện thoại Android cũ hoặc cấu hình không mạnh (ít RAM, chip phổ thông, bộ nhớ chậm — như máy thử nghiệm thực tế Vivo Y11 RAM 3GB, Android 11) thường gặp vấn đề khi gắn lên xe máy:
* **Dễ giật lag, nóng máy** khi vừa xem bản đồ dẫn đường vừa mở nhạc hoặc video.
* **Màn hình gốc quá nặng**, chạy nhiều dịch vụ ngầm không cần thiết lúc đi đường.
* **Khó bấm nhanh** các nút quan trọng (Wi-Fi, 4G, GPS, tăng giảm sáng) khi đang di chuyển.

### 2. Người dùng được lợi gì?
* **Tận dụng lại máy cũ:** Giải phóng bộ nhớ để máy chạy mượt hơn, tập trung tài nguyên cho bản đồ dẫn đường.
* **Gọn gàng trong 1 màn hình:** Không cần chuyển qua lại nhiều ứng dụng.
* **Cài đặt an toàn, dễ quay lại:** Toàn bộ bước tối ưu đều có chế độ **chạy thử trước** và có thể **khôi phục về mặc định chỉ với 1 lệnh**.

### 3. Bố cục màn hình (2 cột trực quan)
* **Cột trái — Trung tâm tương tác (Bản đồ & Giải trí):**
  * Chuyển nhanh giữa **Google Maps | YouTube | TikTok**.
  * Có nút **Mở app đầy đủ** để nhảy thẳng sang ứng dụng gốc trên máy: Google Maps (chế độ xe máy), VietMap Live (dẫn đường dự phòng), YouTube ReVanced, TikTok Lite.
* **Cột phải — Bảng trạng thái hệ thống:**
  * Hiện đồng hồ, ngày/tháng, `% pin`, trạng thái sạc, nhiệt độ máy (`°C`) và dung lượng RAM đang trống.
  * Nút bật/tắt nhanh **Wi-Fi / 4G / Bluetooth / GPS**, thanh chỉnh **Độ sáng / Âm lượng**.
  * Nút **Dọn RAM | Ứng dụng | Cài đặt giao diện** (chỉnh tỷ lệ 2 cột, màu sắc, ngôn ngữ Việt/Anh, chế độ kính mờ).

### 4. Cách nó hoạt động (Giải thích dễ hiểu)
* **Dùng chung 1 khung web (1 WebView duy nhất):** Thay vì mở 3 trình duyệt riêng gây tốn RAM, cả 3 tab Bản đồ / YouTube / TikTok dùng chung 1 khung web. Đổi tab xong, ứng dụng tự xóa bớt lịch sử và bộ nhớ đệm cũ.
* **Chế độ Siêu Nhẹ (Ultra-Low RAM):**
  * Tắt các hiệu ứng chuyển cảnh mượt nhưng nặng máy.
  * Giảm tần suất kiểm tra thông số pin/RAM (từ `3 giây/lần` xuống `30 giây/lần` khi xem video; tạm dừng khi xem toàn màn hình).
  * Tự động tắt định vị GPS ở các tab không phải bản đồ, ẩn ảnh đại diện/bình luận nặng trên YouTube và hạ chất lượng video mặc định xuống **`≤ 480p`** để máy đỡ nóng và tốn ít RAM.
  * Có tùy chọn dùng nền màu trơn (`#090D12`) thay vì nạp ảnh nền.
* **Dọn RAM thông minh (RAM Boost):** Đóng các ứng dụng chạy ngầm dư thừa nhưng **bảo vệ an toàn** các app quan trọng (màn hình chính, dịch vụ Google, Google Maps, VietMap, Shizuku). Nếu máy có bật **Shizuku** (công cụ cấp quyền nâng cao không cần root), nó sẽ dọn sâu hơn nữa.
* **Vì sao dùng chuẩn cũ (`targetSdk = 28`)?** Các bản Android mới (từ Android 10 trở lên) chặn ứng dụng tự bật/tắt Wi-Fi trực tiếp. Dự án chủ đích giữ mức tương thích này để nút Wi-Fi trên màn hình xe bấm là ăn ngay.

### 5. So sánh nhanh
| Tiêu chí | BikeAutoLauncher v3.4.0 | Màn hình gốc của máy | Android Auto / App xe hơi |
| :--- | :--- | :--- | :--- |
| **Máy cấu hình yếu** | Tối ưu riêng cho RAM ít | Nhiều dịch vụ ngầm, dễ chậm | Thường đòi hỏi máy/đầu xe mạnh |
| **Bản đồ + Video cùng lúc** | Chia 2 cột trên 1 màn hình | Phải bấm thoát ra/vào lại | Hạn chế video khi di chuyển |
| **Nút bật/tắt nhanh** | Có sẵn ngay trên màn hình | Phải kéo thanh thông báo/mở Cài đặt | Phụ thuộc từng hãng xe |
| **Khôi phục về như cũ** | **1 lệnh PowerShell** | Mặc định | Khó can thiệp |

### 6. Cấu trúc thư mục
```text
BikeAutoLauncher/
├── src/        # Mã nguồn ứng dụng (Android Kotlin)
├── apk/        # File cài đặt app-debug.apk (v3.4.0)
├── scripts/    # Bộ lệnh PowerShell cài qua Wi-Fi, cấp quyền, dọn máy & khôi phục
└── docs/       # Tài liệu hướng dẫn & danh sách ứng dụng máy thử nghiệm
```

### 7. Cách cài đặt & tối ưu qua Wi-Fi (PowerShell)
```powershell
$env:PHONE_IP = "IP điện thoại của bạn"
$env:ADB_PORT = "Port điện thoại của bạn" # mặc định 5555 nếu không đặt

# Kiểm tra kết nối, cài app và tự động cấp quyền (Vị trí, Độ sáng, GPS)
.\scripts\check-adb.ps1
.\scripts\install-wifi.ps1 -Build -Launch
.\scripts\grant-permissions.ps1

# Tắt hiệu ứng thừa toàn máy & giới hạn số app chạy ngầm
.\scripts\debloat.ps1 -DisableAnimations -LimitBackground

# Xem trước các app rác sẽ tắt (Dry-Run - chưa xóa gì cả)
.\scripts\debloat.ps1

# Thực sự áp dụng (tự tạo bản sao lưu trước khi làm)
.\scripts\debloat.ps1 -Apply -DisableAnimations -LimitBackground

# Khôi phục toàn bộ về mặc định ban đầu nếu muốn
.\scripts\rollback-debloat.ps1 -RestoreAnimations -RestoreLauncher
```

> **Lưu ý nhỏ sau khi cài:** Bật quyền *Chạy nền / Tự khởi chạy* cho `BikeAutoLauncher` trong Cài đặt Pin, bật **Shizuku** (nếu muốn bấm nút 4G trực tiếp và dọn RAM sâu), rồi đặt `BikeAutoLauncher` làm Màn hình chính mặc định.

---

## 🇬🇧 PART 2: ENGLISH

### 1. Why This Project Exists
Older or entry-level Android phones (low RAM, basic processors, slower storage—field-tested on a 3GB RAM Vivo Y11 running Android 11) struggle when used as motorcycle dashboards:
* They **stutter or overheat** when running navigation maps and media at the same time.
* Stock OEM launchers keep **unnecessary background services** running.
* Important toggles (Wi-Fi, 4G, GPS, brightness) take **too many taps** while riding.

### 2. Key Benefits
* **Repurpose older phones:** Frees up memory so navigation stays smooth and reliable.
* **Everything in one view:** No more constantly switching between apps.
* **Safe to try, easy to undo:** System optimization scripts run in **preview mode (Dry-Run)** first and can be **undone with a single command**.

### 3. Screen Layout (2-Column Cockpit)
* **Left Column — Interactive Hub:** Switch between **Google Maps | YouTube | TikTok**, plus **Open Full App** shortcuts for installed apps (Google Maps two-wheeler mode, VietMap Live, YouTube ReVanced, TikTok Lite).
* **Right Column — System Status:** Shows clock, date, battery `%`, charging state, temperature (`°C`), free RAM, quick toggles (**Wi-Fi / 4G / BT / GPS**), **Brightness / Volume** sliders, and **Clean RAM | Apps | UI Settings**.

### 4. How It Works (In Plain English)
* **Single shared web view:** Instead of running three heavy browser windows, Maps, YouTube, and TikTok share one view. Switching tabs automatically clears old history and cache.
* **Ultra-Low RAM Mode:** Turns off decorative animations, slows down background status checks (from `3s` to `30s` during video; paused in fullscreen), disables GPS outside Maps, hides heavy YouTube avatars/comments, caps default video quality at **`≤ 480p`**, and offers a solid-color background (`#090D12`).
* **Smart RAM Boost:** Closes unneeded background apps while **protecting essentials** (launcher, Google Services, Maps, VietMap, Shizuku). Goes even deeper if **Shizuku** (a no-root advanced permission helper) is running.
* **Why `targetSdk = 28`?** Newer Android versions block apps from toggling Wi-Fi directly. Targeting API 28 keeps the dashboard's Wi-Fi button working with a single tap.

### 5. Quick Comparison
| Feature | BikeAutoLauncher v3.4.0 | Stock Phone Launcher | Android Auto / Car Apps |
| :--- | :--- | :--- | :--- |
| **Low-spec hardware** | Purpose-built for low RAM | Heavy background bloat | Often needs stronger specs |
| **Maps + Media together** | 2-column split view | Constant app switching | Video restricted while moving |
| **Quick controls** | Right on the dashboard | Buried in menus/shade | Depends on the vehicle |
| **Going back to stock** | **1 PowerShell command** | Default | Limited control |

### 6. Project Structure & Quick Start
Same folder structure (`src/`, `apk/`, `scripts/`, `docs/`) and PowerShell commands shown in the Vietnamese section above.
