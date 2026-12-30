import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models/duaa_model.dart';
import '../ornament.dart';
import '../widgets.dart';

/// الدعاء كاملاً مع العدّاد والمفضلة والنسخ والمشاركة.
class DuaaScreen extends StatelessWidget {
  const DuaaScreen({super.key, required this.state, required this.duaa});

  final AppState state;
  final DuaaModel duaa;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final favorite = state.isFavorite(duaa.id);
        final count = state.countOf(duaa.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(duaa.category.label),
            actions: [
              IconButton(
                tooltip: 'نسخ',
                icon: const Icon(Icons.copy_rounded),
                onPressed: () async {
                  await Clipboard.setData(
                      ClipboardData(text: '${duaa.text}\n\n${duaa.source}'));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('تم النسخ')));
                },
              ),
              IconButton(
                tooltip: 'المفضلة',
                icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                onPressed: () => state.toggleFavorite(duaa.id),
              ),
            ],
          ),
          body: PatternBackground(child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                        child: Column(
                      children: [
                        Text(duaa.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge),
                        const OrnamentDivider(),
                        const SizedBox(height: 12),
                        Text(
                          duaa.text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: duaa.fontFamily,
                              fontSize: duaa.category == DuaaCategory.quran ? 28 : 22,
                              height: 2.1),
                        ),
                        const SizedBox(height: 12),
                        const OrnamentDivider(),
                        Text(duaa.source, textAlign: TextAlign.center),
                      ],
                    ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (!duaa.isPoetry) Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                state.increment(duaa.id);
                              },
                              child: Text('التكرار: $count', style: const TextStyle(fontSize: 20)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.outlined(
                            tooltip: 'تصفير العدّاد',
                            iconSize: 28,
                            onPressed: count == 0 ? null : () => state.resetCount(duaa.id),
                            icon: const Icon(Icons.restart_alt),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => openShare(context, duaa),
                          icon: const Icon(Icons.image_outlined),
                          label: const Text('مشاركة كصورة'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
        );
      },
    );
  }
}
