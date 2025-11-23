import 'dart:async';
import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/components/level.dart';
import 'package:ct312h_project/components/jump_button.dart';
import 'package:ct312h_project/components/pause_button.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:ct312h_project/services/score_service.dart';
import 'package:ct312h_project/services/database_service.dart';
import 'package:ct312h_project/services/user_manager.dart';
import 'package:ct312h_project/services/notification_service.dart';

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
  
  // Checkpoint system
  Vector2? checkpointPosition;
  bool hasReachedCheckpoint = false;

  @override
  Color backgroundColor() => const Color(0xFF211F30);

  // Camera phải là late vì khởi tạo sau
  late CameraComponent cam;
  Player player = Player(character: 'Pink Man');
  late JoystickComponent joystick;

  bool showMobileControls = true;
  bool playSounds = false; // Tắt âm thanh tạm thời nếu gặp lỗi codec
  double soundVolume = 1.0;

  // Hàm phát nhạc chung
  void playSfx(String soundName) {
    if (playSounds) {
      try {
        FlameAudio.play(soundName, volume: soundVolume);
      } catch (e) {
        print("Lỗi phát âm thanh $soundName: $e");
      }
    }
  }

  @override
  Future<void> onLoad() async {
    // 1. Load toàn bộ ảnh
    await images.loadAllImages();

    // 2. Load âm thanh (với error handling)
    if (playSounds) {
      try {
        // Preload audio files
        await FlameAudio.audioCache.loadAll([
          'jump.wav',
          'hit.wav',
          'collect_fruit.wav',
          'disappear.wav',
          'bounce.wav',
        ]);
        print("Âm thanh đã load thành công");
      } catch (e) {
        print("Lỗi nạp âm thanh: $e");
        // Disable sounds if loading fails
        playSounds = false;
      }
    }

    // 3. KHỞI TẠO MÀN CHƠI ĐẦU TIÊN (Làm trực tiếp ở đây để có Camera ngay)
    // Nếu gọi _loadLevel() ở đây sẽ bị delay -> Camera chưa có -> Lỗi addJoystick
    _initFirstLevel();

    // 4. Thêm nút điều khiển (Lúc này cam đã có rồi nên an toàn)
    if (showMobileControls) {
      addJoystick();
      addJumpButton();
      addPauseButton();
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
      // Reset checkpoint khi chuyển level
      checkpointPosition = null;
      hasReachedCheckpoint = false;
      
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

      // Thêm lại các control buttons nếu cần
      if (showMobileControls) {
        // Xóa buttons cũ trong viewport
        cam.viewport.removeWhere((component) => 
          component is JoystickComponent || 
          component is JumpButton || 
          component is PauseButton
        );
        
        // Thêm lại buttons mới
        addJoystick();
        addJumpButton();
        addPauseButton();
      }
    });
  }

  // --- HÀM CHO PHÉP MÀN HÌNH CHỌN LEVEL GỌI ---
  void loadLevelSpecific(int index) {
    if (index >= 0 && index < levelNames.length) {
      currentLevelIndex = index;
      _loadLevel(); // Gọi hàm chuyển level có delay
    }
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

  void addPauseButton() {
    cam.viewport.add(PauseButton());
  }

  bool _joystickActive = false;

  void updateJoystick() {
    // Check if joystick is being used
    if (joystick.direction != JoystickDirection.idle) {
      _joystickActive = true;
      
      // Update player movement based on joystick direction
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
          break;
      }
    } else if (_joystickActive) {
      // Joystick was active but now released
      player.horizontalMovement = 0;
      _joystickActive = false;
    }
    // If joystick was never active, don't touch horizontalMovement
    // This allows keyboard input to work
  }

  @override
  void update(double dt) {
    if (showMobileControls) {
      updateJoystick();
    }
    super.update(dt);
  }

  // --- HÀM XỬ LÝ KHI QUA MÀN ---
  void levelCompleted() async {
    print("Level Complete!");

    // 1. Hiện màn hình kết quả
    overlays.add('GameOver');

    // 2. Lưu điểm
    int currentScore = score;
    
    // Lưu vào remote database
    ScoreService.saveScore(currentScore).then((_) {
      print("Score saved successfully");
    });
    
    // Lưu vào local database
    final userName = await UserManager.getUserName();
    await DatabaseService.saveLocalScore(
      userName: userName,
      score: currentScore,
      levelName: levelNames[currentLevelIndex],
    );
    
    // 3. Hiển thị notification
    await NotificationService.showLevelCompleted(
      currentLevelIndex + 1,
      currentScore,
    );

    // 4. Reset nhân vật
    player.position = player.startingPosition;
    player.velocity = Vector2.zero();

    // 5. Pause game
    pauseEngine();
  }
}
