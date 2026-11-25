# Bản đồ và Firebase

Đã ghép phần cấu hình từ `do_an_uddd-main` vào dự án `do_an`.

- `lib/main.dart`: chờ `AppInitializer.initialize()` trước `runApp`, đăng ký route `/map`.
- `lib/services/app_initializer.dart`: khởi tạo Firebase trên Android; nền tảng chưa cấu hình vẫn mở được giao diện hiện có.
- `lib/firebase_options.dart`: cấu hình Firebase của nhóm (project `viet-di-app`).
- `lib/screens/map_screen.dart`: bản đồ MapLibre, thẻ điểm đi/đến, chip phương tiện kèm thời gian, bảng tuyến đường kéo lên, nút xem toàn tuyến.
- `lib/services/routes_service.dart`: gọi OSRM, đọc tuyến chính và tuyến thay thế, thông báo lỗi tiếng Việt.
- `lib/services/route_planner.dart`: trạng thái chỉ đường (phương tiện, tuyến đang chọn, đảo điểm, bỏ kết quả cũ).
- `lib/services/map_style.dart`: tải style OpenFreeMap và đổi nhãn sang tên tiếng Việt (`name:vi`).
- `lib/config/map_config.dart`: địa chỉ style và máy chủ OSRM, ghi đè bằng `--dart-define=MAP_STYLE_URL=...` và `--dart-define=OSRM_BASE_URL=...`.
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

## Bản đồ (OpenStreetMap)

Không cần khoá API, không cần Google Cloud.

- Bản đồ: `maplibre_gl` với style Liberty của OpenFreeMap (`https://tiles.openfreemap.org/styles/liberty`), dữ liệu OpenStreetMap.
- Chỉ đường: OSRM trên máy chủ FOSSGIS (`https://routing.openstreetmap.de`), hồ sơ `routed-car` cho ô tô và xe máy, `routed-foot` cho đi bộ. OSRM không có hồ sơ xe máy nên thời gian xe máy đang tính theo ô tô; app ghi rõ điều này.
- Đường đi màu xanh có viền, tuyến thay thế màu xám (chạm để chọn), thời gian và quãng đường ở bảng dưới.
- Nhãn bản đồ hiện tên tiếng Việt khi OSM có `name:vi`; thêm nhãn “Quần đảo Hoàng Sa (Việt Nam)” và “Quần đảo Trường Sa (Việt Nam)” ở mức thu nhỏ.
- Phải giữ ghi nguồn OpenStreetMap/OpenFreeMap (nút “i” trên bản đồ và dòng chữ cuối bảng tuyến).
- Máy chủ FOSSGIS là dịch vụ công cộng miễn phí, chỉ hợp với demo; mỗi lần chỉ đường gửi 2 yêu cầu (tuyến đang chọn và thời gian đi bộ hoặc lái xe). Dùng lâu dài thì tự dựng OSRM rồi trỏ `OSRM_BASE_URL` tới đó.
- Web và desktop hiển thị thông báo thay cho bản đồ (`test/widget_test.dart` dựa vào điều này).

Trước đây dùng Google Maps + Routes API nhưng Routes API trả 403: khoá chỉ được phép dùng Maps SDK for Android (Geocoding cũng bị chặn). Đã bỏ khoá Google khỏi dự án.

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

Tài liệu: [Firebase Flutter setup](https://firebase.google.com/docs/flutter/setup), [maplibre_gl](https://pub.dev/packages/maplibre_gl), [OpenFreeMap](https://openfreemap.org), [OSRM API](https://project-osrm.org/docs/v5.24.0/api/).

## Kiểm tra đã chạy

- `flutter test --no-pub`: đạt 85 test, trong đó `test/routes_service_test.dart` (URL OSRM, đọc tuyến, lỗi, định dạng) và `test/route_planner_test.dart` (đổi phương tiện, chọn tuyến, đảo điểm, bỏ kết quả cũ, nhãn tiếng Việt, bảng tuyến).
- `dart analyze`: không có vấn đề.
- `flutter build apk --debug --no-pub`: thành công. Có cảnh báo tương thích Kotlin tương lai từ plugin.
- Chưa kiểm chứng bản đồ MapLibre trên thiết bị thật.
