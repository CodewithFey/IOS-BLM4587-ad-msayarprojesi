import 'package:flutter/material.dart';

import 'giris_sayfasi.dart';

class ProfilSayfasi extends StatelessWidget {
  const ProfilSayfasi({
    super.key,
    required this.eposta,
    required this.kediAdi,
    required this.gunlukHedef,
  });

  final String eposta;
  final String kediAdi;
  final int gunlukHedef;

  Future<void> _cikisYap(BuildContext context) async {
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
    if (onay != true || !context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const GirisSayfasi()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.orange[200],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.orange.shade100,
            child: Image.asset('assets/images/kedi_mutlu.png', width: 100),
          ),
          const SizedBox(height: 12),
          Text(
            kediAdi,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email),
                  title: const Text('E-posta'),
                  subtitle: Text(eposta),
                ),
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: const Text('Günlük hedef'),
                  subtitle: Text('$gunlukHedef adım'),
                ),
                const ListTile(
                  leading: Icon(Icons.badge),
                  title: Text('Rol'),
                  subtitle: Text('Kullanıcı'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _cikisYap(context),
            icon: const Icon(Icons.logout),
            label: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
  }
}
