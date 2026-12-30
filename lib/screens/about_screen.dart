import 'package:flutter/material.dart';

import '../ornament.dart';

/// عن التطبيق وسياسة الخصوصية (شاشة أصلية بلا صفحات ويب).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const supportEmail = 'ghaithaljounidi@gmail.com';

  static const _sections = [
    ('جمع البيانات', 'التطبيق لا يجمع أي بيانات شخصية، ولا يطلب إنشاء حساب، ولا يحتوي إعلانات أو أدوات تتبّع أو تحليلات.'),
    ('ما يُحفظ على جهازك', 'المفضلة ووضع الإضاءة يُحفظان على جهازك فقط، ويُحذفان بحذف التطبيق (وقد تشملهما نسخ النظام الاحتياطية). عدّاد التكرار لا يُحفظ بعد إغلاق التطبيق.'),
    ('الصور', 'يُطلب إذن إضافة الصور فقط عند ضغطك على «حفظ». التطبيق لا يقرأ صورك.'),
    ('المشاركة', 'لا تُشارك البطاقة إلا حين تختار ذلك، ويخضع التطبيق الذي تختاره لسياسة خصوصيته.'),
    ('الأطفال', 'لا نجمع أي بيانات من أي مستخدم، ومنهم الأطفال.'),
    ('التواصل', supportEmail),
    ('المصادر', 'نص القرآن: quran-json (رسم quranenc.com) برخصة CC BY-SA 4.0.\nالحديث: البخاري ومسلم وأبو داود والترمذي.\nالخطوط: المراعي وأميري برخصة OFL.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عن التطبيق والخصوصية')),
      body: PatternBackground(child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (title, body) in _sections)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SelectableText(body, style: const TextStyle(fontSize: 15, height: 1.8)),
                  ],
                ),
              ),
            ),
          OutlinedButton(
            onPressed: () => showLicensePage(context: context, applicationName: 'أثر الدعاء'),
            child: const Text('تراخيص البرمجيات'),
          ),
        ],
      )),
    );
  }
}
