import '../models/taxonomy.dart';

export '../models/taxonomy.dart';

/// 34 đơn vị hành chính cấp tỉnh từ ngày 01/7/2025 theo Nghị quyết
/// 202/2025/QH15, xếp từ Bắc vào Nam. Diện tích, dân số của 23 tỉnh/thành
/// hình thành sau sắp xếp lấy từ Điều 1 của Nghị quyết.
const List<Province> sampleProvinces = [
  Province(
    id: 'ha-noi',
    name: 'Hà Nội',
    description:
        'Thủ đô, thành phố trực thuộc trung ương (không sắp xếp năm 2025). '
        'Nghìn năm văn hiến với Hồ Gươm, phố cổ 36 phố phường, Văn Miếu và '
        'Hoàng thành Thăng Long.',
  ),
  Province(
    id: 'cao-bang',
    name: 'Cao Bằng',
    description:
        'Tỉnh miền núi Đông Bắc (không sắp xếp năm 2025), nổi tiếng với thác '
        'Bản Giốc, khu di tích Pác Bó và Công viên địa chất toàn cầu UNESCO '
        'Non nước Cao Bằng.',
  ),
  Province(
    id: 'tuyen-quang',
    name: 'Tuyên Quang',
    description:
        'Hợp nhất tỉnh Hà Giang và tỉnh Tuyên Quang. Diện tích 13.795,50 km², '
        'dân số 1.865.270 người. Có cao nguyên đá Đồng Văn, đèo Mã Pí Lèng, '
        'sông Nho Quế và thủ đô kháng chiến Tân Trào.',
  ),
  Province(
    id: 'dien-bien',
    name: 'Điện Biên',
    description:
        'Tỉnh biên giới Tây Bắc (không sắp xếp năm 2025), gắn với chiến thắng '
        'Điện Biên Phủ 1954 và cánh đồng Mường Thanh rộng lớn.',
  ),
  Province(
    id: 'lai-chau',
    name: 'Lai Châu',
    description:
        'Tỉnh vùng cao Tây Bắc (không sắp xếp năm 2025), có đèo Ô Quy Hồ, '
        'đỉnh Pu Si Lung, Pu Ta Leng và văn hóa của nhiều dân tộc thiểu số.',
  ),
  Province(
    id: 'son-la',
    name: 'Sơn La',
    description:
        'Tỉnh Tây Bắc (không sắp xếp năm 2025) với cao nguyên Mộc Châu, đỉnh '
        'Tà Xùa săn mây và lòng hồ thủy điện Sơn La.',
  ),
  Province(
    id: 'lao-cai',
    name: 'Lào Cai',
    description:
        'Hợp nhất tỉnh Yên Bái và tỉnh Lào Cai. Diện tích 13.256,92 km², dân '
        'số 1.778.785 người. Có Sa Pa, đỉnh Fansipan và ruộng bậc thang Mù '
        'Cang Chải.',
  ),
  Province(
    id: 'thai-nguyen',
    name: 'Thái Nguyên',
    description:
        'Hợp nhất tỉnh Bắc Kạn và tỉnh Thái Nguyên. Diện tích 8.375,21 km², '
        'dân số 1.799.489 người. Nổi tiếng với chè Tân Cương và hồ Ba Bể.',
  ),
  Province(
    id: 'lang-son',
    name: 'Lạng Sơn',
    description:
        'Tỉnh biên giới phía Bắc (không sắp xếp năm 2025), có khu du lịch '
        'Mẫu Sơn, động Tam Thanh và chợ Đông Kinh.',
  ),
  Province(
    id: 'quang-ninh',
    name: 'Quảng Ninh',
    description:
        'Tỉnh ven biển Đông Bắc (không sắp xếp năm 2025), sở hữu di sản thiên '
        'nhiên thế giới vịnh Hạ Long, quần thể Yên Tử và đảo Cô Tô.',
  ),
  Province(
    id: 'bac-ninh',
    name: 'Bắc Ninh',
    description:
        'Hợp nhất tỉnh Bắc Giang và tỉnh Bắc Ninh. Diện tích 4.718,60 km², '
        'dân số 3.619.433 người. Cái nôi dân ca quan họ với nhiều chùa cổ.',
  ),
  Province(
    id: 'phu-tho',
    name: 'Phú Thọ',
    description:
        'Hợp nhất tỉnh Vĩnh Phúc, tỉnh Hòa Bình và tỉnh Phú Thọ. Diện tích '
        '9.361,38 km², dân số 4.022.638 người. Đất Tổ với Đền Hùng, khu nghỉ '
        'mát Tam Đảo và thung lũng Mai Châu.',
  ),
  Province(
    id: 'hai-phong',
    name: 'Hải Phòng',
    description:
        'Thành phố trực thuộc trung ương, hợp nhất thành phố Hải Phòng và tỉnh '
        'Hải Dương. Diện tích 3.194,72 km², dân số 4.664.124 người. Có quần '
        'đảo Cát Bà và khu di tích Côn Sơn - Kiếp Bạc.',
  ),
  Province(
    id: 'hung-yen',
    name: 'Hưng Yên',
    description:
        'Hợp nhất tỉnh Thái Bình và tỉnh Hưng Yên. Diện tích 2.514,81 km², dân '
        'số 3.567.943 người. Có thương cảng cổ Phố Hiến và chùa Keo.',
  ),
  Province(
    id: 'ninh-binh',
    name: 'Ninh Bình',
    description:
        'Hợp nhất tỉnh Hà Nam, tỉnh Nam Định và tỉnh Ninh Bình. Diện tích '
        '3.942,62 km², dân số 4.412.264 người. Có Quần thể danh thắng Tràng '
        'An - di sản thế giới kép, chùa Bái Đính và nhà thờ đá Phát Diệm.',
  ),
  Province(
    id: 'thanh-hoa',
    name: 'Thanh Hóa',
    description:
        'Tỉnh Bắc Trung Bộ (không sắp xếp năm 2025), có biển Sầm Sơn và di sản '
        'văn hóa thế giới Thành nhà Hồ.',
  ),
  Province(
    id: 'nghe-an',
    name: 'Nghệ An',
    description:
        'Tỉnh có diện tích lớn ở Bắc Trung Bộ (không sắp xếp năm 2025), quê '
        'hương Chủ tịch Hồ Chí Minh, có biển Cửa Lò.',
  ),
  Province(
    id: 'ha-tinh',
    name: 'Hà Tĩnh',
    description:
        'Tỉnh Bắc Trung Bộ (không sắp xếp năm 2025), có khu di tích Ngã ba '
        'Đồng Lộc và biển Thiên Cầm.',
  ),
  Province(
    id: 'quang-tri',
    name: 'Quảng Trị',
    description:
        'Hợp nhất tỉnh Quảng Bình và tỉnh Quảng Trị. Diện tích 12.700 km², dân '
        'số 1.870.845 người. Có Vườn quốc gia Phong Nha - Kẻ Bàng và Thành cổ '
        'Quảng Trị.',
  ),
  Province(
    id: 'hue',
    name: 'Huế',
    description:
        'Thành phố trực thuộc trung ương (không sắp xếp năm 2025), cố đô triều '
        'Nguyễn với Quần thể di tích Cố đô Huế được UNESCO công nhận.',
  ),
  Province(
    id: 'da-nang',
    name: 'Đà Nẵng',
    description:
        'Thành phố trực thuộc trung ương, hợp nhất thành phố Đà Nẵng và tỉnh '
        'Quảng Nam. Diện tích 11.859,59 km², dân số 3.065.628 người. Có biển '
        'Mỹ Khê, Bà Nà, phố cổ Hội An và thánh địa Mỹ Sơn.',
  ),
  Province(
    id: 'quang-ngai',
    name: 'Quảng Ngãi',
    description:
        'Hợp nhất tỉnh Kon Tum và tỉnh Quảng Ngãi. Diện tích 14.832,55 km², '
        'dân số 2.161.755 người. Có đảo Lý Sơn và khu du lịch sinh thái Măng '
        'Đen.',
  ),
  Province(
    id: 'gia-lai',
    name: 'Gia Lai',
    description:
        'Hợp nhất tỉnh Bình Định và tỉnh Gia Lai. Diện tích 21.576,53 km², dân '
        'số 3.583.693 người. Trải từ cao nguyên Pleiku đến biển Quy Nhơn, Kỳ '
        'Co - Eo Gió.',
  ),
  Province(
    id: 'khanh-hoa',
    name: 'Khánh Hòa',
    description:
        'Hợp nhất tỉnh Ninh Thuận và tỉnh Khánh Hòa. Diện tích 8.555,86 km², '
        'dân số 2.243.554 người. Có vịnh Nha Trang, vịnh Vĩnh Hy và các tháp '
        'Chăm cổ.',
  ),
  Province(
    id: 'dak-lak',
    name: 'Đắk Lắk',
    description:
        'Hợp nhất tỉnh Phú Yên và tỉnh Đắk Lắk. Diện tích 18.096,40 km², dân '
        'số 3.346.853 người. Từ thủ phủ cà phê Buôn Ma Thuột đến Gành Đá Đĩa và '
        'Mũi Điện.',
  ),
  Province(
    id: 'lam-dong',
    name: 'Lâm Đồng',
    description:
        'Hợp nhất tỉnh Đắk Nông, tỉnh Bình Thuận và tỉnh Lâm Đồng; tỉnh có '
        'diện tích lớn nhất cả nước: 24.233,07 km², dân số 3.872.999 người. Có '
        'Đà Lạt, Mũi Né và đảo Phú Quý.',
  ),
  Province(
    id: 'dong-nai',
    name: 'Đồng Nai',
    description:
        'Hợp nhất tỉnh Bình Phước và tỉnh Đồng Nai. Diện tích 12.737,18 km², '
        'dân số 4.491.408 người. Có Vườn quốc gia Cát Tiên và núi Bà Rá.',
  ),
  Province(
    id: 'tp-ho-chi-minh',
    name: 'TP. Hồ Chí Minh',
    description:
        'Thành phố trực thuộc trung ương, hợp nhất Thành phố Hồ Chí Minh, tỉnh '
        'Bà Rịa - Vũng Tàu và tỉnh Bình Dương. Diện tích 6.772,59 km², dân số '
        '14.002.598 người. Trải từ trung tâm Sài Gòn đến biển Vũng Tàu và Côn '
        'Đảo.',
  ),
  Province(
    id: 'tay-ninh',
    name: 'Tây Ninh',
    description:
        'Hợp nhất tỉnh Long An và tỉnh Tây Ninh. Diện tích 8.536,44 km², dân '
        'số 3.254.170 người. Có núi Bà Đen và Tòa Thánh Cao Đài.',
  ),
  Province(
    id: 'dong-thap',
    name: 'Đồng Tháp',
    description:
        'Hợp nhất tỉnh Tiền Giang và tỉnh Đồng Tháp. Diện tích 5.938,64 km², '
        'dân số 4.370.046 người. Xứ sen hồng với Tràm Chim, cồn Thới Sơn và '
        'chùa Vĩnh Tràng.',
  ),
  Province(
    id: 'vinh-long',
    name: 'Vĩnh Long',
    description:
        'Hợp nhất tỉnh Bến Tre, tỉnh Trà Vinh và tỉnh Vĩnh Long. Diện tích '
        '6.296,20 km², dân số 4.257.581 người. Miệt vườn sông nước với xứ dừa '
        'Bến Tre và văn hóa Khmer Trà Vinh.',
  ),
  Province(
    id: 'an-giang',
    name: 'An Giang',
    description:
        'Hợp nhất tỉnh Kiên Giang và tỉnh An Giang. Diện tích 9.888,91 km², '
        'dân số 4.952.238 người. Có đặc khu Phú Quốc, rừng tràm Trà Sư và núi '
        'Sam.',
  ),
  Province(
    id: 'can-tho',
    name: 'Cần Thơ',
    description:
        'Thành phố trực thuộc trung ương, hợp nhất thành phố Cần Thơ, tỉnh Sóc '
        'Trăng và tỉnh Hậu Giang. Diện tích 6.360,83 km², dân số 4.199.824 '
        'người. Có chợ nổi Cái Răng và chùa Dơi.',
  ),
  Province(
    id: 'ca-mau',
    name: 'Cà Mau',
    description:
        'Hợp nhất tỉnh Bạc Liêu và tỉnh Cà Mau. Diện tích 7.942,39 km², dân số '
        '2.606.672 người. Điểm cực Nam Tổ quốc với Mũi Cà Mau và nhà Công tử '
        'Bạc Liêu.',
  ),
];

