import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class AnimatedBackground extends StatefulWidget {
  final String imagePath;
  final Widget child;
  final double scrollSpeed;

  const AnimatedBackground({
    super.key,
    required this.imagePath,
    required this.child,
    this.scrollSpeed = 20.0,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _offset = 0;
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _loadImage();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _controller.addListener(() {
      if (mounted) {
        setState(() {
          _offset += widget.scrollSpeed / 60;
          if (_offset >= 64) {
            _offset -= 64;
          }
        });
      }
    });
  }

  Future<void> _loadImage() async {
    final data = await DefaultAssetBundle.of(context).load(widget.imagePath);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 64,
      targetHeight: 64,
    );
    final frame = await codec.getNextFrame();
    if (mounted) {
      setState(() {
        _image = frame.image;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _BackgroundPainter(
              image: _image,
              offset: _offset,
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final ui.Image? image;
  final double offset;

  _BackgroundPainter({
    required this.image,
    required this.offset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (image == null) return;

    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    const tileSize = 64.0;
    final numTilesX = (size.width / tileSize).ceil() + 1;
    final numTilesY = (size.height / tileSize).ceil() + 2;

    for (int y = -1; y < numTilesY; y++) {
      for (int x = 0; x < numTilesX; x++) {
        final dx = x * tileSize;
        final dy = y * tileSize + offset;
        
        canvas.drawImageRect(
          image!,
          Rect.fromLTWH(0, 0, image!.width.toDouble(), image!.height.toDouble()),
          Rect.fromLTWH(dx, dy, tileSize, tileSize),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter oldDelegate) {
    return oldDelegate.offset != offset || oldDelegate.image != image;
  }
}
