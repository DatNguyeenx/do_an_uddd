/// Quy trình cho một địa danh: tìm ứng viên → chấm điểm → lấy trường → kiểm tra.
library;

import 'dart:math' as math;

import 'bang_tinh.dart';
import 'kiem_tra.dart';
import 'so_khop_ten.dart';
import 'toa_do.dart';
import 'wikimedia.dart';

/// Địa danh hiện có trong app (đọc từ `lib/data/places_data.dart`).
class DiaDanh {
  DiaDanh({
    required this.id,
    required this.ten,
    required this.tinh,
    required this.loaiHinh,
    required this.provinceId,
    required this.categoryId,
    required this.lat,
    required this.lng,
    required this.moTa,
    required this.imageUrl,
  });

  final String id;
  final String ten;
  final String tinh;
  final String loaiHinh;
  final String? provinceId;
  final String? categoryId;
  final double? lat;
  final double? lng;
  final String moTa;
  final String imageUrl;
}

class CanhBao {
  CanhBao(this.ma, this.noiDung);

  final String ma;
  final String noiDung;

  Map<String, String> toJson() => {'ma': ma, 'noiDung': noiDung};
}

/// Mô tả ngắn từng mã cảnh báo (dùng trong báo cáo Markdown).
const Map<String, String> moTaCanhBao = {
  'KHONG_TIM_THAY': 'Không tìm thấy thực thể Wikidata phù hợp',
  'LOI_MANG': 'Wikimedia giới hạn tốc độ, chưa tra xong (chạy lại)',
  'LOI_CONG_CU': 'Công cụ gặp lỗi khi xử lý địa danh này',
  'NHIEU_KET_QUA': 'Có nhiều ứng viên điểm sát nhau',
  'TEN_KHONG_KHOP_HAN': 'Tên trên Wikidata khác tên trong app',
  'KHOP_NOI_BAO_QUANH': 'Khớp vào thành phố/huyện bao quanh, không phải chính địa danh',
  'LOAI_HINH_KHAC': 'Loại (P31) trên Wikidata không hợp loại hình trong app',
  'KHONG_CO_TOA_DO': 'Wikidata không có toạ độ (P625)',
  'TOA_DO_NGOAI_VN': 'Toạ độ Wikidata nằm ngoài lãnh thổ Việt Nam',
  'TOA_DO_LECH': 'Toạ độ Wikidata lệch 10–30 km so với toạ độ hiện có',
  'TOA_DO_XA': 'Toạ độ Wikidata lệch trên 30 km so với toạ độ hiện có',
  'XA_TAM_TINH': 'Toạ độ nằm xa tâm tỉnh đang gán',
  'TINH_KHONG_KHOP': 'Tỉnh suy ra từ Wikidata (sau khi đổi sang tỉnh mới) khác tỉnh đang gán',
  'KHONG_XAC_DINH_TINH': 'Không suy ra được tỉnh từ P131',
  'WIKIDATA_GHI_TINH_CU': 'Wikidata còn ghi theo tỉnh cũ (đã đổi sang tỉnh mới)',
  'KHONG_CO_ANH': 'Wikidata không có ảnh (P18)',
  'ANH_KHONG_MO_DUOC': 'Ảnh không mở được',
  'ANH_KHONG_RO_GIAY_PHEP': 'Ảnh thiếu thông tin giấy phép',
  'ANH_GIAY_PHEP_KHONG_TU_DO': 'Ảnh có giấy phép không tự do',
  'ANH_THIEU_TAC_GIA': 'Ảnh cần ghi công nhưng thiếu tác giả',
  'KHONG_CO_BAI_VIWIKI': 'Không có bài Wikipedia tiếng Việt',
};

class _UngVien {
  _UngVien(this.tt);

  final ThucThe tt;
  double diemTen = 0;
  bool trungTenHan = false;
  String? tenKhop;
  double? lechKm;
  bool trongVN = false;
  double diemSoBo = 0;
  double tongDiem = 0;
  _Tinh? tinh;
  List<String> nhanLoai = const [];
}

class _Tinh {
  _Tinh(this.ketQua, this.chuoi, this.tenTrenWikidata);

