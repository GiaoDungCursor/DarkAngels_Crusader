import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Short-lived combat feedback. Damage is supplied by the game state diff.
class ImpactFeedback extends PositionComponent {
  ImpactFeedback({
    required Vector2 position,
    required this.damage,
    this.delay = 0,
  }) : super(position: position, priority: 9);
  final int damage;
  final double delay;
  double _age = 0;
  late final TextPainter _label = TextPainter(
    text: TextSpan(
      text: damage > 0 ? '−$damage' : 'BLOCKED',
      style: const TextStyle(
        color: Color(0xFFF0E7D2),
        fontSize: 17,
        fontWeight: FontWeight.w800,
        shadows: [Shadow(color: Colors.black, blurRadius: 4)],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age > delay + 0.72) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    if (_age < delay) return;
    final progress = ((_age - delay) / 0.72).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = const Color(0xFFC5A66B).withValues(alpha: 1 - progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * (1 - progress);
    final radius = 8 + progress * 28;
    canvas.drawCircle(Offset.zero, radius, paint);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      canvas.drawLine(
        Offset(math.cos(angle) * radius, math.sin(angle) * radius),
        Offset(math.cos(angle) * (radius + 8), math.sin(angle) * (radius + 8)),
        paint,
      );
    }
    canvas.saveLayer(
      Rect.fromLTWH(-60, -70, 120, 100),
      Paint()..color = Colors.white.withValues(alpha: 1 - progress),
    );
    _label.paint(canvas, Offset(-_label.width / 2, -28 - progress * 28));
    canvas.restore();
  }
}
