import 'dart:math' as math;

import 'package:flutter/material.dart';

class Waveform extends StatefulWidget {
  const Waveform({
    super.key,
    required this.playing,
    this.busy = false,
    this.bars = 44,
    this.height = 56,
    this.color,
  });

  final bool playing;
  final bool busy;
  final int bars;
  final double height;
  final Color? color;

  @override
  State<Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<Waveform> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing || widget.busy) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant Waveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    final animate = widget.playing || widget.busy;
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _WavePainter(
            progress: _controller.value,
            bars: widget.bars,
            color: color,
            active: widget.playing || widget.busy,
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.progress, required this.bars, required this.color, required this.active});

  final double progress;
  final int bars;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars <= 0) return;
    final slot = size.width / bars;
    final barWidth = math.max(2.0, slot * 0.42);
    final paint = Paint()
      ..color = color.withValues(alpha: active ? 0.9 : 0.35)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.fill;

    for (var i = 0; i < bars; i++) {
      final seed = math.sin(i * 12.9898) * 43758.5453;
      final noise = seed - seed.floorToDouble();
      final wave = active
          ? 0.35 + 0.65 * (0.5 + 0.5 * math.sin(progress * math.pi * 2 + i * 0.55))
          : 0.22 + 0.28 * noise;
      final barHeight = (size.height * (0.18 + 0.72 * wave * (0.55 + 0.45 * noise)));
      final x = slot * i + slot / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, size.height / 2), width: barWidth, height: barHeight),
        Radius.circular(barWidth),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.active != active || oldDelegate.color != color;
}
