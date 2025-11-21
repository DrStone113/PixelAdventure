import 'dart:async';

import 'package:ct312h_project/components/background_tile.dart';
import 'package:ct312h_project/components/checkpoint.dart';
import 'package:ct312h_project/components/collision_block.dart';
import 'package:ct312h_project/components/fruit.dart';
import 'package:ct312h_project/components/level_completion.dart';
import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/components/saw.dart';
import 'package:ct312h_project/components/spike.dart';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

class Level extends World with HasGameReference<PixelAdventure>, CollisionCallbacks {
  final String levelName;
  final Player player;
  Level({required this.levelName, required this.player});
  late TiledComponent level;
  List<CollisionBlock> collisionBlocks = [];

  @override
  FutureOr<void> onLoad() async {
    level = await TiledComponent.load('$levelName.tmx', Vector2.all(16));

    add(level);

    _scrollingBackground();
    _spawningObject();
    _addCollisions();

    
    
    return super.onLoad();
  }
  
  void _scrollingBackground() {
    final backgroundLayer = level.tileMap.getLayer('Background');

    const tileSize = 64;

    final numTilesY = (game.size.y / tileSize).floor();
    final numTilesX = (game.size.x / tileSize).floor();

    if(backgroundLayer != null) {
      final backgroundColor = backgroundLayer.properties.getValue('BackgroundColor');
      
      for(double y = 0; y < game.size.y / numTilesY; y++) {
        for(double x = 0; x < numTilesX; x++) {
          final backgroundTile = BackgroundTile(
            color: backgroundColor ?? 'Gray',
            position: Vector2(x * tileSize, y * tileSize),
          );

        add(backgroundTile);
        }
      }
    }
  }
  
  void _spawningObject() {
    final spawnPointsLayer = level.tileMap.getLayer<ObjectGroup>('Spawnpoints');

    for (final spawnPoint in spawnPointsLayer!.objects) {
      switch (spawnPoint.class_) {
        case 'Player':
          player.position = Vector2(spawnPoint.x, spawnPoint.y);
          add(player);
          break;
        case 'Fruit':
          final fruit = Fruit(
            fruit: spawnPoint.name,
            position: Vector2(spawnPoint.x, spawnPoint.y),
            size: Vector2(spawnPoint.width, spawnPoint.height),
          );
          add(fruit);
          break;
        case 'Saw':
          final isVertical = spawnPoint.properties.getValue('isVertical') ?? false;
          final offNeg = spawnPoint.properties.getValue('offNeg')?.toDouble() ?? 0.0;
          final offPos = spawnPoint.properties.getValue('offPos')?.toDouble() ?? 0.0;
          final saw = Saw(
            isVertical: isVertical,
            offNeg: offNeg,
            offPos: offPos,
            position: Vector2(spawnPoint.x, spawnPoint.y),
            size: Vector2(spawnPoint.width, spawnPoint.height),
          );
          add(saw);
          break;
        case 'Spike':
          final width = spawnPoint.width;
          final height = spawnPoint.height;
          final numSpikes = (width / 16).round();
          
          for (int i = 0; i < numSpikes; i++) {
            final spike = Spike(
              position: Vector2(spawnPoint.x + i * 16, spawnPoint.y),
              size: Vector2(16, height),
            );
            add(spike);
          }
          break;
        case 'Checkpoint':
          final checkpoint = Checkpoint(
            position: Vector2(spawnPoint.x, spawnPoint.y),
            size: Vector2(spawnPoint.width, spawnPoint.height),
          );
          add(checkpoint);
          break;
        case 'End':
          final end = LevelCompletion(
            position: Vector2(spawnPoint.x, spawnPoint.y),
            size: Vector2(spawnPoint.width, spawnPoint.height),
          );
          add(end);
          break;
        default:
      }
    }
  }
  
  void _addCollisions() {
    final collisionsLayer = level.tileMap.getLayer<ObjectGroup>('Collisions');
    
    if(collisionsLayer != null) {
      for(final collision in collisionsLayer.objects) {
        switch (collision.class_) {
          case 'Platform':
            final platform = CollisionBlock(
              position: Vector2(collision.x, collision.y),
              size: Vector2(collision.width, collision.height),
              isPlatform: true,
            );
            collisionBlocks.add(platform);
            add(platform);
            break;
          default:
          final block = CollisionBlock(
            position: Vector2(collision.x, collision.y),
            size: Vector2(collision.width, collision.height),
          );
          collisionBlocks.add(block);
          add(block);
        }
      }
    }
    player.collisionBlocks = collisionBlocks;
  }
}
