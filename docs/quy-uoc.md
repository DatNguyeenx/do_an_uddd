# Quy ước code Việt Đi

Áp dụng cho mọi thay đổi từ đợt làm lại giao diện (tháng 11/2026). Code cũ sửa tới đâu đưa về quy ước tới đó, không cần sửa một lần hết.

## 1. Comment

- Viết tiếng Việt có dấu, như đang giải thích cho bạn cùng nhóm.
- Chỉ ghi **vì sao** làm vậy hoặc chỗ khó hiểu: ràng buộc của Firestore Rules, lỗi của thư viện, dữ liệu cũ cần đọc được, lý do chọn một cách thay vì cách dễ hơn.
- Không kể lại code. `// Nút đăng nhập`, `// Gọi API`, `// Hiển thị danh sách` là thừa: tên widget, tên hàm đã nói lên điều đó.
- Không dùng dòng kẻ trang trí (`// ----`, `// ====`, `//Sidebar`), không để `// FIX:`, `// TODO` không có người nhận, không để code cũ bị comment lại. Code cũ đã có git giữ.
- Doc comment `///` cho lớp, hàm public khi tên chưa đủ rõ (đơn vị, giá trị `null` nghĩa là gì, ai gọi).

Ví dụ nên viết:

```dart
// Rules chỉ cho sửa đúng các trường này, thêm trường khác sẽ bị PERMISSION_DENIED.
await store.update('reviews', id, {'stars': stars, 'content': content, 'updatedAt': now});
```

## 2. Thư mục

```
lib/
  models/          lớp dữ liệu, fromMap/toMap
  provider/        ChangeNotifier, đọc ghi Firestore qua RemoteStore
  services/        việc không gắn với một màn (upload ảnh, chỉ đường, migration)
  theme/           app_theme.dart, app_palette.dart, app_spacing.dart
  widgets/         widget dùng chung từ 2 màn trở lên, mỗi widget một file
  screens/
    explore/       explore_page.dart, place_detail_page.dart, widgets riêng của màn
    posts/         posts_page.dart, post_detail_page.dart, community_tab.dart
    profile/       profile_page.dart, edit_profile_page.dart
    auth/          login_page.dart, register_page.dart
    map/           map_page.dart, route_point_picker.dart
    admin/         admin_shell.dart, overview_tab.dart, statistics_tab.dart, các bảng quản lý
```

- Mỗi màn một thư mục `lib/screens/<ten>/`. Widget chỉ dùng trong màn đó để cùng thư mục (file riêng nếu dài hơn khoảng 80 dòng).
- Một file không quá khoảng 400 dòng. `admin_dashboard.dart` (1674 dòng) và `places_pages.dart` (1413 dòng) sẽ tách theo cấu trúc trên.

## 3. Giao diện chỉ lấy từ theme

- Không viết `Color(0x…)`, `Colors.teal`, `Colors.grey[…]` trong `lib/screens/` và `lib/widgets/`. Màu lấy từ `Theme.of(context).colorScheme` hoặc `context.palette` (ThemeExtension cho màu ngoài ColorScheme: sao, thành công, cảnh báo).
- Cỡ chữ lấy từ `Theme.of(context).textTheme` (`titleMedium`, `bodySmall`…). Muốn đậm hơn thì `copyWith(fontWeight: …)`, không tự đặt `fontSize`.
- Khoảng cách, bo góc dùng hằng `AppSpace`, `AppRadius`. Không viết số lẻ như 14, 18, 22 trong màn hình.
- Khung có chữ không đặt `height` cứng; dùng `minHeight` hoặc để nội dung quyết định, để chữ to 1.6 lần không bị cắt.
- Ngoại lệ: lớp mờ đen trên ảnh và chữ trắng trên ảnh (luôn trắng ở cả hai chế độ) được khai báo một lần trong `AppPalette`, không viết lại trong màn.

## 4. Đặt tên

- File `snake_case.dart`, lớp `PascalCase`, biến và hàm `camelCase`, hằng `camelCase` (theo Dart, không `SCREAMING_CASE`).
- Màn hình kết thúc bằng `Page` (`PlaceDetailPage`), widget con là danh từ (`PlaceCard`, `SectionHeader`), provider kết thúc bằng `Provider`.
- Tên trong code bằng tiếng Anh; chữ hiển thị cho người dùng bằng tiếng Việt, viết hoa chữ đầu câu ("Mới cập nhật", không "Mới Cập Nhật").
- Giá trị lưu Firestore là mã tiếng Anh viết thường (`published`, `locked`); nhãn tiếng Việt chỉ để hiển thị (`PostStatus.label`).

## 5. Lược đồ dữ liệu v2 (Firestore)

Đọc từ `lib/models/`, `lib/provider/` và `firestore.rules`. Ngày giờ lưu kiểu `timestamp`. Trường `?` có thể thiếu hoặc `null`.

