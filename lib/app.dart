import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/attendance/attendance_list_screen.dart';
import 'screens/export/export_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/scanner/scanner_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/upload/upload_screen.dart';

class QrAttendanceApp extends StatelessWidget {
  const QrAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EnerCore — Entry Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppConstants.routeSplash,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppConstants.routeSplash:
            return _fadeRoute(const SplashScreen(), settings);
          case AppConstants.routeHome:
            return _fadeRoute(const HomeScreen(), settings);
          case AppConstants.routeUpload:
            return _sharedAxisRoute(const UploadScreen(), settings);
          case AppConstants.routeScanner:
            return _sharedAxisRoute(const ScannerScreen(), settings);
          case AppConstants.routeAttendance:
            return _sharedAxisRoute(const AttendanceListScreen(), settings);
          case AppConstants.routeExport:
            return _sharedAxisRoute(const ExportScreen(), settings);
          default:
            return _fadeRoute(const SplashScreen(), settings);
        }
      },
    );
  }

  PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  PageRoute _sharedAxisRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}
