import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'provider/account_provider.dart';
import 'provider/admin_provider.dart';
import 'provider/checkin_provider.dart';
import 'provider/comment_provider.dart';
import 'provider/firebase_account_provider.dart';
import 'provider/notification_provider.dart';
import 'provider/place_provider.dart';
import 'provider/post_provider.dart';
import 'provider/profile_provider.dart';
import 'provider/user_location_provider.dart';
import 'screens/admin_dashboard.dart';
import 'screens/admin_gate.dart';
import 'screens/auth/login_page.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/map_screen.dart';
import 'services/app_initializer.dart';
import 'services/geocoding_service.dart';
import 'services/image_upload_service.dart';
import 'services/link_launcher.dart';
import 'services/remote_store.dart';
import 'theme/app_theme.dart';
import 'widgets/write_error_listener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await AppInitializer.initialize();
  runApp(MyApp(store: firebaseReady ? FirestoreStore() : null));
}

/// [store] là Firestore khi Firebase sẵn sàng; `null` thì dùng dữ liệu demo
/// trong bộ nhớ (web, desktop, test).
class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.store,
    this.images,
    this.links,
    this.location,
  });

  final RemoteStore? store;

  /// Chọn và tải ảnh; `null` thì dùng Cloudinary thật.
  final ImageService? images;

  /// Mở link ngoài (Google Maps, Booking); `null` thì dùng url_launcher.
  final LinkLauncher? links;

  /// Lấy vị trí cho "Gần tôi"; `null` thì dùng geolocator.
  final LocationService? location;

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          Provider<RemoteStore?>.value(value: store),
          Provider<ImageService>(create: (_) => images ?? ImageService()),
          Provider<LinkLauncher>(create: (_) => links ?? LinkLauncher()),
          ChangeNotifierProvider(
            create: (_) =>
                UserLocationProvider(location ?? const LocationService()),
          ),
          ChangeNotifierProvider<AccountProvider>(
            create: (_) => store == null
                ? AccountProvider()
                : FirebaseAccountProvider(
                    auth: FirebaseAuth.instance,
                    store: store!,
                  ),
          ),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(
            create: (_) => NotificationProvider(store: store),
          ),
          ChangeNotifierProvider(
            create: (context) => PlaceProvider(
              store: store,
              notifications: context.read<NotificationProvider>(),
            ),
          ),
          ChangeNotifierProvider(
            create: (context) => PostProvider(
              store: store,
              notifications: context.read<NotificationProvider>(),
            ),
          ),
          ChangeNotifierProvider(
            create: (context) => CommentProvider(
              store: store,
              notifications: context.read<NotificationProvider>(),
            ),
          ),
          ChangeNotifierProvider(create: (_) => CheckInProvider(store: store)),
          // Admin đọc/ghi thẳng vào các provider ở trên nên phải khai báo sau.
          ChangeNotifierProvider(
            create: (context) => AdminProvider(
              places: context.read<PlaceProvider>(),
              posts: context.read<PostProvider>(),
              comments: context.read<CommentProvider>(),
              accounts: context.read<AccountProvider>(),
              store: store,
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Việt Đi',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.light,
          builder: (context, child) => WriteErrorListener(child: child!),
          initialRoute: '/login',
          routes: {
            '/login': (_) => const LoginPage(),
            '/home': (_) => const MainNavigationScreen(),
            '/admin': (_) => const AdminGate(child: AdminDashboard()),
            '/map': (_) => const MapScreen(),
          },
        ),
      );
}
