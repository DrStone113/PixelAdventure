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
      backgroundColor: Colors.black.withValues(alpha: 0.7),
      body: Center(
        child: Container(
          width: containerWidth,
          padding: const EdgeInsets.all(16),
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3D6B1F),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD4E89E), width: 2),
                ),
                child: const Text(
                  'LEVEL\nCOMPLETED!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFE66D),
                    height: 1.1,
                  ),
                ),
              ),
              
              const SizedBox(height: 12),

              // 2. HIỂN THỊ ĐIỂM
              Container(
                padding: const EdgeInsets.all(12),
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${game.score}',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFE66D),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 3. BUTTONS ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Restart button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Restart.png',
                    size: 56,
                    onPressed: () {
                      game.overlays.remove('GameOver');
                      game.score = 0;
                      game.player.currentHealth = game.player.maxHealth;
                      game.updateHealthDisplay();
                      game.loadLevelSpecific(game.currentLevelIndex);
                      game.resumeEngine();
                    },
                  ),
                  
                  const SizedBox(width: 20),
                  
                  // Close/Menu button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Close.png',
                    size: 56,
                    onPressed: () {
                      game.score = 0;
                      game.player.currentHealth = game.player.maxHealth;
                      game.updateHealthDisplay();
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
