# Kết quả đối chiếu địa danh với Wikidata / Wikipedia

Tạo lúc 2026-11-26T17:28 bằng `tool/enrich_places`. Chi tiết từng trường (giá trị cũ, đề xuất, nguồn, cảnh báo) ở `ket_qua.json`.

Nguồn: Wikidata (CC0), Wikipedia tiếng Việt (CC BY-SA 4.0, chỉ dùng làm tham khảo, phải viết lại), ảnh Wikimedia Commons (giấy phép theo từng tệp).

## Tổng quan

| Độ tin cậy | Số địa danh |
|---|---|
| Cao | 38 |
| Trung bình | 49 |
| Thấp | 2 |
| Không tìm thấy | 1 |
| Lỗi mạng (chạy lại) | 0 |
| Lỗi công cụ | 0 |
| **Tổng** | **90** |

Có đề xuất: toạ độ 84 · ảnh 66 (mở được và giấy phép tự do: 66) · website 13 · bài Wikipedia tiếng Việt 86.

**Cao** = tên khớp, toạ độ lệch ≤ 10 km, tỉnh khớp, loại hình hợp, không có ứng viên sát điểm. Các mức khác cần người xem.

## Cảnh báo hay gặp

| Mã | Ý nghĩa | Số lần |
|---|---|---|
| `TEN_KHONG_KHOP_HAN` | Tên trên Wikidata khác tên trong app | 26 |
| `KHONG_CO_ANH` | Wikidata không có ảnh (P18) | 23 |
| `NHIEU_KET_QUA` | Có nhiều ứng viên điểm sát nhau | 19 |
| `LOAI_HINH_KHAC` | Loại (P31) trên Wikidata không hợp loại hình trong app | 19 |
| `KHONG_XAC_DINH_TINH` | Không suy ra được tỉnh từ P131 | 19 |
| `KHOP_NOI_BAO_QUANH` | Khớp vào thành phố/huyện bao quanh, không phải chính địa danh | 15 |
| `WIKIDATA_GHI_TINH_CU` | Wikidata còn ghi theo tỉnh cũ (đã đổi sang tỉnh mới) _(thông tin)_ | 12 |
| `KHONG_CO_TOA_DO` | Wikidata không có toạ độ (P625) | 5 |
| `KHONG_CO_BAI_VIWIKI` | Không có bài Wikipedia tiếng Việt _(thông tin)_ | 3 |
| `TOA_DO_LECH` | Toạ độ Wikidata lệch 10–30 km so với toạ độ hiện có | 2 |
| `TOA_DO_NGOAI_VN` | Toạ độ Wikidata nằm ngoài lãnh thổ Việt Nam | 1 |
| `KHONG_TIM_THAY` | Không tìm thấy thực thể Wikidata phù hợp | 1 |

## Cần người xem (52)

