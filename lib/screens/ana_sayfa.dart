import 'package:material_ui/material_ui.dart';

import 'kesfet_ekrani.dart';
import 'profil_ekrani.dart';
import 'rafim_ekrani.dart';

/// Alt gezinme çubuğunu (BottomNavigationBar) taşıyan ana iskelet.
class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int _seciliSekme = 0;

  final List<Widget> _ekranlar = const [
    KesfetEkrani(),
    RafimEkrani(),
    ProfilEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: sekme değişse de ekranların durumu korunur.
      body: IndexedStack(index: _seciliSekme, children: _ekranlar),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _seciliSekme,
        onTap: (index) => setState(() => _seciliSekme = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Keşfet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_stories_outlined),
            activeIcon: Icon(Icons.auto_stories),
            label: 'Rafım',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
