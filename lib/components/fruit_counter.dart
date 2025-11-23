import 'dart:async';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class FruitCounter extends PositionComponent with HasGameReference<PixelAdventure> {
  FruitCounter({super.position});

  late TextComponent counterText;
  late SpriteComponent fruitIcon;

  @override
  FutureOr<void> onLoad() {
    priority = 1000;
    
    // Icon quả (dùng strawberry làm icon)
    try {
      final fruitImage = game.images.fromCache('Items/Fruits/Strawberry.png');
      fruitIcon = SpriteComponent(
        sprite: Sprite(
          fruitImage,
          srcPosition: Vector2(0, 0),
          srcSize: Vector2(32, 32),
        ),
        size: Vector2.all(20),
        position: Vector2(0, 0),
      );
      add(fruitIcon);
    } catch (e) {
      // ignore: avoid_print
      print('Error loading fruit icon: $e');
    }
    
    // Text hiển thị điểm số - nhỏ hơn và anchor bên phải
    counterText = TextComponent(
      text: '${game.score}/${game.maxScoreInLevel}',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(1, 1),
              color: Colors.black,
              blurRadius: 2,
            ),
          ],
        ),
      ),
      position: Vector2(22, 10),
      anchor: Anchor.centerLeft,
    );
    add(counterText);
    
    return super.onLoad();
  }

  void updateCounter() {
    counterText.text = '${game.score}/${game.maxScoreInLevel}';
  }
}
