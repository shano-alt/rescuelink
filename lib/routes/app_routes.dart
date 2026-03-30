import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/notifications_page/notifications_page.dart';
import '../presentation/sos_page/sos_page.dart';
import '../presentation/authentication_screen/authentication_screen.dart';
import '../presentation/map_page/map_page.dart';
import '../presentation/home_page/home_page.dart';
import '../presentation/profile_page/profile_page.dart';
import '../presentation/auth_wrapper.dart';

class AppRoutes {
  // TODO: Add your routes here
  
  static const String initial = '/splash-screen';
  static const String splash = '/splash-screen';
  static const String notifications = '/notifications-page';
  static const String sos = '/sos-page';
  static const String authentication = '/authentication-screen';
  static const String map = '/map-page';
  static const String home = '/home-page';
  static const String profile = '/profile-page';

  static Map<String, WidgetBuilder> routes = {
    '/': (context) => const AuthWrapper(),
    splash: (context) => const SplashScreen(),
    notifications: (context) => const NotificationsPage(),
    sos: (context) => const SosPage(),
    authentication: (context) => const AuthenticationScreen(),
    map: (context) => const MapPage(),
    home: (context) => const HomePage(),
    profile: (context) => const ProfilePage(),
    // TODO: Add your other routes here
  };
}
