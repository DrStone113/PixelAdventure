import 'dart:async';
import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/components/level.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';

class PixelAdventure extends FlameGame
    with
        HasKeyboardHandlerComponents,
        DragCallbacks,
        HasCollisionDetection,
        TapCallbacks {
  @override
  Color backgroundColor() => const Color(0xFF211F30);

  late final CameraComponent cam;
  Player player = Player(character: 'Pink Man'); // Đổi nhân vật ở đây nếu muốn
  late JoystickComponent joystick;

  bool showMobileControls = true; // Hiện nút bấm ảo

  // --- BẬT ÂM THANH ---
  bool playSounds = true;
  double soundVolume = 1.0;
  void playSfx(String soundName) {
    if (playSounds) {
      // Chỉ phát nếu biến playSounds = true
      FlameAudio.play(soundName, volume: soundVolume);
    }
  }

  @override
  Future<void> onLoad() async {
    // Load toàn bộ ảnh vào cache
    await images.loadAllImages();

    // --- NẠP ÂM THANH (Khớp với thư mục assets của bạn) ---
    if (playSounds) {
      try {
        await FlameAudio.audioCache.loadAll([
          'jump.wav',
          'hit.wav',
          'collect_fruit.wav',
          'disappear.wav',
          'bounce.wav',
        ]);
        print("Đã nạp âm thanh thành công!");
      } catch (e) {
        print("Lỗi nạp âm thanh: $e");
      }
    }

    final world = Level(player: player, levelName: 'Level-01');

    cam = CameraComponent.withFixedResolution(
      world: world,
      width: 640,
      height: 360,
    );
    cam.viewfinder.anchor = Anchor.topLeft;

    add(cam);
    add(world);

    if (showMobileControls) {
      addJoystick();
      addJumpButton();
    }

    return super.onLoad();
  }

  @override
  void update(double dt) {
    // updateJoystick(); // Có thể bỏ comment nếu cần logic riêng
    super.update(dt);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (showMobileControls) {
      final tapPosition = event.localPosition;

      final buttonMargin = 32.0; // <--- Tên biến là buttonMargin
      final buttonSize = 64.0;

      // --- SỬA LẠI 2 DÒNG NÀY ---
      final buttonX =
          size.x -
          buttonMargin -
          buttonSize; // Đổi 'margin' thành 'buttonMargin'
      final buttonY =
          size.y -
          buttonMargin -
          buttonSize; // Đổi 'margin' thành 'buttonMargin'
      // --------------------------

      // Logic kiểm tra chạm (Optional vì đã có JumpButton class xử lý)
      if (tapPosition.x >= buttonX &&
          tapPosition.x <= buttonX + buttonSize &&
          tapPosition.y >= buttonY &&
          tapPosition.y <= buttonY + buttonSize) {
        player.hasJumped = true;
      }
    }
    super.onTapDown(event);
  }

  void addJoystick() {
    joystick = JoystickComponent(
      knob: SpriteComponent(sprite: Sprite(images.fromCache('HUD/Knob.png'))),
      background: SpriteComponent(
        sprite: Sprite(images.fromCache('HUD/Joystick.png')),
      ),
      margin: const EdgeInsets.only(left: 32, bottom: 32),
    );
    cam.viewport.add(joystick);
  }

  void addJumpButton() {
    final jumpButton = JumpButton();
    cam.viewport.add(jumpButton);
  }

  void updateJoystick() {
    switch (joystick.direction) {
      case JoystickDirection.left:
      case JoystickDirection.upLeft:
      case JoystickDirection.downLeft:
        player.horizontalMovement = -1;
        break;
      case JoystickDirection.right:
      case JoystickDirection.upRight:
      case JoystickDirection.downRight:
        player.horizontalMovement = 1;
        break;
      default:
        player.horizontalMovement = 0;
        break;
    }
  }
}

class JumpButton extends SpriteComponent
    with HasGameReference<PixelAdventure>, TapCallbacks {
  JumpButton();
  final margin = 32.0;
  final buttonSize = 64.0;

  @override
  FutureOr<void> onLoad() async {
    sprite = Sprite(game.images.fromCache('HUD/JumpButton.png'));
    size = Vector2.all(buttonSize);
    priority = 10; // Đảm bảo nút luôn nổi lên trên cùng
    return super.onLoad();
  }

  @override
  void update(double dt) {
    // Cập nhật vị trí nút luôn ở góc màn hình camera
    position = Vector2(
      game.cam.viewport.size.x - margin - buttonSize,
      game.cam.viewport.size.y - margin - buttonSize,
    );
    super.update(dt);
  }

  @override
  void onTapDown(TapDownEvent event) {
    game.player.hasJumped = true; // Kích hoạt nhảy
    super.onTapDown(event);
  }
}
