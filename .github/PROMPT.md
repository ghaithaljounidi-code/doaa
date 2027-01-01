# build.yml
بناء يدوي فقط (Android APK للتجربة، وفحص بناء iOS بلا توقيع). لا يوقّع ولا يرفع للمتاجر.
testflight.yml: رفع يدوي إلى TestFlight ويحتاج أسرار ASC الثلاثة.
- android-release.yml: يدوي، يبني AAB موقّعاً لـ Google Play (السرّان ATHAR_KEYSTORE_BASE64 و ATHAR_KEYSTORE_PASSWORD).
