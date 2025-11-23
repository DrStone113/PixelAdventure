import 'dart:async';

import 'package:ct312h_project/components/collision_block.dart';
import 'package:ct312h_project/components/custom_hitbox.dart';
import 'package:ct312h_project/components/fruit.dart';
import 'package:ct312h_project/components/saw.dart';
import 'package:ct312h_project/components/spike.dart';
import 'package:ct312h_project/components/utils.dart';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';

enum PlayerState {
  idle,
  running,
  falling,
  jumping,
  doubleJumping,
  hit,
  appearing,
  disappearing,
}

class Player extends SpriteAnimationGroupComponent
    with HasGameReference<PixelAdventure>, KeyboardHandler, CollisionCallbacks {
  String character;
  Player({super.position, this.character = 'Ninja Frog'});

  final double stepTime = 0.05;
  late SpriteAnimation idleAnimation;
  late SpriteAnimation runningAnimation;
  late SpriteAnimation jumpingAnimation;
  late SpriteAnimation doubleJumpingAnimation;
  late SpriteAnimation fallingAnimation;
  late SpriteAnimation hitAnimation;
  late SpriteAnimation appearingAnimation;
  late SpriteAnimation disappearingAnimation;

  final double _gravity = 9.8;
  final double _jumpForce = 260;
  final double _terminalVelocity = 300;
  double horizontalMovement = 0;
  double moveSpeed = 100;
  Vector2 startingPosition = Vector2.zero();
  Vector2 velocity = Vector2.zero();
  bool isOnGround = false;
  bool hasJumped = false;
  bool gotHit = false;
  bool reachedCheckpoint = false;
  
  // Double jump
  int jumpCount = 0;
  final int maxJumps = 2;
  
  // Dropdown through platform
  bool isDropping = false;
  double dropTimer = 0;
  final double dropDuration = 0.3; // 0.3 giây để rơi qua platform
  bool hasDropped = false; // Theo dõi xem đã dropdown trong lần ấn này chưa
  
  // Health system
  int maxHealth = 9; // 3 mạng x 3 tim
  int currentHealth = 9;
  bool isInvincible = false;
  double invincibilityTimer = 0;
  final double invincibilityDuration = 2.0; // 2 giây bất tử
  final double hitStunDuration = 0.3; // 0.3 giây gián đoạn di chuyển
  List<CollisionBlock> collisionBlocks = [];
  CustomHitbox hitbox = CustomHitbox(
    offsetX: 10,
    offsetY: 4,
    width: 14,
    height: 28,
  );

  @override
  FutureOr<void> onLoad() {
    _loadAllAnimations();
    // debugMode = true; // Bật cái này nếu muốn xem khung va chạm
    startingPosition = Vector2(position.x, position.y);
    add(
      RectangleHitbox(
        position: Vector2(hitbox.offsetX, hitbox.offsetY),
        size: Vector2(hitbox.width, hitbox.height),
      ),
    );
    return super.onLoad();
  }

  @override
  void update(double dt) {
    // Clamp dt để tránh physics explosion khi FPS drop quá thấp
    // Max 3 frames worth of time (20 FPS minimum)
    dt = dt.clamp(0.0, 0.05);
    
    // Cập nhật invincibility timer
    if (isInvincible) {
      invincibilityTimer -= dt;
      if (invincibilityTimer <= 0) {
        isInvincible = false;
        opacity = 1.0;
      } else {
        // Hiệu ứng nhấp nhấy
        opacity = (invincibilityTimer * 10).floor() % 2 == 0 ? 1.0 : 0.3;
      }
    }
    
    // Cập nhật dropdown timer
    if (isDropping) {
      dropTimer -= dt;
      if (dropTimer <= 0) {
        isDropping = false;
      }
    }
    
    if (!gotHit && !reachedCheckpoint) {
      _updatePlayerState();
      _updatePlayerMovement(dt);
      _checkHorizontalCollisions();
      _applyGravity(dt);
      _checkVerticalCollisions();
    }
    super.update(dt);
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    horizontalMovement = 0;
    
    // Check for left movement keys (A or Arrow Left)
    final isLeftKeyPressed =
        keysPressed.contains(LogicalKeyboardKey.keyA) ||
        keysPressed.contains(LogicalKeyboardKey.arrowLeft);
    
    // Check for right movement keys (D or Arrow Right)
    final isRightKeyPressed =
        keysPressed.contains(LogicalKeyboardKey.keyD) ||
        keysPressed.contains(LogicalKeyboardKey.arrowRight);

    // Apply horizontal movement
    horizontalMovement += isLeftKeyPressed ? -1 : 0;
    horizontalMovement += isRightKeyPressed ? 1 : 0;

    // Check for jump (Space key)
    if (keysPressed.contains(LogicalKeyboardKey.space)) {
      hasJumped = true;
    }
    
    // Check for dropdown (S or Arrow Down)
    final isDownKeyPressed =
        keysPressed.contains(LogicalKeyboardKey.keyS) ||
        keysPressed.contains(LogicalKeyboardKey.arrowDown);
    
    if (isDownKeyPressed && isOnGround && !hasDropped) {
      isDropping = true;
      dropTimer = dropDuration;
      hasDropped = true; // Đánh dấu đã dropdown
    } else if (!isDownKeyPressed) {
      hasDropped = false; // Reset khi thả phím
    }

    return super.onKeyEvent(event, keysPressed);
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    if (reachedCheckpoint) return;
    if (other is Fruit) other.collidingWithPlayer();
    if (other is Saw || other is Spike) takeDamage();
    super.onCollision(intersectionPoints, other);
  }
  
  void takeDamage() {
    // Không nhận sát thương nếu đang bất tử hoặc đã bị hit
    if (isInvincible || gotHit) return;
    
    currentHealth--;
    game.tookDamage = true; // Track damage cho star rating
    game.updateHealthDisplay();
    
    // Kiểm tra xem có hết mạng không (health % 3 == 0 nghĩa là hết 1 mạng)
    final isLifeLost = currentHealth % 3 == 0;
    
    if (currentHealth <= 0) {
      // Hết tất cả mạng -> game over
      _gameOver();
    } else if (isLifeLost) {
      // Hết 1 mạng nhưng còn mạng khác -> respawn với 3 tim mới
      _respawnWithNewLife();
    } else {
      // Còn tim trong mạng hiện tại -> hit animation và bất tử tạm thời
      _playHitAnimation();
    }
  }
  
  void _gameOver() async {
    gotHit = true;
    current = PlayerState.hit;
    
    game.playSfx('hit.wav');
    
    // Chờ animation hit
    await animationTicker?.completed;
    animationTicker?.reset();
    
    if (game.playSounds) {
      FlameAudio.play('disappear.wav', volume: game.soundVolume);
    }
    
    // Disappearing animation
    current = PlayerState.disappearing;
    await animationTicker?.completed;
    animationTicker?.reset();
    
    // Hiện game over screen
    game.overlays.add('GameOver');
    game.pauseEngine();
    
    // Reset health cho lần chơi tiếp theo
    currentHealth = maxHealth;
    gotHit = false;
  }
  
  void _respawnWithNewLife() async {
    gotHit = true;
    current = PlayerState.hit;
    
    game.playSfx('hit.wav');
    
    // Chờ animation hit
    await animationTicker?.completed;
    animationTicker?.reset();
    
    if (game.playSounds) {
      FlameAudio.play('disappear.wav', volume: game.soundVolume);
    }
    
    // Xác định vị trí respawn
    Vector2 respawnPosition = game.hasReachedCheckpoint && game.checkpointPosition != null
        ? game.checkpointPosition!
        : startingPosition;
    
    // Appearing animation
    scale.x = 1;
    position = respawnPosition - Vector2.all(32);
    current = PlayerState.appearing;
    
    await animationTicker?.completed;
    animationTicker?.reset();
    
    // Reset và bắt đầu mạng mới với 3 tim
    velocity = Vector2.zero();
    position = respawnPosition;
    isInvincible = true;
    invincibilityTimer = invincibilityDuration;
    gotHit = false;
    _updatePlayerState();
  }
  
  void _playHitAnimation() async {
    gotHit = true;
    current = PlayerState.hit;
    
    game.playSfx('hit.wav');
    
    // Chờ animation hit (hit stun)
    await Future.delayed(Duration(milliseconds: (hitStunDuration * 1000).toInt()));
    
    // Kích hoạt bất tử
    isInvincible = true;
    invincibilityTimer = invincibilityDuration;
    
    // Reset trạng thái
    gotHit = false;
    _updatePlayerState();
  }

  void _loadAllAnimations() {
    idleAnimation = _spriteAmimation('Idle', 11);
    runningAnimation = _spriteAmimation('Run', 12);
    jumpingAnimation = _spriteAmimation('Jump', 1);
    doubleJumpingAnimation = _spriteAmimation('Double Jump', 6);
    fallingAnimation = _spriteAmimation('Fall', 1);
    hitAnimation = _spriteAmimation('Hit', 7)..loop = false;
    appearingAnimation = _specialSpriteAnimation('Appearing', 7);
    disappearingAnimation = _specialSpriteAnimation('Desappearing', 7);

    // List of all animations
    animations = {
      PlayerState.idle: idleAnimation,
      PlayerState.running: runningAnimation,
      PlayerState.falling: fallingAnimation,
      PlayerState.jumping: jumpingAnimation,
      PlayerState.doubleJumping: doubleJumpingAnimation,
      PlayerState.hit: hitAnimation,
      PlayerState.appearing: appearingAnimation,
      PlayerState.disappearing: disappearingAnimation,
    };

    // Set current animation
    current = PlayerState.idle;
  }

  // Method để reload animations khi character thay đổi
  void reloadAnimations() {
    _loadAllAnimations();
  }

  SpriteAnimation _spriteAmimation(String state, int amount) {
    return SpriteAnimation.fromFrameData(
      game.images.fromCache('Main Characters/$character/$state (32x32).png'),
      SpriteAnimationData.sequenced(
        amount: amount,
        stepTime: stepTime,
        textureSize: Vector2.all(32),
      ),
    );
  }

  void _updatePlayerState() {
    PlayerState playerState = PlayerState.idle;

    if (velocity.x < 0 && scale.x > 0) {
      flipHorizontallyAroundCenter();
    } else if (velocity.x > 0 && scale.x < 0) {
      flipHorizontallyAroundCenter();
    }

    // Check if moving, set running
    if (velocity.x > 0 || velocity.x < 0) playerState = PlayerState.running;

    // Check if falling set to falling
    if (velocity.y > _gravity) playerState = PlayerState.falling;

    // Check if jumping set to jumping or double jumping
    if (velocity.y < 0) {
      playerState = jumpCount == 2 ? PlayerState.doubleJumping : PlayerState.jumping;
    }

    current = playerState;
  }

  void _updatePlayerMovement(double dt) {
    // Xử lý nhảy và double jump
    if (hasJumped && jumpCount < maxJumps) {
      _playerJump(dt);
    }

    // Handle joystick input
    double dirX = horizontalMovement;
    // Ưu tiên Joystick nếu không dùng phím
    if (game.showMobileControls && dirX == 0) {
      switch (game.joystick.direction) {
        case JoystickDirection.left:
        case JoystickDirection.upLeft:
        case JoystickDirection.downLeft:
          dirX = -1;
          break;
        case JoystickDirection.right:
        case JoystickDirection.upRight:
        case JoystickDirection.downRight:
          dirX = 1;
          break;
        default:
          dirX = 0;
          break;
      }
    }

    velocity.x = dirX * moveSpeed;
    position.x += velocity.x * dt;
  }

  void _checkHorizontalCollisions() {
    for (final block in collisionBlocks) {
      if (!block.isPlatform) {
        if (checkCollision(this, block)) {
          if (velocity.x > 0) {
            velocity.x = 0;
            position.x = block.x - hitbox.offsetX - hitbox.width;
            break;
          }
          if (velocity.x < 0) {
            velocity.x = 0;
            position.x = block.x + block.width + hitbox.width + hitbox.offsetX;
            break;
          }
        }
      }
    }
  }

  void _applyGravity(double dt) {
    // Gravity phải nhân với dt để consistent với FPS
    velocity.y += _gravity * dt * 60; // Normalize to 60 FPS
    velocity.y = velocity.y.clamp(-_jumpForce, _terminalVelocity);
    position.y += velocity.y * dt;
  }

  void _checkVerticalCollisions() {
    for (final block in collisionBlocks) {
      if (block.isPlatform) {
        // Bỏ qua platform nếu đang dropdown
        if (isDropping) continue;
        
        if (checkCollision(this, block)) {
          if (velocity.y > 0) {
            velocity.y = 0;
            position.y = block.y - hitbox.height - hitbox.offsetY;
            isOnGround = true;
            jumpCount = 0; // Reset jump count khi chạm đất
            break;
          }
        }
      } else {
        if (checkCollision(this, block)) {
          if (velocity.y > 0) {
            velocity.y = 0;
            position.y = block.y - hitbox.height - hitbox.offsetY;
            isOnGround = true;
            jumpCount = 0; // Reset jump count khi chạm đất
            break;
          }
          if (velocity.y < 0) {
            velocity.y = 0;
            position.y = block.y + block.height - hitbox.offsetY;
            break;
          }
        }
      }
    }
  }

  void _playerJump(double dt) {
    // Phát âm thanh nhảy
    game.playSfx('jump.wav');

    // Set velocity trực tiếp, không nhân với dt
    // Gravity sẽ xử lý movement trong _applyGravity
    velocity.y = -_jumpForce;
    isOnGround = false;
    hasJumped = false;
    jumpCount++; // Tăng số lần nhảy
    
    // Tạo hiệu ứng bụi khi double jump
    if (jumpCount == 2) {
      _createDoubleJumpEffect();
    }
  }
  
  void _createDoubleJumpEffect() {
    // Tạo hiệu ứng bụi cho double jump
    try {
      final dustImage = game.images.fromCache('Other/Dust Particle.png');
      final dustEffect = SpriteComponent(
        sprite: Sprite(dustImage),
        size: Vector2.all(16),
        position: Vector2(position.x + width / 2 - 8, position.y + height / 2),
        anchor: Anchor.center,
      );
      
      // Thêm hiệu ứng fade out
      dustEffect.add(
        OpacityEffect.fadeOut(
          EffectController(duration: 0.3),
          onComplete: () => dustEffect.removeFromParent(),
        ),
      );
      
      parent?.add(dustEffect);
    } catch (e) {
      // Nếu không load được ảnh thì bỏ qua hiệu ứng
      // Double jump vẫn hoạt động bình thường
    }
  }

  void respawn() async {
    // --- KHẮC PHỤC LỖI ÂM THANH Ở ĐÂY ---
    // Nếu đã dính đòn rồi thì không chạy logic bên dưới nữa
    // Điều này ngăn âm thanh bị rè do phát chồng lên nhau hàng chục lần
    if (gotHit) return;

    gotHit = true;
    current = PlayerState.hit;

    game.playSfx('hit.wav');

    // Chờ animation 'Hit' chạy xong
    await animationTicker?.completed;
    animationTicker?.reset();

    if (game.playSounds) {
      FlameAudio.play('disappear.wav', volume: game.soundVolume);
    }

    // Xác định vị trí respawn: checkpoint nếu có, không thì startingPosition
    Vector2 respawnPosition = game.hasReachedCheckpoint && game.checkpointPosition != null
        ? game.checkpointPosition!
        : startingPosition;

    // Dịch chuyển nhân vật về vị trí spawn nhưng ẩn đi (dùng Appearing anim)
    scale.x = 1;
    position = respawnPosition - Vector2.all(32);
    current = PlayerState.appearing;

    // Chờ animation 'Appearing' chạy xong
    await animationTicker?.completed;
    animationTicker?.reset();

    // Reset mọi thứ để chơi tiếp
    velocity = Vector2.zero();
    position = respawnPosition;
    currentHealth = maxHealth; // Reset health về đầy
    isInvincible = true;
    invincibilityTimer = invincibilityDuration;
    opacity = 1.0;
    game.updateHealthDisplay();
    _updatePlayerState();

    // Mở khóa để có thể bị dính đòn lần tiếp theo
    gotHit = false;
  }

  SpriteAnimation _specialSpriteAnimation(String state, int amount) {
    return SpriteAnimation.fromFrameData(
      game.images.fromCache('Main Characters/$state (96x96).png'),
      SpriteAnimationData.sequenced(
        amount: amount,
        stepTime: stepTime,
        textureSize: Vector2.all(96),
        loop: false,
      ),
    );
  }
}
