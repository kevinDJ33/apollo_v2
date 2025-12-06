import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/game_state.dart';
import '../models/tile_status.dart';

class AnimatedTile extends StatefulWidget {
  final String letter;
  final TileStatus status;
  final bool doFlip;
  final bool doBounce;
  final Duration delay;
  final String textureKey;

  const AnimatedTile({
    super.key,
    required this.letter,
    required this.status,
    required this.doFlip,
    required this.doBounce,
    required this.delay,
    required this.textureKey,
  });

  @override
  State<AnimatedTile> createState() => _AnimatedTileState();
}

class _AnimatedTileState extends State<AnimatedTile>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnim;

  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();

    _flipController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _flipAnim = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOut,
    );

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 260),
      vsync: this,
    );
    _bounceAnim = CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.doFlip && widget.doFlip) {
      Future.delayed(widget.delay, () {
        if (mounted) {
          _flipController.forward(from: 0);
        }
      });
    }

    if (!oldWidget.doBounce && widget.doBounce) {
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) {
          _bounceController.forward(from: 0);
        }
      });
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  Color _statusColor(TileStatus s) {
    switch (s) {
      case TileStatus.correct:
        return Colors.green.shade600;
      case TileStatus.present:
        return Colors.orange.shade600;
      case TileStatus.wrong:
        return Colors.grey.shade700;
      case TileStatus.empty:
      default:
        return Colors.black87;
    }
  }

  Color _tint(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _textColor(Color bg) {
    return bg.computeLuminance() > 0.5
        ? Colors.black.withOpacity(0.99)
        : Colors.white;
  }

  Widget _tileLabel(Color textColor) {
    return Container(
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          widget.letter,
          style: TextStyle(
            color: textColor,
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildFace(Color bg, Color borderColor) {
    switch (widget.textureKey) {
      case 'flat':
        final textColor = _textColor(bg);
        return Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          alignment: Alignment.center,
          child: _tileLabel(textColor),
        );
      case 'dots':
        final textColor = _textColor(bg);
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_tint(bg, 0.12), _shade(bg, 0.12)],
            ),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: CustomPaint(
            painter: _DotsPainter(color: Colors.white.withOpacity(0.12)),
            child: _tileLabel(textColor),
          ),
        );
      case 'hatch':
        final textColor = _textColor(bg);
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_tint(bg, 0.1), _shade(bg, 0.15)],
            ),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: CustomPaint(
            painter: _HatchPainter(color: Colors.white.withOpacity(0.08)),
            child: _tileLabel(textColor),
          ),
        );
      case 'glass':
      default:
        final textColor = _textColor(bg);
        final glassGradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _tint(bg, 0.24).withOpacity(0.82),
            _shade(bg, 0.08).withOpacity(0.68),
          ],
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5),
                child: const SizedBox.expand(),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: glassGradient,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.7),
                    width: 1.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 9,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
              CustomPaint(
                painter: _BubblePainter(color: Colors.white.withOpacity(0.14)),
                child: _tileLabel(textColor),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 18,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.4),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -6,
                bottom: -6,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withOpacity(0.28),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_flipAnim, _bounceAnim]),
      builder: (context, child) {
        final double t = _flipAnim.value;
        final double rawAngle = t * 3.14159265;
        final bool isFlipping = widget.doFlip && _flipController.isAnimating;
        final double angle = isFlipping ? rawAngle : 0.0;
        final bool isFront = angle <= 3.14159265 / 2;
        final double scale =
            1.0 + (widget.doBounce ? _bounceAnim.value * 0.10 : 0);

        final front = _buildFace(Colors.black87, Colors.white24);
        final backFlipping = Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()..rotateY(3.14159265),
          child: _buildFace(_statusColor(widget.status), Colors.white24),
        );
        final backStatic = _buildFace(
          _statusColor(widget.status),
          Colors.white24,
        );

        final Widget face = isFlipping
            ? (isFront ? front : backFlipping)
            : backStatic;

        return Transform.scale(
          scale: scale,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: face,
          ),
        );
      },
    );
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

class _NoisePainter extends CustomPainter {
  final double opacity;
  const _NoisePainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(opacity);
    const step = 5.0;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        paint.color = paint.color.withOpacity(
          opacity * (0.6 + (x * y % 7) / 14),
        );
        canvas.drawRect(Rect.fromLTWH(x, y, 1.2, 1.2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NoisePainter oldDelegate) {
    return oldDelegate.opacity != opacity;
  }
}

class _RipplePainter extends CustomPainter {
  final Color color;
  const _RipplePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = size.center(Offset.zero);
    final maxR = (size.shortestSide) / 2;
    for (double r = maxR; r > 4; r -= 6) {
      paint.color = color.withOpacity((r / maxR) * color.opacity);
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) {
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
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final centers = [
      Offset(size.width * 0.25, size.height * 0.3),
      Offset(size.width * 0.7, size.height * 0.2),
      Offset(size.width * 0.6, size.height * 0.7),
    ];
    final radii = [10.0, 8.0, 12.0];
    for (int i = 0; i < centers.length; i++) {
      canvas.drawCircle(centers[i], radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class GameBoard extends StatelessWidget {
  final GameState state;
  final String textureKey;

  const GameBoard({super.key, required this.state, required this.textureKey});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: state.maxCols / state.maxRows.toDouble(),
      child: Column(
        children: List.generate(state.maxRows, (row) {
          return Expanded(
            child: Row(
              children: List.generate(state.maxCols, (col) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: AnimatedTile(
                      letter: state.boardLetters[row][col],
                      status: state.boardStatuses[row][col],
                      doFlip: state.flipRow == row,
                      doBounce: state.bounceRow == row,
                      delay: Duration(milliseconds: col * 160),
                      textureKey: textureKey,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}
