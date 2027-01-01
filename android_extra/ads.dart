import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// إعلانات AdMob (أندرويد فقط). لا يوجد شراء أو اشتراك في التطبيق.
class Ads {
  static const dataText =
      'لا يطلب التطبيق إنشاء حساب ولا يجمع بياناتك بنفسه. يعرض إعلانات من Google AdMob، '
      'وقد تجمع Google معرّف الإعلانات وعنوان IP (ومنه الموقع التقريبي) والتفاعل مع الإعلانات وبيانات التشخيص.';
  static const childrenText = 'التطبيق غير موجّه للأطفال دون 13 سنة، والإعلانات مقيّدة بالتصنيف العام G.';

  // إعلانات اختبار من Google ما لم يُبنَ بـ --dart-define=REAL_ADS=true
  static const _real = bool.fromEnvironment('REAL_ADS');
  static const _bannerId = _real
      ? 'ca-app-pub-9282932024603879/5746070983'
      : 'ca-app-pub-3940256099942544/6300978111';
  static const _interstitialId = _real
      ? 'ca-app-pub-9282932024603879/9419867319'
      : 'ca-app-pub-3940256099942544/1033173712';

  static final ready = ValueNotifier<bool>(false);
  static InterstitialAd? _interstitial;
  static int _closed = 0;
  static DateTime _lastShown = DateTime.now();

  static Future<void> init() async {
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => _start()),
      (_) => _start(),
    );
  }

  static Future<void> _start() async {
    if (ready.value || !await ConsentInformation.instance.canRequestAds()) return;
    await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.g));
    await MobileAds.instance.initialize();
    ready.value = true;
    _load();
  }

  static void _load() {
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  /// إعلان بيني عند الرجوع من دعاء فقط: كل رابع مرة، وبفاصل 3 دقائق على الأقل.
  static void onDuaaClosed() {
    _closed++;
    final ad = _interstitial;
    if (ad == null ||
        _closed < 4 ||
        DateTime.now().difference(_lastShown) < const Duration(minutes: 3)) {
      return;
    }
    _closed = 0;
    _lastShown = DateTime.now();
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _load();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _load();
      },
    );
    ad.show();
  }

  static Widget banner() => const _Banner();

  static Widget privacyOptionsButton() => FutureBuilder(
        future: ConsentInformation.instance.getPrivacyOptionsRequirementStatus(),
        builder: (context, snapshot) =>
            snapshot.data == PrivacyOptionsRequirementStatus.required
                ? OutlinedButton(
                    onPressed: () => ConsentForm.showPrivacyOptionsForm((_) {}),
                    child: const Text('خيارات خصوصية الإعلانات'),
                  )
                : const SizedBox.shrink(),
      );
}

class _Banner extends StatefulWidget {
  const _Banner();

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    Ads.ready.addListener(_load);
    _load();
  }

  void _load() {
    if (!Ads.ready.value || _ad != null) return;
    _ad = BannerAd(
      adUnitId: Ads._bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    Ads.ready.removeListener(_load);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    // مسافة تحت الإعلان تفصله عن شريط التنقل لتجنّب النقر الخطأ.
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
