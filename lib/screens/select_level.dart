import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flutter/material.dart';

class SelectLevel extends StatelessWidget {
  final PixelAdventure game;

  const SelectLevel({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211F30),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'SELECT LEVEL',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Pixel',
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 50),

            // NÚT LEVEL 1
            _buildLevelButton(context, "LEVEL 01", 0),

            const SizedBox(height: 20),

            // NÚT LEVEL 2
            _buildLevelButton(context, "LEVEL 02", 1),

            const SizedBox(height: 40),

            // NÚT BACK
            TextButton(
              onPressed: () {
                game.overlays.remove('SelectLevel');
                game.overlays.add('MainMenu');
              },
              child: const Text(
                'BACK',
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelButton(BuildContext context, String label, int levelIndex) {
    return SizedBox(
      width: 200,
      height: 60,
      child: ElevatedButton(
        onPressed: () {
          // 1. Gọi hàm load màn chơi cụ thể
          game.loadLevelSpecific(levelIndex);

          // 2. Ẩn màn hình chọn
          game.overlays.remove('SelectLevel');

          // 3. Cho game chạy
          game.resumeEngine();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
