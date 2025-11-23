import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:ct312h_project/pixel_adventure.dart';

class DropButton extends SpriteComponent
    with HasGameReference<PixelAdventure>, TapCallbacks {
  final margin = 32.0;
  final buttonSize = 32.0; // Nhỏ hơn một nửa jump button (64/2)
  bool isPressed = false; // Theo dõi trạng thái nút

  DropButton();

  @override
  FutureOr<void> onLoad() {
    // Load ảnh dropdown button (dùng ảnh có sẵn)
    try {
      sprite = Sprite(game.images.fromCache('HUD/DropDownButton.png'));
    } catch (e) {
      // ignore: avoid_print
      print("Lỗi load ảnh dropdown button: $e");
    }

    priority = 1000;
    anchor = Anchor.bottomRight;
    size = Vector2.all(buttonSize);

    // Vị trí: bên trái nút jump, ngang hàng
    // Jump button ở (viewport.width - margin, viewport.height - margin)
    // Dropdown button ở (viewport.width - margin - 64 - 8, viewport.height - margin)
    position = Vector2(
      game.cam.viewport.virtualSize.x - margin - 64 - 8, // 8px spacing
      game.cam.viewport.virtualSize.y - margin,
    );

    return super.onLoad();
  }

  @override
  void onTapDown(TapDownEvent event) {
    // Kích hoạt dropdown nếu đang đứng trên platform và chưa ấn
    if (game.player.isOnGround && !isPressed) {
      game.player.isDropping = true;
      game.player.dropTimer = game.player.dropDuration;
      isPressed = true;
    }
    super.onTapDown(event);
  }

  @override
  void onTapUp(TapUpEvent event) {
    // Reset khi thả nút
    isPressed = false;
    super.onTapUp(event);
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    // Reset khi cancel
    isPressed = false;
    super.onTapCancel(event);
  }
}
