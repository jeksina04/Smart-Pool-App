import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class MiscService {
  static const MethodChannel _messagingChannel =
      MethodChannel('com.smartpool/messaging');

  void getFullScreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  }

  void revertFullScreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);
  }

  Future<PackageInfo> getPackageInfo() async {
    return await PackageInfo.fromPlatform();
  }

  void shareApp(String text) {
    Share.share(text);
  }

  void rateApp() async {
    final InAppReview inAppReview = InAppReview.instance;

    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    }
  }

  /*By default, Android opens up a browser when handling URLs.
  You can pass forceWebView: true parameter to tell the plugin to open a WebView instead.
  On iOS, the default behavior is to open all web URLs within the app.
  Everything else is redirected to the app handler.*/
  void openBrowser(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not open the browser.';
    }
  }

  openMail(String to, {String subject = "", String body = ""}) async {
    final mailUri = Uri.parse("mailto:$to?subject=$subject&body=$body");
    if (!await launchUrl(mailUri, mode: LaunchMode.externalApplication)) {
      throw 'Could not open the mail client.';
    }
  }

  static String sanitizePhoneNumber(String number) {
    final trimmed = number.trim();
    if (trimmed.isEmpty) return '';
    final withoutScheme = trimmed
        .replaceFirst(RegExp(r'^(tel:|smsto:|sms:)', caseSensitive: false), '')
        .trim();
    final beforeExtension =
        withoutScheme.split(RegExp(r'(ext\.?|x|,|;|#)', caseSensitive: false)).first.trim();
    final hasLeadingPlus = beforeExtension.startsWith('+');
    final digitsOnly = beforeExtension.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return '';
    return hasLeadingPlus ? '+$digitsOnly' : digitsOnly;
  }

  openPhoneDial(String number) async {
    final sanitized = sanitizePhoneNumber(number);
    final target = sanitized.isNotEmpty ? sanitized : number.trim();
    final phoneUri = Uri.parse("tel:$target");
    if (!await launchUrl(phoneUri, mode: LaunchMode.externalApplication)) {
      throw 'Could not open the phone dial';
    }
  }

  Future<bool> openSms(String number) async {
    final target = sanitizePhoneNumber(number);
    if (target.isEmpty) return false;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final opened = await _messagingChannel.invokeMethod<bool>(
          'openSms',
          <String, dynamic>{'phone': target},
        );
        if (opened == true) return true;
      } catch (_) {}
    }

    for (final uri in <Uri>[
      Uri(scheme: 'sms', path: target),
      Uri.parse('sms:$target'),
      Uri.parse('smsto:$target'),
    ]) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }
}
