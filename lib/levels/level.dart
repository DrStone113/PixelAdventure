import 'dart:async';

import 'package:ct312h_project/actors/player.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';

class Level extends World {
  late TiledComponent level;

  @override
  FutureOr<void> onLoad() async {
    level = await TiledComponent.load('Level-01.tmx', Vector2.all(16));

    add(level);
    add(Player(character: 'Virtual Guy'));

    return super.onLoad();
  }
}
