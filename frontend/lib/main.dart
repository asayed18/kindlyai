import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/face_detection_provider.dart';
import 'providers/contact_provider.dart';
import 'providers/camera_provider.dart';
import 'services/api_service.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MemintoApp());
}

class MemintoApp extends StatelessWidget {
  const MemintoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Services
        Provider<ApiService>(
          create: (_) => ApiService(baseUrl: AppConstants.apiBaseUrl),
        ),
        
        // State Providers
        ChangeNotifierProvider<FaceDetectionProvider>(
          create: (context) => FaceDetectionProvider(
            apiService: context.read<ApiService>(),
          ),
        ),
        ChangeNotifierProvider<ContactProvider>(
          create: (context) => ContactProvider(
            apiService: context.read<ApiService>(),
          ),
        ),
        ChangeNotifierProvider<CameraProvider>(
          create: (_) => CameraProvider(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

