import 'dart:convert';
import 'dart:io';

import 'package:athar_alduaa/models/duaa_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final duas = (jsonDecode(File('assets/duas.json').readAsStringSync()) as List)
      .map((e) => DuaaModel.fromJson(e as Map<String, dynamic>))
      .toList();

  test('كل دعاء له نص ومصدر ومعرّف فريد', () {
    expect(duas.map((d) => d.id).toSet().length, duas.length);
    expect(duas.every((d) => d.text.isNotEmpty && d.source.isNotEmpty), isTrue);
  });

  test('البحث الإملائي يطابق الرسم العثماني', () {
    for (final query in ['ربنا آتنا', 'الظالمين', 'مقيم الصلاة', 'لا إله إلا أنت']) {
      expect(duas.any((d) => d.matches(query)), isTrue, reason: query);
    }
  });
}
