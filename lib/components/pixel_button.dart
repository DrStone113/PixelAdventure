import 'package:flutter/material.dart';

class PixelButton extends StatefulWidget {
  final String imagePath;
  final VoidCallback onPressed;
  final double size;

  const PixelButton({
    super.key,
    required this.imagePath,
    required this.onPressed,
    this.size = 64,
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Image.asset(
          widget.imagePath,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none, // Pixel perfect rendering
        ),
      ),
    );
  }
}
