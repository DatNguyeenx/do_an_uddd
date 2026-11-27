# enrich_places: đối chiếu địa danh với Wikidata / Wikipedia

Công cụ này chạy trên máy, không chạy trong app. Nó đọc 90 địa danh mẫu ở
`lib/data/places_data.dart`, tìm thực thể tương ứng trên Wikidata, rồi xuất
**đề xuất** để người duyệt xem trước khi đưa vào app. Công cụ không sửa
`lib/` và không ghi gì lên Firestore hay Cloudinary.

## Chạy

Chạy từ thư mục gốc dự án:

```powershell
flutter pub get
dart run tool/enrich_places/bin/enrich_places.dart
```

Tuỳ chọn:

| Tuỳ chọn | Ý nghĩa |
|---|---|
| `--id 1,5,13` | Chỉ chạy các id này |
| `--gioi-han 10` | Chỉ chạy 10 địa danh đầu |
| `--chi-cache` | Không gọi mạng, chỉ dùng cache (báo lỗi nếu thiếu) |
| `--nguon-anh <file>` | Bảng ghi công ảnh hiện có, mặc định `docs/07-nguon-anh.md`. Có bảng này thì ảnh cũ được đưa vào `imageCredits.cu` để so sánh. |
| `--out <thư mục>` | Nơi ghi kết quả, mặc định `tool/enrich_places/out` |

Lần chạy đầu cho đủ 90 địa danh mất khoảng 30–60 phút, vì công cụ chỉ gọi
khoảng 1 yêu cầu mỗi giây và phải chờ khi Wikimedia trả lỗi 429. Mọi phản hồi
được lưu ở `tool/enrich_places/cache/` (đã gitignore), nên các lần chạy sau
chỉ mất vài giây. Muốn lấy dữ liệu mới thì xoá thư mục cache.

Test (chỉ phần logic thuần, không gọi mạng):

```powershell
flutter test tool/enrich_places/test
```

## Nguồn dữ liệu

| Nguồn | Lấy gì | Giấy phép |
|---|---|---|
| Wikidata | toạ độ P625, ảnh P18, website P856, đơn vị hành chính P131, loại P31 | CC0 |
| Wikipedia tiếng Việt | link bài và đoạn tóm tắt (REST `page/summary`) | CC BY-SA 4.0: chỉ để tham khảo, **phải viết lại** mô tả, không chép nguyên văn |
| Wikimedia Commons | URL ảnh 1600px, tác giả, giấy phép | Theo từng tệp |

Công cụ không lấy dữ liệu từ Google Maps, TripAdvisor hay Booking, không cần
khoá API, và dùng User-Agent chung chung `VietDiDataTool/0.1`, không chứa
thông tin cá nhân.

## Cách khớp

1. **Tìm ứng viên** theo tên đầy đủ, theo phần lõi của tên (bỏ tiền tố
   "Biển", "Chùa", "Vườn quốc gia"...) và theo từng vế của tên ghép (dạng
   "A - B"). Nguồn tìm: `wbsearchentities`, tìm toàn văn Wikidata lọc
   `P17=Q881` (Việt Nam), và tìm bài trên Wikipedia tiếng Việt.
2. **Chấm điểm**:
   `0,45 × tên + 0,35 × khoảng cách tới toạ độ hiện có + 0,15 × tỉnh khớp + 0,05 × thuộc Việt Nam`.
   Nếu chỉ khớp được phần lõi của tên thì điểm tên tối đa là 0,8.
3. **Suy ra tỉnh**: đi ngược chuỗi P131 tới khi gặp tên tỉnh/thành, rồi đổi
   sang tỉnh mới bằng `data/tinh_cu_sang_moi.json`. Bảng này chuyển 63 tỉnh
   cũ sang 34 tỉnh/thành mới theo Nghị quyết 202/2025/QH15 và có thêm các
   cách viết khác hay gặp.
4. **Kiểm tra**: toạ độ nằm trong lãnh thổ Việt Nam (đường bao thô cộng các
   vùng đảo xa), lệch bao nhiêu so với toạ độ hiện có (hoặc so với tâm tỉnh
   nếu chưa có toạ độ), tỉnh sau khi đổi có khớp tỉnh đang gán không, ảnh có
   mở được không (HEAD) và có giấy phép tự do không, có nhiều ứng viên sát
   điểm hay không tìm thấy, loại P31 có hợp loại hình trong app không.

### Độ tin cậy

| Mức | Điều kiện |
|---|---|
| `cao` | Tổng ≥ 0,75, điểm tên ≥ 0,85, lệch ≤ 10 km, tỉnh khớp, không khớp nhầm sang thành phố/huyện bao quanh, loại hình hợp (hoặc tên trùng hẳn), không có ứng viên sát điểm |
| `trung_binh` | Có ứng viên nhưng thiếu một trong các điều kiện trên |
| `thap` | Tỉnh khác, lệch hơn 30 km, toạ độ ngoài Việt Nam, hoặc tổng < 0,6 |
| `khong_tim_thay` | Không có ứng viên nào đạt tổng ≥ 0,45 |

## Kết quả (`out/`)

- `ket_qua.json`: mỗi địa danh gồm `doTinCay`, `diem`, `wikidata` (QID,
  nhãn, loại P31), `ungVien` (tối đa 4 ứng viên đầu), `truong`, `canhBao`.
  Trong `truong`, mỗi trường có `cu` (giá trị đang dùng), `deXuat` (đề
  xuất, `null` nếu không có) và `nguon`. Tên trường theo lược đồ v2:
  `lat`, `lng`, `provinceId`, `categoryId`, `website`, `sourceUrl`,
  `imageCredits` [{`url`, `author`, `license`, `sourceUrl`}], `description`.
  - `description.deXuat` luôn là `null`. Đoạn tóm tắt Wikipedia nằm ở
    `description.thamKhao` kèm link nguồn, chỉ để tham khảo khi viết lại.
  - `categoryId` không được tự đề xuất. Công cụ chỉ đối chiếu với P31.
  - `imageCredits.deXuat[].url` là ảnh trên Commons. Muốn dùng thì phải tải
    ảnh lên Cloudinary rồi thay `url`, và giữ nguyên `author`, `license`,
    `sourceUrl`.
- `tom_tat.md`: bảng tóm tắt để duyệt nhanh. Gồm số địa danh theo mức tin
  cậy, các cảnh báo hay gặp, danh sách địa danh cần người xem và danh sách
  khớp chắc chắn.

## Cấu trúc

```text
tool/enrich_places/
  bin/enrich_places.dart     lệnh chạy chính
  data/tinh_cu_sang_moi.json bảng 63 → 34 tỉnh, tâm và bán kính kiểm tra thô
  src/so_khop_ten.dart       chuẩn hoá tiếng Việt, điểm giống tên
  src/toa_do.dart            khoảng cách, đường bao lãnh thổ
  src/bang_tinh.dart         đọc bảng chuyển tỉnh
  src/kiem_tra.dart          giấy phép, loại hình, độ tin cậy, đọc bảng nguồn ảnh
  src/may_khach.dart         HTTP: giới hạn tốc độ, thử lại, cache
  src/wikimedia.dart         gọi Wikidata / Wikipedia / Commons
  src/lam_giau.dart          quy trình cho từng địa danh
  src/bao_cao.dart           bảng tóm tắt Markdown
  test/                      test logic thuần
```

Công cụ nằm trong package gốc `do_an`, dùng `http` có sẵn và đọc dữ liệu qua
`package:do_an/data/...`, nên không cần `pubspec.yaml` riêng.