  final KetQuaTra? ketQua;
  final List<String> chuoi;
  final String? tenTrenWikidata;
}

class LamGiau {
  LamGiau(this.wm, this.bang, {this.nguonAnhCu = const {}});

  final Wikimedia wm;
  final BangTinh bang;
  final Map<String, GhiCongCu> nguonAnhCu;

  /// Đi ngược chuỗi P131 tới khi gặp tên tỉnh/thành có trong bảng.
  Future<_Tinh> _timTinh(ThucThe tt) async {
    final chuoi = <String>[];
    final daQua = <String>{tt.id};
    String? hienTai = tt.donViHanhChinh;
    for (var sau = 0; sau < 8 && hienTai != null; sau++) {
      if (!daQua.add(hienTai) || hienTai == 'Q881') break;
      final nhan = (await wm.layNhan([hienTai]))[hienTai] ?? const {};
      final vi = nhan['vi'] ?? nhan['en'] ?? hienTai;
      chuoi.add(vi);
      final r = bang.tra(vi) ?? (nhan['en'] != null ? bang.tra(nhan['en']!) : null);
      if (r != null) return _Tinh(r, chuoi, vi);
      final tren = await wm.layDonVi(hienTai);
      hienTai = tren.isEmpty ? null : tren.first.$1;
    }
    return _Tinh(null, chuoi, null);
  }

