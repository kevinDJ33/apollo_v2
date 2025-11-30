import 'package:flutter/material.dart';

class CycleButton extends StatefulWidget {
  final List<String> options;
  final void Function(String) onTap;

  const CycleButton({
    super.key,
    required this.options,
    required this.onTap,
  });

  @override
  State<CycleButton> createState() => _CycleButtonState();
}

class _CycleButtonState extends State<CycleButton> {
  int index = 0;

  void _cycle() {
    setState(() {
      index = (index + 1) % widget.options.length;
    });
    widget.onTap(widget.options[index]);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _cycle,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        alignment: Alignment.center,
        child: Text(
          widget.options[index],
          style: const TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
    );
  }
}
