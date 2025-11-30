import 'package:flutter/material.dart';
import 'flick_key.dart';
import 'cycle_button.dart';

class TwelveKeyFlickKeyboard extends StatefulWidget {
  final void Function(String) onKey;
  final VoidCallback onBackspace;
  final VoidCallback onEnter;
  final VoidCallback onDakuten;
  final VoidCallback onHandakuten;
  final VoidCallback onSmall;

  const TwelveKeyFlickKeyboard({
    super.key,
    required this.onKey,
    required this.onBackspace,
    required this.onEnter,
    required this.onDakuten,
    required this.onHandakuten,
    required this.onSmall,
  });

  @override
  State<TwelveKeyFlickKeyboard> createState() => _TwelveKeyFlickKeyboardState();
}

class _TwelveKeyFlickKeyboardState extends State<TwelveKeyFlickKeyboard> {
  // Bubble state
  bool _showBubble = false;
  Offset _bubblePos = Offset.zero;
  Map<FlickDirection, String> _bubbleChars = {};
  FlickDirection _bubbleDir = FlickDirection.center;

  // Helpers
  Map<FlickDirection, String> flick(
      String a, String i, String u, String e, String o) {
    return {
      FlickDirection.center: a,
      FlickDirection.up: i,
      FlickDirection.right: u,
      FlickDirection.down: e,
      FlickDirection.left: o,
    };
  }

  // Convert global → local coordinates inside keyboard
  void _updateBubblePos(Offset globalPos) {
    final box = context.findRenderObject() as RenderBox;
    final local = box.globalToLocal(globalPos);
    setState(() => _bubblePos = local);
  }

  // CALLBACK: Start preview
  void _onPreviewStart(
      Offset globalPos, Map<FlickDirection, String> chars, FlickDirection dir) {
    _bubbleChars = chars;
    _bubbleDir = dir;
    _showBubble = true;

    _updateBubblePos(globalPos);
  }

  // CALLBACK: Update direction
  void _onPreviewUpdate(FlickDirection dir) {
    if (!_showBubble) return;
    setState(() => _bubbleDir = dir);
  }

  // CALLBACK: End preview
  void _onPreviewEnd(FlickDirection dir) {
    setState(() => _showBubble = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _row([
                _f("あ", "い", "う", "え", "お"),
                _f("か", "き", "く", "け", "こ"),
                _f("さ", "し", "す", "せ", "そ"),
              ]),
              _row([
                _f("た", "ち", "つ", "て", "と"),
                _f("な", "に", "ぬ", "ね", "の"),
                _f("は", "ひ", "ふ", "へ", "ほ"),
              ]),
              _row([
                _f("ま", "み", "む", "め", "も"),
                _f("や", "ゃ", "ゅ", "ょ", "よ"),
                _f("ら", "り", "る", "れ", "ろ"),
              ]),
              _row([
                _cycleDakuten(),
                _cycleWa(),
                _backspace(),
              ]),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: widget.onEnter,
                child: Container(
                  width: double.infinity,
                  height: 55,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade700,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "Enter",
                    style: TextStyle(color: Colors.white, fontSize: 22),
                  ),
                ),
              ),
            ],
          ),

          // ★★★★★ THE BUBBLE THAT APPEARS ABOVE EVERYTHING ★★★★★
          if (_showBubble)
            Positioned(
              left: _bubblePos.dx - 75,
              top: _bubblePos.dy - 150,
              child: _buildBubble(),
            )
        ],
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: children
            .map((c) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: SizedBox(width: 55, height: 55, child: c),
                ))
            .toList(),
      ),
    );
  }

  // Connect PREVIEW CALLBACKS
  Widget _f(String a, String i, String u, String e, String o) {
    return FlickKey(
      chars: flick(a, i, u, e, o),
      onInput: widget.onKey,
      onPreviewStart: _onPreviewStart,
      onPreviewUpdate: _onPreviewUpdate,
      onPreviewEnd: _onPreviewEnd,
    );
  }

  Widget _cycleDakuten() {
    return CycleButton(
      options: const ["゛", "゜", "小"],
      onTap: (v) {
        if (v == "゛")
          widget.onDakuten();
        else if (v == "゜")
          widget.onHandakuten();
        else
          widget.onSmall();
      },
    );
  }

  Widget _cycleWa() {
    return CycleButton(
      options: const ["わ", "ん", "ー"],
      onTap: widget.onKey,
    );
  }

  Widget _backspace() {
    return GestureDetector(
      onTap: widget.onBackspace,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade700,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: const Text("⌫",
            style: TextStyle(color: Colors.white, fontSize: 22)),
      ),
    );
  }

  // ★★★★★ Bubble UI ★★★★★
  Widget _buildBubble() {
    String center = _bubbleChars[FlickDirection.center] ?? "";
    String up = _bubbleChars[FlickDirection.up] ?? "";
    String right = _bubbleChars[FlickDirection.right] ?? "";
    String down = _bubbleChars[FlickDirection.down] ?? "";
    String left = _bubbleChars[FlickDirection.left] ?? "";

    Widget c(String ch, bool sel) => AnimatedContainer(
          duration: const Duration(milliseconds: 60),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: sel ? Colors.blue : Colors.white12,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            ch,
            style: TextStyle(
              color: Colors.white,
              fontSize: sel ? 26 : 22,
              fontWeight: sel ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );

    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: 150,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black87,
              ),
            ),
            c(center, _bubbleDir == FlickDirection.center),
            if (up.isNotEmpty)
              Positioned(
                  top: 14, child: c(up, _bubbleDir == FlickDirection.up)),
            if (right.isNotEmpty)
              Positioned(
                  right: 14,
                  child: c(right, _bubbleDir == FlickDirection.right)),
            if (down.isNotEmpty)
              Positioned(
                  bottom: 14,
                  child: c(down, _bubbleDir == FlickDirection.down)),
            if (left.isNotEmpty)
              Positioned(
                  left: 14, child: c(left, _bubbleDir == FlickDirection.left)),
          ],
        ),
      ),
    );
  }
}
