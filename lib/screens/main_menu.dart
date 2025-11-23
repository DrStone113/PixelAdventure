import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';

class MainMenu extends StatelessWidget {
  final PixelAdventure game;

  const MainMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Background/Background.png'),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.none,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'PIXEL ADVENTURE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(
                            offset: Offset(3, 3),
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 40),

                  // Play Button
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Play.png',
                    size: 80,
                    onPressed: () {
                      game.overlays.remove('MainMenu');
                      game.overlays.add('CharacterSelection');
                    },
                  ),
                  
                  const SizedBox(height: 20),

                  // Second row of buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Achievements button
                      PixelButton(
                        imagePath: 'assets/images/Menu/Buttons/Achievements.png',
                        size: 64,
                        onPressed: () {
                          // Không remove MainMenu để giữ background
                          game.overlays.add('Achievements');
                        },
                      ),
                      
                      const SizedBox(width: 20),
                      
                      // Profile button (using Leaderboard icon)
                      PixelButton(
                        imagePath: 'assets/images/Menu/Buttons/Leaderboard.png',
                        size: 64,
                        onPressed: () {
                          // Không remove MainMenu để giữ background
                          game.overlays.add('Profile');
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),

                  // Third row - Settings button only
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Settings.png',
                    size: 64,
                    onPressed: () {
                      // Không remove MainMenu để giữ background
                      game.overlays.add('Settings');
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
