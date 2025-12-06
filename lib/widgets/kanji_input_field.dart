import 'package:characters/characters.dart';
import 'package:flutter/material.dart';

class KanjiInputField extends StatefulWidget {
  final void Function(String text) onSubmit; // valid input
  final VoidCallback onInvalid; // invalid input callback
  final int requiredLength; // 4 or 5 etc.
  final bool kanjiOnly; // true only for 四字熟語
  final Color accentColor;
  final Color onAccentColor;

  const KanjiInputField({
    super.key,
    required this.onSubmit,
    required this.onInvalid,
    required this.requiredLength,
    required this.kanjiOnly,
    this.accentColor = Colors.black,
    this.onAccentColor = Colors.white,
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
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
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
}
