import 'dart:async';

import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class LevelCompletion extends SpriteAnimationComponent
    with HasGameReference<PixelAdventure>, CollisionCallbacks {
  LevelCompletion({
    position,
    size,
  }) : super(
          position: position,
          size: size,
        );

  bool reachedEnd = false;

  @override
  FutureOr<void> onLoad() {
    // debugMode = true;
    add(RectangleHitbox(
      position: Vector2(18, 56),
      size: Vector2(12, 8),
      collisionType: CollisionType.passive,
    ));

    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('Items/Checkpoints/End/End (Idle).png'),
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: 1,
        textureSize: Vector2.all(64),
      ),
    );
    return super.onLoad();
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    if (other is Player && !reachedEnd) _reachedEnd(other);
    super.onCollisionStart(intersectionPoints, other);
  }

  void _reachedEnd(Player player) async {
    reachedEnd = true;
    player.reachedCheckpoint = true;
    
    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('Items/Checkpoints/End/End (Pressed) (64x64).png'),
      SpriteAnimationData.sequenced(
        amount: 7,
        stepTime: 0.05,
        textureSize: Vector2.all(64),
        loop: false,
      ),
    );

    await animationTicker?.completed;

    // Player disappearing animation
    // Save current position and adjust for 96x96 sprite
    final playerPos = player.position.clone();
    player.position = Vector2(playerPos.x + 32, playerPos.y - 32);
    player.current = PlayerState.disappearing;

    await player.animationTicker?.completed;

    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('Items/Checkpoints/End/End (Idle).png'),
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: 1,
        textureSize: Vector2.all(64),
      ),
    );

    // TODO: Load next level or show completion screen
    player.removeFromParent();
  }
}
