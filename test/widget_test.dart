import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:okuma_rafim/models/kitap.dart';
import 'package:okuma_rafim/models/kullanici.dart';
import 'package:okuma_rafim/screens/giris_ekrani.dart';
import 'package:okuma_rafim/widgets/bos_durum.dart';

void main() {
  group('Birim testleri', () {
    test('Kitap.fromJson JSON verisini modele doğru çevirir', () {
      final kitap = Kitap.fromJson({
        'id': 12,
        'baslik': 'Dune',
        'yazar': 'Frank Herbert',
        'tur': 'Bilim Kurgu',
        'sayfaSayisi': 710,
        'yil': 1965,
        'kapak': '',
        'aciklama': 'Çöl gezegeni Arrakis',
      });

      expect(kitap.id, 12);
      expect(kitap.baslik, 'Dune');
      expect(kitap.tur, 'Bilim Kurgu');
      expect(kitap.sayfaSayisi, 710);
      expect(kitap.kapakUrl, isEmpty);
    });

    test('Kullanıcının baş harfleri ve hedef etiketi doğru üretilir', () {
      const kullanici = Kullanici(
        adSoyad: 'Anıl Üre',
        eposta: 'anil@ornek.com',
        aylikHedef: 4,
      );

      expect(kullanici.basHarfler, 'AÜ');
      expect(kullanici.hedefEtiketi, 'Ayda 4+ kitap');
    });
  });

  group('Widget testleri', () {
    testWidgets('BosDurum başlığı, açıklamayı ve düğmeyi gösterir',
        (tester) async {
      var tiklandi = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BosDurum(
              ikon: Icons.shelves,
              baslik: 'Rafın henüz boş',
              aciklama: 'Keşfet sekmesinden kitap ekle.',
              eylem: ElevatedButton(
                onPressed: () => tiklandi = true,
                child: const Text('Tekrar dene'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Rafın henüz boş'), findsOneWidget);
      expect(find.text('Keşfet sekmesinden kitap ekle.'), findsOneWidget);

      await tester.tap(find.text('Tekrar dene'));
      expect(tiklandi, isTrue);
    });

    testWidgets('Kayıt formu boş gönderilince hata mesajları görünür',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GirisEkrani()));

      final dugme = find.text('Kayıt Ol ve Başla');
      await tester.ensureVisible(dugme);
      await tester.tap(dugme);
      await tester.pump();

      expect(find.text('Ad soyad boş bırakılamaz.'), findsOneWidget);
      expect(find.text('E-posta boş bırakılamaz.'), findsOneWidget);
      expect(find.text('Parola boş bırakılamaz.'), findsOneWidget);
      expect(find.text('Koşulları kabul etmen gerekiyor.'), findsOneWidget);
    });

    testWidgets('Hatalı e-posta ve kısa parola için açıklayıcı hata verilir',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GirisEkrani()));

      final alanlar = find.byType(TextFormField);
      await tester.enterText(alanlar.at(0), 'Anıl Üre');
      await tester.enterText(alanlar.at(1), 'anil@');
      await tester.enterText(alanlar.at(2), 'abc');

      final dugme = find.text('Kayıt Ol ve Başla');
      await tester.ensureVisible(dugme);
      await tester.tap(dugme);
      await tester.pump();

      expect(find.text('Geçerli bir e-posta gir (ör. ad@ornek.com).'),
          findsOneWidget);
      expect(find.text('Parola en az 8 karakter olmalı.'), findsOneWidget);
      expect(find.text('Ad soyad boş bırakılamaz.'), findsNothing);
    });
  });
}
