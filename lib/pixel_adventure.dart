import 'dart:async';
import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/components/level.dart';
import 'package:ct312h_project/components/jump_button.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:ct312h_project/services/score_service.dart';
// Import các màn hình giao diện
import 'package:ct312h_project/screens/select_level.dart';

class PixelAdventure extends FlameGame
    with
        HasKeyboardHandlerComponents,
        DragCallbacks,
        HasCollisionDetection,
        TapCallbacks {
  // --- QUẢN LÝ ĐIỂM VÀ LEVEL ---
  int score = 0;
  List<String> levelNames = ['Level-01', 'Level-02'];
  int currentLevelIndex = 0;

  @override
  Color backgroundColor() => const Color(0xFF211F30);

  // Camera phải là late vì khởi tạo sau
  late CameraComponent cam;
  Player player = Player(character: 'Pink Man');
  late JoystickComponent joystick;

  bool showMobileControls = true;
  bool playSounds = true;
  double soundVolume = 1.0;

  // Hàm phát nhạc chung
  void playSfx(String soundName) {
    if (playSounds) {
      FlameAudio.play(soundName, volume: soundVolume);
    }
  }

  @override
  Future<void> onLoad() async {
    // 1. Load toàn bộ ảnh
    await images.loadAllImages();

    // 2. Load âm thanh
    if (playSounds) {
      try {
        await FlameAudio.audioCache.loadAll([
          'jump.wav',
          'hit.wav',
          'collect_fruit.wav',
          'disappear.wav',
          'bounce.wav',
        ]);
      } catch (e) {
        print("Lỗi nạp âm thanh: $e");
      }
    }

    // 3. KHỞI TẠO MÀN CHƠI ĐẦU TIÊN (Làm trực tiếp ở đây để có Camera ngay)
    // Nếu gọi _loadLevel() ở đây sẽ bị delay -> Camera chưa có -> Lỗi addJoystick
    _initFirstLevel();

    // 4. Thêm nút điều khiển (Lúc này cam đã có rồi nên an toàn)
    if (showMobileControls) {
      addJoystick();
      addJumpButton();
    }

    // 5. Hiện Menu và Pause Game
    overlays.add('MainMenu');
    pauseEngine();

    return super.onLoad();
  }

  // --- HÀM KHỞI TẠO LEVEL 1 (Chạy ngay lập tức) ---
  void _initFirstLevel() {
    Level world = Level(
      player: player,
      levelName: levelNames[currentLevelIndex],
    );

    cam = CameraComponent.withFixedResolution(
      world: world,
      width: 640,
      height: 360,
    );
    cam.viewfinder.anchor = Anchor.topLeft;

    add(cam);
    add(world);
  }

  // --- HÀM CHUYỂN LEVEL (Dùng khi chọn màn hoặc qua màn) ---
  // Có delay nhẹ để tránh giật lag
  void _loadLevel() {
    Future.delayed(const Duration(milliseconds: 100), () {
      // Xóa level cũ
      removeWhere((component) => component is Level);

      // Tạo level mới
      Level world = Level(
        player: player,
        levelName: levelNames[currentLevelIndex],
      );

      // Cập nhật Camera vào thế giới mới
      cam.world = world;
      add(world);
    });
  }

  // --- HÀM CHO PHÉP MÀN HÌNH CHỌN LEVEL GỌI ---
  void loadLevelSpecific(int index) {
    if (index >= 0 && index < levelNames.length) {
      currentLevelIndex = index;
      _loadLevel(); // Gọi hàm chuyển level có delay
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
  }

  void addJoystick() {
    joystick = JoystickComponent(
      priority: 10,
      knob: SpriteComponent(sprite: Sprite(images.fromCache('HUD/Knob.png'))),
      background: SpriteComponent(
        sprite: Sprite(images.fromCache('HUD/Joystick.png')),
      ),
      margin: const EdgeInsets.only(left: 32, bottom: 32),
    );
    cam.viewport.add(joystick);
  }

  void addJumpButton() {
    cam.viewport.add(JumpButton());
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

  @override
  void update(double dt) {
    if (showMobileControls) {
      updateJoystick();
    }
    super.update(dt);
  }

  // --- HÀM XỬ LÝ KHI QUA MÀN ---
  void levelCompleted() {
    print("Level Complete!");

    // 1. Hiện màn hình kết quả
    overlays.add('GameOver');

    // 2. Lưu điểm
    int currentScore = score;
    ScoreService.saveScore(currentScore).then((_) {
      print("Score saved successfully");
    });

    // 3. Reset nhân vật
    player.position = player.startingPosition;
    player.velocity = Vector2.zero();

    // 4. Pause game
    pauseEngine();
  }
}
