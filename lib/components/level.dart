import 'dart:async';
import 'package:ct312h_project/components/background_tile.dart';
import 'package:ct312h_project/components/checkpoint.dart';
import 'package:ct312h_project/components/chicken.dart';
import 'package:ct312h_project/components/collision_block.dart';
import 'package:ct312h_project/components/fruit.dart';
import 'package:ct312h_project/components/level_completion.dart';
import 'package:ct312h_project/components/player.dart';
import 'package:ct312h_project/components/saw.dart';
import 'package:ct312h_project/components/spike.dart';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flame/collisions.dart';

class Level extends World
    with HasGameReference<PixelAdventure>, CollisionCallbacks {
  final String levelName;
  final Player player;

  Level({required this.levelName, required this.player});

  late TiledComponent level;
  List<CollisionBlock> collisionBlocks = [];

  @override
  FutureOr<void> onLoad() async {
    // Load bản đồ từ file .tmx
    try {
      level = await TiledComponent.load('$levelName.tmx', Vector2.all(16));
      add(level);

      _scrollingBackground();
      _spawningObjects();
      _addCollisions();
      
      // Cập nhật fruit counter sau khi đã đếm xong tất cả fruits
      game.updateFruitCounter();
    } catch (e) {
      print("Lỗi load level: $e");
    }

    return super.onLoad();
  }

  void _scrollingBackground() {
    final backgroundLayer = level.tileMap.getLayer('Background');

    if (backgroundLayer != null) {
      final backgroundColor = backgroundLayer.properties.getValue(
        'BackgroundColor',
      );

      // Tự động tính toán số lượng gạch nền cần thiết để lấp đầy màn hình
      const tileSize = 64;
      final numTilesY = (game.size.y / tileSize).floor();
      final numTilesX = (game.size.x / tileSize).floor();

      for (double y = 0; y < (game.size.y / tileSize) + 1; y++) {
        // +1 để lấp kẽ hở
        for (double x = 0; x < (game.size.x / tileSize) + 1; x++) {
          final backgroundTile = BackgroundTile(
            color:
                backgroundColor ??
                'Gray', // Mặc định màu Xám nếu không có thuộc tính
            position: Vector2(x * tileSize, y * tileSize),
          );
          add(backgroundTile);
        }
      }
    } else {
      // Phòng trường hợp không có layer Background, vẽ đại 1 cái nền xám
      final backgroundTile = BackgroundTile(
        color: 'Gray',
        position: Vector2(0, 0),
      );
      add(backgroundTile);
    }
  }

  void _spawningObjects() {
    final spawnPointsLayer = level.tileMap.getLayer<ObjectGroup>('Spawnpoints');

    if (spawnPointsLayer != null) {
      for (final spawnPoint in spawnPointsLayer.objects) {
        switch (spawnPoint.class_) {
          case 'Player':
            // Nếu có checkpoint, spawn tại checkpoint, nếu không thì spawn tại vị trí ban đầu
            if (game.hasReachedCheckpoint && game.checkpointPosition != null) {
              player.position = game.checkpointPosition!.clone();
              player.startingPosition = game.checkpointPosition!.clone();
            } else {
              player.position = Vector2(spawnPoint.x, spawnPoint.y);
              player.startingPosition = Vector2(spawnPoint.x, spawnPoint.y);
            }
            player.scale.x = 1;
            player.velocity = Vector2.zero();
            add(player);
            break;

          case 'Fruit':
            final fruit = Fruit(
              fruit: spawnPoint.name,
              position: Vector2(spawnPoint.x, spawnPoint.y),
              size: Vector2(spawnPoint.width, spawnPoint.height),
            );
            add(fruit);
            game.totalFruitsInLevel++; // Đếm tổng số fruit
            game.maxScoreInLevel += 10; // Mỗi fruit = 10 điểm
            break;

          case 'Saw':
            final isVertical =
                spawnPoint.properties.getValue('isVertical') ?? false;
            final offNeg =
                spawnPoint.properties.getValue('offNeg')?.toDouble() ?? 0.0;
            final offPos =
                spawnPoint.properties.getValue('offPos')?.toDouble() ?? 0.0;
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

          // --- CHICKEN (Chỉ spawn nếu map có object Chicken) ---
          case 'Chicken':
            final offNeg =
                spawnPoint.properties.getValue('offNeg')?.toDouble() ?? 0.0;
            final offPos =
                spawnPoint.properties.getValue('offPos')?.toDouble() ?? 0.0;
            final chicken = Chicken(
              position: Vector2(spawnPoint.x, spawnPoint.y),
              size: Vector2(spawnPoint.width, spawnPoint.height),
              offNeg: offNeg,
              offPos: offPos,
            );
            add(chicken);
            break;

          // --- CHECKPOINT (Lá Cờ - Thường ở Level 1) ---
          case 'Checkpoint':
            final checkpoint = Checkpoint(
              position: Vector2(spawnPoint.x, spawnPoint.y),
              size: Vector2(spawnPoint.width, spawnPoint.height),
            );
            add(checkpoint);
            break;

          // --- END (Cái Cúp - Thường ở Level 2) ---
          case 'End':
            final end = LevelCompletion(
              position: Vector2(spawnPoint.x, spawnPoint.y),
              size: Vector2(spawnPoint.width, spawnPoint.height),
            );
            add(end);
            break;

          default:
            // Bỏ qua các object lạ
            break;
        }
      }
    }
  }

  void _addCollisions() {
    final collisionsLayer = level.tileMap.getLayer<ObjectGroup>('Collisions');

    if (collisionsLayer != null) {
      for (final collision in collisionsLayer.objects) {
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
