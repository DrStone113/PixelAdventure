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
  
  // Achievement tracking
  double levelStartTime = 0;
  int totalFruitsCollected = 0; // Tổng số quả đã ăn (tất cả level)

  @override
  Color backgroundColor() => const Color(0xFF211F30);

  // Camera phải là late vì khởi tạo sau
  late CameraComponent cam;
  Player player = Player(character: 'Pink Man');
  late JoystickComponent joystick;
  late HealthBar healthBar;
  late FruitCounter fruitCounter;

  bool showMobileControls = true;
  bool playSounds = true; // Sẽ được load từ database trong onLoad()
  double soundVolume = 1.0;

  // Background music
  bool _isPlayingMenuMusic = false;
  bool _isPlayingLevelMusic = false;

  // Audio pool để quản lý và tái sử dụng audio players
  final Map<String, int> _soundPlayCount = {};
  final Map<String, DateTime> _lastPlayTime = {};
  static const int maxConcurrentSounds = 3; // Giới hạn số âm thanh cùng loại phát đồng thời
  static const Duration soundCooldown = Duration(milliseconds: 50); // Cooldown giữa các lần phát

  // Hàm phát nhạc chung với audio pool để tránh memory leak
  void playSfx(String soundName) {
    if (!playSounds) return;
    
    try {
      final now = DateTime.now();
      
      // Kiểm tra cooldown - tránh spam âm thanh
      if (_lastPlayTime.containsKey(soundName)) {
        final timeSinceLastPlay = now.difference(_lastPlayTime[soundName]!);
        if (timeSinceLastPlay < soundCooldown) {
          return; // Bỏ qua nếu phát quá nhanh
        }
      }
      
      // Kiểm tra số lượng âm thanh đang phát
      final currentCount = _soundPlayCount[soundName] ?? 0;
      if (currentCount >= maxConcurrentSounds) {
        return; // Bỏ qua nếu đã đạt giới hạn
      }
      
      // Tăng counter
      _soundPlayCount[soundName] = currentCount + 1;
      _lastPlayTime[soundName] = now;
      
      // Phát âm thanh với AudioPool (tự động quản lý và tái sử dụng)
      FlameAudio.play(soundName, volume: soundVolume).then((_) {
        // Giảm counter sau khi phát xong
        _soundPlayCount[soundName] = (_soundPlayCount[soundName] ?? 1) - 1;
      }).catchError((e) {
        // ignore: avoid_print
        print("Lỗi phát âm thanh $soundName: $e");
        _soundPlayCount[soundName] = (_soundPlayCount[soundName] ?? 1) - 1;
      });
    } catch (e) {
      // ignore: avoid_print
      print("Lỗi phát âm thanh $soundName: $e");
    }
  }
  
  // Hàm dọn dẹp audio khi dispose
  @override
  void onRemove() {
    _soundPlayCount.clear();
    _lastPlayTime.clear();
    stopAllMusic();
    FlameAudio.audioCache.clearAll();
    super.onRemove();
  }
  
  // --- BACKGROUND MUSIC MANAGEMENT ---
  Future<void> playMenuMusic() async {
    if (!playSounds || _isPlayingMenuMusic) return;
    
    stopLevelMusic();
    
    try {
      // FlameAudio.bgm dùng chung audioCache đã có prefix 'assets/audio/'
      // Chỉ cần path từ songs/ trở đi
      await FlameAudio.bgm.play(
        'songs/PixelAdventure-MainMenu.mp3',
        volume: soundVolume * 0.5,
      );
      
      _isPlayingMenuMusic = true;
      _isPlayingLevelMusic = false;
      // ignore: avoid_print
      print('🎵 Playing menu music (looping)');
    } catch (e) {
      // ignore: avoid_print
      print('Error playing menu music: $e');
    }
  }
  
  Future<void> playLevelMusic() async {
    if (!playSounds || _isPlayingLevelMusic) return;
    
    stopMenuMusic();
    
    try {
      // FlameAudio.bgm dùng chung audioCache đã có prefix 'assets/audio/'
      // Chỉ cần path từ songs/ trở đi
      await FlameAudio.bgm.play(
        'songs/PixelAdventure-Level.mp3',
        volume: soundVolume * 0.5,
      );
      
      _isPlayingLevelMusic = true;
      _isPlayingMenuMusic = false;
      // ignore: avoid_print
      print('🎵 Playing level music (looping)');
    } catch (e) {
      // ignore: avoid_print
      print('Error playing level music: $e');
    }
  }
  
  void stopMenuMusic() {
    if (_isPlayingMenuMusic) {
      FlameAudio.bgm.stop();
      _isPlayingMenuMusic = false;
    }
  }
  
  void stopLevelMusic() {
    if (_isPlayingLevelMusic) {
      FlameAudio.bgm.stop();
      _isPlayingLevelMusic = false;
    }
  }
  
  void stopAllMusic() {
    FlameAudio.bgm.stop();
    _isPlayingMenuMusic = false;
    _isPlayingLevelMusic = false;
  }
  
  void updateMusicVolume() {
    if (_isPlayingMenuMusic || _isPlayingLevelMusic) {
      FlameAudio.bgm.audioPlayer.setVolume(soundVolume * 0.5);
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

    // 2.5. Load settings âm thanh từ database
    final soundsStr = await DatabaseService.getSetting('playSounds');
    final volumeStr = await DatabaseService.getSetting('soundVolume');
    final controlsStr = await DatabaseService.getSetting('showMobileControls');
    final totalFruitsStr = await DatabaseService.getSetting('totalFruitsCollected');
    
    playSounds = soundsStr == '1' || soundsStr == null; // Mặc định bật nếu chưa có setting
    soundVolume = double.tryParse(volumeStr ?? '1.0') ?? 1.0;
    showMobileControls = controlsStr == '1' || controlsStr == null;
    totalFruitsCollected = int.tryParse(totalFruitsStr ?? '0') ?? 0;

    // 3. Load âm thanh với audio pool (với error handling)
    if (playSounds) {
      try {
        // Cấu hình audio cache với giới hạn
        FlameAudio.audioCache.prefix = 'assets/audio/';
        
        // Preload audio files vào cache
        await FlameAudio.audioCache.loadAll([
          'jump.wav',
          'hit.wav',
          'collect_fruit.wav',
          'disappear.wav',
          'bounce.wav',
        ]);
        
        // ignore: avoid_print
        print("Âm thanh đã load thành công với audio pool");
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
    
    // 7. Phát nhạc menu
    playMenuMusic();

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
      
      // Reset level timer
      levelStartTime = 0;
      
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
      playLevelMusic(); // Phát nhạc level
    }
  }
  
  // Override resumeEngine để tự động play level music
  @override
  void resumeEngine() {
    super.resumeEngine();
    // Chỉ play level music nếu không có overlay nào (đang chơi game)
    if (overlays.activeOverlays.isEmpty) {
      playLevelMusic();
    }
  }
  
  // Helper function để show main menu với music
  void showMainMenu() {
    overlays.add('MainMenu');
    playMenuMusic();
    pauseEngine();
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
    
    // Track level time (chỉ khi game đang chạy)
    if (!paused && levelStartTime > 0) {
      levelStartTime += dt;
    } else if (!paused && levelStartTime == 0) {
      levelStartTime = dt; // Bắt đầu đếm thời gian
    }
    
    super.update(dt);
  }
  
  // --- HÀM KIỂM TRA VÀ UNLOCK ACHIEVEMENTS ---
  Future<void> _checkAndUnlockAchievements() async {
    // Achievement 1: First Steps - Complete your first level
    if (!await DatabaseService.isAchievementUnlocked('First Steps')) {
      await DatabaseService.unlockAchievement('First Steps');
      // ignore: avoid_print
      print('🏆 Achievement Unlocked: First Steps');
    }
    
    // Achievement 2: Fruit Collector - Collect 50 fruits (tổng cộng)
    // Cập nhật tổng số quả đã ăn
    totalFruitsCollected += collectedFruits;
    await DatabaseService.saveSetting('totalFruitsCollected', totalFruitsCollected.toString());
    
    if (totalFruitsCollected >= 50 && !await DatabaseService.isAchievementUnlocked('Fruit Collector')) {
      await DatabaseService.unlockAchievement('Fruit Collector');
      // ignore: avoid_print
      print('🏆 Achievement Unlocked: Fruit Collector ($totalFruitsCollected fruits)');
    }
    
    // Achievement 3: Speed Runner - Complete a level in under 30 seconds
    if (levelStartTime > 0 && levelStartTime < 30 && !await DatabaseService.isAchievementUnlocked('Speed Runner')) {
      await DatabaseService.unlockAchievement('Speed Runner');
      // ignore: avoid_print
      print('🏆 Achievement Unlocked: Speed Runner (${levelStartTime.toStringAsFixed(1)}s)');
    }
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
    
    // 3. Kiểm tra và unlock achievements
    await _checkAndUnlockAchievements();
    
    // 4. Hiển thị notification
    await NotificationService.showLevelCompleted(
      currentLevelIndex + 1,
      currentScore,
    );

    // 5. Reset nhân vật
    player.position = player.startingPosition;
    player.velocity = Vector2.zero();

    // 6. Pause game
    pauseEngine();
  }
}
