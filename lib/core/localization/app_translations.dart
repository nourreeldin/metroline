import 'package:get/get.dart';
import 'package:metroline/core/localization/en_us.dart';
import 'package:metroline/core/localization/ar_eg.dart';

/// GetX translations registry for English and Arabic.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': enUS,
        'ar_EG': arEG,
      };
}
