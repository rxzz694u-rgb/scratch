import 'dart:async';
import 'package:flutter/material.dart';

/// Shows a live HH:MM:SS countdown to local midnight, when the next
/// scratch card unlocks. Rebuilds itself once per second via its own timer
/// rather than relying on a parent rebuild loop.
class MidnightCountdown extends StatefulWidget {
  final TextStyle? style;

  const MidnightCountdown({super.key, this.style});

  @override
  State<MidnightCountdown> createState() => _MidnightCountdownState();
}

class _MidnightCountdownState extends State<MidnightCountdown> {
  late Timer _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _computeRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _remaining = _computeRemaining());
    });
  }

  Duration _computeRemaining() {
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    return nextMidnight.difference(now);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final h = _remaining.inHours;
    final m = _remaining.inMinutes % 60;
    final s = _remaining.inSeconds % 60;
    return Text(
      'Next card in ${_two(h)}:${_two(m)}:${_two(s)}',
      style: widget.style,
    );
  }
}
