import 'package:flutter/material.dart';

enum FlickDirection { center, up, right, down, left }

class FlickKey extends StatefulWidget {
  final Map<FlickDirection, String> chars;
  final void Function(String) onInput;

  final void Function(Offset globalPos, Map<FlickDirection, String> chars,
      FlickDirection dir)? onPreviewStart;
  final void Function(FlickDirection dir)? onPreviewUpdate;
  final void Function(FlickDirection dir)? onPreviewEnd;

  const FlickKey({
    super.key,
    required this.chars,
    required this.onInput,
    this.onPreviewStart,
    this.onPreviewUpdate,
    this.onPreviewEnd,
  });

  @override
  State<FlickKey> createState() => _FlickKeyState();
}

class _FlickKeyState extends State<FlickKey>
    with SingleTickerProviderStateMixin {
  FlickDirection currentDirection = FlickDirection.center;
  Offset startPos = Offset.zero;

  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnimation = Tween(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        final box = context.findRenderObject() as RenderBox;
        final globalCenter =
            box.localToGlobal(Offset(box.size.width / 2, box.size.height / 2));

        startPos = details.localPosition;
        currentDirection = FlickDirection.center;

        _pressController.forward();

        widget.onPreviewStart
            ?.call(globalCenter, widget.chars, currentDirection);
      },
      onPanUpdate: (details) {
        final dx = details.localPosition.dx - startPos.dx;
        final dy = details.localPosition.dy - startPos.dy;

        const t = 20;

        if (dx.abs() < t && dy.abs() < t) {
          currentDirection = FlickDirection.center;
        } else if (dx.abs() > dy.abs()) {
          currentDirection =
              dx > 0 ? FlickDirection.right : FlickDirection.left;
        } else {
          currentDirection = dy > 0 ? FlickDirection.down : FlickDirection.up;
        }

        widget.onPreviewUpdate?.call(currentDirection);
      },
      onPanEnd: (_) {
        widget.onInput(widget.chars[currentDirection] ?? "");
        widget.onPreviewEnd?.call(currentDirection);
        _pressController.reverse();
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.chars[FlickDirection.center] ?? '',
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
        ),
      ),
    );
  }
}
