# tool
setup.py يولّد ios وandroid ويضيف الصلاحيات وملف الخصوصية والأيقونات. ios_extra فيه PrivacyInfo.xcprivacy.

- أضيف NSPhotoLibraryUsageDescription (أبل رفضت البناء 3 بالخطأ 90683 بدونه).

- `.github/workflows/screenshots.yml` (2026-12-30): لقطات المتجر من محاكي آيفون إلى design/screenshots عبر --dart-define=SCENE.
- setup.py يضيف توقيع أندرويد من متغيرات البيئة ATHAR_KEYSTORE_PATH/PASSWORD.
- 2027-01-01: نسخة أندرويد فيها إعلانات AdMob (android_extra/ads.dart يستبدل lib/ads.dart وقت البناء، آيفون بلا إعلانات). إعلانات اختبار ما لم يُمرَّر --dart-define=REAL_ADS=true.
