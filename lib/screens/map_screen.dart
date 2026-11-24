import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../services/routes_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.destination, this.destinationName});

  /// Điểm đến (vd: toạ độ địa danh). Bỏ trống thì dùng điểm mẫu Chợ Bến Thành.
  final LatLng? destination;
  final String? destinationName;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;
  final RoutesService _routes = RoutesService();
  int _routeRequest = 0;
  bool _loading = false;
  String? _routeError;
  bool get _isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // Controllers cho ô nhập liệu
  final TextEditingController _originController = TextEditingController(
    text: 'Trường ĐH Công Thương TP.HCM',
  );
  final TextEditingController _destinationController = TextEditingController(
    text: 'Chợ Bến Thành',
  );

  // Trạng thái lộ trình
  String _selectedMode = 'driving'; // driving, motorcycle, walking
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  // Tọa độ đang được chọn để tìm đường
  LatLng _currentOrigin = const LatLng(10.8061, 106.6262);
  LatLng _currentDestination = const LatLng(10.7725, 106.6980);

  @override
  void initState() {
    super.initState();
    final destination = widget.destination;
    if (destination != null) {
      _currentDestination = destination;
      _destinationController.text = widget.destinationName ?? 'Điểm đến';
    }
    if (_isSupported) _setupInitialRoute();
  }

  @override
  void dispose() {
    _routeRequest++;
    _originController.dispose();
    _destinationController.dispose();
    mapController?.dispose();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _fitRoute();
  }

  // Khởi tạo Marker và gọi API vẽ đường ban đầu
  void _setupInitialRoute() {
    _updateMarkers();
    _fetchRoutePolyline();
  }

  // Cập nhật lại các điểm Marker trên bản đồ
  void _updateMarkers() {
    setState(() {
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('origin'),
          position: _currentOrigin,
          infoWindow: InfoWindow(title: _originController.text),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
      _markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: _currentDestination,
          infoWindow: InfoWindow(title: _destinationController.text),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    });
  }

  // Hàm gọi Google Routes API và vẽ đường chi tiết
  Future<void> _fetchRoutePolyline() async {
    final request = ++_routeRequest;
    setState(() {
      _loading = true;
      _routeError = null;
      _polylines.clear();
    });
    // Chuyển đổi phương tiện sang chuẩn của Routes API
    String routingPreferenceMode = 'DRIVE';
    if (_selectedMode == 'motorcycle') routingPreferenceMode = 'TWO_WHEELER';
    if (_selectedMode == 'walking') routingPreferenceMode = 'WALK';

    try {
      final result = await _routes.computeRoute(
        originLat: _currentOrigin.latitude,
        originLng: _currentOrigin.longitude,
        destinationLat: _currentDestination.latitude,
        destinationLng: _currentDestination.longitude,
        travelMode: routingPreferenceMode,
      );
      if (!mounted || request != _routeRequest) return;

      final encodedPolyline = result.encodedPolyline;
      if (encodedPolyline == null) {
        setState(() => _routeError = result.error);
        return;
      }
      final polylineCoordinates = PolylinePoints.decodePolyline(
        encodedPolyline,
      ).map((point) => LatLng(point.latitude, point.longitude)).toList();

      setState(() {
        _polylines.clear();
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('real_route'),
            points: polylineCoordinates,
            color: const Color(0xFF0F766E),
            width: 5,
            patterns: _selectedMode == 'walking'
                ? [PatternItem.dash(20), PatternItem.gap(10)]
                : [],
          ),
        );
      });
      _fitRoute();
    } catch (e) {
      if (!mounted || request != _routeRequest) return;
      setState(
        () => _routeError =
            'Không kết nối được dịch vụ chỉ đường. Vui lòng thử lại.',
      );
    } finally {
      if (mounted && request == _routeRequest) {
        setState(() => _loading = false);
      }
    }
  }

  // Chỉnh góc nhìn camera bao quát toàn bộ lộ trình
  void _fitRoute() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted || mapController == null) return;
      LatLngBounds bounds = LatLngBounds(
        southwest: LatLng(
          _currentDestination.latitude < _currentOrigin.latitude
              ? _currentDestination.latitude
              : _currentOrigin.latitude,
          _currentDestination.longitude < _currentOrigin.longitude
              ? _currentDestination.longitude
              : _currentOrigin.longitude,
        ),
        northeast: LatLng(
          _currentDestination.latitude > _currentOrigin.latitude
              ? _currentDestination.latitude
              : _currentOrigin.latitude,
          _currentDestination.longitude > _currentOrigin.longitude
              ? _currentDestination.longitude
              : _currentOrigin.longitude,
        ),
      );
      mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSupported) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chỉ đường')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Bản đồ hiện được cấu hình cho Android. Vui lòng chạy ứng dụng trên thiết bị hoặc giả lập Android.',
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: Stack(
        children: [
          // Lớp 1: Bản đồ Google Map
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _currentOrigin,
              zoom: 14.0,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),

          // Lớp 2: Bảng điều khiển tìm đường (Routing Panel)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_loading) const LinearProgressIndicator(),
                      if (_routeError != null)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                _routeError!,
                                style: const TextStyle(color: Colors.red),
                              ),
                              TextButton(
                                onPressed: _fetchRoutePolyline,
                                child: const Text('Thử lại'),
                              ),
                            ],
                          ),
                        ),
                      // Header có nút Back
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Text(
                            'Chỉ đường',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      // Thanh chọn phương tiện
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildTransportButton(
                              'driving',
                              Icons.directions_car,
                            ),
                            _buildTransportButton(
                              'motorcycle',
                              Icons.two_wheeler,
                            ),
                            _buildTransportButton(
                              'walking',
                              Icons.directions_walk,
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 24),

                      // Ô nhập Điểm đi và Điểm đến
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16,
                          right: 16,
                          bottom: 16,
                        ),
                        child: Row(
                          children: [
                            // Cột icon chấm tròn và đường kẻ
                            Column(
                              children: [
                                const Icon(
                                  Icons.radio_button_checked,
                                  color: Colors.blue,
                                  size: 16,
                                ),
                                Container(
                                  width: 2,
                                  height: 30,
                                  color: Colors.grey.shade300,
                                ),
                                const Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                  size: 16,
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            // Cột TextField
                            Expanded(
                              child: Column(
                                children: [
                                  TextField(
                                    controller: _originController,
                                    readOnly: true, // Tạm thời để readOnly vì chưa làm Google Places
                                    decoration: InputDecoration(
                                      hintText: 'Vị trí của bạn',
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _destinationController,
                                    readOnly: true,
                                    decoration: InputDecoration(
                                      hintText: 'Chọn điểm đến',
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Nút hoán đổi vị trí
                            IconButton(
                              icon: const Icon(Icons.swap_vert),
                              onPressed: () {
                                // Đảo ngược text
                                String tempText = _originController.text;
                                _originController.text =
                                    _destinationController.text;
                                _destinationController.text = tempText;

                                // Đảo ngược tọa độ
                                LatLng tempLatLng = _currentOrigin;
                                _currentOrigin = _currentDestination;
                                _currentDestination = tempLatLng;

                                // Cập nhật marker và vẽ lại đường
                                _updateMarkers();
                                _fetchRoutePolyline();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget nút chọn phương tiện
  Widget _buildTransportButton(String mode, IconData icon) {
    bool isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () {
        if (_selectedMode != mode) {
          setState(() {
            _selectedMode = mode;
          });
          // Gọi API vẽ lại đường đi theo phương tiện mới
          _fetchRoutePolyline();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF0F766E).withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isSelected ? const Color(0xFF0F766E) : Colors.grey.shade600,
          size: 28,
        ),
      ),
    );
  }
}