### `users/{uid}`

| Trường | Kiểu | Giá trị hợp lệ / ghi chú |
|---|---|---|
| name | string | |
| email | string | không đổi được trong app |
| phone | string | có thể rỗng |
| role | string | `user` \| `admin`; tự tạo chỉ được `user` |
| status | string | `active` \| `locked`; chỉ admin đổi, không khoá được admin khác |
| joinedAt | timestamp | người dùng không tự sửa |
| avatarUrl | string | link Cloudinary, rỗng nếu chưa có |
| favorites | array&lt;string&gt; | id địa danh yêu thích |

Người dùng không tự sửa được `role`, `status`, `email`, `joinedAt`.

### `users/{uid}/checkins/{id}`

placeId, placeName, provinceId?, categoryId?, location, category, imageUrl (string), note (string), createdAt (timestamp). Chỉ chủ tài khoản đọc ghi.

### `users/{uid}/notifications/{id}`

| Trường | Kiểu | Giá trị hợp lệ |
|---|---|---|
| type | string | `comment_reply` \| `post_like` \| `comment_like` \| `content_hidden` (chỉ admin tạo) |
| actorId, actorName | string | actorId phải là người tạo |
| targetType | string | `post` \| `place` \| `comment` |
| targetId | string | |
| postId | string? | bài chứa bình luận khi targetType = `comment` |
| message | string | |
| read | bool | tạo mới luôn `false`; chủ tài khoản chỉ được đổi trường này |
| createdAt | timestamp | |

### `provinces/{id}`, `categories/{id}`

name (string), description (string). Ai cũng đọc, admin ghi.

### `destinations/{id}`

| Trường | Kiểu | Ghi chú |
|---|---|---|
| name, description, imageUrl, address | string | |
| provinceId, categoryId | string? | liên kết chính |
| location, category | string | bản sao tên tỉnh, loại hình để hiển thị |
| rating | number | điểm có sẵn từ dữ liệu mẫu |
| reviewCount | number | số đánh giá có sẵn |
| lat, lng | number? | độ thập phân |
| isHidden | bool | |
| sourceUrl | string? | trang nguồn nội dung |
| imageCredits | array&lt;map&gt; | mỗi phần tử {url, author, license, sourceUrl} |
| createdAt, updatedAt | timestamp | |

### `reviews/{placeId}_{uid}`

placeId, author, authorId (string), stars (int 1–5), content (string), photos (array&lt;string&gt;, tối đa 3), isHidden (bool, tạo mới luôn `false`), createdAt, updatedAt. Mỗi người một đánh giá cho một địa danh; chủ đánh giá chỉ sửa `stars`, `content`, `author`, `photos`, `updatedAt`.

### `posts/{id}`

| Trường | Kiểu | Ghi chú |
|---|---|---|
| title, author, summary, content | string | |
| authorId | string? | `null` với bài mẫu |
| categories | array&lt;string&gt; | |
| imageUrl | string? | |
| status | string | `published` \| `draft` \| `hidden`; bài cộng đồng tạo mới luôn `published` |
| isCommunity | bool | `true` là bài cộng đồng |
| likedBy, bookmarkedBy | array&lt;string&gt; | uid; mỗi người chỉ thêm/bớt chính mình |
| likeCount | number | luôn bằng số phần tử `likedBy` |
| createdAt, updatedAt | timestamp | |

### `comments/{id}`

postId, author, content (string), authorId (string), parentId (string?, trả lời trỏ về bình luận cha), likedBy (array), likeCount (number), createdAt, updatedAt. Lưu phẳng, cây trả lời dựng trong bộ nhớ.

Dữ liệu cũ (tên thay cho id, nhãn tiếng Việt thay cho mã, ngày dạng `dd/MM/yyyy`) vẫn đọc được qua `fromMap`; công cụ chuyển đổi v2 (`lib/services/migration_service.dart`) ghi lại về dạng trên.

## 6. Quy trình làm việc

- Mỗi việc một nhánh cắt từ `main` mới nhất, một PR.
- Commit nhỏ, mỗi commit một ý, message tiếng Việt ngắn gọn ("Tách PlaceCard ra lib/widgets"). Không thêm dòng ghi công công cụ (Co-Authored-By, "Generated with…").
- Tính năng mới hoặc sửa lỗi có test (`test/`): provider có unit test, màn hình có widget test cho luồng chính và cỡ chữ lớn.
- Trước khi mở PR: `flutter analyze` sạch, `flutter test` qua hết.
- Test tay trên máy ảo Android (Pixel_8 hoặc Pixel_4), không dùng điện thoại thật. Mỗi lúc chỉ một người/session dùng máy ảo; dùng xong ghi lại trạng thái (đang đăng nhập tài khoản nào, dữ liệu test nào còn lại).
- Máy ảo dùng Firestore thật: dữ liệu test đặt tiền tố `[TEST]` và xoá sau khi xong.
- Đổi `firestore.rules` thì nói rõ trong PR và deploy rules cùng lúc merge.

