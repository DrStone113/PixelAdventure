import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/screens/main_menu.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:ct312h_project/screens/scoreboard.dart';
import 'package:ct312h_project/screens/game_over_screen.dart';
import 'package:ct312h_project/screens/level_completed_screen.dart';
import 'package:ct312h_project/screens/select_level.dart';
import 'package:ct312h_project/screens/settings_screen.dart';
import 'package:ct312h_project/screens/profile_screen.dart';
import 'package:ct312h_project/screens/character_selection.dart';
import 'package:ct312h_project/screens/achievements_screen.dart';
import 'package:ct312h_project/screens/pause_menu.dart';
import 'package:ct312h_project/services/notification_service.dart';
import 'package:ct312h_project/services/database_service.dart';

void main() async {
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

  runApp(
    GameWidget(
      // MẸO: Nên dùng trực tiếp biến 'game' để đảm bảo chỉ có 1 bản game chạy
      // Tránh lỗi Menu không hiện do tạo 2 bản game khác nhau
      game: game,

      // --- ĐĂNG KÝ CÁC MÀN HÌNH GIAO DIỆN Ở ĐÂY ---
      overlayBuilderMap: {
        'MainMenu': (BuildContext context, PixelAdventure game) {
          return MainMenu(game: game);
        },

        // --- THÊM DÒNG NÀY VÀO ĐÂY ---
        'Scoreboard': (BuildContext context, PixelAdventure game) {
          return Scoreboard(game: game);
        },
        'GameOver': (context, game) =>
            GameOverScreen(game: game as PixelAdventure),
        'LevelCompleted': (context, game) =>
            LevelCompletedScreen(game: game as PixelAdventure),
        'SelectLevel': (context, game) =>
            SelectLevel(game: game as PixelAdventure),
        'Settings': (context, game) =>
            SettingsScreen(game: game as PixelAdventure),
        'Profile': (context, game) =>
            ProfileScreen(game: game as PixelAdventure),
        'CharacterSelection': (context, game) =>
            CharacterSelection(game: game as PixelAdventure),
        'Achievements': (context, game) =>
            AchievementsScreen(game: game as PixelAdventure),
        'PauseMenu': (context, game) =>
            PauseMenu(game: game as PixelAdventure),
      },
    ),
  );
}