const List<PlaceCategory> sampleCategories = [
  PlaceCategory(
    id: 'bien-dao',
    name: 'Biển đảo',
    description:
        'Bãi biển, vịnh, đảo và quần đảo để nghỉ dưỡng, lặn ngắm san hô.',
  ),
  PlaceCategory(
    id: 'nui-rung',
    name: 'Núi rừng',
    description: 'Đỉnh núi, đèo, cao nguyên và vùng núi để trekking, săn mây.',
  ),
  PlaceCategory(
    id: 'thien-nhien',
    name: 'Thiên nhiên',
    description: 'Hang động, thác nước, hồ và vườn quốc gia.',
  ),
  PlaceCategory(
    id: 'di-tich-lich-su',
    name: 'Di tích lịch sử',
    description: 'Kinh thành, lăng tẩm, thành cổ và di tích cách mạng.',
  ),
  PlaceCategory(
    id: 'tam-linh',
    name: 'Tâm linh',
    description: 'Chùa, đền, miếu, nhà thờ và các công trình tôn giáo.',
  ),
  PlaceCategory(
    id: 'van-hoa',
    name: 'Văn hóa',
    description: 'Phố cổ, chợ truyền thống, làng nghề và bản làng dân tộc.',
  ),
  PlaceCategory(
    id: 'sinh-thai',
    name: 'Sinh thái',
    description: 'Miệt vườn, rừng tràm, đồi chè và khu du lịch sinh thái.',
  ),
  PlaceCategory(
    id: 'vui-choi-giai-tri',
    name: 'Vui chơi giải trí',
    description: 'Khu vui chơi, công viên chủ đề và cáp treo.',
  ),
];
