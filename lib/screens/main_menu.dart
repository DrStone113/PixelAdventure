import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flutter/material.dart';

class MainMenu extends StatelessWidget {
  // Tham chiếu đến game để điều khiển (start/pause)
  final PixelAdventure game;

  const MainMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211F30), // Màu nền tím than của game
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. TÊN GAME
            const Text(
              'PIXEL ADVENTURE',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 4,
                fontFamily: 'Pixel', // Nếu chưa set font thì nó ra font thường
              ),
            ),
            const SizedBox(height: 50),

            // 2. NÚT PLAY (SỬA LẠI ĐỂ MỞ TRANG CHỌN LEVEL)
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Thay vì resumeEngine ngay, ta mở màn hình chọn Level
                  game.overlays.remove('MainMenu');
                  game.overlays.add('SelectLevel');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black, // Màu chữ
                ),
                child: const Text(
                  'PLAY',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 3. NÚT SCOREBOARD
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  game.overlays.remove('MainMenu'); // Ẩn Menu
                  game.overlays.add('Scoreboard'); // Hiện Bảng xếp hạng
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'SCOREBOARD',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
