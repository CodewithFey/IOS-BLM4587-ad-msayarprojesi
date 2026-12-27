import 'package:flutter/material.dart';

import 'api_servisi.dart';

class GecmisSayfasi extends StatefulWidget {
  const GecmisSayfasi({super.key, required this.gunlukHedef});

  final int gunlukHedef;

  @override
  State<GecmisSayfasi> createState() => _GecmisSayfasiState();
}

class _GecmisSayfasiState extends State<GecmisSayfasi> {
  late Future<List<dynamic>> _adimlar;

  @override
  void initState() {
    super.initState();
    _adimlar = adimlariGetir();
  }

  void _yenile() {
    setState(() {
      _adimlar = adimlariGetir();
    });
  }

  String _tarihYazisi(DateTime tarih) {
    String gun = tarih.day.toString().padLeft(2, '0');
    String ay = tarih.month.toString().padLeft(2, '0');
    return '$gun.$ay.${tarih.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Adım Geçmişi'),
        backgroundColor: Colors.orange[200],
        actions: [
          IconButton(onPressed: _yenile, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _adimlar,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Adımlar yüklenemedi'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _yenile,
                    child: const Text('Tekrar dene'),
                  ),
                ],
              ),
            );
          }

          final List<dynamic> kayitlar = snapshot.data!;
          if (kayitlar.isEmpty) {
            return const Center(child: Text('Henüz adım kaydın yok'));
          }

          int toplam = 0;
          for (final kayit in kayitlar) {
            toplam += kayit['adimSayisi'] as int;
          }
          final int ortalama = toplam ~/ kayitlar.length;

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Günlük ortalama'),
                    const SizedBox(height: 4),
                    Text(
                      '$ortalama adım',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: kayitlar.length,
                  itemBuilder: (context, index) {
                    final kayit = kayitlar[index];
                    final bool hedefeUlasti =
                        kayit['adimSayisi'] >= widget.gunlukHedef;

                    return ListTile(
                      leading: Icon(
                        Icons.directions_walk,
                        color: hedefeUlasti ? Colors.orange : Colors.grey,
                      ),
                      title: Text(_tarihYazisi(DateTime.parse(kayit['tarih']))),
                      subtitle: Text(
                        hedefeUlasti ? 'Hedefe ulaşıldı' : 'Hedefe ulaşılmadı',
                      ),
                      trailing: Text(
                        '${kayit['adimSayisi']} adım',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
