import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';

class GameOverScreen extends StatelessWidget {
  final PixelAdventure game;

  const GameOverScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    // Responsive layout
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final containerWidth = isLandscape ? size.width * 0.4 : size.width * 0.8;
    
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Center(
        child: Container(
          width: containerWidth,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF2D5016), // Dark green background
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFB8D978), width: 4), // Light green border
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. TIÊU ĐỀ
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3D6B1F),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD4E89E), width: 2),
                ),
                child: const Text(
                  'LEVEL\nCOMPLETED!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFE66D),
                    height: 1.2,
                  ),
                ),
              ),
              
              const SizedBox(height: 32),

              // 2. HIỂN THỊ ĐIỂM
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF3D6B1F),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFB8D978), width: 2),
                ),
                child: Column(
                  children: [
                    const Text(
                      'SCORE',
                      style: TextStyle(
                        color: Color(0xFFD4E89E),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${game.score}',
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFE66D),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 3. BUTTONS ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Restart button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Restart.png',
                    size: 64,
                    onPressed: () {
                      game.overlays.remove('GameOver');
                      game.score = 0;
                      game.loadLevelSpecific(game.currentLevelIndex);
                      game.resumeEngine();
                    },
                  ),
                  
                  const SizedBox(width: 20),
                  
                  // Next button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Next.png',
                    size: 64,
                    onPressed: () {
                      game.overlays.remove('GameOver');
                      game.score = 0;
                      if (game.currentLevelIndex < game.levelNames.length - 1) {
                        game.currentLevelIndex++;
                        game.loadLevelSpecific(game.currentLevelIndex);
                        game.resumeEngine();
                      } else {
                        game.overlays.add('MainMenu');
                      }
                    },
                  ),
                  
                  const SizedBox(width: 20),
                  
                  // Close/Menu button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Close.png',
                    size: 64,
                    onPressed: () {
                      game.score = 0;
                      game.overlays.remove('GameOver');
                      game.overlays.add('MainMenu');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
