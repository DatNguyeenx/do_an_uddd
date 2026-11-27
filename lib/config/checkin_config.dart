/// Phải ở trong bán kính này quanh toạ độ địa danh mới check-in được (mét).
const double checkInRadiusMeters = 500;

/// Chờ GPS tối đa chừng này rồi báo lỗi, để nút check-in không quay mãi.
const Duration checkInLocationTimeout = Duration(seconds: 20);
