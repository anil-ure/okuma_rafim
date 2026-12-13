import 'package:material_ui/material_ui.dart';

import '../models/kitap.dart';
import 'kitap_kapagi.dart';

/// Keşfet listesindeki tek bir kitap satırı.
class KitapKarti extends StatelessWidget {
  final Kitap kitap;
  final VoidCallback onTap;

  const KitapKarti({super.key, required this.kitap, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(tag: 'kapak-${kitap.id}', child: KitapKapagi(kitap: kitap)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kitap.baslik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(kitap.yazar, style: tema.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _Etiket(ikon: Icons.local_offer_outlined, metin: kitap.tur),
                        _Etiket(
                            ikon: Icons.description_outlined,
                            metin: '${kitap.sayfaSayisi} sayfa'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Etiket extends StatelessWidget {
  final IconData ikon;
  final String metin;

  const _Etiket({required this.ikon, required this.metin});

  @override
  Widget build(BuildContext context) {
    final renk = Theme.of(context).colorScheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 14, color: renk),
          const SizedBox(width: 4),
          Text(metin, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
