import 'package:flutter/material.dart';

import 'aksesuarlar_sayfasi.dart';
import 'api_servisi.dart';
import 'gecmis_sayfasi.dart';
import 'main.dart';
import 'profil_sayfasi.dart';
import 'yonetici_sayfasi.dart';

class Iskelet extends StatefulWidget {
  const Iskelet({super.key});

  @override
  State<Iskelet> createState() => _IskeletState();
}

class _IskeletState extends State<Iskelet> {
  int _seciliSayfa = 0;
  bool _yonetici = false;
  List<dynamic> _aksesuarlarim = [];

  @override
  void initState() {
    super.initState();
    _rolunuOku();
    _aksesuarlarimiGetir();
  }

  Future<void> _rolunuOku() async {
    final bool yonetici = await yoneticiMi();
    if (!mounted) return;
    setState(() {
      _yonetici = yonetici;
    });
  }

  Future<void> _aksesuarlarimiGetir() async {
    try {
      final Map<String, dynamic> profil = await profilGetir();
      if (!mounted) return;
      setState(() {
        _aksesuarlarim = profil['aksesuarlar'];
      });
    } catch (hata) {
      return;
    }
  }

  Widget _digerSayfa() {
    if (_seciliSayfa == 1) {
      return const GecmisSayfasi(gunlukHedef: 5000);
    } else if (_seciliSayfa == 2) {
      return AksesuarlarSayfasi(satinAlinca: _aksesuarlarimiGetir);
    } else if (_seciliSayfa == 3) {
      return const ProfilSayfasi();
    } else {
      return const SizedBox();
    }
  }

  void _sayfayaGit(int index) {
    Navigator.pop(context);
    setState(() {
      _seciliSayfa = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.orange.shade200),
              child: Column(
                children: [
                  Image.asset('assets/images/kedi_mutlu.png', width: 90),
                  const Text(
                    'Adım Sayar',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Ana Sayfa'),
              selected: _seciliSayfa == 0,
              onTap: () => _sayfayaGit(0),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Geçmiş'),
              selected: _seciliSayfa == 1,
              onTap: () => _sayfayaGit(1),
            ),
            ListTile(
              leading: const Icon(Icons.storefront),
              title: const Text('Mağaza'),
              selected: _seciliSayfa == 2,
              onTap: () => _sayfayaGit(2),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profil'),
              selected: _seciliSayfa == 3,
              onTap: () => _sayfayaGit(3),
            ),
            if (_yonetici)
              ListTile(
                leading: const Icon(Icons.admin_panel_settings),
                title: const Text('Yönetici Paneli'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const YoneticiSayfasi(),
                    ),
                  );
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Hakkında'),
              onTap: () {
                Navigator.pop(context);
                showAboutDialog(
                  context: context,
                  applicationName: 'Adım Sayar',
                  applicationVersion: '1.0',
                  children: const [
                    Text(
                      'Kedinle birlikte yürümeyi eğlenceli hale getiren adım sayar.',
                    ),
                  ],
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Çıkış yap'),
              onTap: () {
                Navigator.pop(context);
                cikisYap(context);
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _seciliSayfa == 0 ? 0 : 1,
        children: [
          AnaSayfa(aksesuarlar: _aksesuarlarim),
          _digerSayfa(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _seciliSayfa,
        onDestinationSelected: (index) {
          setState(() {
            _seciliSayfa = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Geçmiş'),
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Mağaza'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
