import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../models/tile_status.dart';

class AnimatedTile extends StatefulWidget {
  final String letter;
  final TileStatus status;
  final bool doFlip; // ENTER したときのフリップ
  final bool doBounce; // 勝利行のバウンド
  final Duration delay; // 列ごとのディレイ

  const AnimatedTile({
    super.key,
    required this.letter,
    required this.status,
    required this.doFlip,
    required this.doBounce,
    required this.delay,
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

  static final AudioPlayer _flipPlayer = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop);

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
    // doFlip が false → true になったときだけフリップ開始（ENTER 時）
    if (!oldWidget.doFlip && widget.doFlip) {
      Future.delayed(widget.delay, () {
        if (mounted) {
          _playFlipSound();
          _flipController.forward(from: 0);
        }
      });
    }

    // doBounce が false → true になったときだけバウンド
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

  Future<void> _playFlipSound() async {
    try {
      await _flipPlayer.stop();
      await _flipPlayer.play(AssetSource('sfx/flip-tile-01.mp3'), volume: 1);
    } catch (_) {}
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

  Widget _buildFace(Color bg, Color borderColor) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          widget.letter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_flipAnim, _bounceAnim]),
      builder: (context, child) {
        final double t = _flipAnim.value; // 0 → 1
        final double rawAngle = t * 3.14159265; // 0 → π

        // 「今フリップ中か？」（コントローラが動いていて、かつ doFlip が true）
        final bool isFlipping = widget.doFlip && _flipController.isAnimating;

        // フリップ中だけ角度を使う。終わったら 0 に戻す。
        final double angle = isFlipping ? rawAngle : 0.0;

        // フロントかバックか（フリップ中だけ意味がある）
        final bool isFront = angle <= 3.14159265 / 2;

        // バウンド用スケール
        final double scale =
            1.0 + (widget.doBounce ? _bounceAnim.value * 0.10 : 0);

        // FRONT: 判定前（黒）
        final front = _buildFace(Colors.black87, Colors.white24);

        // BACK（アニメ中用）: Y 軸 180 度回転して正しい向きに
        final backFlipping = Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()..rotateY(3.14159265),
          child: _buildFace(_statusColor(widget.status), Colors.white24),
        );

        // BACK（静止表示用）: 回転なしでそのまま表示
        final backStatic = _buildFace(
          _statusColor(widget.status),
          Colors.white24,
        );

        // 表示する面の決定
        final Widget face = isFlipping
            ? (isFront ? front : backFlipping)
            : backStatic; // フリップしてないときは常に色付き面

        // 実際のタイル回転（フリップしてないときは angle=0）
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
