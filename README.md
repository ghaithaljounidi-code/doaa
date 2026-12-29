# أثر الدعاء

## التشغيل (مرة واحدة)
يحتاج Flutter 3.27 أو أحدث.

    python3 tool/setup.py
    flutter test
    flutter run

## الصلاحيات
يضيفها `tool/setup.py` إلى الملفات التي يولّدها Flutter:
- `ios/Runner/Info.plist`: `NSPhotoLibraryAddUsageDescription`.
- `AndroidManifest.xml`: `WRITE_EXTERNAL_STORAGE` (حتى Android 10) و `requestLegacyExternalStorage`.
المشاركة إلى واتساب وإنستغرام وفيسبوك تتم عبر قائمة النظام ولا تحتاج صلاحية.

## مصادر النصوص
- القرآن: حزمة quran-json 3.1.2 (رسم عثماني من quranenc.com)، رخصة CC BY-SA 4.0.
- الحديث والآثار: github.com/fawazahmed0/hadith-api
- الخط: المراعي وأميري، رخصة OFL.

راجع النصوص مع مختص قبل النشر.
دليل الرفع على المتجرين: store/STORE.md

## البناء من GitHub
Actions ← Build ← Run workflow، ثم اختر المنصة. ينتج APK للتجربة (موقّع بمفتاح التجربة، لا يصلح للرفع)، وiOS يُبنى بلا توقيع للتأكد فقط.
