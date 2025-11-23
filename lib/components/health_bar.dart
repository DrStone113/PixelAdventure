import 'dart:async';
import 'dart:ui' as ui;
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' hide Image;

class HealthBar extends PositionComponent with HasGameReference<PixelAdventure> {
  HealthBar({super.position});

  final double heartSize = 14;
  final double spacing = 4;
  final double lifeIconSize = 24;
  
  List<SpriteComponent> hearts = [];
  SpriteComponent? lifeIcon;
  TextComponent? livesText;
  bool _isInitialized = false;

  @override
  FutureOr<void> onLoad() async {
    priority = 1000;
    if (!_isInitialized) {
      await _createHealthDisplay();
      _isInitialized = true;
    }
    return super.onLoad();
  }

  Future<void> _createHealthDisplay() async {
    // Xóa các component cũ nếu có
    removeAll(children);
    hearts.clear();
    
    try {
      // 1. Icon nhân vật (lấy frame đầu tiên của Idle animation)
      final characterImage = game.images.fromCache(
        'Main Characters/${game.player.character}/Idle (32x32).png',
      );
      lifeIcon = SpriteComponent(
        sprite: Sprite(
          characterImage,
          srcPosition: Vector2(0, 0),
          srcSize: Vector2(32, 32),
        ),
        size: Vector2.all(lifeIconSize),
        position: Vector2(0, 0),
      );
      add(lifeIcon!);
      
      // 2. Text "x3" (số mạng)
      livesText = TextComponent(
        text: 'x3',
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        position: Vector2(lifeIconSize + spacing, lifeIconSize / 2 - 8),
      );
      add(livesText!);
      
      // 3. 3 hearts (health của mạng hiện tại)
      // Thử load Heart.png, nếu không được thì dùng Strawberry
      late ui.Image heartImage;
      try {
        heartImage = game.images.fromCache('HUD/Heart.png');
      } catch (e) {
        // ignore: avoid_print
        print('Heart.png not in cache, trying to load...');
        try {
          await game.images.load('HUD/Heart.png');
          heartImage = game.images.fromCache('HUD/Heart.png');
        } catch (e2) {
          // ignore: avoid_print
          print('Failed to load Heart.png, using Strawberry: $e2');
          heartImage = game.images.fromCache('Items/Fruits/Strawberry.png');
        }
      }
      
      final heartsStartX = lifeIconSize + spacing + 25; // Sau icon và text
      
      for (int i = 0; i < 3; i++) {
        final heart = SpriteComponent(
          sprite: Sprite(heartImage),
          size: Vector2.all(heartSize),
          position: Vector2(
            heartsStartX + i * (heartSize + spacing),
            lifeIconSize / 2 - heartSize / 2,
          ),
        );
        hearts.add(heart);
        add(heart);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error loading health bar images: $e');
    }
  }

  void updateHealth(int currentHealth) {
    if (hearts.isEmpty) return;
    
    // Tính số mạng còn lại và health trong mạng hiện tại
    final livesRemaining = ((currentHealth - 1) ~/ 3) + 1; // 1-3 HP = 1 mạng, 4-6 = 2 mạng, 7-9 = 3 mạng
    final healthInCurrentLife = ((currentHealth - 1) % 3) + 1; // 1-3
    
    // Cập nhật text số mạng
    if (livesText != null) {
      livesText!.text = 'x$livesRemaining';
    }
    
    // Cập nhật hearts (chỉ hiển thị health của mạng hiện tại)
    for (int i = 0; i < hearts.length; i++) {
      hearts[i].opacity = i < healthInCurrentLife ? 1.0 : 0.2;
    }
  }

  void reloadCharacterSprite() {
    if (lifeIcon == null) return;
    
    try {
      final characterImage = game.images.fromCache(
        'Main Characters/${game.player.character}/Idle (32x32).png',
      );
      lifeIcon!.sprite = Sprite(
        characterImage,
        srcPosition: Vector2(0, 0),
        srcSize: Vector2(32, 32),
      );
    } catch (e) {
      // ignore: avoid_print
      print('Error reloading character sprite: $e');
    }
  }
}
