import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:ct312h_project/services/database_service.dart';
import 'package:flutter/material.dart';

class SelectLevel extends StatefulWidget {
  final PixelAdventure game;

  const SelectLevel({super.key, required this.game});

  @override
  State<SelectLevel> createState() => _SelectLevelState();
}

class _SelectLevelState extends State<SelectLevel> {
  Map<int, int> _levelScores = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLevelScores();
  }

  Future<void> _loadLevelScores() async {
    final scores = <int, int>{};
    for (int i = 0; i < widget.game.levelNames.length; i++) {
      final levelName = widget.game.levelNames[i];
      final highScore = await DatabaseService.getHighScore(levelName);
      scores[i] = highScore;
    }
    if (mounted) {
      setState(() {
        _levelScores = scores;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              const Text(
                'SELECT LEVEL',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      offset: Offset(2, 2),
                      color: Colors.black,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Level List - Horizontal Scroll
              SizedBox(
                height: 240,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      )
                    : Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              widget.game.levelNames.length,
                              (index) => Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: _buildLevelCard(index),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),

              const SizedBox(height: 20),

              // Back button
              PixelButton(
                imagePath: 'assets/images/Menu/Buttons/Back.png',
                size: 56,
                onPressed: () {
                  widget.game.overlays.remove('SelectLevel');
                  widget.game.overlays.add('CharacterSelection');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard(int levelIndex) {
    final isUnlocked = levelIndex == 0 || (_levelScores[levelIndex - 1] ?? 0) > 0;
    final levelNumber = levelIndex + 1;
    final score = _levelScores[levelIndex] ?? 0;
    final hasPlayed = score > 0;

    return GestureDetector(
      onTap: isUnlocked
          ? () {
              widget.game.loadLevelSpecific(levelIndex);
              widget.game.overlays.remove('SelectLevel');
              widget.game.resumeEngine();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 170,
        decoration: BoxDecoration(
          color: isUnlocked
              ? (hasPlayed
                  ? const Color(0xFF4A90E2).withValues(alpha: 0.3)
                  : const Color(0xFF2E5C8A).withValues(alpha: 0.5))
              : const Color(0xFF1A3040).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked
                ? (hasPlayed ? const Color(0xFF4A90E2) : const Color(0xFF5A8A2F))
                : Colors.grey,
            width: hasPlayed ? 4 : 3,
          ),
          boxShadow: hasPlayed
              ? [
                  BoxShadow(
                    color: const Color(0xFF4A90E2).withValues(alpha: 0.5),
                    blurRadius: 15,
                    spreadRadius: 1,
                  )
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 12),

            // Level icon - TO HƠN
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? (hasPlayed
                        ? const Color(0xFF4A90E2).withValues(alpha: 0.2)
                        : Colors.black.withValues(alpha: 0.3))
                    : Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: isUnlocked ? 1.0 : 0.3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/Menu/Levels/${levelNumber.toString().padLeft(2, '0')}.png',
                        width: 130,
                        height: 130,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                  ),
                  if (!isUnlocked)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock,
                        color: Colors.grey,
                        size: 32,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // Level name - TO HƠN
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Level $levelNumber',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isUnlocked ? Colors.white : Colors.grey,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: const [
                    Shadow(
                      offset: Offset(2, 2),
                      color: Colors.black,
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 6),

            // Stars display - TO HƠN
            if (isUnlocked)
              FutureBuilder<int>(
                future: DatabaseService.getLevelStars(widget.game.levelNames[levelIndex]),
                builder: (context, snapshot) {
                  final stars = snapshot.data ?? 0;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (starIndex) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(
                          starIndex < stars ? Icons.star : Icons.star_border,
                          color: starIndex < stars ? const Color(0xFFFFA500) : Colors.grey,
                          size: 22,
                          shadows: const [
                            Shadow(
                              offset: Offset(1, 1),
                              color: Colors.black,
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      );
                    }),
                  );
                },
              ),
            
            const SizedBox(height: 4),
            
            // Score - TO HƠN
            if (isUnlocked && hasPlayed)
              Text(
                '$score pts',
                style: const TextStyle(
                  color: Color(0xFFFFA500),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(1, 1),
                      color: Colors.black,
                      blurRadius: 2,
                    ),
                  ],
                ),
              )
            else if (!isUnlocked)
              Text(
                'Locked',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                  shadows: const [
                    Shadow(
                      offset: Offset(1, 1),
                      color: Colors.black,
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
