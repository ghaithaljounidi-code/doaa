import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// مسار نجمة ثمانية (خاتم).
Path starPath(Offset center, double radius, [double inner = 0.54]) {
  final path = Path();
  for (var i = 0; i < 16; i++) {
    final r = i.isEven ? radius : radius * inner;
    final a = i * math.pi / 8;
    final p = center + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// شبكة هندسية خفيفة خلف الشاشات.
class _LatticePainter extends CustomPainter {
  const _LatticePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 64.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width + step; x += step) {
      for (var y = 0.0; y <= size.height + step; y += step) {
        final c = Offset(x, y);
        canvas.drawPath(starPath(c, 19, 0.72), paint);
        canvas.drawLine(c + const Offset(19, 0), c + const Offset(45, 0), paint);
        canvas.drawLine(c + const Offset(0, 19), c + const Offset(0, 45), paint);
        canvas.drawCircle(c + const Offset(32, 32), 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_LatticePainter oldDelegate) => oldDelegate.color != color;
}

/// خلفية مزخرفة لمحتوى الشاشة.
class PatternBackground extends StatelessWidget {
  const PatternBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      painter: _LatticePainter(AppColors.gold.withValues(alpha: dark ? 0.08 : 0.13)),
      child: child,
    );
  }
}

/// إطار إسلامي: زوايا مقعرة وخطان ذهبيان.
class IslamicBorder extends OutlinedBorder {
  const IslamicBorder({super.side = const BorderSide(color: AppColors.gold), this.corner = 16});

  final double corner;

  Path _path(Rect r, double c) {
    final radius = Radius.circular(c);
    return Path()
      ..moveTo(r.left + c, r.top)
      ..lineTo(r.right - c, r.top)
      ..arcToPoint(Offset(r.right, r.top + c), radius: radius, clockwise: false)
      ..lineTo(r.right, r.bottom - c)
      ..arcToPoint(Offset(r.right - c, r.bottom), radius: radius, clockwise: false)
      ..lineTo(r.left + c, r.bottom)
      ..arcToPoint(Offset(r.left, r.bottom - c), radius: radius, clockwise: false)
      ..lineTo(r.left, r.top + c)
      ..arcToPoint(Offset(r.left + c, r.top), radius: radius, clockwise: false)
      ..close();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect, corner);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width), corner);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final paint = side.toPaint();
    canvas.drawPath(_path(rect.deflate(side.width / 2), corner), paint);
    canvas.drawPath(
      _path(rect.deflate(5), corner - 3),
      paint
        ..strokeWidth = 0.6
        ..color = side.color.withValues(alpha: side.color.a * 0.7),
    );
  }

  @override
  IslamicBorder copyWith({BorderSide? side}) =>
      IslamicBorder(side: side ?? this.side, corner: corner);

  @override
  ShapeBorder scale(double t) => IslamicBorder(side: side.scale(t), corner: corner * t);
}

/// إطار على شكل محراب (قوس مدبب).
class ArchBorder extends OutlinedBorder {
  const ArchBorder({super.side = const BorderSide(color: AppColors.gold)});

  Path _path(Rect r) {
    final shoulder = r.top + r.height * 0.34;
    final base = Radius.circular(r.height * 0.08);
    return Path()
      ..moveTo(r.left, shoulder)
      ..cubicTo(r.left, r.top + r.height * 0.1, r.center.dx - r.width * 0.18,
          r.top + r.height * 0.11, r.center.dx, r.top)
      ..cubicTo(r.center.dx + r.width * 0.18, r.top + r.height * 0.11, r.right,
          r.top + r.height * 0.1, r.right, shoulder)
      ..lineTo(r.right, r.bottom - base.y)
      ..arcToPoint(Offset(r.right - base.x, r.bottom), radius: base)
      ..lineTo(r.left + base.x, r.bottom)
      ..arcToPoint(Offset(r.left, r.bottom - base.y), radius: base)
      ..close();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect.deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final paint = side.toPaint();
    canvas.drawPath(_path(rect.deflate(side.width / 2)), paint);
    canvas.drawPath(_path(rect.deflate(4)), paint..strokeWidth = 0.6);
  }

  @override
  ArchBorder copyWith({BorderSide? side}) => ArchBorder(side: side ?? this.side);

  @override
  ShapeBorder scale(double t) => ArchBorder(side: side.scale(t));
}

/// فاصل: خطان ذهبيان بينهما نجمة.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(child: Divider(color: AppColors.gold, thickness: 1));
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [line, SizedBox(width: 8), StarBadge(size: 18), SizedBox(width: 8), line]),
    );
  }
}

/// نجمة ثمانية صغيرة، ويمكن وضع أيقونة داخلها.
class StarBadge extends StatelessWidget {
  const StarBadge({super.key, this.size = 40, this.child});

  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _StarPainter(AppColors.gold),
      child: SizedBox.square(dimension: size, child: Center(child: child)),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(starPath(center, radius, 0.76), paint);
    if (radius < 20) canvas.drawCircle(center, radius * 0.22, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.color != color;
}

/// عنوان الشاشة بين نجمتين مع فاصل.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(title,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
        const OrnamentDivider(),
      ],
    );
  }
}
