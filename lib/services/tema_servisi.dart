import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Açık/koyu tema tercihini tutar ve SharedPreferences ile saklar.
class TemaServisi {
  static const String _anahtar = 'koyu_tema';

  static final ValueNotifier<ThemeMode> temaModu =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  /// Uygulama açılırken kayıtlı tercihi okur.
  static Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final bool koyuMu = prefs.getBool(_anahtar) ?? false;
    temaModu.value = koyuMu ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> degistir(bool koyuMu) async {
    temaModu.value = koyuMu ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_anahtar, koyuMu);
  }
}
