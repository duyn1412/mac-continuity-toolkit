# mac-continuity-toolkit

Bộ công cụ tổng hợp giúp **tự động giữ ổn định và khắc phục nhanh lỗi Universal Control, Universal Clipboard và AirDrop (AWDL)** giữa các máy Mac (đặc biệt hữu ích khi dùng kèm Mac đời cũ chạy OpenCore Legacy Patcher / OCLP).

## Bao gồm những gì?

1. **[`diegonzn/apple-universal-control-fix`](https://github.com/diegonzn/apple-universal-control-fix) (`uc-watchdog`)**
   - LaunchAgent chạy nền theo dõi log `UniversalControl` theo thời gian thực.
   - Tự động khởi động lại `rapportd` / `sharingd` / `UniversalControl` khi kết nối bị rớt hoặc bị link storm / tràn RAM.
2. **[`cdamken/fix-universal-clipboard`](https://github.com/cdamken/fix-universal-clipboard)**
   - Chẩn đoán (`--check`) và sửa lỗi Universal Clipboard (copy/paste giữa Mac & iPhone/iPad/Mac khác bị kẹt) mà vẫn giữ nguyên nội dung clipboard text hiện tại.
3. **`local.uc-clipboard-watchdog` (`scripts/uc-clipboard-auto.sh`)**
   - LaunchAgent chạy mỗi 15 phút, kiểm tra bằng `fix-universal-clipboard --check`.
   - Chỉ tự động sửa khi phát hiện `WARN` hoặc `FAIL` (không làm gián đoạn lúc đang copy/paste bình thường).
4. **`fix-uc` (`scripts/fix-uc`)**
   - Lệnh khẩn cấp xử lý trường hợp **2 máy không thấy nhau ngay từ đầu** (AirDrop không gửi được / Universal Control báo `RPErrorDomain -71143` / `kNetworkErr`).
   - Tự động reset tầng Wi-Fi Direct (`awdl0`), `airportd`, `rapportd`, `sharingd`, `UniversalControl` và `fix-universal-clipboard` — hỗ trợ chạy cho cả máy hiện tại lẫn máy Mac thứ 2 qua SSH.

## Cài đặt

```bash
git clone https://github.com/duyn1412/mac-continuity-toolkit.git
cd mac-continuity-toolkit
./install.sh
```

Cài đồng thời sang máy Mac thứ 2 qua SSH:

```bash
./install.sh user@other-mac.local
```

Đảm bảo `~/.local/bin` nằm trong `PATH` (thêm vào `~/.zshrc` nếu chưa có):

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Sử dụng

- Kiểm tra trạng thái Universal Clipboard:
  ```bash
  fix-universal-clipboard --check
  ```
- Sửa nhanh khi Universal Control / AirDrop bị kẹt tầng AWDL (không cần khởi động lại máy):
  ```bash
  fix-uc                 # chạy trên máy hiện tại (và máy remote nếu đã đặt UC_IMAC_HOST)
  fix-uc local           # chỉ chạy trên máy hiện tại
  UC_IMAC_HOST=user@other-mac.local fix-uc   # chạy cho cả 2 máy
  ```
- Xem log:
  ```bash
  tail -f ~/Library/Logs/uc-watchdog.log
  tail -f ~/Library/Logs/uc-clipboard-watchdog.log
  ```

## Lưu ý chẩn đoán thực tế (Checklist khi mất kết nối)

- Nếu **AirDrop từ máy A → máy B được nhưng B → A không thấy**, kiểm tra:
  1. **Firewall / Stealth Mode** trên máy B (`System Settings > Network > Firewall > Options...`): thử tắt **Stealth Mode** nếu chặn AWDL.
  2. **Tầng `awdl0` / `airportd` bị treo**: chạy `fix-uc` trên cả 2 máy (không cần reboot).
- Cài đặt trên **cả 2 máy Mac** để `uc-watchdog` và `uc-clipboard-watchdog` giữ ổn định từ cả hai phía.

## Gỡ cài đặt

```bash
./uninstall.sh
```
