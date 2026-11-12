import '../models/place.dart';

export '../models/place.dart';

/// 15 địa danh mẫu. Toạ độ là vị trí gần đúng của trung tâm địa danh
/// (dùng cho bản đồ, cần xác nhận lại nếu cần độ chính xác cao).
const List<Place> samplePlaces = [
  Place(
    id: '1',
    name: 'Vịnh Hạ Long',
    location: 'Quảng Ninh',
    category: 'Biển',
    lat: 20.9101,
    lng: 107.1839,
    rating: 4.8,
    reviewCount: 128,
    description:
        'Di sản thiên nhiên thế giới với gần 2.000 đảo đá vôi nhấp nhô trên mặt nước xanh ngọc, nổi tiếng với hang Sửng Sốt, đảo Ti Tốp và trải nghiệm chèo kayak, nghỉ đêm trên du thuyền.',
    imageUrl:
        'https://images.unsplash.com/photo-1528127269322-539801943592?w=600',
  ),
  Place(
    id: '2',
    name: 'Thành phố Đà Lạt',
    location: 'Lâm Đồng',
    category: 'Núi',
    lat: 11.9404,
    lng: 108.4583,
    rating: 4.9,
    reviewCount: 256,
    description:
        'Thành phố ngàn hoa trên cao nguyên Lâm Viên, khí hậu mát mẻ quanh năm, nổi tiếng với hồ Xuân Hương, đồi chè Cầu Đất, những quán cà phê săn mây và chợ đêm sôi động.',
    imageUrl:
        'https://vstatic.vietnam.vn/vietnam/resource/IMAGE/2025/1/19/ee6ebc59825f4871997c8782281b485a',
  ),
  Place(
    id: '3',
    name: 'Phố cổ Hội An',
    location: 'Quảng Nam',
    category: 'Văn hóa',
    lat: 15.8801,
    lng: 108.338,
    rating: 4.7,
    reviewCount: 190,
    description:
        'Thương cảng cổ được UNESCO công nhận là di sản văn hóa thế giới, với Chùa Cầu, những dãy nhà tường vàng, đêm phố đèn lồng lung linh bên sông Hoài và ẩm thực Cao Lầu, Mì Quảng.',
    imageUrl:
        'https://tinviettravel.com.vn/uploads/cam-nang-du-lich/2025_07/hoi-an-6.jpg',
  ),
  Place(
    id: '4',
    name: 'Đảo Phú Quốc',
    location: 'Kiên Giang',
    category: 'Biển',
    lat: 10.2899,
    lng: 103.984,
    rating: 4.9,
    reviewCount: 950,
    description:
        'Đảo Ngọc Phú Quốc nổi tiếng với các bãi biển cát trắng trải dài, hoàng hôn lãng mạn và hệ sinh thái biển phong phú.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSeUZfEkt572Cm3H3-AF9XsMxBK2X6Y7y63waJnp2_9ibYmoImu96SY1CQY&s=10',
  ),
  Place(
    id: '5',
    name: 'Bãi biển Nha Trang',
    location: 'Khánh Hòa',
    category: 'Biển',
    lat: 12.2388,
    lng: 109.1967,
    rating: 4.7,
    reviewCount: 820,
    description:
        'Nha Trang sở hữu một trong những vịnh biển đẹp nhất thế giới với dải cát vàng mịn, làn nước trong xanh và nhiều hoạt động thể thao dưới nước.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRzwcoNbK7wpzccy4LoqcKboctk1P68JEGE1zjhXbKf3A&s=10',
  ),
  Place(
    id: '6',
    name: 'Mũi Né',
    location: 'Bình Thuận',
    category: 'Biển',
    lat: 10.9333,
    lng: 108.2872,
    rating: 4.6,
    reviewCount: 640,
    description:
        'Mũi Né hấp dẫn du khách bởi những đồi cát bay mênh mông, bãi biển lung linh nắng ấm và làng chài bình yên.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRYIE5V_LaBdhrIIG825tNog_gItxsxEemJkI3UPFzUCw&s=10',
  ),
  Place(
    id: '7',
    name: 'Quần đảo Côn Đảo',
    location: 'Bà Rịa - Vũng Tàu',
    category: 'Biển',
    lat: 8.6826,
    lng: 106.6091,
    rating: 4.9,
    reviewCount: 430,
    description:
        'Côn Đảo mang vẻ đẹp hoang sơ, huyền bí với vô số bãi tắm tuyệt đẹp, rặng san hô tự nhiên và di tích lịch sử linh thiêng.',
    imageUrl:
        'https://cdn2.tuoitre.vn/nld/291774122806476800/2026/3/2/img6889-1772430465727648357996.jpeg',
  ),
  Place(
    id: '11',
    name: 'Thị trấn Sa Pa',
    location: 'Lào Cai',
    category: 'Núi',
    lat: 20.847,
    lng: 104.638,
    rating: 4.8,
    reviewCount: 1780,
    description:
        'Sa Pa nằm dưới chân dãy Hoàng Liên Sơn, nổi tiếng với ruộng bậc thang hùng vĩ, đỉnh Fansipan huyền thoại và văn hóa dân tộc độc đáo.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQCf4ks68jkVAv54guwqw0sRjHpm5a8Ok0ESMMgF-FD6A&s=10',
  ),
  Place(
    id: '8',
    name: 'Đỉnh Mẫu Sơn',
    location: 'Lạng Sơn',
    category: 'Núi',
    lat: 22.3364,
    lng: 103.8438,
    rating: 4.5,
    reviewCount: 310,
    description:
        'Vùng núi cao Mẫu Sơn có khí hậu thuần lạnh quanh năm, không gian tĩnh lặng và là điểm săn tuyết rơi lý tưởng vào mùa đông.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTkW1BN3oKkNVgcTJpBGffGqlxzsaUadcyRnFcf4aKP6Q&s=10',
  ),
  Place(
    id: '9',
    name: 'Hà Giang - Cao nguyên đá',
    location: 'Hà Giang',
    category: 'Núi',
    lat: 21.853,
    lng: 106.938,
    rating: 4.9,
    reviewCount: 1420,
    description:
        'Hà Giang gây ấn tượng mạnh với đèo Mã Pí Lèng hiểm trở, dòng sông Nho Quế xanh ngọc và cao nguyên đá Đồng Văn hùng vĩ.',
    imageUrl:
        'https://lh7-rt.googleusercontent.com/docsz/AD_4nXdMREV9njd2l9p6EVdpp5XbZ7TpYB5Rylp9oig5W4Y4V-nHRiCsxDTHWAjnklmd9Wg1NoviDH32a2rawfuikDUBZhbo1CZ7cW-JPN9nHySopR0DATcu6kkpem-2Y3sYKy1mJhTmtNGhxaS_tC37T_OPEl4?key=0o_qhYvjBhYLDAMpKkS7TA',
  ),
  Place(
    id: '10',
    name: 'Mộc Châu',
    location: 'Sơn La',
    category: 'Núi',
    lat: 23.279,
    lng: 105.362,
    rating: 4.7,
    reviewCount: 890,
    description:
        'Cao nguyên Mộc Châu nổi tiếng với những đồi chè xanh mướt trải dài ngút ngàn, rừng hoa mận trắng xóa và không khí trong lành.',
    imageUrl:
        'https://cloudcdnvod.tek4tv.vn/2025/10/1/11/444817194_146567886cao-nguyen-moc-chau.webp',
  ),
  Place(
    id: '12',
    name: 'Cố đô Huế',
    location: 'Thừa Thiên Huế',
    category: 'Văn hóa',
    lat: 16.4698,
    lng: 107.5786,
    rating: 4.7,
    reviewCount: 1350,
    description:
        'Cố đô Huế lưu giữ quần thể di tích Đại Nội cổ kính, các lăng tẩm triều Nguyễn cùng nét văn hóa sông Hương trầm mặc.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQxze2EixMQIZMP7e_NtbrTN3chtP61297G5d5oRMQepQ&s=10',
  ),
  Place(
    id: '13',
    name: 'Quần thể Tràng An',
    location: 'Ninh Bình',
    category: 'Văn hóa',
    lat: 20.2526,
    lng: 105.915,
    rating: 4.9,
    reviewCount: 1620,
    description:
        'Tràng An là di sản thế giới kép kết hợp giữa vẻ đẹp thiên nhiên non nước hữu tình và các di tích lịch sử tâm linh lâu đời.',
    imageUrl:
        'https://thungnham.com/wp-content/uploads/2024/03/khu-du-lich-trang-an-2.webp',
  ),
  Place(
    id: '14',
    name: 'Chùa Bái Đính',
    location: 'Ninh Bình',
    category: 'Văn hóa',
    lat: 20.2756,
    lng: 105.864,
    rating: 4.6,
    reviewCount: 780,
    description:
        'Quần thể chùa Bái Đính là một trong những ngôi chùa lớn nhất Việt Nam với nhiều kỷ lục Châu Á và không gian tâm linh thanh bình.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRSTq45itqk6fs8IB15Hr59xE4ma-t9pvZyo0-MxltnDQ&s=10',
  ),
  Place(
    id: '15',
    name: 'Chợ Bến Thành',
    location: 'TP. Hồ Chí Minh',
    category: 'Văn hóa',
    lat: 10.7725,
    lng: 106.698,
    rating: 4.5,
    reviewCount: 1100,
    description:
        'Biểu tượng lịch sử và văn hóa sôi động nằm tại trung tâm Sài Gòn, nơi giao thoa ẩm thực và mua sắm sầm uất.',
    imageUrl:
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTbg55D4tc1W9LgFyf78zwyUlReuWqus4jmsfmZfg51ww&s=10',
  ),
];
