import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flutter/material.dart';

class GameOverScreen extends StatelessWidget {
  final PixelAdventure game;

  const GameOverScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(
        0.7,
      ), // Nền đen mờ nhìn xuyên thấu
      body: Center(
        child: Container(
          width: 320,
          height: 320,
          decoration: BoxDecoration(
            color: const Color(0xFF211F30),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. TIÊU ĐỀ
              const Text(
                'LEVEL COMPLETED',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Pixel',
                ),
              ),
              const SizedBox(height: 30),

              // 2. HIỂN THỊ ĐIỂM
              const Text(
                'Score',
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
              Text(
                '${game.score}', // Lấy điểm từ game
                style: const TextStyle(
                  fontSize: 50,
                  fontWeight: FontWeight.bold,
                  color: Colors.yellow,
                  fontFamily: 'Pixel',
                ),
              ),

              const SizedBox(height: 40),

              // 3. NÚT VỀ MENU
              SizedBox(
                width: 200,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // --- LOGIC KHI BẤM NÚT ---

                    // 1. Reset điểm về 0
                    game.score = 0;

                    // 2. Đóng màn hình này lại
                    game.overlays.remove('GameOver');

                    // 3. Mở màn hình Menu chính
                    game.overlays.add('MainMenu');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text(
                    'MAIN MENU',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
