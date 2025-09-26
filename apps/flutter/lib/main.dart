import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'core/di/service_locator.dart';
import 'core/navigation/app_router.dart';
import 'core/utils/logger_utils.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/certificate/presentation/bloc/certificate_bloc.dart';
import 'features/device/presentation/bloc/device_bloc.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/wipe/presentation/bloc/wipe_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize logging
  LoggerUtils.init();
  final logger = Logger();
  
  try {
    // Initialize Hive for local storage
    await Hive.initFlutter();
    
    // Initialize dependency injection
    await ServiceLocator.init();
    
    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    
    // Set preferred orientations
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    logger.i('🚀 Secure Data Wipe app starting...');
    
    runApp(const SecureDataWipeApp());
    
  } catch (e, stackTrace) {
    logger.e('❌ Failed to start app', e, stackTrace);
    runApp(ErrorApp(error: e.toString()));
  }
}

class SecureDataWipeApp extends StatelessWidget {
  const SecureDataWipeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ServiceLocator.get<AuthBloc>()
            ..add(AuthInitialize()),
        ),
        BlocProvider(
          create: (context) => ServiceLocator.get<SettingsBloc>()
            ..add(LoadSettings()),
        ),
        BlocProvider(
          create: (context) => ServiceLocator.get<DeviceBloc>(),
        ),
        BlocProvider(
          create: (context) => ServiceLocator.get<WipeBloc>(),
        ),
        BlocProvider(
          create: (context) => ServiceLocator.get<CertificateBloc>(),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          return MaterialApp.router(
            title: 'Secure Data Wipe',
            debugShowCheckedModeBanner: false,
            
            // Theme configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsState is SettingsLoaded 
                ? settingsState.settings.themeMode 
                : ThemeMode.system,
            
            // Routing
            routerConfig: AppRouter.router,
            
            // Localization
            locale: settingsState is SettingsLoaded 
                ? settingsState.settings.locale 
                : const Locale('en', 'US'),
            
            supportedLocales: AppConfig.supportedLocales,
            
            // Accessibility
            builder: (context, child) {
              // Add global accessibility wrapper
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaleFactor: MediaQuery.of(context).textScaleFactor.clamp(0.8, 2.0),
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}

class ErrorApp extends StatelessWidget {
  final String error;
  
  const ErrorApp({Key? key, required this.error}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Data Wipe - Error',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: Scaffold(
        backgroundColor: const Color(0xFF0B0F14),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Color(0xFFF85149),
                ),
                const SizedBox(height: 24),
                const Text(
                  '⚠️ App Initialization Failed',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE6EDF3),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  error,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9FB1C1),
                    fontFamily: 'monospace',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    // Restart the app
                    SystemNavigator.pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F9CF9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Restart App'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}