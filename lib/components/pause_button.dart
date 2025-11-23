import 'dart:async';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

class PauseButton extends SpriteComponent
    with HasGameReference<PixelAdventure>, TapCallbacks {
  PauseButton();

  final margin = 32.0;
  final buttonSize = 48.0;

  @override
  FutureOr<void> onLoad() {
    sprite = Sprite(game.images.fromCache('Menu/Buttons/Settings.png'));
    
    // Set priority cao để hiển thị trên cùng
    priority = 1000;
    
    // Set anchor và size
    anchor = Anchor.topRight;
    size = Vector2.all(buttonSize);
    
    // Tính vị trí dựa trên viewport
    position = Vector2(
      game.cam.viewport.virtualSize.x - margin,
      margin,
    );
    
    return super.onLoad();
  }

  @override
  void onTapDown(TapDownEvent event) {
    game.pauseEngine();
    game.overlays.add('PauseMenu');
    super.onTapDown(event);
  }
}
