import 'package:material_ui/material_ui.dart';

import '../models/kitap.dart';
import '../models/raf_kaydi.dart';
import '../services/raf_servisi.dart';
import 'kitap_kapagi.dart';

/// Rafım ekranındaki tek bir kitap: okuma durumu ve sayfa ilerlemesi.
class RafKitapKarti extends StatefulWidget {
  final Kitap kitap;
  final RafKaydi kayit;

  const RafKitapKarti({super.key, required this.kitap, required this.kayit});

  @override
  State<RafKitapKarti> createState() => _RafKitapKartiState();
}

class _RafKitapKartiState extends State<RafKitapKarti> {
  final RafServisi _raf = RafServisi.ornek;

  // Kaydırıcı sürüklenirken gösterilen geçici değer.
  late double _sayfa = widget.kayit.okunanSayfa.toDouble();

  @override
  void didUpdateWidget(covariant RafKitapKarti eski) {
    super.didUpdateWidget(eski);
    _sayfa = widget.kayit.okunanSayfa.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kitap = widget.kitap;
    final kayit = widget.kayit;
    final int toplam = kitap.sayfaSayisi;
    final double oran = toplam == 0 ? 0 : _sayfa / toplam;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KitapKapagi(kitap: kitap, genislik: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kitap.baslik,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text(kitap.yazar, style: tema.textTheme.bodyMedium),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Raftan çıkar',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _raf.cikar(kitap.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: OkumaDurumu.values.map((durum) {
                return ChoiceChip(
                  label: Text(durum.etiket),
                  selected: kayit.durum == durum,
                  onSelected: (_) {
                    _raf.durumGuncelle(kitap.id, durum, toplam);
                    setState(() {
                      _sayfa = kayit.okunanSayfa.toDouble();
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: oran.clamp(0.0, 1.0),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('%${(oran * 100).round()}',
                    style: tema.textTheme.labelLarge),
              ],
            ),
            Slider(
              value: _sayfa.clamp(0, toplam.toDouble()),
              min: 0,
              max: toplam.toDouble(),
              label: '${_sayfa.round()}',
              onChanged: (deger) => setState(() => _sayfa = deger),
              onChangeEnd: (deger) =>
                  _raf.sayfaGuncelle(kitap.id, deger.round(), toplam),
            ),
            Text('${_sayfa.round()} / $toplam sayfa okundu',
                style: tema.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
