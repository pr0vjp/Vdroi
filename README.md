# Vdroi — Giả lập Android 14 gọn nhẹ

**Vdroi** là trình quản lý máy ảo **Android 14** có sẵn **CH Play** dành cho **Windows 10/11 (64-bit)**, **macOS (Apple Silicon M1–M4 & Intel)** và **Linux (x86_64)** — mã nguồn mở theo giấy phép **GNU GPL v3.0** (bản clone & đổi tên từ [svfuns/Vietdroid](https://github.com/svfuns/Vietdroid)).

- Giấy phép: **GNU General Public License v3.0** (`LICENSE`)
- Bản cục bộ mặc định **tắt gửi telemetry** và **tắt tự động cập nhật từ máy chủ gốc** để chạy độc lập trên máy.

---

## Tính năng nổi bật (v1.23.12.12.16.06)

- **Đầy đủ 4 nền tảng:** Windows 10/11 (64-bit), macOS Apple Silicon (M1–M4 native ARM64), macOS Intel (x86_64) và Linux x64 (`.deb` / `.tar.gz`).
- **100 mẫu điện thoại Android thật** (Google Pixel, Samsung Galaxy, Xiaomi, OPPO, vivo, OnePlus, realme, Sony, ASUS, HONOR...) với tài khoản, dữ liệu và thông số tách biệt từng máy.
- **Chạy nhiều máy ảo song song** cùng lúc, kéo giãn & ghi nhớ kích thước cửa sổ tự do.
- **4 chế độ hiệu năng linh hoạt:**
  - **Siêu nhẹ:** 2 nhân CPU · 2 GB RAM · Mở nhanh (tự chọn mặc định cho máy cấu hình thấp ≤ 8 GB RAM).
  - **Mượt:** 4 nhân CPU · 3 GB RAM · 45 Hz cho sử dụng hằng ngày.
  - **Chơi game:** 6 nhân CPU · 4 GB RAM · 720p · 60 Hz · tăng tốc GPU.
  - **Tối đa:** Khai thác tối đa nhân CPU, RAM (tối đa 75% máy), độ phân giải gốc & GPU.
- **Bật Root riêng từng máy (`adb root / su`)** bằng ảnh Android 14 chính chủ từ Google.
- **Proxy riêng từng máy:** Hỗ trợ **HTTP / HTTPS** và **SOCKS5** (có xác thực user/pass, cầu nối nội bộ riêng từng máy) kèm nút **Test IP** kiểm tra trực tiếp.
- **Tự động tải Android 14 chính chủ** từ máy chủ Google Android SDK.

---

## 1. Chạy trực tiếp từ mã nguồn (nhanh nhất)

### Yêu cầu
- Python **3.11+** có sẵn `tkinter` (`python3-tk` trên Ubuntu/Debian)

### Chạy ngay
- **Windows:**
  ```powershell
  python Vdroi.pyw
  ```
  *(hoặc nhấp đúp `Vdroi.pyw` nếu Python đã liên kết `.pyw`)*
- **macOS / Linux:**
  ```bash
  python3 Vdroi.pyw
  ```
- **Linux — Bật tăng tốc phần cứng KVM (chạy 1 lần rồi đăng nhập lại):**
  ```bash
  sudo usermod -aG kvm "$USER"
  ```

---

## 2. Đóng gói bản cài đặt cho từng hệ điều hành

- **Windows (`.exe` + `Vdroi-Setup.exe`):**
  ```powershell
  pip install pyinstaller certifi
  .\installer\build-installer.ps1 -SkipSign
  ```
- **macOS (`Vdroi.app` + `.dmg`):**
  ```bash
  pip3 install pyinstaller certifi
  chmod +x installer/build-macos.sh
  ./installer/build-macos.sh
  ```
- **Linux (`.tar.gz` + `.deb`):**
  ```bash
  pip3 install pyinstaller certifi
  chmod +x installer/build-linux.sh
  ./installer/build-linux.sh
  ```

---

## 3. Sử dụng nhanh

- **Tạo máy:** Bấm **+ Tạo máy** → tìm trong 100 mẫu điện thoại → chọn thư mục lưu → **Tạo**.
- **Đổi tên máy:** Bấm biểu tượng cây bút bên cạnh tên máy hoặc nhấn phím **F2**.
- **Ghim lối tắt Desktop:** Chọn máy → bấm **Thêm vào Desktop**.
- **Bật Root / Proxy:** Tích chọn **Bật Root (adb root / su)** hoặc cấu hình **Proxy riêng** (HTTP/SOCKS5) cho từng máy rồi bấm **Test** trước khi khởi động.
- **Thư mục dữ liệu riêng của Vdroi:**
  - Windows: `%LOCALAPPDATA%\Vdroi` và `D:\Vdroi-AVD`
  - macOS: `~/Library/Application Support/Vdroi` và `~/Vdroi-AVD`
  - Linux: `~/.local/share/Vdroi` và `~/Vdroi-AVD`

---

## 4. Xử lý các lỗi thường gặp

- **Thiếu tăng tốc ảo hóa:**
  - *Windows:* Bật **Windows Hypervisor Platform** trong *Turn Windows features on or off* (và bật Intel VT-x / AMD-V trong BIOS) rồi khởi động lại.
  - *Linux:* Chạy `sudo usermod -aG kvm $USER` và đăng nhập lại.
- **CH Play tự thoát khi đăng nhập:** Dừng máy → đổi **Đồ họa** sang **Tương thích (OpenGL)** → Khởi động lại.
- **Màn hình đen / đứng hình:** Thử chuyển **Đồ họa** sang **Kết xuất bằng CPU** (ứng dụng thường) hoặc **GPU của máy** (game 3D).
- **Mở nhanh chế độ Siêu nhẹ bị lỗi:** Bấm **Dừng** → bấm **Khởi động lại** (không mất dữ liệu).
- **Không đủ dung lượng:** Cần tối thiểu **6 GB** trống để tải Android 14 và tạo máy ảo.

---

## Bản quyền

**Vdroi** là bản chỉnh sửa dựa trên mã nguồn mở **VietDroid** (Bản quyền gốc © 2026 **Vietdroid.com**).  
Dự án được phát hành theo giấy phép **GNU General Public License v3.0 (GPL-3.0)** — xem chi tiết trong tệp [LICENSE](LICENSE).
