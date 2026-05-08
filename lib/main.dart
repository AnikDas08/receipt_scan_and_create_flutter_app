import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'config/core/global_error_handler.dart';
import 'config/dependency/dependency_injection.dart';
import 'services/socket/socket_service.dart';
import 'services/storage/storage_services.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (d) => globalError(d.exception, d.stack);

    // ✅ Run ALL setup BEFORE runApp — so storage is ready before any screen loads
    await init();

    runApp(const MainEntryApp());
  }, (error, stack) => globalError(error, stack));
}

Future<void> init() async {
  try {
    final dI = DependencyInjection();
    dI.dependencies();

    await Future.wait([
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]),
      LocalStorage.getAllPrefData(), // ✅ storage loads BEFORE runApp
    ]);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    // Socket can still be delayed — it doesn't affect storage
    Future.delayed(const Duration(seconds: 2), () {
      try {
        SocketService.connect();
      } catch (e) {
        print('Socket connection error: $e');
      }
    });
  } catch (e, stack) {
    globalError(e, stack);
  }
}