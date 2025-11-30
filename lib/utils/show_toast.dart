import 'package:flutter/material.dart';

void showTopToast(BuildContext context, String message) {
  final overlay = Overlay.of(context);

  // REMOVE previous toasts (optional)
  overlay.insert(_createOverlayEntry(context, message));
}

OverlayEntry _createOverlayEntry(BuildContext context, String message) {
  return OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.of(context).padding.top + 60, // below AppBar
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: _Toast(message: message),
      ),
    ),
  );
}

class _Toast extends StatefulWidget {
  final String message;
  const _Toast({required this.message});

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  late Animation<double> opacity = CurvedAnimation(
    parent: controller,
    curve: Curves.easeInOut,
  );

  @override
  void initState() {
    super.initState();
    controller.forward();

    // Fade out after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      controller.reverse();
    });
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
