import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/router/app_router.dart';
import 'package:ct312h_project/screens/loading_screen.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';
import 'package:ct312h_project/services/notification_service.dart';
import 'package:ct312h_project/services/database_service.dart';

void main() {
  runApp(const LoadingApp());
}

class LoadingApp extends StatelessWidget {
  const LoadingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppInitializer(),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  late Future<AppRouter> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initializeApp();
  }

  Future<AppRouter> _initializeApp() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Khởi tạo notification service
    await NotificationService.initialize();
    
    // Khởi tạo database
    await DatabaseService.database;
    
    // Cài đặt toàn màn hình và chế độ ngang
    await Flame.device.fullScreen();
    await Flame.device.setLandscape();

    // Khởi tạo instance của game
    final game = PixelAdventure();
    
    // Khởi tạo router
    final appRouter = AppRouter(game);
    
    // Đợi thêm 3 giây để hiển thị loading screen
    await Future.delayed(const Duration(seconds: 3));
    
    return appRouter;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppRouter>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return MyApp(router: snapshot.data!);
        }
        return const LoadingScreen();
      },
    );
  }
}

class MyApp extends StatelessWidget {
  final AppRouter router;

  const MyApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
