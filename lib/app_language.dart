import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _defaultLanguagePrefKey = 'horof_default_language_is_bangla';

final ValueNotifier<bool> appLanguageBangla = ValueNotifier<bool>(true);
final ValueNotifier<bool> defaultLanguageBangla = ValueNotifier<bool>(true);

Future<void> loadDefaultAppLanguage() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final isBangla = prefs.getBool(_defaultLanguagePrefKey) ?? true;
    defaultLanguageBangla.value = isBangla;
    appLanguageBangla.value = isBangla;
  } catch (_) {}
}

Future<void> setDefaultAppLanguage({required bool isBangla}) async {
  defaultLanguageBangla.value = isBangla;
  appLanguageBangla.value = isBangla;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_defaultLanguagePrefKey, isBangla);
  } catch (_) {}
}