  Future<Map<String, dynamic>> xuLy(DiaDanh d) async {
    final canhBao = <CanhBao>[];
    void bao(String ma, [String? chiTiet]) =>
        canhBao.add(CanhBao(ma, chiTiet ?? moTaCanhBao[ma] ?? ma));

    // 1. Gom ứng viên từ ba nguồn tìm kiếm.
    final ids = <String>[];
    void them(Iterable<String> ds) {
      for (final i in ds) {
        if (!ids.contains(i)) ids.add(i);
      }
    }

    final tuKhoa = tuKhoaTimKiem(d.ten).take(3).toList();
    for (final t in tuKhoa) {
      them(await wm.timNhan(t));
      them(await wm.timToanVan(t));
    }
    them(await wm.timViwiki(d.ten));
    final thucThe = await wm.layThucThe(ids.take(24).toList());

    // 2. Chấm sơ bộ: tên + khoảng cách + thuộc Việt Nam.
    final uv = <_UngVien>[];
    for (final tt in thucThe.values) {
      final u = _UngVien(tt);
      for (final n in tt.tatCaTen) {
        final s = diemTen(d.ten, n);
        if (s > u.diemTen) {
          u.diemTen = s;
          u.tenKhop = n;
        }
        if (trungTen(d.ten, n)) u.trungTenHan = true;
      }
      final td = tt.toaDo;
      if (td != null && d.lat != null && d.lng != null) {
        u.lechKm = khoangCachKm(d.lat!, d.lng!, td.$1, td.$2);
      }
      u.trongVN = tt.quocGia.contains('Q881') ||
          (td != null && trongVietNam(td.$1, td.$2));
      u.diemSoBo = 0.5 * u.diemTen +
          0.4 * diemKhoangCach(u.lechKm) +
          0.1 * (u.trongVN ? 1 : 0);
      uv.add(u);
    }
    uv.sort((a, b) => b.diemSoBo.compareTo(a.diemSoBo));
    final top = uv
        .where((u) => u.diemTen >= 0.5 || (u.lechKm != null && u.lechKm! <= 10))
        .take(4)
        .toList();

    // 3. Với vài ứng viên đầu: suy ra tỉnh, lấy nhãn P31, chấm điểm cuối.
    final idLoai = {for (final u in top) ...u.tt.loai}.toList();
    final nhanLoai = idLoai.isEmpty ? <String, Map<String, String>>{} : await wm.layNhan(idLoai);
    for (final u in top) {
      // Lấy cả nhãn vi và en để so từ khoá loại hình.
      u.nhanLoai = {
        for (final l in u.tt.loai) ...[
          ?nhanLoai[l]?['vi'],
          ?nhanLoai[l]?['en'],
        ],
      }.toList();
      u.tinh = await _timTinh(u.tt);
      final idTinh = u.tinh!.ketQua?.tinh.id;
      final diemTinh = idTinh == null ? 0.5 : (idTinh == d.provinceId ? 1.0 : 0.0);
      u.tongDiem = 0.45 * u.diemTen +
          0.35 * diemKhoangCach(u.lechKm) +
          0.15 * diemTinh +
          0.05 * (u.trongVN ? 1 : 0);
    }
    top.sort((a, b) => b.tongDiem.compareTo(a.tongDiem));

    final kq = <String, dynamic>{
      'id': d.id,
      'name': d.ten,
    };
    final ungVien = [
      for (final u in top)
        {
          'qid': u.tt.id,
          'nhan': u.tt.nhan('vi') ?? u.tt.nhan('en'),
          'moTa': u.tt.moTa('vi') ?? u.tt.moTa('en'),
          'diem': _lam(u.tongDiem),
          'diemTen': _lam(u.diemTen),
          'lechKm': u.lechKm == null ? null : _lam(u.lechKm!, 1),
          'tinh': u.tinh?.ketQua?.tinh.id,
        },
    ];

    final tot = top.isEmpty ? null : top.first;
    if (tot == null || tot.tongDiem < nguongCoUngVien) {
      bao('KHONG_TIM_THAY',
          'Không tìm thấy thực thể Wikidata phù hợp (đã tìm: ${tuKhoa.join('; ')})');
      return {
        ...kq,
        'doTinCay': tenDoTinCay(DoTinCay.khongTimThay),
        'diem': tot == null ? 0 : _lam(tot.tongDiem),
        'wikidata': null,
        'ungVien': ungVien,
        'truong': _truongCu(d),
        'canhBao': canhBao.map((c) => c.toJson()).toList(),
      };
    }

    final nhi = top.length > 1 ? top[1] : null;
    final nhieuKetQua = nhi != null &&
        nhi.tongDiem >= tot.tongDiem - 0.05 &&
        nhi.diemTen >= 0.8;
    if (nhieuKetQua) {
      bao('NHIEU_KET_QUA',
          'Ứng viên ${nhi.tt.id} (${nhi.tt.nhan('vi') ?? ''}) điểm ${_lam(nhi.tongDiem)} sát ${tot.tt.id} (${_lam(tot.tongDiem)})');
    }
    final tt = tot.tt;
    if (tot.diemTen < 0.85) {
      bao('TEN_KHONG_KHOP_HAN',
          'Tên khớp tốt nhất trên Wikidata: "${tot.tenKhop}" (điểm ${_lam(tot.diemTen)})');
    }
    final hopLoai = d.categoryId == null ? null : loaiHinhHop(d.categoryId!, tot.nhanLoai);
    final donVi = laDonViHanhChinh(tot.nhanLoai);
    if (donVi && !tot.trungTenHan) {
      bao('KHOP_NOI_BAO_QUANH',
          'Thực thể là ${tot.nhanLoai.join(', ')} — có thể là nơi bao quanh địa danh');
    } else if (hopLoai == false) {
      bao('LOAI_HINH_KHAC',
          'P31: ${tot.nhanLoai.join(', ')}; loại hình trong app: ${d.loaiHinh}');
    }

    // Toạ độ.
    final td = tt.toaDo;
    Map<String, dynamic>? lat, lng;
    if (td == null) {
      bao('KHONG_CO_TOA_DO');
    } else {
      final trong = trongVietNam(td.$1, td.$2);
      if (!trong) bao('TOA_DO_NGOAI_VN', 'Toạ độ ${td.$1}, ${td.$2}');
      String? muc;
      if (tot.lechKm != null) {
        final m = mucLech(tot.lechKm!);
        muc = m.name;
        if (m == MucLech.lech) {
          bao('TOA_DO_LECH', 'Lệch ${_lam(tot.lechKm!, 1)} km so với toạ độ hiện có');
        } else if (m == MucLech.xa) {
          bao('TOA_DO_XA', 'Lệch ${_lam(tot.lechKm!, 1)} km so với toạ độ hiện có');
        }
      } else if (d.provinceId != null && vungDaoXaCua(td.$1, td.$2) == null) {
        final t = bang.theoId(d.provinceId!);
        if (t != null) {
          final km = khoangCachKm(td.$1, td.$2, t.tamLat, t.tamLng);
          if (km > t.banKinhKm) {
            bao('XA_TAM_TINH', 'Cách tâm ${t.ten} ${km.round()} km (ngưỡng ${t.banKinhKm.round()} km)');
          }
        }
      }
      final chung = {
        'nguon': 'Wikidata P625 (${tt.id})',
        'lechKm': tot.lechKm == null ? null : _lam(tot.lechKm!, 2),
        'mucLech': muc,
        'trongVietNam': trong,
      };
      lat = {'cu': d.lat, 'deXuat': _lam(td.$1, 5), ...chung};
      lng = {'cu': d.lng, 'deXuat': _lam(td.$2, 5), ...chung};
    }

    // Tỉnh/thành.
    final tinh = tot.tinh!;
    final idTinh = tinh.ketQua?.tinh.id;
    if (idTinh == null) {
      bao('KHONG_XAC_DINH_TINH',
          'Chuỗi P131: ${tinh.chuoi.isEmpty ? '(trống)' : tinh.chuoi.join(' → ')}');
    } else {
      if (idTinh != d.provinceId) {
        bao('TINH_KHONG_KHOP',
            'Wikidata: ${tinh.tenTrenWikidata} → ${tinh.ketQua!.tinh.ten}; app đang gán: ${d.tinh}');
      }
      if (tinh.ketQua!.laTinhCu) {
        bao('WIKIDATA_GHI_TINH_CU',
            'Wikidata ghi "${tinh.tenTrenWikidata}", nay thuộc ${tinh.ketQua!.tinh.ten}');
      }
    }

    // Ảnh.
    final anhCu = nguonAnhCu[d.id];
    Map<String, dynamic> imageCredits = {
      'cu': anhCu == null
          ? null
          : [
              {
                'url': d.imageUrl,
                'author': anhCu.author,
                'license': anhCu.license,
                'sourceUrl': anhCu.sourceUrl,
              }
            ],
      'deXuat': null,
      'nguon': null,
    };
    if (tt.anh == null) {
      bao('KHONG_CO_ANH');
    } else {
      final a = await wm.layAnh(tt.anh!);
      if (a == null) {
        bao('ANH_KHONG_MO_DUOC', 'Không lấy được thông tin tệp File:${tt.anh} trên Commons');
      } else {
        final (ma, kieu) = await wm.kiemTraAnh(a.urlAnh);
        final moDuoc = ma == 200 && (kieu ?? '').startsWith('image/');
        if (!moDuoc) bao('ANH_KHONG_MO_DUOC', 'HTTP $ma, content-type $kieu');
        final tuDo = giayPhepTuDo(a.giayPhep);
        if (a.giayPhep == null) {
          bao('ANH_KHONG_RO_GIAY_PHEP');
        } else if (!tuDo) {
          bao('ANH_GIAY_PHEP_KHONG_TU_DO', 'Giấy phép: ${a.giayPhep}');
        }
        if (canGhiCong(a.giayPhep) && a.tacGia == null) bao('ANH_THIEU_TAC_GIA');
        String chuanTen(String s) =>
            s.replaceAll('_', ' ').toLowerCase().trim();
        imageCredits = {
          ...imageCredits,
          'deXuat': [
            {
              'url': a.urlAnh,
              'author': a.tacGia,
              'license': a.giayPhep,
              'sourceUrl': a.trangMoTa,
            }
          ],
          'nguon': 'Wikidata P18 (${tt.id}) + Commons API',
          'kiemTra': {
            'moDuoc': moDuoc,
            'maHttp': ma,
            'mime': a.mime,
            'kichThuoc': a.rong == null ? null : '${a.rong}x${a.cao}',
            'giayPhepTuDo': tuDo,
            'urlGiayPhep': a.urlGiayPhep,
            'trungAnhCu': anhCu == null
                ? null
                : chuanTen(anhCu.tenFile) == chuanTen(a.tenFile),
          },
          'ghiChu': 'Muốn dùng phải tải lên Cloudinary rồi thay url; giữ author/license/sourceUrl.',
        };
      }
    }

    // Wikipedia tiếng Việt.
    Map<String, dynamic>? sourceUrl;
    Map<String, dynamic>? thamKhao;
    if (tt.tieuDeViwiki == null) {
      bao('KHONG_CO_BAI_VIWIKI');
      sourceUrl = {'cu': null, 'deXuat': tt.url, 'nguon': 'Wikidata (CC0)'};
    } else {
      final tom = await wm.layTomTat(tt.tieuDeViwiki!);
      final url = tom?.url ??
          'https://vi.wikipedia.org/wiki/${Uri.encodeComponent(tt.tieuDeViwiki!.replaceAll(' ', '_'))}';
      sourceUrl = {
        'cu': null,
        'deXuat': url,
        'nguon': 'Wikipedia tiếng Việt, bài "${tt.tieuDeViwiki}"',
      };
      if (tom != null && tom.tomTat.isNotEmpty) {
        thamKhao = {
          'tomTat': rutGon(tom.tomTat),
          'nguonUrl': url,
          'giayPhep': 'CC BY-SA 4.0 (Wikipedia tiếng Việt)',
          'ghiChu': 'Chỉ để tham khảo khi viết lại mô tả; không chép nguyên văn vào app.',
        };
      }
    }

    final doTinCay = xepDoTinCay(DuKien(
      tongDiem: tot.tongDiem,
      diemTen: tot.diemTen,
      lechKm: tot.lechKm,
      tinhKhop: idTinh == null ? null : idTinh == d.provinceId,
      loaiHinhHop: hopLoai,
      trungTenHan: tot.trungTenHan,
      laDonViHanhChinh: donVi,
      nhieuKetQua: nhieuKetQua,
      trongVietNam: td == null ? tot.trongVN : trongVietNam(td.$1, td.$2),
    ));

    return {
      ...kq,
      'doTinCay': tenDoTinCay(doTinCay),
      'diem': _lam(tot.tongDiem),
      'wikidata': {
        'qid': tt.id,
        'url': tt.url,
        'nhan': tt.nhan('vi') ?? tt.nhan('en'),
        'moTa': tt.moTa('vi') ?? tt.moTa('en'),
        'loai': tot.nhanLoai,
        'tenKhop': tot.tenKhop,
        'diemTen': _lam(tot.diemTen),
      },
      'ungVien': ungVien,
      'truong': {
        'lat': lat ?? {'cu': d.lat, 'deXuat': null},
        'lng': lng ?? {'cu': d.lng, 'deXuat': null},
        'provinceId': {
          'cu': d.provinceId,
          'deXuat': idTinh,
          'nguon': 'Wikidata P131 → bảng chuyển tỉnh',
          'tenTrenWikidata': tinh.tenTrenWikidata,
          'chuoiHanhChinh': tinh.chuoi,
        },
        'categoryId': {
          'cu': d.categoryId,
          'deXuat': null,
          'loaiWikidata': tot.nhanLoai,
          'hop': hopLoai,
          'ghiChu': 'Không tự đề xuất loại hình; chỉ đối chiếu P31.',
        },
        'website': {
          'cu': null,
          'deXuat': tt.website,
          'nguon': tt.website == null ? null : 'Wikidata P856 (${tt.id})',
        },
        'sourceUrl': sourceUrl,
        'imageCredits': imageCredits,
        'description': {
          'cu': d.moTa,
          'deXuat': null,
          'thamKhao': thamKhao,
        },
      },
      'canhBao': canhBao.map((c) => c.toJson()).toList(),
    };
  }

  Map<String, dynamic> _truongCu(DiaDanh d) => {
        'lat': {'cu': d.lat, 'deXuat': null},
        'lng': {'cu': d.lng, 'deXuat': null},
        'provinceId': {'cu': d.provinceId, 'deXuat': null},
        'categoryId': {'cu': d.categoryId, 'deXuat': null},
        'website': {'cu': null, 'deXuat': null},
        'sourceUrl': {'cu': null, 'deXuat': null},
        'imageCredits': {'cu': null, 'deXuat': null},
        'description': {'cu': d.moTa, 'deXuat': null, 'thamKhao': null},
      };
}

double _lam(double x, [int so = 3]) {
  final h = math.pow(10, so);
  return (x * h).round() / h;
}
