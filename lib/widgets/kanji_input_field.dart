import 'package:flutter/material.dart';

class KanjiInputField extends StatefulWidget {
  final void Function(String text) onSubmit;

  const KanjiInputField({super.key, required this.onSubmit});

  @override
  State<KanjiInputField> createState() => _KanjiInputFieldState();
}

class _KanjiInputFieldState extends State<KanjiInputField> {
  final controller = TextEditingController();

  void submit() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    widget.onSubmit(text);

    // Clear after submit
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          // ---- TEXT FIELD ----
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.deepPurple, width: 2),
              ),
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: "漢字を入力...",
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: InputBorder.none,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => submit(),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ---- SUBMIT BUTTON ----
          GestureDetector(
            onTap: submit,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.deepPurple, width: 2),
              ),
              child: const Icon(
                Icons.arrow_forward,
                size: 32,
                color: Colors.deepPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
