import 'package:flutter/material.dart';

import 'api_servisi.dart';
import 'giris_sayfasi.dart';

Future<void> cikisYap(BuildContext context) async {
  final bool? onay = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Çıkış yapılsın mı?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Çıkış yap'),
        ),
      ],
    ),
  );
  if (onay != true) return;

  await oturumuKapat();
  if (!context.mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const GirisSayfasi()),
    (route) => false,
  );
}

class ProfilSayfasi extends StatefulWidget {
  const ProfilSayfasi({super.key});

  @override
  State<ProfilSayfasi> createState() => _ProfilSayfasiState();
}

class _ProfilSayfasiState extends State<ProfilSayfasi> {
  late Future<Map<String, dynamic>> _profil;
  List<dynamic> _gorevler = [];

  @override
  void initState() {
    super.initState();
    _profil = _verileriGetir();
  }

  Future<Map<String, dynamic>> _verileriGetir() async {
    _gorevler = await gorevleriGetir();
    return profilGetir();
  }

  void _yenile() {
    setState(() {
      _profil = _verileriGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Profil'),
        backgroundColor: Colors.orange[200],
        actions: [
          IconButton(onPressed: _yenile, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profil,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Profil bilgileri alınamadı'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _yenile,
                    child: const Text('Tekrar dene'),
                  ),
                ],
              ),
            );
          }

          final Map<String, dynamic> profil = snapshot.data!;
          final String rol = profil['rol'] == 'yonetici'
              ? 'Yönetici'
              : 'Kullanıcı';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.orange.shade100,
                child: Image.asset('assets/images/kedi_mutlu.png', width: 100),
              ),
              const SizedBox(height: 12),
              Text(
                profil['kedi']['ad'],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('Ad'),
                      subtitle: Text(profil['ad']),
                    ),
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text('E-posta'),
                      subtitle: Text(profil['eposta']),
                    ),
                    ListTile(
                      leading: const Icon(Icons.flag),
                      title: const Text('Günlük hedef'),
                      subtitle: Text('${profil['gunlukHedef']} adım'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.star),
                      title: const Text('Puan'),
                      subtitle: Text('${profil['puan']}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.badge),
                      title: const Text('Rol'),
                      subtitle: Text(rol),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Bugünün görevleri',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Card(
                child: Column(
                  children: [
                    for (final gorev in _gorevler)
                      ListTile(
                        leading: Icon(
                          Icons.flag,
                          color: profil['bugunkuAdim'] >= gorev['hedefAdim']
                              ? Colors.orange
                              : Colors.grey,
                        ),
                        title: Text(gorev['baslik']),
                        subtitle: Text('${gorev['hedefAdim']} adım'),
                        trailing: Text('+${gorev['odulPuani']} puan'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => cikisYap(context),
                icon: const Icon(Icons.logout),
                label: const Text('Çıkış yap'),
              ),
            ],
          );
        },
      ),
    );
  }
}
