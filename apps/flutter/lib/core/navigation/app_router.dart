import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/certificate/presentation/pages/certificate_list_page.dart';
import '../../features/certificate/presentation/pages/certificate_detail_page.dart';
import '../../features/certificate/presentation/pages/verify_certificate_page.dart';
import '../../features/device/presentation/pages/device_list_page.dart';
import '../../features/device/presentation/pages/device_detail_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/main/presentation/pages/main_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/wipe/presentation/pages/wipe_process_page.dart';
import '../../features/wipe/presentation/pages/wipe_history_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // Splash & Auth
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      
      // Main app with bottom navigation
      ShellRoute(
        builder: (context, state, child) => MainPage(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/devices',
            name: 'devices',
            builder: (context, state) => const DeviceListPage(),
            routes: [
              GoRoute(
                path: '/:deviceId',
                name: 'device-detail',
                builder: (context, state) => DeviceDetailPage(
                  deviceId: state.pathParameters['deviceId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/wipe',
            name: 'wipe',
            builder: (context, state) => const WipeProcessPage(),
          ),
          GoRoute(
            path: '/certificates',
            name: 'certificates',
            builder: (context, state) => const CertificateListPage(),
            routes: [
              GoRoute(
                path: '/verify',
                name: 'verify-certificate',
                builder: (context, state) => const VerifyCertificatePage(),
              ),
              GoRoute(
                path: '/:certificateId',
                name: 'certificate-detail',
                builder: (context, state) => CertificateDetailPage(
                  certificateId: state.pathParameters['certificateId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      
      // Standalone pages
      GoRoute(
        path: '/wipe-history',
        name: 'wipe-history',
        builder: (context, state) => const WipeHistoryPage(),
      ),
    ],
    
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The page "${state.location}" could not be found.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}

// Navigation helper extensions
extension AppNavigationContext on BuildContext {
  void goToHome() => go('/home');
  void goToDevices() => go('/devices');
  void goToWipe() => go('/wipe');
  void goToCertificates() => go('/certificates');
  void goToSettings() => go('/settings');
  void goToLogin() => go('/login');
  
  void goToDeviceDetail(String deviceId) => go('/devices/$deviceId');
  void goToCertificateDetail(String certificateId) => go('/certificates/$certificateId');
  void goToVerifyCertificate() => go('/certificates/verify');
  void goToWipeHistory() => go('/wipe-history');
}