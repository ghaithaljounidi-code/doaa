import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum DuaaCategory {
  quran('أدعية القرآن', Icons.menu_book_rounded),
  prophet('أدعية السنة', Icons.mosque_rounded),
  companions('أدعية الصحابة', Icons.history_edu_rounded),
  forgotten('أدعية مهجورة', Icons.auto_awesome_rounded),
  praise('في مدح النبي ﷺ', Icons.format_quote_rounded);

  const DuaaCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

class DuaaModel {
  const DuaaModel({
    required this.id,
    required this.category,
    required this.title,
    required this.text,
    required this.source,
  });

  final String id;
  final DuaaCategory category;
  final String title;
  final String text;
  final String source;

  bool get isPoetry => category == DuaaCategory.praise;

  /// الرسم العثماني يحتاج خط أميري؛ خط المراعي لا يحوي علاماته.
  String get fontFamily => category == DuaaCategory.quran ? 'Amiri' : 'Almarai';

  factory DuaaModel.fromJson(Map<String, dynamic> json) => DuaaModel(
        id: json['id'] as String,
        category: DuaaCategory.values.byName(json['category'] as String),
        title: json['title'] as String,
        text: json['text'] as String,
        source: json['source'] as String,
      );

  static Future<List<DuaaModel>> loadAll() async {
    try {
      final raw = await rootBundle.loadString('assets/duas.json');
      return (jsonDecode(raw) as List)
          .map((e) => DuaaModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (error) {
      debugPrint('تعذر تحميل duas.json: $error');
      return sampleDuas;
    }
  }

  bool matches(String query) {
    final q = normalizeArabic(query);
    if (q.isEmpty) return true;
    return normalizeArabic('$title $text $source').contains(q);
  }
}

/// يوحّد الكتابة حتى يطابق البحثُ الإملائي الرسمَ العثماني.
/// تُحذف الألفات والهمزات المفردة من الطرفين.
String normalizeArabic(String input) => input
    .replaceAll('و\u0670', '')
    .replaceAll(RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '')
    .replaceAll(RegExp('[اأإآٱء]'), '')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// تُستخدم فقط إن تعذرت قراءة ملف الأدعية.
const List<DuaaModel> sampleDuas = [
  DuaaModel(
    id: 'sample_quran',
    category: DuaaCategory.quran,
    title: 'خير الدنيا والآخرة',
    text: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    source: 'سورة البقرة: 201',
  ),
  DuaaModel(
    id: 'sample_prophet',
    category: DuaaCategory.prophet,
    title: 'الهدى والتقى',
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
    source: 'صحيح مسلم (2721)',
  ),
  DuaaModel(
    id: 'sample_companions',
    category: DuaaCategory.companions,
    title: 'دعاء عمر بن الخطاب رضي الله عنه',
    text: 'اللَّهُمَّ ارْزُقْنِي شَهَادَةً فِي سَبِيلِكَ، وَاجْعَلْ مَوْتِي فِي بَلَدِ رَسُولِكَ',
    source: 'صحيح البخاري (1890)',
  ),
];
