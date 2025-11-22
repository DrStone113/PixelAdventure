import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/screens/main_menu.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ct312h_project/screens/scoreboard.dart';
import 'package:ct312h_project/screens/game_over_screen.dart';
import 'package:ct312h_project/screens/select_level.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
        'SelectLevel': (context, game) =>
            SelectLevel(game: game as PixelAdventure),
      },
    ),
  );
}
