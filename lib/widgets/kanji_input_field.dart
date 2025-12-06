import 'package:characters/characters.dart';
import 'package:flutter/material.dart';

class KanjiInputField extends StatefulWidget {
  final void Function(String text) onSubmit; // valid input
  final VoidCallback onInvalid; // invalid input callback
  final int requiredLength; // 4 or 5 etc.
  final bool kanjiOnly; // true only for 四字熟語
  final Color accentColor;
  final Color onAccentColor;
  final String textureKey;

  const KanjiInputField({
    super.key,
    required this.onSubmit,
    required this.onInvalid,
    required this.requiredLength,
    required this.kanjiOnly,
    this.accentColor = Colors.black,
    this.onAccentColor = Colors.white,
    this.textureKey = 'flat',
  });

  @override
  State<KanjiInputField> createState() => _KanjiInputFieldState();
}

class _KanjiInputFieldState extends State<KanjiInputField>
    with TickerProviderStateMixin {
  final controller = TextEditingController();

  late AnimationController shakeController;
  late Animation<double> shakeAnimation;

  late AnimationController flashController;
  late Animation<Color?> flashColor;

  @override
  void initState() {
    super.initState();

    shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
          TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 8, end: -8), weight: 2),
          TweenSequenceItem(tween: Tween(begin: -8, end: 0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: shakeController, curve: Curves.easeInOut),
        );

    flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    flashColor = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(flashController);
  }

  @override
  void dispose() {
    shakeController.dispose();
    flashController.dispose();
    controller.dispose();
    super.dispose();
  }

  bool _isValidInput(String text) {
    if (text.trim().isEmpty) return false;

    final length = text.characters.length;
    if (length != widget.requiredLength) return false;

    if (widget.kanjiOnly) {
      final kanjiRegex = RegExp(r'^[\u4E00-\u9FFF]+$');
      return kanjiRegex.hasMatch(text);
    }

    final kanaRegex = RegExp(r'^[\u3040-\u30FFー]+$');
    return kanaRegex.hasMatch(text);
  }

  void triggerFlash(Color color) {
    flashColor = ColorTween(
      begin: color,
      end: Colors.transparent,
    ).animate(flashController);

    flashController.forward(from: 0);
  }

  void submit() {
    final text = controller.text.trim();

    if (!_isValidInput(text)) {
      shakeController.forward(from: 0);
      triggerFlash(Colors.redAccent);
      widget.onInvalid();
      return;
    }

    triggerFlash(Colors.green);

    widget.onSubmit(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final flash = flashColor.value ?? widget.accentColor.withOpacity(0.6);

    return AnimatedBuilder(
      animation: shakeController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(shakeAnimation.value, 0),
          child: child,
        );
      },
      child: AnimatedBuilder(
        animation: flashController,
        builder: (context, child) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: widget.kanjiOnly
                          ? '四字熟語を入力...'
                          : '${widget.requiredLength}文字のことばを入力...',
                      isCollapsed: true,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: flash, width: 1.1),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: flash, width: 1.4),
                      ),
                    ),
                    onSubmitted: (_) => submit(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: submit,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: _arrowDecoration(),
                    child: Icon(
                      Icons.arrow_forward,
                      size: 20,
                      color: widget.onAccentColor,
                      weight: 800,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  BoxDecoration _arrowDecoration() {
    final bg = widget.accentColor;
    final radius = BorderRadius.circular(12);
    switch (widget.textureKey) {
      case 'hatch':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _tint(bg, 0.1),
              _shade(bg, 0.1),
            ],
          ),
          borderRadius: radius,
          border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        );
      case 'dots':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _tint(bg, 0.12),
              _shade(bg, 0.08),
            ],
          ),
          borderRadius: radius,
          border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        );
      case 'glass':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _tint(bg, 0.2).withOpacity(0.8),
              _shade(bg, 0.06).withOpacity(0.7),
            ],
          ),
          borderRadius: radius,
          border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        );
      case 'flat':
      default:
        return BoxDecoration(
          color: bg,
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        );
    }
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
