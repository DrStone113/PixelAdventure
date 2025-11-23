import 'dart:async';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

class PauseButton extends SpriteComponent
    with HasGameReference<PixelAdventure>, TapCallbacks {
  PauseButton();

  final margin = 32;
  final buttonSize = 48;

  @override
  FutureOr<void> onLoad() {
    sprite = Sprite(game.images.fromCache('Menu/Buttons/Settings.png'));
    position = Vector2(
      game.size.x - margin - buttonSize,
      margin.toDouble(),
    );
    size = Vector2.all(buttonSize.toDouble());
    priority = 10;
    return super.onLoad();
  }

  @override
  void onTapDown(TapDownEvent event) {
    game.pauseEngine();
    game.overlays.add('PauseMenu');
    super.onTapDown(event);
  }
}
