import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: const Text(
                    'PIXEL ADVENTURE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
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
                
                const SizedBox(height: 20),

                // Play Button - 2x larger than other buttons
                PixelButton(
                  imagePath: 'assets/images/Menu/Buttons/Play.png',
                  size: 128, // 64 * 2 = 128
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
                    // Achievements button - Using go_router
                    PixelButton(
                      imagePath: 'assets/images/Menu/Buttons/Achievements.png',
                      size: 64,
                      onPressed: () {
                        context.push('/achievements');
                      },
                    ),
                    
                    const SizedBox(width: 20),
                    
                    // Profile button - Using go_router
                    PixelButton(
                      imagePath: 'assets/images/Menu/Buttons/Leaderboard.png',
                      size: 64,
                      onPressed: () {
                        context.push('/profile');
                      },
                    ),
                  ],
                ),
                
                const SizedBox(height: 15),

                // Third row - Settings button only - Using go_router
                PixelButton(
                  imagePath: 'assets/images/Menu/Buttons/Settings.png',
                  size: 64,
                  onPressed: () {
                    context.push('/settings');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
