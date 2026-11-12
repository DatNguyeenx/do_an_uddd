import '../models/review.dart';
import 'places_data.dart';

export '../models/review.dart';

const _reviewers = ['Minh Tuấn', 'Khánh Linh', 'Gia Bảo', 'Thảo Nguyên'];
const _contents = [
  'Trải nghiệm tuyệt vời, cảnh đẹp và dịch vụ thân thiện.',
  'Thông tin hữu ích, mình sẽ quay lại lần tới.',
  'Địa điểm đẹp, cần cập nhật thêm thông tin giờ mở cửa.',
];

/// 12 đánh giá mẫu (trước đây chỉ nằm trong trang quản trị). Đánh giá
/// `review2` ở trạng thái ẩn để minh hoạ chức năng kiểm duyệt.
final List<Review> sampleReviews = List.generate(
  12,
  (i) => Review(
    id: 'review$i',
    placeId: samplePlaces[i % samplePlaces.length].id,
    author: _reviewers[i % _reviewers.length],
    stars: (i % 3) + 3,
    content: _contents[i % _contents.length],
    createdAt: DateTime(2026, 9, (i % 9) + 1),
    isHidden: i == 2,
  ),
);
