import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/crusade_theme.dart';

class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color = CrusadeTheme.brass});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      color: color,
      fontSize: 10,
      letterSpacing: 2.4,
      fontWeight: FontWeight.w700,
    ),
  );
}

class ChapterMark extends StatelessWidget {
  const ChapterMark({super.key, this.size = 42});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _ChapterPainter()),
  );
}

class _ChapterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final paint = Paint()..color = CrusadeTheme.brass;
    final sword = Path()
      ..moveTo(32, 5)
      ..lineTo(36, 16)
      ..lineTo(34, 40)
      ..lineTo(43, 42)
      ..lineTo(43, 46)
      ..lineTo(34, 45)
      ..lineTo(34, 57)
      ..lineTo(30, 57)
      ..lineTo(30, 45)
      ..lineTo(21, 46)
      ..lineTo(21, 42)
      ..lineTo(30, 40)
      ..lineTo(28, 16)
      ..close();
    canvas.drawPath(sword, paint);
    for (final side in [-1, 1]) {
      for (var i = 0; i < 4; i++) {
        final y = 17.0 + i * 5;
        final feather = Path()
          ..moveTo(32 + side * 8.0, y + 7)
          ..lineTo(32 + side * (29.0 - i * 4), y - 7)
          ..lineTo(32 + side * (25.0 - i * 4), y + 2)
          ..lineTo(32 + side * 8.0, y + 11)
          ..close();
        canvas.drawPath(feather, paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChapterPainter oldDelegate) => false;
}

/// Existing artwork stays intact; layout and contrast are handled at runtime.
class CampaignBackdrop extends StatelessWidget {
  const CampaignBackdrop({
    super.key,
    required this.asset,
    this.character = false,
  });
  final String asset;
  final bool character;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 720;
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: CrusadeTheme.ink),
          if (character)
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: box.maxWidth * (compact ? 1 : 0.68),
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            )
          else
            Image.asset(asset, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: character
                    ? [
                        CrusadeTheme.ink,
                        CrusadeTheme.ink.withValues(
                          alpha: compact ? 0.88 : 0.92,
                        ),
                        CrusadeTheme.ink.withValues(
                          alpha: compact ? 0.68 : 0.08,
                        ),
                      ]
                    : [
                        CrusadeTheme.ink.withValues(alpha: 0.88),
                        CrusadeTheme.ink.withValues(alpha: 0.24),
                      ],
                stops: character ? const [0, 0.30, 0.82] : null,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0x70090E0C),
                  Colors.transparent,
                  Color(0xEE090E0C),
                ],
                stops: [0, 0.32, 1],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      );
    },
  );
}

class CampaignHeader extends StatelessWidget {
  const CampaignHeader({
    super.key,
    required this.section,
    this.trailing,
    this.onBack,
  });
  final String section;
  final Widget? trailing;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: CrusadeTheme.line)),
    ),
    child: Row(
      children: [
        if (onBack != null) ...[
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 19),
          ),
          const SizedBox(width: 12),
        ] else ...[
          const ChapterMark(size: 34),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Kicker('Dark Angels'),
              const SizedBox(height: 3),
              Text(
                section,
                style: const TextStyle(fontSize: 12, color: CrusadeTheme.muted),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class CampaignPanel extends StatelessWidget {
  const CampaignPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.selected = false,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool selected;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: CrusadeTheme.panel.withValues(alpha: 0.93),
      border: Border.all(
        color: selected ? CrusadeTheme.brass : CrusadeTheme.line,
      ),
      borderRadius: BorderRadius.circular(3),
    ),
    child: child,
  );
}

class EmberField extends StatefulWidget {
  const EmberField({super.key});
  @override
  State<EmberField> createState() => _EmberFieldState();
}

class _EmberFieldState extends State<EmberField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _EmberPainter(_clock))),
  );
}

class _EmberPainter extends CustomPainter {
  _EmberPainter(this.clock) : super(repaint: clock);
  final Animation<double> clock;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < 22; i++) {
      final progress = (clock.value + i * 0.137) % 1;
      final x =
          ((i * 0.197 + math.sin(progress * 5 + i) * 0.025) % 1) * size.width;
      final y = (1 - progress) * size.height;
      paint.color = CrusadeTheme.brass.withValues(
        alpha: math.sin(progress * math.pi) * 0.35,
      );
      canvas.drawCircle(Offset(x, y), i.isEven ? 1 : 1.7, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmberPainter oldDelegate) =>
      oldDelegate.clock != clock;
}