## 7. Design tokens

Khớp bản mẫu giao diện v1, **đã duyệt ngày 27/11/2026**.

### Quyết định đã chốt

1. Màu chính giữ teal `#0F766E`. Bỏ phương án xanh biển.
2. Font Be Vietnam Pro, nhúng trong `assets/fonts/` (400, 500, 600, 700) để chạy offline.
3. Gộp Bài viết và Cộng đồng thành một tab "Bài viết" có nút chuyển Cẩm nang / Cộng đồng. Thanh điều hướng 4 tab: Khám phá, Bài viết, Đã lưu, Cá nhân.
4. Chế độ tối để sau. Bước 3 khai báo sẵn bảng màu tối (cột "Tối" bên dưới) nhưng app vẫn chỉ chạy chế độ sáng (`themeMode: ThemeMode.light`).
5. Bỏ nút nổi "Đăng bài" ở Cộng đồng, thay bằng ô "Chia sẻ chuyến đi…" ở đầu danh sách. Đợt này không thêm đăng ảnh cho bài cộng đồng (thẻ bài chỉ hiện ảnh nếu bài đã có `imageUrl`).

### Màu

| Token | Sáng | Tối (khai báo sẵn, chưa bật) | Dùng cho |
|---|---|---|---|
| primary | `#0F766E` | `#5CC6B8` | nút chính, link, icon nhấn |
| onPrimary | `#FFFFFF` | `#00302B` | chữ trên primary |
| primaryContainer | `#D3EEE9` | `#1D3D39` | chip/tab đang chọn, nút tonal |
| onPrimaryContainer | `#0A4B45` | `#B6EDE4` | chữ trên primaryContainer |
| background | `#F5F7F6` | `#0E1513` | nền màn |
| surface | `#FFFFFF` | `#161F1D` | thẻ, thanh điều hướng, sheet |
| surfaceMuted | `#EDF2F0` | `#1E2926` | nền phụ, ô icon, skeleton |
| border | `#DCE4E1` | `#2B3734` | viền thẻ, đường kẻ |
| textPrimary | `#13201E` | `#E4ECE9` | chữ chính |
| textSecondary | `#4B5B57` | `#A3B2AE` | chữ phụ |
| textMuted | `#82918D` | `#74837F` | gợi ý, chú thích |
| star | `#E59A0B` | `#F2B544` | sao đánh giá |
| success | `#1E7F4F` | `#6FCF97` | trạng thái tốt |
| warning | `#A85C05` | `#F0B35B` | cần chú ý |
| danger | `#C0352B` | `#F08A80` | lỗi, xoá, đăng xuất |

Ngoài bảng: lớp mờ dưới ảnh là gradient trong suốt → `rgba(5,15,13,0.78)`, chữ và nút tròn trên ảnh luôn trắng `#FFFFFF` (nền nút trắng 94%). Hai giá trị này khai báo trong `AppPalette`.

### Chữ

Font Be Vietnam Pro, dự phòng Roboto.

| TextTheme | Cỡ/dòng | Độ đậm | Dùng cho |
|---|---|---|---|
| displaySmall | 26/32 | 700 | câu mở đầu màn Khám phá |
| headlineSmall | 22/28 | 700 | tên địa danh, tiêu đề AppBar lớn |
| titleMedium | 18/24 | 600 | tiêu đề mục |
| titleSmall | 16/22 | 600 | tên trên thẻ, tiêu đề bài |
| bodyLarge | 15/22 | 400 | nội dung |
| bodySmall | 13/18 | 400 | thông tin phụ |
| labelLarge | 13/16 | 600 | nút chữ, chip |
| labelSmall | 12/16 | 500 | chú thích, nguồn ảnh (nhỏ nhất) |

### Khoảng cách và hình khối

- Khoảng cách: xs 4, sm 8, md 12, lg 16, xl 24, xxl 32. Lề màn 16, giữa các mục 24.
- Bo góc: sm 8 (tag), md 12 (nút, ô nhập, chip), lg 16 (thẻ), sheet 22, tròn cho avatar và nút icon.
- Nút cao 48 (nhỏ 40), ô nhập cao 52, vùng bấm tối thiểu 48×48.
- Đổ bóng: thẻ thường không bóng, viền 1dp `border`; thẻ ảnh nổi bật và nút tròn trên ảnh elevation 1.
- Icon: `Icons.*_rounded` 24dp; viền khi chưa chọn, đặc khi đang chọn.
- Thanh điều hướng 4 tab: Khám phá, Bài viết, Đã lưu, Cá nhân. Khi cỡ chữ lớn hơn 1.3 chỉ hiện nhãn tab đang chọn.
