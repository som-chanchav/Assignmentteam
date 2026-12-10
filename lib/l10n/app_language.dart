import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'english_strings.dart';

abstract final class AppLanguage {
  static const _key = 'app.language';
  static final _locale = ValueNotifier(const Locale('km'));
  static ValueListenable<Locale> get locale => _locale;
  static Future<void> _pending = Future<void>.value();

  static Future<void> load() async {
    try {
      final code = await SharedPreferencesAsync().getString(_key);
      if (code == 'en') _locale.value = const Locale('en');
    } catch (error) {
      debugPrint('Could not load language preference: $error');
    }
  }

  static void select(String code) {
    if (code != 'km' && code != 'en') return;
    if (_locale.value.languageCode == code) return;
    _locale.value = Locale(code);
    _pending = _pending.then((_) async {
      try {
        await SharedPreferencesAsync().setString(_key, code);
      } catch (error) {
        debugPrint('Could not save language preference: $error');
      }
    });
  }
}

extension AppTranslations on BuildContext {
  bool get isEnglish => Localizations.localeOf(this).languageCode == 'en';

  String translate(String text) {
    if (!isEnglish) return text;
    final translation = englishStrings[text];
    if (translation != null) return translation;

    if (text.startsWith('ថ្លៃឈ្នួលផ្ទះ (') && text.endsWith(' ខែ)')) {
      final months = text.substring(
        'ថ្លៃឈ្នួលផ្ទះ ('.length,
        text.length - ' ខែ)'.length,
      );
      return 'Rent ($months mo.)';
    }
    const paymentErrorPrefix = '❌ មានបញ្ហាក្នុងការទូទាត់: ';
    if (text.startsWith(paymentErrorPrefix)) {
      return 'Payment error: ${text.substring(paymentErrorPrefix.length)}';
    }
    for (final (khmer, english) in const [
      ('/ខែ', '/mo.'),
      (' ខែ', ' mo.'),
      (' គ្រែ', ' bed(s)'),
      (' បន្ទប់គេង', ' bedroom(s)'),
      (' បន្ទប់ទឹក', ' bathroom(s)'),
      (' បន្ទប់', ' room(s)'),
    ]) {
      if (text.endsWith(khmer) &&
          RegExp(
            r'\d$',
          ).hasMatch(text.substring(0, text.length - khmer.length))) {
        return text.substring(0, text.length - khmer.length) + english;
      }
    }
    return text;
  }
}

class LocalizedText extends StatelessWidget {
  const LocalizedText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.overflow,
    this.maxLines,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      context.translate(data),
      style: style,
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLines,
    );
  }
}
