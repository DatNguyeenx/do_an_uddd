import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'provider/account_provider.dart';
import 'provider/admin_provider.dart';
import 'provider/checkin_provider.dart';
import 'provider/comment_provider.dart';
import 'provider/place_provider.dart';
import 'provider/post_provider.dart';
import 'provider/profile_provider.dart';
import 'screens/admin_dashboard.dart';
import 'screens/admin_gate.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/map_screen.dart';
import 'services/app_initializer.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitializer.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AccountProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => PlaceProvider()),
          ChangeNotifierProvider(create: (_) => PostProvider()),
          ChangeNotifierProvider(create: (_) => CommentProvider()),
          ChangeNotifierProvider(create: (_) => CheckInProvider()),
          // Admin đọc/ghi thẳng vào các provider ở trên nên phải khai báo sau.
          ChangeNotifierProvider(
            create: (context) => AdminProvider(
              places: context.read<PlaceProvider>(),
              posts: context.read<PostProvider>(),
              comments: context.read<CommentProvider>(),
              accounts: context.read<AccountProvider>(),
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Việt Đi',
          theme: buildAppTheme(),
          initialRoute: '/login',
          routes: {
            '/login': (_) => const LoginScreen(),
            '/home': (_) => const MainNavigationScreen(),
            '/admin': (_) => const AdminGate(child: AdminDashboard()),
            '/map': (_) => const MapScreen(),
          },
        ),
      );
}
