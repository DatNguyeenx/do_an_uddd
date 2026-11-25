<div align="center">

<img src="docs/vietdi_banner.svg" alt="Việt Đi - Khám Phá Du Lịch Việt Nam" width="100%" />

<br/>

[![Typing SVG](https://readme-typing-svg.demolab.com?font=Be+Vietnam+Pro&weight=700&size=21&duration=3200&pause=1000&color=0D9488&center=true&vCenter=true&width=720&lines=Ch%E1%BA%A1m+v%C3%A0o+t%E1%BB%ABng+mi%E1%BB%81n+di+s%E1%BA%A3n+Vi%E1%BB%87t+Nam+%F0%9F%87%BB%F0%9F%87%B3;G%E1%BB%A3i+%C3%BD+%C4%91i%E1%BB%83m+%C4%91%E1%BA%BFn%2C+c%E1%BA%A9m+nang+l%E1%BB%8Bch+tr%C3%ACnh+%26+b%E1%BA%A3n+%C4%91%E1%BB%93+s%E1%BB%91;K%E1%BA%BFt+n%E1%BB%91i+c%E1%BB%99ng+%C4%91%E1%BB%93ng+%C4%91am+m%C3%AA+kh%C3%A1m+ph%C3%A1+%26+tr%E1%BA%A3i+nghi%E1%BB%87m)](https://git.io/typing-svg)

<p>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/Google_Maps-API-34A853?style=for-the-badge&logo=googlemaps&logoColor=white" alt="Google Maps" />
</p>

</div>

---

## 🌿 Giới thiệu về Việt Đi

**Việt Đi** là ứng dụng di động hỗ trợ khám phá du lịch Việt Nam toàn diện, kết nối du khách với vẻ đẹp thiên nhiên, văn hóa và ẩm thực trải dài từ Bắc vào Nam. Ứng dụng đóng vai trò như một **người bạn đồng hành số**, giúp người dùng dễ dàng tra cứu địa danh nổi bật, định vị điểm đến trên bản đồ trực quan, đọc cẩm nang kinh nghiệm thực tế và chia sẻ hành trình cùng cộng đồng yêu du lịch.

---

## ✨ Tính năng nổi bật

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🏞️ Khám phá Địa danh & Điểm đến</h3>
      <ul>
        <li>Tra cứu danh thắng theo <b>Tỉnh/thành phố</b> và <b>Loại hình trải nghiệm</b> (Biển đảo, Văn hóa – Lịch sử, Sinh thái, Ẩm thực...).</li>
        <li>Tìm kiếm thông minh, lọc nhanh theo mức độ yêu thích và điểm đánh giá thực tế từ du khách.</li>
        <li>Lưu danh sách <b>Địa điểm yêu thích</b> để lên kế hoạch cho những chuyến đi sắp tới.</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>🗺️ Bản đồ số & Check-in Hành trình</h3>
      <ul>
        <li>Tích hợp bản đồ trực quan hiển thị tọa độ chính xác của từng địa danh du lịch.</li>
        <li>Hỗ trợ định vị vị trí, xem khoảng cách và gợi ý các điểm tham quan lân cận.</li>
        <li>Ghi dấu <b>Check-in</b> tại các điểm đến đã đặt chân qua để lưu giữ nhật ký xê dịch cá nhân.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>📖 Cẩm nang Du lịch Chuyên sâu</h3>
      <ul>
        <li>Kho bài viết hướng dẫn lịch trình, mẹo di chuyển, thời điểm lý tưởng và đặc sản địa phương.</li>
        <li>Phân loại bài viết rõ ràng theo từng chủ đề giúp người dùng dễ dàng tra cứu trước mỗi chuyến đi.</li>
        <li>Hỗ trợ tương tác, lưu bài viết và thảo luận trực tiếp dưới mỗi cẩm nang.</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>💬 Cộng đồng Chia sẻ & Đánh giá</h3>
      <ul>
        <li>Không gian để thành viên đăng bài chia sẻ khoảnh khắc, kinh nghiệm thực tế và cảm nhận chuyến đi.</li>
        <li>Hệ thống <b>Đánh giá sao & Nhận xét</b> minh bạch cho từng địa điểm du lịch.</li>
        <li>Tương tác thời gian thực qua lượt thích, bình luận và quản lý hồ sơ cá nhân.</li>
      </ul>
    </td>
  </tr>
</table>

---

## 🛠️ Công nghệ & Kiến trúc hệ thống

* **Frontend Framework:** Flutter & Dart (Cross-platform cho Android, iOS, Web).
* **State Management:** `Provider` quản lý trạng thái tập trung theo từng miền dữ liệu (`PlaceProvider`, `PostProvider`, `CommentProvider`, `AccountProvider`, `AdminProvider`).
* **Backend & Cloud:**
  * **Firebase Authentication:** Đăng ký, đăng nhập và phân quyền người dùng (`Thành viên` / `Quản trị viên`).
  * **Cloud Firestore:** Lưu trữ và đồng bộ dữ liệu thời gian thực (Địa danh, Bài viết, Đánh giá, Bình luận, Check-in).
  * **Firestore Security Rules:** Kiểm soát quyền truy cập và bảo vệ toàn vẹn dữ liệu.
* **Bản đồ & Vị trí:** Tích hợp Google Maps SDK & tọa độ địa lý cho từng điểm đến.

---

## 📂 Cấu trúc thư mục chính

```text
do_an_uddd/
├── docs/                        # Tài liệu thiết kế, sơ đồ UML & tài nguyên đồ họa
├── lib/
│   ├── config/                  # Cấu hình bản đồ & môi trường ứng dụng
│   ├── constants/               # Bảng màu chủ đạo (AppColors) & hằng số giao diện
│   ├── models/                  # Định nghĩa cấu trúc dữ liệu (Place, Post, Review, Account...)
│   ├── provider/                # Quản lý trạng thái & đồng bộ nghiệp vụ với Firestore
│   ├── screens/                 # Các màn hình chức năng (Trang chủ, Bản đồ, Cẩm nang, Cộng đồng, Admin...)
│   ├── services/                # Dịch vụ kết nối Firebase, phiên đăng nhập & khởi tạo dữ liệu
│   ├── utils/                   # Các hàm tiện ích xử lý văn bản, ngày tháng
│   └── main.dart                # Điểm khởi chạy chính của ứng dụng
├── test/                        # Bộ kiểm thử tự động & Firestore Emulator tests
├── firestore.rules              # Quy tắc phân quyền & bảo mật cơ sở dữ liệu
└── pubspec.yaml                 # Khai báo thư viện và tài nguyên dự án
```

---

## 🚀 Hướng dẫn cài đặt & Chạy ứng dụng

### 1. Yêu cầu môi trường
* **Flutter SDK:** `>= 3.0.0`
* **Dart SDK:** `>= 3.0.0`
* Thiết bị ảo (Android Emulator / iOS Simulator) hoặc thiết bị thật đã bật USB Debugging.

### 2. Các bước khởi chạy

```bash
# 1. Clone repository về máy
git clone https://github.com/DatNguyeenx/do_an_uddd.git
cd do_an_uddd

# 2. Cài đặt các gói thư viện phụ thuộc
flutter pub get

# 3. Chạy ứng dụng trên thiết bị kết nối
flutter run
```

---

## 👥 Nhóm phát triển

| Thành viên | GitHub |
| :--- | :--- |
| **DatNguyeenx** | [@DatNguyeenx](https://github.com/DatNguyeenx) |
| **xXHvngXx** | [@xXHvngXx](https://github.com/xXHvngXx) |

---

<div align="center">
  <sub>Được xây dựng với ❤️ và niềm tự hào về cảnh sắc Việt Nam · <b>Việt Đi App</b></sub>
</div>
