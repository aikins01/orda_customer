import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orda_customer/models/user_model.dart';
import 'package:orda_customer/services/navigation_service.dart';
import 'package:orda_customer/utils/theme.dart';
import 'package:orda_customer/views/splash_screen.dart';

Completer<AndroidMapRenderer?>? _initializedRendererCompleter;

Future<AndroidMapRenderer?> initializeMapRenderer() async {
  if (!Platform.isAndroid) {
    return null;
  }

  if (_initializedRendererCompleter != null) {
    return _initializedRendererCompleter!.future;
  }

  final Completer<AndroidMapRenderer?> completer =
      Completer<AndroidMapRenderer?>();
  _initializedRendererCompleter = completer;

  WidgetsFlutterBinding.ensureInitialized();

  final GoogleMapsFlutterAndroid platform =
      GoogleMapsFlutterPlatform.instance as GoogleMapsFlutterAndroid;
  unawaited(
    platform
        .initializeWithRenderer(AndroidMapRenderer.latest)
        .then(
          (AndroidMapRenderer initializedRenderer) =>
              completer.complete(initializedRenderer),
        )
        .then((_) => platform.warmup()),
  );

  return completer.future;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  initializeMapRenderer();
  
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

