import 'package:material_ui/material_ui.dart';

import 'screens/ana_sayfa.dart';
import 'screens/giris_ekrani.dart';
import 'services/kullanici_servisi.dart';
import 'services/raf_servisi.dart';
import 'services/tema_servisi.dart';
import 'theme/uygulama_temasi.dart';

Future<void> main() async {
  // SharedPreferences'ı runApp'ten önce kullanabilmek için gerekli.
  WidgetsFlutterBinding.ensureInitialized();
  await TemaServisi.yukle();
  await RafServisi.ornek.yukle();
  await KullaniciServisi.yukle();
  runApp(const OkumaRafimApp());
}

class OkumaRafimApp extends StatelessWidget {
  const OkumaRafimApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema modu değişince (açık/koyu) MaterialApp yeniden çizilir.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: TemaServisi.temaModu,
      builder: (context, mod, _) {
        return MaterialApp(
          title: 'Okuma Rafım',
          debugShowCheckedModeBanner: false,
          theme: UygulamaTemasi.acik,
          darkTheme: UygulamaTemasi.koyu,
          themeMode: mod,
          // Daha önce kayıt olunmuşsa doğrudan ana sayfa açılır.
          home: KullaniciServisi.aktif == null
              ? const GirisEkrani()
              : const AnaSayfa(),
        );
      },
    );
  }
}
