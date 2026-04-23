import 'package:google_mobile_ads/google_mobile_ads.dart';

class ConsentManager {
  bool _canRequestAds = false;
  bool get canRequestAds => _canRequestAds;

  Future<void> initialize() async {
    final params = ConsentRequestParameters();

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        if (await ConsentInformation.instance.isConsentFormAvailable()) {
          _loadConsentForm();
        } else {
          _canRequestAds = true;
        }
      },
      (error) {
        // On error, allow ads (graceful degradation)
        _canRequestAds = true;
      },
    );
  }

  void _loadConsentForm() {
    ConsentForm.loadConsentForm(
      (form) async {
        final status = await ConsentInformation.instance.getConsentStatus();
        if (status == ConsentStatus.required) {
          form.show((formError) {
            _canRequestAds = true;
          });
        } else {
          _canRequestAds = true;
        }
      },
      (error) {
        _canRequestAds = true;
      },
    );
  }

  void reset() {
    ConsentInformation.instance.reset();
    _canRequestAds = false;
  }
}
