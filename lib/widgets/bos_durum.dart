import 'package:material_ui/material_ui.dart';

/// Liste boşken, aramada sonuç yokken veya hata olduğunda
/// gösterilen bilgilendirme ekranı. İsteğe bağlı bir düğme alabilir.
class BosDurum extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String aciklama;
  final Widget? eylem;

  const BosDurum({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.aciklama,
    this.eylem,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 72, color: tema.colorScheme.secondary),
            const SizedBox(height: 16),
            Text(baslik,
                style: tema.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(aciklama,
                style: tema.textTheme.bodyMedium, textAlign: TextAlign.center),
            if (eylem != null) ...[
              const SizedBox(height: 20),
              eylem!,
            ],
          ],
        ),
      ),
    );
  }
}
