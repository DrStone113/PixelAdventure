import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';

class LevelCompletedScreen extends StatelessWidget {
  final PixelAdventure game;

  const LevelCompletedScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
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
            color: const Color(0xFF1E3A5F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF4A90E2), width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // TIÊU ĐỀ
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E5C8A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF7BB3E8), width: 2),
                ),
                child: const Text(
                  'LEVEL\nCOMPLETED!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF87CEEB),
                    height: 1.1,
                  ),
                ),
              ),
              
              const SizedBox(height: 12),

              // HIỂN THỊ ĐIỂM
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E5C8A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF7BB3E8), width: 2),
                ),
                child: Column(
                  children: [
                    const Text(
                      'SCORE',
                      style: TextStyle(
                        color: Color(0xFFB8D4E8),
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
                        color: Color(0xFF87CEEB),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // STARS RATING
              _buildStarsDisplay(),

              const SizedBox(height: 16),

              // BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Restart button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Restart.png',
                    size: 56,
                    onPressed: () {
                      game.overlays.remove('LevelCompleted');
                      game.score = 0;
                      game.collectedFruits = 0;
                      game.tookDamage = false;
                      game.player.currentHealth = game.player.maxHealth;
                      game.updateHealthDisplay();
                      // Reset checkpoint khi restart
                      game.checkpointPosition = null;
                      game.hasReachedCheckpoint = false;
                      game.loadLevelSpecific(game.currentLevelIndex);
                      game.resumeEngine();
                    },
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Next button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Next.png',
                    size: 56,
                    onPressed: () {
                      game.overlays.remove('LevelCompleted');
                      game.score = 0;
                      game.collectedFruits = 0;
                      game.tookDamage = false;
                      game.player.currentHealth = game.player.maxHealth;
                      game.updateHealthDisplay();
                      // Reset checkpoint khi chuyển màn
                      game.checkpointPosition = null;
                      game.hasReachedCheckpoint = false;
                      if (game.currentLevelIndex < game.levelNames.length - 1) {
                        game.currentLevelIndex++;
                        game.loadLevelSpecific(game.currentLevelIndex);
                        game.resumeEngine();
                      } else {
                        game.overlays.add('MainMenu');
                      }
                    },
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Close/Menu button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Close.png',
                    size: 56,
                    onPressed: () {
                      game.score = 0;
                      game.collectedFruits = 0;
                      game.tookDamage = false;
                      game.player.currentHealth = game.player.maxHealth;
                      game.updateHealthDisplay();
                      game.overlays.remove('LevelCompleted');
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
  
  Widget _buildStarsDisplay() {
    final stars = game.calculateStars();
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isFilled = index < stars;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Image.asset(
            'assets/images/Items/Stars/GoldStar.png.png',
            width: 32,
            height: 32,
            color: isFilled ? null : Colors.grey.withValues(alpha: 0.3),
            colorBlendMode: isFilled ? null : BlendMode.saturation,
          ),
        );
      }),
    );
  }
}
