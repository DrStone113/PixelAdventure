import 'dart:async';

import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/components/level.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class PixelAdventure extends FlameGame with HasKeyboardHandlerComponents, DragCallbacks, HasCollisionDetection, TapCallbacks {
  @override
  Color backgroundColor() => const Color(0xFF211F30);
  late final CameraComponent cam;
  Player player = Player(character: 'Pink Man');
  late JoystickComponent joystick;
  bool showMobileControls = true;
  bool playSounds = false; // TODO: Enable for mobile (Android/iOS) only
  double soundVolume = 1.0;

  @override
  Future<void> onLoad() async {
    //Load all images to cache
    await images.loadAllImages();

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
    //updateJoystick();
    super.update(dt);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (showMobileControls) {
      final tapPosition = event.localPosition;
      final buttonMargin = 32.0;
      final buttonSize = 64.0;
      final buttonX = size.x - buttonMargin - buttonSize;
      final buttonY = size.y - buttonMargin - buttonSize;
      
      // Check if tap is within jump button bounds
      if (tapPosition.x >= buttonX && 
          tapPosition.x <= buttonX + buttonSize &&
          tapPosition.y >= buttonY && 
          tapPosition.y <= buttonY + buttonSize) {
        print('Jump button tapped!');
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

    // Add to root (not camera) so it's always on top
    add(joystick);
  }

  void addJumpButton() {
    final jumpButton = JumpButton();
    // Add to root (not camera) so it's always on top
    add(jumpButton);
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

class JumpButton extends SpriteComponent with HasGameReference<PixelAdventure>, TapCallbacks {
  JumpButton();

  final margin = 32.0;
  final buttonSize = 64.0;

  @override
  FutureOr<void> onLoad() async {
    sprite = Sprite(game.images.fromCache('HUD/JumpButton.png'));
    size = Vector2.all(buttonSize);
    return super.onLoad();
  }

  @override
  void update(double dt) {
    position = Vector2(
      game.size.x - margin - buttonSize,
      game.size.y - margin - buttonSize,
    );
    super.update(dt);
  }

  @override
  void onTapDown(TapDownEvent event) {
    print('Jump button tapped!'); // Debug
    game.player.hasJumped = true;
    super.onTapDown(event);
  }

  @override
  void onTapUp(TapUpEvent event) {
    print('Jump button released!'); // Debug
    super.onTapUp(event);
  }
}