| Id | Địa danh | Tin cậy | Wikidata | Lệch (km) | Tỉnh app → Wikidata | Ảnh | Website | Cảnh báo |
|---|---|---|---|---|---|---|---|---|
| 2 | Đà Lạt | Trung bình (0.948) | [Q25281](https://www.wikidata.org/wiki/Q25281) Đà Lạt | 2.26 | lam-dong ✓ | ✓ CC BY 2.0 | — | `NHIEU_KET_QUA` `LOAI_HINH_KHAC` |
| 5 | Biển Nha Trang | Trung bình (0.91) | [Q19491](https://www.wikidata.org/wiki/Q19491) Nha Trang | 0.88 | khanh-hoa ✓ | ✓ CC BY 3.0 | [link](http://nhatrang.khanhhoa.gov.vn/) | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 11 | Sa Pa | Trung bình (1.0) | [Q7395483](https://www.wikidata.org/wiki/Q7395483) Sa Pa | 0.23 | lao-cai ✓ | ✓ CC BY 3.0 | [link](https://sapa.laocai.gov.vn/) | `NHIEU_KET_QUA` `LOAI_HINH_KHAC` |
| 8 | Núi Mẫu Sơn | Thấp (0.873) | [Q6922067](https://www.wikidata.org/wiki/Q6922067) Mẫu Sơn | 5.19 | lang-son → **?** | ✓ Public domain | — | `NHIEU_KET_QUA` `TOA_DO_NGOAI_VN` `KHONG_XAC_DINH_TINH` |
| 9 | Cao nguyên đá Đồng Văn | Trung bình (0.91) | [Q342561](https://www.wikidata.org/wiki/Q342561) Đồng Văn | 1.84 | tuyen-quang ✓ | ✓ CC BY-SA 4.0 | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 10 | Cao nguyên Mộc Châu | Trung bình (0.858) | [Q141192059](https://www.wikidata.org/wiki/Q141192059) Mộc Châu | 3.51 | son-la ✓ | — | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` `KHONG_CO_ANH` |
| 17 | Văn Miếu - Quốc Tử Giám | Trung bình (1.0) | [Q10833399](https://www.wikidata.org/wiki/Q10833399) Văn Miếu Quốc Tử Giám | 0.24 | ha-noi ✓ | ✓ CC BY-SA 3.0 | — | `NHIEU_KET_QUA` `LOAI_HINH_KHAC` |
| 20 | Khu di tích Pác Bó | Trung bình (0.925) | [Q7263979](https://www.wikidata.org/wiki/Q7263979) Hang Pác Bó | 0.33 | cao-bang → **?** | ✓ CC BY-SA 3.0 | — | `LOAI_HINH_KHAC` `KHONG_XAC_DINH_TINH` |
| 21 | Đèo Mã Pí Lèng - Sông Nho Quế | Trung bình (0.835) | [Q6949928](https://www.wikidata.org/wiki/Q6949928) Đèo Mã Pí Lèng | 0.84 | tuyen-quang → **?** | ✓ CC BY 2.0 | — | `TEN_KHONG_KHOP_HAN` `KHONG_XAC_DINH_TINH` |
| 22 | Khu di tích Tân Trào | Trung bình (0.858) | [Q10830937](https://www.wikidata.org/wiki/Q10830937) Tân Trào | 2.11 | tuyen-quang ✓ | — | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` `KHONG_CO_ANH` |
| 23 | Di tích Chiến trường Điện Biên Phủ | Trung bình (0.82) | [Q36027](https://www.wikidata.org/wiki/Q36027) Điện Biên Phủ | 1.27 | dien-bien ✓ | ✓ CC BY-SA 3.0 | [link](http://dienbienphu.dienbien.gov.vn/) | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 24 | Đèo Ô Quy Hồ | Trung bình (0.925) | [Q10840552](https://www.wikidata.org/wiki/Q10840552) Đèo Ô Quy Hồ | 0.78 | lai-chau → **?** | ✓ CC BY-SA 4.0 | — | `KHONG_XAC_DINH_TINH` |
| 26 | Đỉnh Fansipan | Trung bình (0.871) | [Q123782](https://www.wikidata.org/wiki/Q123782) Fansipan | 0.03 | lao-cai ✓ | ✓ CC BY-SA 3.0 de | — | `TEN_KHONG_KHOP_HAN` |
| 27 | Ruộng bậc thang Mù Cang Chải | Trung bình (0.91) | [Q10796265](https://www.wikidata.org/wiki/Q10796265) Mù Cang Chải | 1.12 | lao-cai ✓ | ✓ Public domain | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 29 | Đồi chè Tân Cương | Trung bình (0.783) | [Q10830404](https://www.wikidata.org/wiki/Q10830404) Tân Cương | 3.99 | thai-nguyen → **?** | — | — | `NHIEU_KET_QUA` `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 30 | Động Tam Thanh | Trung bình (0.925) | [Q10748541](https://www.wikidata.org/wiki/Q10748541) Chùa Tam Thanh | 1.72 | lang-son → **?** | — | — | `NHIEU_KET_QUA` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 31 | Quần thể Yên Tử | Trung bình (0.858) | [Q10802059](https://www.wikidata.org/wiki/Q10802059) Núi Yên Tử | 2.37 | quang-ninh ✓ | ✓ CC BY-SA 2.0 | — | `NHIEU_KET_QUA` `TEN_KHONG_KHOP_HAN` |
| 32 | Đảo Cô Tô | Trung bình (0.948) | [Q10751934](https://www.wikidata.org/wiki/Q10751934) Cô Tô | 7.39 | quang-ninh ✓ | — | — | `NHIEU_KET_QUA` `LOAI_HINH_KHAC` `KHONG_CO_ANH` |
| 34 | Làng tranh Đông Hồ | Trung bình (0.755) | [Q8079936](https://www.wikidata.org/wiki/Q8079936) Đông Hồ | — | bac-ninh ✓ | — | — | `KHONG_CO_TOA_DO` `KHONG_CO_ANH` |
| 35 | Khu di tích Đền Hùng | Trung bình (0.925) | [Q5964889](https://www.wikidata.org/wiki/Q5964889) Đền Hùng | 0.5 | phu-tho ✓ | ✓ Public domain | — | `TEN_KHONG_KHOP_HAN` |
| 37 | Thung lũng Mai Châu | Trung bình (0.91) | [Q6735119](https://www.wikidata.org/wiki/Q6735119) Mai Châu | 0.41 | phu-tho ✓ | ✓ CC BY 2.0 | — | `NHIEU_KET_QUA` `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 38 | Quần đảo Cát Bà | Trung bình (0.91) | [Q10751801](https://www.wikidata.org/wiki/Q10751801) Cát Bà | 1.07 | hai-phong ✓ | ✓ CC BY 2.0 | — | `NHIEU_KET_QUA` `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 39 | Côn Sơn - Kiếp Bạc | Trung bình (0.835) | [Q10748399](https://www.wikidata.org/wiki/Q10748399) Chùa Côn Sơn | 0.1 | hai-phong → **?** | — | — | `TEN_KHONG_KHOP_HAN` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 40 | Phố Hiến | Trung bình (0.925) | [Q10807145](https://www.wikidata.org/wiki/Q10807145) Phố Hiến | 1.79 | hung-yen → **?** | — | — | `LOAI_HINH_KHAC` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 41 | Chùa Keo | Trung bình (0.722) | [Q10748440](https://www.wikidata.org/wiki/Q10748440) Chùa Keo (Thái Bình) | 3.36 | hung-yen → **?** | — | — | `TEN_KHONG_KHOP_HAN` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 43 | Nhà thờ đá Phát Diệm | Trung bình (0.877) | [Q782099](https://www.wikidata.org/wiki/Q782099) Nhà thờ chính tòa Phát Diệm | 0.11 | ninh-binh ✓ | ✓ Public domain | — | `NHIEU_KET_QUA` `TEN_KHONG_KHOP_HAN` |
| 44 | Biển Sầm Sơn | Trung bình (0.91) | [Q4358513](https://www.wikidata.org/wiki/Q4358513) Sầm Sơn | 0.91 | thanh-hoa ✓ | ✓ CC BY-SA 4.0 | — | `NHIEU_KET_QUA` `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 46 | Khu di tích Kim Liên | Trung bình (0.873) | [Q6409093](https://www.wikidata.org/wiki/Q6409093) Khu di tích lịch sử Kim Liên | 3.37 | nghe-an → **?** | — | — | `NHIEU_KET_QUA` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 47 | Biển Cửa Lò | Trung bình (0.858) | [Q778493](https://www.wikidata.org/wiki/Q778493) Cửa Lò | 2.0 | nghe-an ✓ | ✓ CC BY-SA 3.0 | [link](https://cualo.nghean.gov.vn) | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 48 | Ngã ba Đồng Lộc | Trung bình (0.68) | [Q8079962](https://www.wikidata.org/wiki/Q8079962) Ngã ba Đồng Lộc | — | ha-tinh → **?** | — | — | `NHIEU_KET_QUA` `LOAI_HINH_KHAC` `KHONG_CO_TOA_DO` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 49 | Biển Thiên Cầm | Trung bình (0.858) | [Q10825119](https://www.wikidata.org/wiki/Q10825119) Thiên Cầm | 4.12 | ha-tinh ✓ | — | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` `KHONG_CO_ANH` |
| 50 | Động Phong Nha | Trung bình (0.925) | [Q3395915](https://www.wikidata.org/wiki/Q3395915) Động Phong Nha | 0.17 | quang-tri → **?** | ✓ Public domain | — | `NHIEU_KET_QUA` `KHONG_XAC_DINH_TINH` |
| 54 | Bà Nà Hills | Trung bình (0.925) | [Q5004763](https://www.wikidata.org/wiki/Q5004763) Bà Nà | 0.21 | da-nang → **?** | ✓ CC BY-SA 3.0 | — | `KHONG_XAC_DINH_TINH` |
| 58 | Cù Lao Chàm | Trung bình (0.825) | [Q386184](https://www.wikidata.org/wiki/Q386184) Cù lao Chàm | 18.39 | da-nang ✓ | ✓ Public domain | — | `TOA_DO_LECH` |
| 59 | Đảo Lý Sơn | Trung bình (1.0) | [Q1320095](https://www.wikidata.org/wiki/Q1320095) Lý Sơn | 0.06 | quang-ngai ✓ | ✓ CC BY-SA 3.0 | — | `NHIEU_KET_QUA` |
| 62 | Kỳ Co - Eo Gió | Trung bình (0.858) | [Q86012180](https://www.wikidata.org/wiki/Q86012180) Bãi Kỳ Co | 8.9 | gia-lai ✓ | — | — | `TEN_KHONG_KHOP_HAN` `KHONG_CO_ANH` |
| 63 | Biển Hồ Pleiku | Trung bình (0.807) | [Q30599](https://www.wikidata.org/wiki/Q30599) Pleiku | 8.72 | gia-lai ✓ | ✓ CC BY-SA 3.0 | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |
| 65 | Vịnh Vĩnh Hy | Trung bình (1.0) | [Q131598534](https://www.wikidata.org/wiki/Q131598534) Vĩnh Hy | 0.42 | khanh-hoa ✓ | — | — | `LOAI_HINH_KHAC` `KHONG_CO_ANH` |
| 66 | VinWonders Nha Trang | Không tìm thấy (0) | — | — | khanh-hoa → **?** | — | — | `KHONG_TIM_THAY` |
| 68 | Mũi Điện | Trung bình (0.925) | [Q10796335](https://www.wikidata.org/wiki/Q10796335) Mũi Điện | 0.54 | dak-lak → **?** | ✓ Public domain | — | `KHONG_XAC_DINH_TINH` |
| 71 | Thác Dray Sáp – Gia Long | Thấp (0.59) | [Q10825683](https://www.wikidata.org/wiki/Q10825683) Thác Đray Sáp | — | lam-dong → **?** | — | — | `NHIEU_KET_QUA` `TEN_KHONG_KHOP_HAN` `KHONG_CO_TOA_DO` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 73 | Vườn quốc gia Cát Tiên | Trung bình (0.786) | [Q1995483](https://www.wikidata.org/wiki/Q1995483) Nam Cát Tiên | 2.12 | dong-nai ✓ | — | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` `KHONG_CO_ANH` |
| 77 | Địa đạo Củ Chi | Trung bình (0.825) | [Q192721](https://www.wikidata.org/wiki/Q192721) Địa đạo Củ Chi | 11.42 | tp-ho-chi-minh ✓ | ✓ Public domain | — | `TOA_DO_LECH` |
| 78 | Biển Vũng Tàu - Tượng Chúa Kitô Vua | Trung bình (0.913) | [Q277837](https://www.wikidata.org/wiki/Q277837) Tượng Chúa Kitô Vua | 2.52 | tp-ho-chi-minh ✓ | ✓ CC BY-SA 2.0 | — | `LOAI_HINH_KHAC` |
| 80 | Tòa Thánh Cao Đài Tây Ninh | Trung bình (0.91) | [Q10831162](https://www.wikidata.org/wiki/Q10831162) Tòa Thánh Tây Ninh | 0.85 | tay-ninh ✓ | ✓ CC BY-SA 4.0 | [link](https://caodai.com.vn/en) | `TEN_KHONG_KHOP_HAN` |
| 82 | Cồn Thới Sơn | Trung bình (0.798) | [Q16480765](https://www.wikidata.org/wiki/Q16480765) Cù lao Thới Sơn | 2.66 | dong-thap ✓ | — | — | `TEN_KHONG_KHOP_HAN` `KHONG_CO_ANH` |
| 83 | Ao Bà Om | Trung bình (0.68) | [Q10734443](https://www.wikidata.org/wiki/Q10734443) Ao Bà Om | — | vinh-long → **?** | — | — | `KHONG_CO_TOA_DO` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 84 | Cồn Phụng | Trung bình (0.755) | [Q10752630](https://www.wikidata.org/wiki/Q10752630) Cồn Phụng | — | vinh-long ✓ | ✓ CC BY-SA 3.0 | — | `LOAI_HINH_KHAC` `KHONG_CO_TOA_DO` |
| 87 | Chợ nổi Cái Răng | Trung bình (0.925) | [Q10748803](https://www.wikidata.org/wiki/Q10748803) Chợ nổi Cái Răng | 0.31 | can-tho → **?** | — | — | `NHIEU_KET_QUA` `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 88 | Chùa Dơi | Trung bình (0.925) | [Q10748406](https://www.wikidata.org/wiki/Q10748406) Chùa Dơi | 1.91 | can-tho → **?** | — | — | `KHONG_XAC_DINH_TINH` `KHONG_CO_ANH` |
| 89 | Mũi Cà Mau | Trung bình (0.873) | [Q1394226](https://www.wikidata.org/wiki/Q1394226) Mũi Cà Mau | 2.11 | ca-mau → **?** | ✓ Public domain | — | `NHIEU_KET_QUA` `LOAI_HINH_KHAC` `KHONG_XAC_DINH_TINH` |
| 90 | Nhà Công tử Bạc Liêu | Trung bình (0.807) | [Q36142](https://www.wikidata.org/wiki/Q36142) Bạc Liêu | 0.92 | ca-mau ✓ | ✓ CC BY 3.0 | — | `TEN_KHONG_KHOP_HAN` `KHOP_NOI_BAO_QUANH` |

## Khớp chắc chắn (38)

| Id | Địa danh | Tin cậy | Wikidata | Lệch (km) | Tỉnh app → Wikidata | Ảnh | Website | Cảnh báo |
|---|---|---|---|---|---|---|---|---|
| 1 | Vịnh Hạ Long | Cao (0.948) | [Q190128](https://www.wikidata.org/wiki/Q190128) Vịnh Hạ Long | 2.01 | quang-ninh ✓ | ✓ Public domain | [link](http://www.halong.org.vn/index.asp?lan=en) |  |
| 3 | Phố cổ Hội An | Cao (1.0) | [Q5965459](https://www.wikidata.org/wiki/Q5965459) Phố cổ Hội An | 1.05 | da-nang ✓ | ✓ CC BY-SA 2.0 | [link](https://www.hoianworldheritage.org.vn/) |  |
| 4 | Đảo Phú Quốc | Cao (0.948) | [Q146695](https://www.wikidata.org/wiki/Q146695) Phú Quốc | 7.39 | an-giang ✓ | ✓ CC BY-SA 4.0 | [link](http://www.phuquoc.kiengiang.gov.vn) |  |
| 6 | Mũi Né | Cao (0.948) | [Q1317125](https://www.wikidata.org/wiki/Q1317125) Mũi Né | 6.69 | lam-dong ✓ | ✓ CC BY-SA 3.0 | — | `LOAI_HINH_KHAC` |
| 7 | Côn Đảo | Cao (1.0) | [Q370746](https://www.wikidata.org/wiki/Q370746) Côn Đảo | 0.32 | tp-ho-chi-minh ✓ | ✓ CC BY-SA 3.0 | — |  |
| 12 | Đại Nội Huế | Cao (1.0) | [Q10769129](https://www.wikidata.org/wiki/Q10769129) Hoàng thành Huế | 0.1 | hue ✓ | ✓ CC BY-SA 2.0 | — |  |
| 13 | Quần thể danh thắng Tràng An | Cao (1.0) | [Q10810559](https://www.wikidata.org/wiki/Q10810559) Quần thể Danh thắng Tràng An | 0.35 | ninh-binh ✓ | ✓ CC BY 2.0 | [link](https://disantrangan.vn/home/vi) |  |
| 14 | Chùa Bái Đính | Cao (1.0) | [Q3360468](https://www.wikidata.org/wiki/Q3360468) Chùa Bái Đính | 0.2 | ninh-binh ✓ | — | — | `KHONG_CO_ANH` |
| 15 | Chợ Bến Thành | Cao (1.0) | [Q3232879](https://www.wikidata.org/wiki/Q3232879) Chợ Bến Thành | 0.0 | tp-ho-chi-minh ✓ | ✓ CC BY-SA 2.0 | — |  |
| 16 | Hồ Hoàn Kiếm | Cao (1.0) | [Q1151254](https://www.wikidata.org/wiki/Q1151254) Hoàn Kiếm hồ | 0.02 | ha-noi ✓ | ✓ CC BY 2.0 | — | `LOAI_HINH_KHAC` |
| 18 | Hoàng thành Thăng Long | Cao (1.0) | [Q206219](https://www.wikidata.org/wiki/Q206219) Hoàng thành Thăng Long | 0.31 | ha-noi ✓ | ✓ CC BY-SA 3.0 | [link](https://hoangthanhthanglong.vn/) |  |
| 19 | Thác Bản Giốc | Cao (1.0) | [Q983252](https://www.wikidata.org/wiki/Q983252) Thác Bản Giốc | 0.26 | cao-bang ✓ | ✓ CC BY 2.0 | — |  |
| 25 | Tà Xùa | Cao (0.948) | [Q10830265](https://www.wikidata.org/wiki/Q10830265) Tà Xùa | 4.24 | son-la ✓ | — | — | `LOAI_HINH_KHAC` `KHONG_CO_ANH` |
| 28 | Hồ Ba Bể | Cao (1.0) | [Q1328473](https://www.wikidata.org/wiki/Q1328473) Hồ Ba Bể | 0.52 | thai-nguyen ✓ | ✓ CC BY-SA 3.0 | — |  |
| 33 | Chùa Bút Tháp | Cao (0.948) | [Q1091048](https://www.wikidata.org/wiki/Q1091048) Chùa Bút Tháp | 4.58 | bac-ninh ✓ | ✓ CC BY-SA 4.0 | — |  |
| 36 | Tam Đảo | Cao (1.0) | [Q10823894](https://www.wikidata.org/wiki/Q10823894) Tam Đảo | 0.59 | phu-tho ✓ | ✓ CC BY-SA 4.0 | — | `LOAI_HINH_KHAC` |
| 42 | Tam Cốc - Bích Động | Cao (0.948) | [Q1406000](https://www.wikidata.org/wiki/Q1406000) Tam Cốc - Bích Động | 2.21 | ninh-binh ✓ | ✓ CC BY 4.0 | — |  |
| 45 | Thành nhà Hồ | Cao (1.0) | [Q190060](https://www.wikidata.org/wiki/Q190060) Thành nhà Hồ | 0.03 | thanh-hoa ✓ | ✓ CC BY 2.0 | [link](https://thanhnhaho.vn/) |  |
| 51 | Thành cổ Quảng Trị | Cao (1.0) | [Q10825609](https://www.wikidata.org/wiki/Q10825609) Thành cổ Quảng Trị | 0.29 | quang-tri ✓ | ✓ CC BY-SA 3.0 | — |  |
| 52 | Chùa Thiên Mụ | Cao (1.0) | [Q975568](https://www.wikidata.org/wiki/Q975568) Chùa Thiên Mụ | 0.02 | hue ✓ | ✓ Public domain | — |  |
| 53 | Lăng Khải Định | Cao (1.0) | [Q7818621](https://www.wikidata.org/wiki/Q7818621) Lăng Khải Định | 0.22 | hue ✓ | ✓ CC BY 2.0 | — |  |
| 55 | Biển Mỹ Khê | Cao (0.936) | [Q10796763](https://www.wikidata.org/wiki/Q10796763) Mỹ Khê | 1.03 | da-nang ✓ | ✓ CC BY 2.0 | — |  |
| 56 | Ngũ Hành Sơn | Cao (1.0) | [Q7022659](https://www.wikidata.org/wiki/Q7022659) Ngũ Hành Sơn | 1.22 | da-nang ✓ | ✓ CC BY-SA 4.0 | — | `LOAI_HINH_KHAC` |
| 57 | Thánh địa Mỹ Sơn | Cao (1.0) | [Q391406](https://www.wikidata.org/wiki/Q391406) Thánh địa Mỹ Sơn | 0.1 | da-nang ✓ | ✓ CC BY 4.0 | [link](https://disanvanhoamyson.vn/) |  |
| 60 | Măng Đen | Cao (1.0) | [Q10796319](https://www.wikidata.org/wiki/Q10796319) Măng Đen | 0.22 | quang-ngai ✓ | ✓ CC BY 3.0 | — | `LOAI_HINH_KHAC` |
| 61 | Nhà thờ gỗ Kon Tum | Cao (1.0) | [Q10800901](https://www.wikidata.org/wiki/Q10800901) Nhà thờ chính tòa Kon Tum | 0.92 | quang-ngai ✓ | ✓ CC BY-SA 4.0 | — |  |
| 64 | Tháp Bà Ponagar | Cao (1.0) | [Q600269](https://www.wikidata.org/wiki/Q600269) Tháp Po Nagar | 0.07 | khanh-hoa ✓ | ✓ CC0 | — |  |
| 67 | Gành Đá Đĩa | Cao (0.948) | [Q20984274](https://www.wikidata.org/wiki/Q20984274) Gành Đá Đĩa | 2.89 | dak-lak ✓ | ✓ CC BY-SA 2.0 | — |  |
| 69 | Buôn Đôn | Cao (1.0) | [Q141274888](https://www.wikidata.org/wiki/Q141274888) Buôn Đôn | 0.7 | dak-lak ✓ | ✓ CC BY-SA 3.0 | — | `LOAI_HINH_KHAC` |
| 70 | Thác Datanla | Cao (1.0) | [Q10825643](https://www.wikidata.org/wiki/Q10825643) Thác Datanla | 0.05 | lam-dong ✓ | ✓ CC BY 2.0 | [link](https://datanlawaterfall.com/) |  |
| 72 | Đảo Phú Quý | Cao (1.0) | [Q32192913](https://www.wikidata.org/wiki/Q32192913) Phú Quý | 0.82 | lam-dong ✓ | ✓ Public domain | — |  |
| 74 | Núi Bà Rá | Cao (0.948) | [Q5004767](https://www.wikidata.org/wiki/Q5004767) Núi Bà Rá | 2.82 | dong-nai ✓ | ✓ CC BY-SA 3.0 | — |  |
| 75 | Dinh Độc Lập | Cao (1.0) | [Q933384](https://www.wikidata.org/wiki/Q933384) Dinh Độc Lập | 0.01 | tp-ho-chi-minh ✓ | ✓ CC0 | — |  |
| 76 | Nhà thờ Đức Bà Sài Gòn | Cao (1.0) | [Q428129](https://www.wikidata.org/wiki/Q428129) Nhà thờ Đức Bà Sài Gòn | 0.02 | tp-ho-chi-minh ✓ | ✓ CC BY-SA 3.0 | — |  |
| 79 | Núi Bà Đen | Cao (1.0) | [Q4922113](https://www.wikidata.org/wiki/Q4922113) Núi Bà Đen | 0.52 | tay-ninh ✓ | ✓ CC BY-SA 4.0 | — | `LOAI_HINH_KHAC` |
| 81 | Vườn quốc gia Tràm Chim | Cao (1.0) | [Q586985](https://www.wikidata.org/wiki/Q586985) Vườn quốc gia Tràm Chim | 1.8 | dong-thap ✓ | ✓ CC BY-SA 3.0 | — |  |
| 85 | Rừng tràm Trà Sư | Cao (1.0) | [Q16480259](https://www.wikidata.org/wiki/Q16480259) Rừng tràm Trà Sư | 0.54 | an-giang ✓ | ✓ CC BY-SA 3.0 | — |  |
| 86 | Miếu Bà Chúa Xứ Núi Sam | Cao (1.0) | [Q32208850](https://www.wikidata.org/wiki/Q32208850) Miếu Bà Chúa Xứ Núi Sam | 0.25 | an-giang ✓ | — | — | `KHONG_CO_ANH` |

