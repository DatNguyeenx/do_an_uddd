# Bản đồ và Firebase

Đã ghép phần cấu hình từ `do_an_uddd-main` vào dự án `do_an`.

- `lib/main.dart`: chờ `AppInitializer.initialize()` trước `runApp`, đăng ký route `/map`.
- `lib/services/app_initializer.dart`: khởi tạo Firebase trên Android; nền tảng chưa cấu hình vẫn mở được giao diện hiện có.
- `lib/firebase_options.dart`: cấu hình Firebase của nhóm (project `viet-di-app`).
- `lib/screens/map_screen.dart`: bản đồ MapLibre, thẻ điểm đi/đến, chip phương tiện kèm thời gian, bảng tuyến đường kéo lên, nút xem toàn tuyến.
- `lib/services/routes_service.dart`: gọi Goong Direction (ô tô `car`, xe máy `bike`), giải mã polyline, thông báo lỗi tiếng Việt.
- `lib/services/route_planner.dart`: trạng thái chỉ đường (phương tiện, tuyến đang chọn, đảo điểm, bỏ kết quả cũ).
- `lib/services/geocoding_service.dart`: gợi ý địa điểm Goong (`Place/AutoComplete`, `Place/Detail`) và lấy vị trí GPS (`geolocator`).
- `lib/screens/route_point_picker.dart`: trang chọn điểm đi/đến (vị trí của bạn, địa danh trong app, gợi ý Goong).
- `lib/config/map_config.dart`: hai khoá Goong `GOONG_MAP_KEY` (Map Tiles) và `GOONG_API_KEY` (REST API), có giá trị mặc định, ghi đè được bằng `--dart-define`.
- `android/app/google-services.json`: cấu hình Android Firebase của thành viên.

## Chạy

```sh
flutter pub get
flutter run -d <android-device-id>
```

Trên Windows, cần bật Developer Mode nếu Flutter báo thiếu symlink support.
Đăng nhập mẫu → Khám phá → nút bản đồ “Chỉ đường” ở hàng tiêu đề.
Từ trang chi tiết địa danh, nút “Xem bản đồ” chỉ đường tới địa danh đó.
Điểm đi cố định ở ĐH Công Thương TP.HCM; điểm đến mặc định là Chợ Bến Thành.
Các ô địa chỉ chỉ đọc; chưa có tìm kiếm địa chỉ hoặc lấy GPS.

## Bản đồ (Goong)

- Bản đồ: `maplibre_gl` với style `goong_map_web.json` của Goong.io (dữ liệu Việt Nam, nhãn tiếng Việt).
- Chỉ đường: Goong `Direction` có tuyến thay thế; ô tô dùng `vehicle=car`, xe máy dùng `vehicle=bike`. Thời gian tính theo dữ liệu giao thông Việt Nam nên sát Google Maps hơn OSRM. Goong không hỗ trợ đi bộ nên app chỉ có Ô tô và Xe máy.
- Chọn điểm: chạm ô điểm đi/đến để chọn “Vị trí của bạn” (xin quyền vị trí), địa danh trong app (lọc không dấu) hoặc gợi ý Goong khi gõ (chờ 350 ms giữa các lần gõ). Nhấn giữ bản đồ để ghim điểm đến.
- Ghi nguồn “© Goong” ở góc dưới bản đồ.
- Web và desktop hiển thị thông báo thay cho bản đồ (`test/widget_test.dart` dựa vào điều này). Thiếu khoá thì màn hình bản đồ báo “Chưa cấu hình khoá Goong”.

### Khoá Goong

Hai khoá nằm sẵn trong `lib/config/map_config.dart` (repo riêng tư của nhóm), nên chỉ cần `flutter run`. Muốn dùng khoá khác thì truyền `--dart-define=GOONG_MAP_KEY=...` và `--dart-define=GOONG_API_KEY=...`. Khoá lấy tại [account.goong.io](https://account.goong.io).

Lịch sử: Google Routes API trả 403 do khoá chỉ cho Maps SDK; sau đó dùng OpenFreeMap + OSRM nhưng thời gian bỏ qua kẹt xe, ngắn khoảng một nửa so với Google Maps. Đã thay toàn bộ bằng Goong.

## Cấu hình Android

`applicationId` dùng `com.example.viet_di` để khớp Firebase Android app đã có.
Namespace Kotlin vẫn là `com.example.do_an`; tên package Dart vẫn là `do_an`.
Nếu máy đã cài bản `com.example.do_an`, bản này sẽ là ứng dụng riêng, không nâng cấp dữ liệu bản cũ.
Muốn giữ ID cũ, đăng ký Android app `com.example.do_an` trong Firebase rồi thay cấu hình và `applicationId` tương ứng.

Không bật lớp vị trí của tôi vì chưa triển khai xin quyền GPS.

## Phạm vi Firebase

Đã tích hợp khởi tạo Firebase Core. Đăng nhập, bài viết, bình luận, cộng đồng và check-in vẫn dùng luồng dữ liệu hiện có của `do_an`.
Không chép provider của bản gửi vì chúng còn xung đột Firebase/Supabase và sẽ làm mất chức năng hiện tại.
Chưa tích hợp Firebase Auth hoặc đồng bộ Firestore. Không ghi dữ liệu lên Firebase trong quá trình ghép.
Web/iOS/desktop chưa có cấu hình Firebase; bản đồ chạy trên Android (iOS chưa thử), nền tảng khác hiển thị thông báo.

Tài liệu: [Firebase Flutter setup](https://firebase.google.com/docs/flutter/setup), [maplibre_gl](https://pub.dev/packages/maplibre_gl), [Goong API](https://docs.goong.io).

## Kiểm tra đã chạy

- `flutter test --no-pub`: đạt 100 test, trong đó `test/routes_service_test.dart` (URL Goong Direction, đọc tuyến, giải mã polyline, lỗi), `test/route_planner_test.dart` (phương tiện, chọn tuyến, đảo và đổi điểm, bảng tuyến) và `test/route_point_picker_test.dart` (gợi ý Goong, địa danh, vị trí).
- `dart analyze`: không có vấn đề.
- `flutter build apk --debug --no-pub`: thành công. Có cảnh báo tương thích Kotlin tương lai từ plugin.
- Chưa kiểm chứng bản đồ MapLibre trên thiết bị thật.
