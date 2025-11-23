import 'dart:async';
import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/components/level.dart';
import 'package:ct312h_project/components/jump_button.dart';
import 'package:ct312h_project/components/dropdown_button.dart' as drop;
import 'package:ct312h_project/components/pause_button.dart';
import 'package:ct312h_project/components/health_bar.dart';
import 'package:ct312h_project/components/fruit_counter.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flame_tiled/flame_tiled.dart';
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
  List<String> levelNames = [];
  int currentLevelIndex = 0;
  
  // Checkpoint system
  Vector2? checkpointPosition;
  bool hasReachedCheckpoint = false;
  
  // Star rating system
  int totalFruitsInLevel = 0;
  int collectedFruits = 0;
  bool tookDamage = false;
  int maxScoreInLevel = 0; // Điểm tối đa của màn

  @override
  Color backgroundColor() => const Color(0xFF211F30);

  // Camera phải là late vì khởi tạo sau
  late CameraComponent cam;
  Player player = Player(character: 'Pink Man');
  late JoystickComponent joystick;
  late HealthBar healthBar;
  late FruitCounter fruitCounter;

  bool showMobileControls = true;
  bool playSounds = false; // Tắt âm thanh tạm thời nếu gặp lỗi codec
  double soundVolume = 1.0;

  // Hàm phát nhạc chung với audio pool để tránh memory leak
  void playSfx(String soundName) {
    if (playSounds) {
      try {
        // Dùng FlameAudio.play với mode: PlayerMode.lowLatency để tái sử dụng
        FlameAudio.play(soundName, volume: soundVolume);
      } catch (e) {
        // ignore: avoid_print
        print("Lỗi phát âm thanh $soundName: $e");
      }
    }
  }

  // Tự động phát hiện số lượng level có trong assets
  Future<void> _detectAvailableLevels() async {
    levelNames.clear();
    int levelIndex = 1;
    
    // Thử load từng level cho đến khi gặp lỗi
    while (levelIndex <= 100) { // Giới hạn tối đa 100 level để tránh vòng lặp vô hạn
      final levelName = 'Level-${levelIndex.toString().padLeft(2, '0')}';
      try {
        // Thử load TiledComponent để kiểm tra file có tồn tại không
        await TiledComponent.load('$levelName.tmx', Vector2.all(16));
        levelNames.add(levelName);
        levelIndex++;
      } catch (e) {
        // Không tìm thấy level này, dừng lại
        break;
      }
    }
    
    // Nếu không tìm thấy level nào, mặc định có 3 level
    if (levelNames.isEmpty) {
      levelNames = List.generate(3, (index) => 'Level-${(index + 1).toString().padLeft(2, '0')}');
    }
    
    // ignore: avoid_print
    print("Đã phát hiện ${levelNames.length} level");
  }

  @override
  Future<void> onLoad() async {
    // 1. Load toàn bộ ảnh
    await images.loadAllImages();
    
    // 1.5. Tự động phát hiện số level
    await _detectAvailableLevels();

    // 2. Load character đã lưu từ database
    final savedCharacter = await DatabaseService.getSetting('selectedCharacter');
    if (savedCharacter != null) {
      player.character = savedCharacter;
    }

    // 3. Load âm thanh (với error handling)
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
        // ignore: avoid_print
        print("Âm thanh đã load thành công");
      } catch (e) {
        // ignore: avoid_print
        print("Lỗi nạp âm thanh: $e");
        // Disable sounds if loading fails
        playSounds = false;
      }
    }

    // 4. KHỞI TẠO MÀN CHƠI ĐẦU TIÊN (Làm trực tiếp ở đây để có Camera ngay)
    // Nếu gọi _loadLevel() ở đây sẽ bị delay -> Camera chưa có -> Lỗi addJoystick
    _initFirstLevel();

    // 5. Thêm nút điều khiển (Lúc này cam đã có rồi nên an toàn)
    if (showMobileControls) {
      addJoystick();
      addJumpButton();
      addDropdownButton();
      addPauseButton();
    }
    
    // 5.5. Thêm health bar và fruit counter
    addHealthBar();
    addFruitCounter();

    // 6. Hiện Menu và Pause Game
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
      
      // Reset star tracking
      collectedFruits = 0;
      tookDamage = false;
      totalFruitsInLevel = 0;
      maxScoreInLevel = 0;
      
      // Reset player state
      player.gotHit = false;
      player.reachedCheckpoint = false;
      player.velocity = Vector2.zero();
      player.isOnGround = false;
      player.hasJumped = false;
      player.jumpCount = 0;
      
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
          component is drop.DropButton ||
          component is PauseButton ||
          component is HealthBar ||
          component is FruitCounter
        );
        
        // Thêm lại buttons mới
        addJoystick();
        addJumpButton();
        addDropdownButton();
        addPauseButton();
      }
      
      // Thêm lại health bar và fruit counter
      addHealthBar();
      addFruitCounter();
      
      // Reset health của player
      player.currentHealth = player.maxHealth;
      updateHealthDisplay();
      updateFruitCounter();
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
  
  void addDropdownButton() {
    cam.viewport.add(drop.DropButton());
  }

  void addPauseButton() {
    cam.viewport.add(PauseButton());
  }
  
  void addHealthBar() {
    healthBar = HealthBar(
      position: Vector2(10, 10),
    );
    cam.viewport.add(healthBar);
  }
  
  void updateHealthDisplay() {
    healthBar.updateHealth(player.currentHealth);
  }
  
  void addFruitCounter() {
    // Vị trí: bên trái nút pause, dời vào trong hơn
    fruitCounter = FruitCounter(
      position: Vector2(cam.viewport.virtualSize.x - 120, 10),
    );
    cam.viewport.add(fruitCounter);
  }
  
  void updateFruitCounter() {
    fruitCounter.updateCounter();
  }
  
  int calculateStars() {
    // 3 sao: Ăn đủ quả + không mất HP
    if (collectedFruits >= totalFruitsInLevel && !tookDamage) {
      return 3;
    }
    // 2 sao: Ăn đủ quả nhưng mất HP
    else if (collectedFruits >= totalFruitsInLevel && tookDamage) {
      return 2;
    }
    // 1 sao: Chưa ăn đủ quả hoặc mất HP
    else {
      return 1;
    }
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
    // ignore: avoid_print
    print("Level Complete!");

    // 1. Hiện màn hình kết quả
    overlays.add('LevelCompleted');

    // 2. Lưu điểm
    int currentScore = score;
    
    // Lưu vào remote database
    ScoreService.saveScore(currentScore).then((_) {
      // ignore: avoid_print
      print("Score saved successfully");
    });
    
    // Lưu vào local database
    final userId = await UserManager.getUserId();
    final userName = await UserManager.getUserName();
    await DatabaseService.saveLocalScore(
      userId: userId,
      userName: userName,
      score: currentScore,
      levelName: levelNames[currentLevelIndex],
    );
    
    // Lưu số sao đạt được
    final stars = calculateStars();
    await DatabaseService.saveLevelStars(levelNames[currentLevelIndex], stars);
    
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
