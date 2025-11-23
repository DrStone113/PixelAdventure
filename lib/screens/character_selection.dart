import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/services/database_service.dart';
import 'package:ct312h_project/components/pixel_button.dart';
import 'package:flutter/material.dart';
import 'package:flame/flame.dart';
import 'package:flame/widgets.dart';
import 'package:flame/game.dart';

class CharacterSelection extends StatefulWidget {
  final PixelAdventure game;

  const CharacterSelection({super.key, required this.game});

  @override
  State<CharacterSelection> createState() => _CharacterSelectionState();
}

class _CharacterSelectionState extends State<CharacterSelection>
    with SingleTickerProviderStateMixin {
  final List<String> characters = [
    'Pink Man',
    'Mask Dude',
    'Ninja Frog',
    'Virtual Guy',
  ];

  String _selectedCharacter = 'Pink Man';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _loadSelectedCharacter();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadSelectedCharacter() async {
    final saved = await DatabaseService.getSetting('selectedCharacter');
    if (saved != null && mounted) {
      setState(() {
        _selectedCharacter = saved;
      });
    }
  }

  Future<void> _saveAndContinue() async {
    await DatabaseService.saveSetting('selectedCharacter', _selectedCharacter);
    widget.game.player.character = _selectedCharacter;
    widget.game.player.reloadAnimations(); // Reload animations với character mới

    if (mounted) {
      widget.game.overlays.remove('CharacterSelection');
      widget.game.overlays.add('SelectLevel');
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
            image: AssetImage('assets/images/Background/Green.png'),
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
                'SELECT CHARACTER',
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

              // Character List - Centered
              SizedBox(
                height: 220,
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: characters.map((character) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: _buildCharacterCard(character),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Back.png',
                    size: 56,
                    onPressed: () {
                      widget.game.overlays.remove('CharacterSelection');
                      widget.game.overlays.add('MainMenu');
                    },
                  ),

                  const SizedBox(width: 30),

                  PixelButton(
                    imagePath: 'assets/images/Menu/Buttons/Next.png',
                    size: 56,
                    onPressed: _saveAndContinue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCharacterCard(String character) {
    final isSelected = character == _selectedCharacter;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCharacter = character;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 140,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFFE66D).withValues(alpha: 0.3)
              : const Color(0xFF3D6B1F).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFFFE66D) : const Color(0xFF5A8A2F),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFE66D).withValues(alpha: 0.6),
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

            // Character sprite preview
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFFE66D).withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: SizedBox(
                  width: 70,
                  height: 70,
                  child: _AnimatedCharacterSprite(
                    character: character,
                    isSelected: isSelected,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Character name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                character,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF5A8A2F) : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  shadows: const [
                    Shadow(
                      offset: Offset(1, 1),
                      color: Colors.black,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 6),

            // Check icon for selected
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF5A8A2F),
                size: 20,
              )
            else
              const SizedBox(height: 20),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// Animated character sprite widget
class _AnimatedCharacterSprite extends StatefulWidget {
  final String character;
  final bool isSelected;

  const _AnimatedCharacterSprite({
    required this.character,
    required this.isSelected,
  });

  @override
  State<_AnimatedCharacterSprite> createState() =>
      _AnimatedCharacterSpriteState();
}

class _AnimatedCharacterSpriteState extends State<_AnimatedCharacterSprite> {
  SpriteAnimation? _animation;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnimation();
  }

  Future<void> _loadAnimation() async {
    try {
      // Don't encode spaces for Flame.images.load - it handles paths differently
      final characterFolder = widget.character;
      final image = await Flame.images.load(
        'Main Characters/$characterFolder/Idle (32x32).png',
      );

      final animation = SpriteAnimation.fromFrameData(
        image,
        SpriteAnimationData.sequenced(
          amount: 11, // Idle animation has 11 frames
          stepTime: 0.1, // 100ms per frame
          textureSize: Vector2.all(32),
        ),
      );

      if (mounted) {
        setState(() {
          _animation = animation;
          _isLoading = false;
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error loading animation for ${widget.character}: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      );
    }

    if (_animation == null) {
      return const Icon(
        Icons.person,
        size: 64,
        color: Colors.white,
      );
    }

    return AnimatedScale(
      scale: widget.isSelected ? 1.2 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: SpriteAnimationWidget(
        animation: _animation!,
        playing: true,
        animationTicker: _animation!.createTicker(),
      ),
    );
  }
}
