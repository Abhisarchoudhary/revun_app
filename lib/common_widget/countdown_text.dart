import 'dart:async';

import 'package:flutter/material.dart';

/// Live countdown to [target]. Rebuilds itself every second so only this
/// text updates, not the parent view. Shows "0hr 0min 0s" once elapsed.
class CountdownText extends StatefulWidget {
  final DateTime target;
  final TextStyle? style;
  final String prefix;

  const CountdownText({
    super.key,
    required this.target,
    this.style,
    this.prefix = '',
  });

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format() {
    final diff = widget.target.difference(DateTime.now());
    if (diff.isNegative) return '0hr 0min';
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return '${hours}hr ${minutes}min';
  }

  @override
  Widget build(BuildContext context) {
    return Text('${widget.prefix}${_format()}', style: widget.style);
  }
}
