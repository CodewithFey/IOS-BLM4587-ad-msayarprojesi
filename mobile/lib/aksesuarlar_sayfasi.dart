import 'package:flutter/material.dart';

import 'api_servisi.dart';

class AksesuarlarSayfasi extends StatefulWidget {
  const AksesuarlarSayfasi({super.key});

  @override
  State<AksesuarlarSayfasi> createState() => _AksesuarlarSayfasiState();
}

class _AksesuarlarSayfasiState extends State<AksesuarlarSayfasi> {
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
                  subtitle: Text('Bölge: ${_bolgeAdi(aksesuar['bolge'])}'),
                  trailing: Text(
                    '${aksesuar['fiyat']} puan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
