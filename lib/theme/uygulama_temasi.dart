import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Gece Mavisi & Altın" renk paleti ve yazı tipleri.
class UygulamaTemasi {
  static const Color geceMavisi = Color(0xFF13214A);
  static const Color derinLacivert = Color(0xFF0B1430);
  static const Color altin = Color(0xFFD4A537);
  static const Color krem = Color(0xFFF8F4EA);

  static ThemeData get acik => _olustur(Brightness.light);
  static ThemeData get koyu => _olustur(Brightness.dark);

  static ThemeData _olustur(Brightness parlaklik) {
    final bool koyuMu = parlaklik == Brightness.dark;

    final ColorScheme renkler = ColorScheme.fromSeed(
      seedColor: geceMavisi,
      brightness: parlaklik,
      primary: koyuMu ? altin : geceMavisi,
      secondary: altin,
      surface: koyuMu ? derinLacivert : krem,
    );

    // Gövde yazıları Nunito, başlıklar Merriweather.
    final TextTheme yazilar = GoogleFonts.nunitoTextTheme(
      koyuMu ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: renkler,
      scaffoldBackgroundColor: renkler.surface,
      textTheme: yazilar,
      appBarTheme: AppBarTheme(
        backgroundColor: geceMavisi,
        foregroundColor: krem,
        centerTitle: true,
        titleTextStyle: GoogleFonts.merriweather(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: altin,
        ),
      ),
      cardTheme: CardThemeData(
        color: koyuMu ? geceMavisi : Colors.white,
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: geceMavisi,
        selectedItemColor: altin,
        unselectedItemColor: krem.withValues(alpha: 0.6),
        type: BottomNavigationBarType.fixed,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: altin,
          foregroundColor: derinLacivert,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
