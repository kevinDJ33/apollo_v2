import 'package:flutter/material.dart';

class KanjiInputField extends StatefulWidget {
  final void Function(String text) onSubmit; // Valid input
  final VoidCallback onInvalid; // Invalid input callback

  const KanjiInputField({
    super.key,
    required this.onSubmit,
    required this.onInvalid,
  });

  @override
  State<KanjiInputField> createState() => _KanjiInputFieldState();
}

class _KanjiInputFieldState extends State<KanjiInputField>
    with TickerProviderStateMixin {
  final controller = TextEditingController();

  // SHAKE ANIMATION
  late AnimationController shakeController;
  late Animation<double> shakeAnimation;

  // BORDER FLASH ANIMATION
  late AnimationController flashController;
  late Animation<Color?> flashColor;

  @override
  void initState() {
    super.initState();

    // Shake animation
    shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
          TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 10, end: -10), weight: 2),
          TweenSequenceItem(tween: Tween(begin: -10, end: 0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: shakeController, curve: Curves.easeInOut),
        );

    // Border Flash animation
    flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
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

  bool _isValidKanji(String text) {
    final kanjiRegex = RegExp(r'^[\u4E00-\u9FFF]{4}$'); // EXACT 4 kanji
    return kanjiRegex.hasMatch(text);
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

    if (!_isValidKanji(text)) {
      // ❌ invalid — shake + flash red
      shakeController.forward(from: 0);
      triggerFlash(Colors.redAccent);
      widget.onInvalid();
      return;
    }

    widget.onSubmit(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: flashColor.value ?? Colors.transparent,
                  width: 3,
                ),
              ),
              child: Row(
                children: [
                  // TEXT FIELD
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: "四字熟語を入力...",
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 2,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 2,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => submit(),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // ARROW BUTTON
                  GestureDetector(
                    onTap: submit,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.deepPurple, width: 2),
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        size: 30,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
