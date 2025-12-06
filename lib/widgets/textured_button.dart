import 'dart:ui';

import 'package:flutter/material.dart';

class TexturedButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool primary;
  final Color accent;
  final Color onAccent;
  final String textureKey;
  final IconData? icon;
  final bool outlined;
  final EdgeInsetsGeometry padding;

  const TexturedButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.primary,
    required this.accent,
    required this.onAccent,
    required this.textureKey,
    this.icon,
    this.outlined = false,
    this.padding = const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    final bgColor = primary
        ? accent
        : (outlined ? Colors.transparent : Colors.white);
    final fgColor = primary ? onAccent : accent;

    final decoration =
        _buildDecoration(bgColor, primary, outlined, textureKey, accent);
    final painter = _texturePainter(textureKey);
    final highlight = _highlightOverlay(textureKey, primary);

    return ClipRRect(
      borderRadius: radius,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: Stack(
            children: [
              Container(
                decoration: decoration,
                padding: padding,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: fgColor, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        color: fgColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (painter != null)
                Positioned.fill(
                  child: CustomPaint(
                    painter: painter,
                  ),
                ),
              if (highlight != null) Positioned.fill(child: highlight),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration(
    Color base,
    bool elevated,
    bool outlined,
    String textureKey,
    Color accentColor,
  ) {
    final isGlass = textureKey == 'glass';
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: elevated
          ? [
              _tint(base, isGlass ? 0.18 : 0.12),
              _shade(base, isGlass ? 0.08 : 0.08),
            ]
          : [
              _tint(base, 0.08),
              _shade(base, 0.05),
            ],
    );

    return BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: outlined
            ? (elevated
                ? Colors.white.withOpacity(isGlass ? 0.45 : 0.35)
                : accentColor)
            : (elevated
                ? Colors.white.withOpacity(isGlass ? 0.35 : 0.25)
                : base),
        width: outlined ? 1.6 : (isGlass ? 1.4 : 1.2),
      ),
      boxShadow: elevated
          ? const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 7,
                offset: Offset(0, 3),
              ),
            ]
          : const [
              BoxShadow(
                color: Color(0x11000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
    );
  }

  CustomPainter? _texturePainter(String key) {
    switch (key) {
      case 'hatch':
        return _HatchPainter(color: Colors.white.withOpacity(0.08));
      case 'dots':
        return _DotsPainter(color: Colors.white.withOpacity(0.12));
      case 'glass':
        return _BubblePainter(color: Colors.white.withOpacity(0.12));
      case 'flat':
      default:
        return null;
    }
  }

  Widget? _highlightOverlay(String key, bool elevated) {
    if (key == 'flat') return null;
    final glass = key == 'glass';
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withOpacity(elevated
                  ? (glass ? 0.4 : 0.3)
                  : (glass ? 0.28 : 0.22)),
              Colors.white.withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }

  Color _tint(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  Color _shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

class _HatchPainter extends CustomPainter {
  final Color color;
  const _HatchPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const double spacing = 8;
    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HatchPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _DotsPainter extends CustomPainter {
  final Color color;
  const _DotsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const double spacing = 8;
    for (double y = 2; y < size.height; y += spacing) {
      for (double x = 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _BubblePainter extends CustomPainter {
  final Color color;
  const _BubblePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    final centers = [
      Offset(size.width * 0.25, size.height * 0.35),
      Offset(size.width * 0.65, size.height * 0.25),
      Offset(size.width * 0.55, size.height * 0.7),
    ];
    final radii = [8.0, 7.0, 9.0];
    for (int i = 0; i < centers.length; i++) {
      canvas.drawCircle(centers[i], radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
