import 'package:material_ui/material_ui.dart';

import '../models/kullanici.dart';
import '../services/kullanici_servisi.dart';
import '../theme/uygulama_temasi.dart';
import 'ana_sayfa.dart';

/// Giriş / Kayıt ekranı: Form, TextFormField doğrulayıcıları,
/// okuma hedefi (Dropdown), koşulları kabul (Checkbox) ve SnackBar.
class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _adKontrolu = TextEditingController();
  final _epostaKontrolu = TextEditingController();
  final _parolaKontrolu = TextEditingController();

  int? _aylikHedef;
  bool _kosullarKabul = false;
  bool _kosulHatasi = false;
  bool _parolaGizli = true;

  static final RegExp _epostaKalibi =
      RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  void dispose() {
    _adKontrolu.dispose();
    _epostaKontrolu.dispose();
    _parolaKontrolu.dispose();
    super.dispose();
  }

  // ---------- Doğrulayıcılar (validator) ----------
  String? _adDogrula(String? deger) {
    final ad = deger?.trim() ?? '';
    if (ad.isEmpty) return 'Ad soyad boş bırakılamaz.';
    if (ad.split(RegExp(r'\s+')).length < 2) {
      return 'Lütfen adını ve soyadını birlikte yaz.';
    }
    return null;
  }

  String? _epostaDogrula(String? deger) {
    final eposta = deger?.trim() ?? '';
    if (eposta.isEmpty) return 'E-posta boş bırakılamaz.';
    if (!_epostaKalibi.hasMatch(eposta)) {
      return 'Geçerli bir e-posta gir (ör. ad@ornek.com).';
    }
    return null;
  }

  String? _parolaDogrula(String? deger) {
    final parola = deger ?? '';
    if (parola.isEmpty) return 'Parola boş bırakılamaz.';
    if (parola.length < 8) return 'Parola en az 8 karakter olmalı.';
    if (!parola.contains(RegExp(r'[0-9]'))) {
      return 'Parola en az bir rakam içermeli.';
    }
    return null;
  }

  Future<void> _gonder() async {
    final formGecerli = _formAnahtari.currentState!.validate();
    setState(() => _kosulHatasi = !_kosullarKabul);

    final mesajci = ScaffoldMessenger.of(context);
    if (!formGecerli || !_kosullarKabul) {
      mesajci
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(!formGecerli
              ? 'Lütfen işaretli alanları düzelt.'
              : 'Devam etmek için koşulları kabul etmelisin.'),
        ));
      return;
    }

    final kullanici = Kullanici(
      adSoyad: _adKontrolu.text.trim(),
      eposta: _epostaKontrolu.text.trim(),
      aylikHedef: _aylikHedef!,
    );
    await KullaniciServisi.kaydet(kullanici);
    if (!mounted) return;

    mesajci.showSnackBar(SnackBar(
      content: Text('Hoş geldin, ${kullanici.adSoyad}! Kaydın tamamlandı.'),
    ));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AnaSayfa()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formAnahtari,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: UygulamaTemasi.geceMavisi,
                      child: Icon(Icons.auto_stories,
                          size: 40, color: UygulamaTemasi.altin),
                    ),
                    const SizedBox(height: 16),
                    Text('Okuma Rafım',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Rafını oluşturmak için kayıt ol',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodyMedium),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _adKontrolu,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Ad Soyad',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: _adDogrula,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _epostaKontrolu,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'E-posta',
                        prefixIcon: Icon(Icons.mail_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: _epostaDogrula,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _parolaKontrolu,
                      obscureText: _parolaGizli,
                      decoration: InputDecoration(
                        labelText: 'Parola',
                        helperText: 'En az 8 karakter ve bir rakam',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          tooltip: _parolaGizli ? 'Parolayı göster' : 'Parolayı gizle',
                          icon: Icon(_parolaGizli
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _parolaGizli = !_parolaGizli),
                        ),
                      ),
                      validator: _parolaDogrula,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      initialValue: _aylikHedef,
                      decoration: const InputDecoration(
                        labelText: 'Okuma hedefi',
                        prefixIcon: Icon(Icons.flag_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('Ayda 1 kitap')),
                        DropdownMenuItem(value: 2, child: Text('Ayda 2 kitap')),
                        DropdownMenuItem(value: 4, child: Text('Ayda 4+ kitap')),
                      ],
                      onChanged: (deger) => setState(() => _aylikHedef = deger),
                      validator: (deger) =>
                          deger == null ? 'Lütfen bir okuma hedefi seç.' : null,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Checkbox(
                          value: _kosullarKabul,
                          onChanged: (deger) => setState(() {
                            _kosullarKabul = deger ?? false;
                            if (_kosullarKabul) _kosulHatasi = false;
                          }),
                        ),
                        const Expanded(
                          child: Text('Kullanım koşullarını okudum ve kabul ediyorum.'),
                        ),
                      ],
                    ),
                    if (_kosulHatasi)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text('Koşulları kabul etmen gerekiyor.',
                            style: TextStyle(
                                color: tema.colorScheme.error, fontSize: 12)),
                      ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _gonder,
                      icon: const Icon(Icons.login),
                      label: const Text('Kayıt Ol ve Başla'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
