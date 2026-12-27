import 'package:flutter/material.dart';

import 'api_servisi.dart';

class AksesuarlarSayfasi extends StatefulWidget {
  const AksesuarlarSayfasi({super.key, required this.satinAlinca});

  final VoidCallback satinAlinca;

  @override
  State<AksesuarlarSayfasi> createState() => _AksesuarlarSayfasiState();
}

class _AksesuarlarSayfasiState extends State<AksesuarlarSayfasi> {
  late Future<List<dynamic>> _aksesuarlar;
  int _puan = 0;
  List<int> _alinanlar = [];

  @override
  void initState() {
    super.initState();
    _aksesuarlar = _verileriGetir();
  }

  Future<List<dynamic>> _verileriGetir() async {
    final Map<String, dynamic> profil = await profilGetir();
    _puan = profil['puan'];
    _alinanlar = [for (final aksesuar in profil['aksesuarlar']) aksesuar['id']];
    return aksesuarlariGetir();
  }

  void _yenile() {
    setState(() {
      _aksesuarlar = _verileriGetir();
    });
  }

  Future<void> _satinAl(dynamic aksesuar) async {
    final bool? onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Satın alınsın mı?'),
        content: Text('${aksesuar['ad']} için ${aksesuar['fiyat']} puan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Satın al'),
          ),
        ],
      ),
    );
    if (onay != true) return;

    final String? hata = await aksesuarSatinAl(aksesuar['id']);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(hata ?? '${aksesuar['ad']} alındı')));
    if (hata == null) {
      _yenile();
      widget.satinAlinca();
    }
  }

  String _bolgeAdi(String bolge) {
    if (bolge == 'bas') {
      return 'Baş';
    } else if (bolge == 'yuz') {
      return 'Yüz';
    } else {
      return 'Boyun';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Mağaza'),
        backgroundColor: Colors.orange[200],
        actions: [
          IconButton(onPressed: _yenile, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _aksesuarlar,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Aksesuarlar yüklenemedi'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _yenile,
                    child: const Text('Tekrar dene'),
                  ),
                ],
              ),
            );
          }

          final List<dynamic> aksesuarlar = snapshot.data!;

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Puanın: $_puan',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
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
                        subtitle: Text(
                          'Bölge: ${_bolgeAdi(aksesuar['bolge'])}',
                        ),
                        trailing: _alinanlar.contains(aksesuar['id'])
                            ? const Text('Alındı')
                            : FilledButton(
                                onPressed: () => _satinAl(aksesuar),
                                child: Text('${aksesuar['fiyat']} puan'),
                              ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
