import 'package:material_ui/material_ui.dart';

import '../services/kullanici_servisi.dart';
import '../services/raf_servisi.dart';
import '../services/tema_servisi.dart';
import '../theme/uygulama_temasi.dart';
import 'giris_ekrani.dart';

/// Profil / Ayarlar: kullanıcı bilgileri, okuma istatistikleri,
/// aylık hedef göstergesi, koyu tema ve çıkış.
class ProfilEkrani extends StatelessWidget {
  const ProfilEkrani({super.key});

  Future<void> _cikisYap(BuildContext context) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış yap'),
        content: const Text('Hesabından çıkmak istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
    if (onay != true) return;

    await KullaniciServisi.cikisYap();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const GirisEkrani()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kullanici = KullaniciServisi.aktif;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: UygulamaTemasi.altin,
                child: Text(
                  kullanici?.basHarfler ?? '?',
                  style: const TextStyle(
                    color: UygulamaTemasi.derinLacivert,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(kullanici?.adSoyad ?? 'Misafir'),
              subtitle: Text(kullanici == null
                  ? ''
                  : '${kullanici.eposta}\nHedef: ${kullanici.hedefEtiketi}'),
              isThreeLine: kullanici != null,
            ),
          ),
          // Raf değiştikçe sayılar ve hedef göstergesi kendiliğinden güncellenir.
          ListenableBuilder(
            listenable: RafServisi.ornek,
            builder: (context, _) {
              final raf = RafServisi.ornek;
              final int hedef = kullanici?.aylikHedef ?? 1;
              final int buAy = raf.buAyOkunanSayisi;
              final double oran = (buAy / hedef).clamp(0.0, 1.0);
              return Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          _Sayac(
                              ikon: Icons.check_circle_outline,
                              deger: raf.okunanKitapSayisi,
                              etiket: 'Toplam okunan',
                              tema: tema),
                          _Sayac(
                              ikon: Icons.shelves,
                              deger: raf.kayitlar.length,
                              etiket: 'Raftaki kitap',
                              tema: tema),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.flag_outlined,
                                  color: tema.colorScheme.secondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text('Bu ayki hedefim',
                                    style: tema.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold)),
                              ),
                              Text('$buAy / $hedef kitap',
                                  style: tema.textTheme.titleSmall),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: oran,
                              minHeight: 10,
                              color: UygulamaTemasi.altin,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            buAy >= hedef
                                ? 'Tebrikler, bu ayki hedefine ulaştın! 🎉'
                                : 'Hedefine ulaşmak için ${hedef - buAy} kitap daha.',
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Card(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: TemaServisi.temaModu,
              builder: (context, mod, _) {
                return SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Koyu tema'),
                  value: mod == ThemeMode.dark,
                  onChanged: TemaServisi.degistir,
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _cikisYap(context),
            icon: const Icon(Icons.logout),
            label: const Text('Çıkış Yap'),
            style: OutlinedButton.styleFrom(
              foregroundColor: tema.colorScheme.error,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Geliştiren: Anıl Üre · 25370601023\nMobil Uygulama Geliştirme Projesi',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Sayac extends StatelessWidget {
  final IconData ikon;
  final int deger;
  final String etiket;
  final ThemeData tema;

  const _Sayac(
      {required this.ikon,
      required this.deger,
      required this.etiket,
      required this.tema});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(ikon, color: tema.colorScheme.secondary),
          const SizedBox(height: 4),
          Text('$deger',
              style: tema.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(etiket, style: tema.textTheme.bodySmall),
        ],
      ),
    );
  }
}
