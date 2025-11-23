import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:ct312h_project/pixel_adventure.dart'; // Sửa package nếu cần
// Cần cái này để dùng màu Colors.red

class JumpButton extends SpriteComponent
    with HasGameReference<PixelAdventure>, TapCallbacks {
  final margin = 32.0;
  final buttonSize = 64.0;

  JumpButton();

  @override
  FutureOr<void> onLoad() {
    // 1. Load ảnh
    try {
      sprite = Sprite(game.images.fromCache('HUD/JumpButton.png'));
    } catch (e) {
      // ignore: avoid_print
      print("Lỗi load ảnh: $e");
    }

    // 2. Set độ ưu tiên cao nhất để nổi lên trên map
    priority = 1000;

    // 3. XÓA DÒNG positionType NÀY ĐI -> // positionType = PositionType.viewport;

    // 4. Các thiết lập vị trí
    anchor = Anchor.bottomRight;
    size = Vector2.all(buttonSize);

    // Tính toán vị trí
    position = Vector2(
      game.cam.viewport.virtualSize.x - margin,
      game.cam.viewport.virtualSize.y - margin,
    );

    return super.onLoad();
  }

  @override
  void onTapDown(TapDownEvent event) {
    // Debug: kiểm tra tap event
    // ignore: avoid_print
    print("DEBUG: Đã bấm vào nút Jump!");
    // Cho phép nhảy nếu còn lượt nhảy (bao gồm cả double jump)
    if (game.player.jumpCount < game.player.maxJumps) {
      game.player.hasJumped = true;
    }
    super.onTapDown(event);
  }

  @override
  void onTapUp(TapUpEvent event) {
    game.player.hasJumped = false;
    super.onTapUp(event);
  }
}
