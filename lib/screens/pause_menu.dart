import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';

class PauseMenu extends StatelessWidget {
  final PixelAdventure game;

  const PauseMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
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
            color: const Color(0xFF2D5016),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFE66D), width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              const Text(
                'PAUSED',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFE66D),
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      offset: Offset(2, 2),
                      color: Colors.black,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Resume Button
              PixelButton(
                imagePath: 'assets/images/Menu/Buttons/Play.png',
                size: 80,
                onPressed: () {
                  game.overlays.remove('PauseMenu');
                  game.resumeEngine();
                },
              ),

              const SizedBox(height: 20),

              // Buttons Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Restart Button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Restart.png',
                    size: 64,
                    onPressed: () {
                      game.overlays.remove('PauseMenu');
                      game.score = 0;
                      game.loadLevelSpecific(game.currentLevelIndex);
                      game.resumeEngine();
                    },
                  ),

                  const SizedBox(width: 20),

                  // Settings Button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Settings.png',
                    size: 64,
                    onPressed: () {
                      // Keep pause menu and show settings on top
                      game.overlays.add('Settings');
                    },
                  ),

                  const SizedBox(width: 20),

                  // Exit to Menu Button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Close.png',
                    size: 64,
                    onPressed: () {
                      game.overlays.remove('PauseMenu');
                      game.overlays.add('MainMenu');
                      game.score = 0;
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
