import 'package:flutter/material.dart';

void showTopToast(BuildContext context, String message) {
  final overlay = Overlay.of(context);

  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.of(context).padding.top, // below AppBar
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: _Toast(
          message: message,
          onFinish: () {
            entry.remove(); // REMOVE CLEANLY
          },
        ),
      ),
    ),
  );

  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  final String message;
  final VoidCallback onFinish;

  const _Toast({required this.message, required this.onFinish});

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> opacity;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    opacity = CurvedAnimation(parent: controller, curve: Curves.easeInOut);

    controller.forward();

    // Fade out after 2 seconds
    Future.delayed(const Duration(seconds: 2), () async {
      await controller.reverse();
      widget.onFinish(); // REMOVE
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: opacity,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          widget.message,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
