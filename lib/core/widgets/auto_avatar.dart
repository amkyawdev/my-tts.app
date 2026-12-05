import 'package:flutter/material.dart';

const _skins = [
  Color(0xFFF3D3B5),
  Color(0xFFE8C09A),
  Color(0xFFD9A97F),
  Color(0xFFC68F63),
  Color(0xFFA9714B),
];

const _hairs = [
  Color(0xFF1E2430),
  Color(0xFF2E2119),
  Color(0xFF4A3524),
  Color(0xFF12202E),
  Color(0xFF3B2A3F),
];

const _shirts = [
  Color(0xFF4F46E5),
  Color(0xFF0E9F8F),
  Color(0xFFD97706),
  Color(0xFFDB2777),
  Color(0xFF2563EB),
  Color(0xFF059669),
];

const _backs = [
  Color(0xFFE7E9FF),
  Color(0xFFE1F5F1),
  Color(0xFFFDF0DD),
  Color(0xFFFDE7F0),
  Color(0xFFE3EEFF),
  Color(0xFFE4F7EC),
];

/// Deterministic, asset-free avatar. Indices 0-14 are boys, 15-29 girls.
class AutoAvatar extends StatelessWidget {
  const AutoAvatar({super.key, required this.index, this.size = 56, this.selected = false});

  final int index;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? primary : Colors.transparent,
          width: selected ? 2.5 : 0,
        ),
      ),
      child: ClipOval(child: CustomPaint(painter: _AvatarPainter(index))),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter(this.index);

  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final i = index.abs() % 30;
    final female = i >= 15;
    final slot = i % 15;
    final skin = _skins[slot % _skins.length];
    final hair = _hairs[(slot + i ~/ 5) % _hairs.length];
    final shirt = _shirts[(slot + 2) % _shirts.length];
    final back = _backs[(slot + 1) % _backs.length];

    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [back, Color.lerp(back, Colors.white, 0.35)!],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final shirtPaint = Paint()..color = shirt;
    canvas.drawCircle(Offset(w * 0.5, h * 1.06), w * 0.42, shirtPaint);

    final neck = Paint()..color = Color.lerp(skin, Colors.black, 0.08)!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.5, h * 0.63), width: w * 0.16, height: h * 0.14),
        Radius.circular(w * 0.06),
      ),
      neck,
    );

    final headCenter = Offset(w * 0.5, h * 0.45);
    canvas.drawCircle(headCenter, w * 0.215, Paint()..color = skin);

    if (female) {
      final hairPaint = Paint()..color = hair;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(w * 0.22, h * 0.29, w * 0.78, h * 0.80),
          Radius.circular(w * 0.2),
        ),
        hairPaint,
      );
      canvas.drawCircle(headCenter, w * 0.218, Paint()..color = skin);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(w * 0.5, h * 0.42), radius: w * 0.235),
        3.14,
        3.14,
        true,
        hairPaint,
      );
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(w * 0.5, h * 0.4), radius: w * 0.225),
        3.05,
        3.25,
        true,
        Paint()..color = hair,
      );
    }

    final eye = Paint()..color = const Color(0xFF20242C);
    canvas.drawCircle(Offset(w * 0.435, h * 0.46), w * 0.022, eye);
    canvas.drawCircle(Offset(w * 0.565, h * 0.46), w * 0.022, eye);

    if (i % 7 == 3) {
      final frame = Paint()
        ..color = const Color(0xFF2B2F38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.012;
      canvas.drawCircle(Offset(w * 0.435, h * 0.46), w * 0.055, frame);
      canvas.drawCircle(Offset(w * 0.565, h * 0.46), w * 0.055, frame);
      canvas.drawLine(Offset(w * 0.49, h * 0.46), Offset(w * 0.51, h * 0.46), frame);
    }

    final smile = Paint()
      ..color = const Color(0xFF9C4A45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.016
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.52), width: w * 0.13, height: h * 0.08),
      0.25,
      2.6,
      false,
      smile,
    );
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter oldDelegate) => oldDelegate.index != index;
}
