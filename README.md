# Okuma Rafım 📚

Kitap keşfetme ve okuma takibi için Flutter ile geliştirilmiş bir Android uygulaması.
**Mobil Uygulama Geliştirme** dersi proje ödevi – Anıl Üre (25370601023).

## Özellikler
- **Giriş / Kayıt:** Form doğrulama (ad soyad, e-posta biçimi, en az 8 karakterli parola), okuma hedefi seçimi, koşulları kabul, SnackBar geri bildirimi
- **Keşfet:** İnternetten çekilen kitap listesi, başlık/yazar araması (Türkçe karakterlere duyarsız), tür filtresi, yükleniyor ve hata durumları
- **Kitap Detay:** Kapak, başlık, yazar, tür, sayfa sayısı, açıklama ve "Rafıma Ekle"
- **Rafım:** Okuma durumu (Okunacak / Okunuyor / Okundu), sayfa ilerlemesi, boş raf ekranı
- **Profil:** Kullanıcı bilgileri, okunan kitap sayısı, aylık hedef göstergesi, koyu tema, çıkış
- Raf, okuma durumları, oturum ve tema tercihi **SharedPreferences** ile kalıcı olarak saklanır

## Kullanılan teknolojiler
| Paket | Kullanım amacı |
|---|---|
| `http` | Kitap listesini REST (GET) ile çekmek |
| `shared_preferences` | Raf, tema ve oturum bilgisini telefonda saklamak |
| `google_fonts` | Merriweather ve Nunito yazı tipleri |
| `material_ui` | Material bileşenleri |
| `flutter_launcher_icons` | Uygulama ikonu (geliştirme bağımlılığı) |

Kitap verisi: [okuma-rafim-veri/kitaplar.json](https://github.com/anil-ure/okuma-rafim-veri)

## Klasör yapısı
```
lib/
├── models/     Kitap, RafKaydi, Kullanici
├── services/   KitapServisi, RafServisi, KullaniciServisi, TemaServisi
├── screens/    Giriş, Ana sayfa, Keşfet, Kitap Detay, Rafım, Profil
├── widgets/    Kitap kartı, kitap kapağı, raf kartı, boş durum
├── theme/      Gece Mavisi & Altın teması
└── main.dart
```

## Çalıştırma
```bash
flutter pub get
flutter run                  # emülatör veya cihazda çalıştırır
flutter test                 # birim ve widget testleri
flutter build apk --release  # release APK oluşturur
```
