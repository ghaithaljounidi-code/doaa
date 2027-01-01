# tool
setup.py يولّد ios وandroid ويضيف الصلاحيات وملف الخصوصية والأيقونات. ios_extra فيه PrivacyInfo.xcprivacy.

- أضيف NSPhotoLibraryUsageDescription (أبل رفضت البناء 3 بالخطأ 90683 بدونه).

- `.github/workflows/screenshots.yml` (2026-12-30): لقطات المتجر من محاكي آيفون إلى design/screenshots عبر --dart-define=SCENE.
- setup.py يضيف توقيع أندرويد من متغيرات البيئة ATHAR_KEYSTORE_PATH/PASSWORD.
