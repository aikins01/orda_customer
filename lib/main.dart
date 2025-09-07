import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orda_customer/models/user_model.dart';
import 'package:orda_customer/services/navigation_service.dart';
import 'package:orda_customer/utils/theme.dart';
import 'package:orda_customer/views/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  Hive.registerAdapter(UserAdapter());
  
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orda Rides',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      navigatorKey: NavigationService().navigationKey,
      home: const SplashScreen(),
    );
  }
}

