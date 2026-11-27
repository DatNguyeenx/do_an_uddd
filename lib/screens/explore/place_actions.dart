import 'package:flutter/material.dart';

import '../../models/place.dart';
import '../../provider/place_provider.dart';
import '../../services/session_service.dart';
import 'place_detail_page.dart';

void openPlaceDetail(BuildContext context, Place place) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => PlaceDetailPage(placeId: place.id)),
);

/// Bản sao [place] mang điểm và số đánh giá đã cộng cả đánh giá người dùng.
///
/// Thẻ dùng chung chỉ đọc `rating`, `reviewCount` của địa danh nên phải đưa
/// số đã tính sẵn vào, nếu không thẻ sẽ hiện điểm gốc của dữ liệu mẫu.
Place withLiveRating(PlaceProvider places, Place place) => place.copyWith(
  rating: places.ratingOf(place),
  reviewCount: places.reviewCountOf(place),
);

void toggleFavorite(BuildContext context, PlaceProvider places, Place place) {
  if (SessionService.requireLogin(context, action: 'lưu địa danh yêu thích')) {
    places.toggleFavorite(place.id);
  }
}
