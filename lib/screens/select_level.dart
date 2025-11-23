import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';

class SelectLevel extends StatelessWidget {
  final PixelAdventure game;

  const SelectLevel({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Background/Yellow.png'),
            repeat: ImageRepeat.repeat,
            filterQuality: FilterQuality.none,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'SELECT LEVEL',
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
              
              const SizedBox(height: 40),

              // Level Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isLandscape ? 6 : 3,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 1,
                  ),
                  itemCount: game.levelNames.length,
                  itemBuilder: (context, index) {
                    return _buildLevelButton(index);
                  },
                ),
              ),

              // Back button
              Padding(
                padding: const EdgeInsets.all(20),
                child: PixelButton(
                  imagePath: 'assets/images/Menu/Buttons/Back.png',
                  size: 64,
                  onPressed: () {
                    game.overlays.remove('SelectLevel');
                    game.overlays.add('CharacterSelection');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelButton(int levelIndex) {
    final isUnlocked = levelIndex == 0; // For now, only level 1 is unlocked
    final levelNumber = levelIndex + 1;
    
    return GestureDetector(
      onTap: isUnlocked
          ? () {
              game.loadLevelSpecific(levelIndex);
              game.overlays.remove('SelectLevel');
              game.resumeEngine();
            }
          : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Level icon
          Opacity(
            opacity: isUnlocked ? 1.0 : 0.5,
            child: Image.asset(
              'assets/images/Menu/Levels/${levelNumber.toString().padLeft(2, '0')}.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
            ),
          ),
          
          // Lock overlay for locked levels
          if (!isUnlocked)
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.lock,
                color: Colors.white,
                size: 32,
              ),
            ),
        ],
      ),
    );
  }
}
