import 'package:flutter/material.dart';

import 'aksesuar_formu.dart';
import 'api_servisi.dart';
import 'gorev_formu.dart';

class YoneticiSayfasi extends StatelessWidget {
  const YoneticiSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Yönetici Paneli'),
          backgroundColor: Colors.orange[200],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.checkroom), text: 'Aksesuarlar'),
              Tab(icon: Icon(Icons.flag), text: 'Görevler'),
            ],
          ),
        ),
        body: const TabBarView(children: [AksesuarYonetimi(), GorevYonetimi()]),
      ),
    );
  }
}

Future<bool> silmeyiOnayla(BuildContext context, String ad) async {
  final bool? cevap = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Silinsin mi?'),
      content: Text('$ad silinecek. Bu işlem geri alınamaz.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sil'),
        ),
      ],
    ),
  );
  return cevap == true;
}

class AksesuarYonetimi extends StatefulWidget {
  const AksesuarYonetimi({super.key});

  @override
  State<AksesuarYonetimi> createState() => _AksesuarYonetimiState();
}

class _AksesuarYonetimiState extends State<AksesuarYonetimi> {
  late Future<List<dynamic>> _aksesuarlar;

  @override
  void initState() {
    super.initState();
    _aksesuarlar = aksesuarlariGetir();
  }

  void _yenile() {
    setState(() {
      _aksesuarlar = aksesuarlariGetir();
    });
  }

  Future<void> _formuAc([Map<String, dynamic>? aksesuar]) async {
    final bool? kaydedildi = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AksesuarFormu(aksesuar: aksesuar),
      ),
    );
    if (kaydedildi == true) {
      _yenile();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Aksesuar kaydedildi')));
    }
  }

  Future<void> _sil(Map<String, dynamic> aksesuar) async {
    if (!await silmeyiOnayla(context, aksesuar['ad'])) return;

    final String? hata = await aksesuarSil(aksesuar['id']);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(hata ?? 'Aksesuar silindi')));
    _yenile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<dynamic>>(
        future: _aksesuarlar,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: FilledButton(
                onPressed: _yenile,
                child: const Text('Tekrar dene'),
              ),
            );
          }

          final List<dynamic> aksesuarlar = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: aksesuarlar.length,
            itemBuilder: (context, index) {
              final aksesuar = aksesuarlar[index];

              return Card(
                child: ListTile(
                  leading: Image.network(
                    '$apiAdresi/resimler/${aksesuar['resim']}',
                    width: 40,
                  ),
                  title: Text(aksesuar['ad']),
                  subtitle: Text('${aksesuar['fiyat']} puan'),
                  onTap: () => _formuAc(aksesuar),
                  trailing: IconButton(
                    onPressed: () => _sil(aksesuar),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _formuAc(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class GorevYonetimi extends StatefulWidget {
  const GorevYonetimi({super.key});

  @override
  State<GorevYonetimi> createState() => _GorevYonetimiState();
}

class _GorevYonetimiState extends State<GorevYonetimi> {
  late Future<List<dynamic>> _gorevler;

  @override
  void initState() {
    super.initState();
    _gorevler = gorevleriGetir();
  }

  void _yenile() {
    setState(() {
      _gorevler = gorevleriGetir();
    });
  }

  Future<void> _formuAc([Map<String, dynamic>? gorev]) async {
    final bool? kaydedildi = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => GorevFormu(gorev: gorev)),
    );
    if (kaydedildi == true) {
      _yenile();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Görev kaydedildi')));
    }
  }

  Future<void> _sil(Map<String, dynamic> gorev) async {
    if (!await silmeyiOnayla(context, gorev['baslik'])) return;

    final String? hata = await gorevSil(gorev['id']);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(hata ?? 'Görev silindi')));
    _yenile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<dynamic>>(
        future: _gorevler,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: FilledButton(
                onPressed: _yenile,
                child: const Text('Tekrar dene'),
              ),
            );
          }

          final List<dynamic> gorevler = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: gorevler.length,
            itemBuilder: (context, index) {
              final gorev = gorevler[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.flag, color: Colors.orange),
                  title: Text(gorev['baslik']),
                  subtitle: Text(
                    '${gorev['hedefAdim']} adım · ${gorev['odulPuani']} puan',
                  ),
                  onTap: () => _formuAc(gorev),
                  trailing: IconButton(
                    onPressed: () => _sil(gorev),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _formuAc(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
