import 'package:flutter/material.dart';

class KanjiInputField extends StatefulWidget {
  final void Function(String text) onSubmit; // valid input
  final VoidCallback onInvalid; // invalid input callback
  final int requiredLength; // 4 or 5 etc.
  final bool kanjiOnly; // true only for 四字熟語

  const KanjiInputField({
    super.key,
    required this.onSubmit,
    required this.onInvalid,
    required this.requiredLength,
    required this.kanjiOnly,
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

    // Shake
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

    // Border flash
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

  bool _isValidInput(String text) {
    if (text.trim().isEmpty) return false;

    final length = text.characters.length;
    if (length != widget.requiredLength) return false;

    // 四字熟語モード → 漢字4文字
    if (widget.kanjiOnly) {
      final kanjiRegex = RegExp(r'^[\u4E00-\u9FFF]+$');
      return kanjiRegex.hasMatch(text);
    }

    // 4文字/5文字 → ひらがな/カタカナ/ー を許可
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
      // ❌ invalid → shake + flash red
      shakeController.forward(from: 0);
      triggerFlash(Colors.redAccent);
      widget.onInvalid();
      return;
    }

    // ✅ valid → flash green
    triggerFlash(Colors.green);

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
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  // 通常は紫、フラッシュ中は赤/緑
                  color: flashColor.value ?? Colors.deepPurple,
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
                        hintText: widget.kanjiOnly
                            ? "四字熟語を入力..."
                            : "${widget.requiredLength}文字のことばを入力...",
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 0, // 外側の枠を使うので 0 でもOK
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 0,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 0,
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
