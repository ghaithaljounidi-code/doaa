import 'package:flutter/material.dart';

/// الإعلانات: هذه نسخة فارغة (بلا إعلانات) تُستعمل في آيفون.
/// بناء أندرويد يستبدلها بالملف android_extra/ads.dart.
class Ads {
  static const dataText =
      'التطبيق لا يجمع أي بيانات شخصية، ولا يطلب إنشاء حساب، ولا يحتوي إعلانات أو أدوات تتبّع أو تحليلات.';
  static const childrenText = 'لا نجمع أي بيانات من أي مستخدم، ومنهم الأطفال.';

  static Future<void> init() async {}
  static Widget banner() => const SizedBox.shrink();
  static Widget privacyOptionsButton() => const SizedBox.shrink();
  static void onDuaaClosed() {}
}
