import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ads.dart';
import 'app_state.dart';
import 'models/duaa_model.dart';
import 'ornament.dart';
import 'screens/duaa_screen.dart';
import 'screens/share_card_screen.dart';

void openDuaa(BuildContext context, AppState state, DuaaModel duaa) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => DuaaScreen(state: state, duaa: duaa),
  )).then((_) => Ads.onDuaaClosed());
}

void openShare(BuildContext context, DuaaModel duaa) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => ShareCardScreen(duaa: duaa),
  ));
}

/// صف مختصر: بداية الدعاء ومصدره، والضغط يفتح الدعاء كاملاً.
class DuaaTile extends StatelessWidget {
  const DuaaTile({super.key, required this.state, required this.duaa});

  final AppState state;
  final DuaaModel duaa;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minVerticalPadding: 16,
        leading: const StarBadge(size: 28),
        onTap: () => openDuaa(context, state, duaa),
        title: Text(
          duaa.text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontFamily: duaa.fontFamily,
              fontSize: duaa.category == DuaaCategory.quran ? 21 : 17,
              height: 1.8),
        ),
        subtitle: Text(duaa.source),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

/// زخرفة نجمة ثمانية في الزوايا.
class OrnamentPainter extends CustomPainter {
  const OrnamentPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final radius = size.shortestSide * 0.3;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final center in [Offset.zero, Offset(size.width, size.height)]) {
      for (final scale in [1.0, 0.72, 0.46]) {
        for (final turn in [0.0, math.pi / 4]) {
          final path = Path();
          for (var i = 0; i < 4; i++) {
            final angle = turn + i * math.pi / 2;
            final point = center + Offset(math.cos(angle), math.sin(angle)) * (radius * scale);
            i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
          }
          canvas.drawPath(path..close(), paint);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OrnamentPainter oldDelegate) => oldDelegate.color != color;
}
