import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// Global Language State & Local Persistence
// ---------------------------------------------------------------------------

const String _defaultLanguagePrefKey = 'horof_default_language_is_bangla';

/// Active session language (`true` = Bangla, `false` = English).
final ValueNotifier<bool> appLanguageBangla = ValueNotifier<bool>(true);

/// Saved default launch language (`true` = Bangla, `false` = English).
final ValueNotifier<bool> defaultLanguageBangla = ValueNotifier<bool>(true);

/// Loads the user's saved default language before building the first frame.
Future<void> loadDefaultAppLanguage() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final isBangla = prefs.getBool(_defaultLanguagePrefKey) ?? true;
    defaultLanguageBangla.value = isBangla;
    appLanguageBangla.value = isBangla;
  } catch (_) {}
}

/// Persists the default launch language locally and updates the active session.
Future<void> setDefaultAppLanguage({required bool isBangla}) async {
  defaultLanguageBangla.value = isBangla;
  appLanguageBangla.value = isBangla;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_defaultLanguagePrefKey, isBangla);
  } catch (_) {}
}
