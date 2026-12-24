# Danh sách Package & Snapshot Vivo Y11 (`vivo 1906`)

Thu thập trực tiếp qua ADB Wi-Fi từ thiết bị:
- **Target**: `192.168.1.182:37037`
- **Model**: `vivo 1906` (Vivo Y11)
- **Android / API**: `11` / `API 30`
- **Funtouch OS**: `11.5`
- **Màn hình**: `720x1544` (Physical density: `320`, Override density: `288` → ngang ≈ `857×400 dp`)
- **Home mặc định ban đầu**: `com.bbk.launcher2/.Launcher`

## 1. Các ứng dụng cốt lõi đã phát hiện

| Chức năng | Package thực tế trên máy | Ghi chú trong `BikeAutoLauncher` |
|---|---|---|
| Google Maps | `com.google.android.apps.maps` | Nút **Mở app đầy đủ** ở tab Maps ưu tiên mode `two-wheeler` |
| VietMap Live | `vn.vietmap.live` | Fallback dẫn đường + hiển thị trong App Drawer |
| YouTube (ReVanced) | `app.revanced.android.youtube` | Nút **Mở app đầy đủ** ở tab YouTube |
| TikTok Lite | `com.zhiliaoapp.musically.go` | Nút **Mở app đầy đủ** ở tab TikTok |
| Stock Launcher | `com.bbk.launcher2` | Nút **Thoát về hệ thống** & rollback ưu tiên về đây |

## 2. Danh sách ứng dụng bên thứ 3 đang cài (`pm list packages -3`)

- `app.revanced.android.gms`
- `app.revanced.android.youtube`
- `com.cloudflare.onedotonedotonedotone`
- `com.cybercat.acbridge`
- `com.example.kinginstaller`
- `com.github.slashmax.aabrowser`
- `com.google.android.apps.authenticator2`
- `com.google.android.safetycore`
- `com.google.android.verifier`
- `com.microsoft.appmanager`
- `com.shihab.diplay`
- `com.shopee.vn`
- `com.sony.songpal.mdr`
- `com.twitter.android`
- `com.zhiliaoapp.musically.go`
- `gb.xxy.hr`
- `org.telegram.messenger`
- `org.zwanoo.android.speedtest`
- `ph.spacedesk.beta`
- `ru.zdevs.zarchiver`
- `vn.vietmap.live`

## 3. Package bloatware an toàn có thể `disable-user` (RAM 3GB)

Được quản lý trong `scripts\debloat-vivo-y11.ps1` (mặc định Dry-Run, thêm `-Apply` để thực thi, tự backup):
- `com.vivo.magazine` (Khóa tạp chí)
- `com.vivo.globalsearch` (Tìm kiếm nhanh Vivo)
- `com.vivo.unionpay`
- `com.vivo.easyshare`
- `com.vivo.ewarranty`
- `com.vivo.scanner`
- `com.vivo.livewallpaper.coffeetime`, `.coralsea`, `.floatingcloud`, `.silk`, `com.vlife.vivo.wallpaper`
- `com.bbk.photoframewidget`, `com.bbk.scene.indoor`, `com.yozo.vivo.office`
- `com.vivo.gamecube`, `com.vivo.gametrain`, `com.vivo.gamewatch`
- `com.vivo.doubletimezoneclock`, `com.vivo.dream.clock`, `com.vivo.dream.weather`
- `com.vivo.smartshot`, `com.vivo.floatingball`
- `com.android.browser`

> **Không đụng vào**: `com.bbk.launcher2`, `com.vivo.permissionmanager`, `com.vivo.daemonService`, `com.google.android.gms`, `com.google.android.apps.maps`, WebView, bàn phím, điện thoại/SMS.

## 4. Lệnh khôi phục nhanh (Rollback)

```powershell
# Bật lại toàn bộ package từ bản backup gần nhất
.\scripts\rollback-debloat.ps1

# Hoặc khôi phục luôn cả Home Launcher mặc định của Vivo
.\scripts\rollback-debloat.ps1 -RestoreLauncher
```
