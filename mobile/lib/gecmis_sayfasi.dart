import 'package:flutter/material.dart';

class GunlukAdim {
  const GunlukAdim({required this.tarih, required this.adim});

  final DateTime tarih;
  final int adim;
}

class GecmisSayfasi extends StatelessWidget {
  const GecmisSayfasi({super.key, required this.gunlukHedef});

  final int gunlukHedef;

  List<GunlukAdim> _ornekKayitlar() {
    const List<int> adimlar = [6200, 4300, 7800, 2500, 5100, 9400, 3600];
    final DateTime bugun = DateTime.now();

    List<GunlukAdim> kayitlar = [];
    for (int i = 0; i < adimlar.length; i++) {
      kayitlar.add(
        GunlukAdim(
          tarih: bugun.subtract(Duration(days: i + 1)),
          adim: adimlar[i],
        ),
      );
    }
    return kayitlar;
  }

  String _tarihYazisi(DateTime tarih) {
    String gun = tarih.day.toString().padLeft(2, '0');
    String ay = tarih.month.toString().padLeft(2, '0');
    return '$gun.$ay.${tarih.year}';
  }

  @override
  Widget build(BuildContext context) {
    final List<GunlukAdim> kayitlar = _ornekKayitlar();

    int toplam = 0;
    for (GunlukAdim kayit in kayitlar) {
      toplam = toplam + kayit.adim;
    }
    int ortalama = toplam ~/ kayitlar.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Adım Geçmişi'),
        backgroundColor: Colors.orange[200],
      ),
      body: Column(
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
                const Text('Son 7 günün ortalaması'),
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
                final GunlukAdim kayit = kayitlar[index];
                final bool hedefeUlasti = kayit.adim >= gunlukHedef;

                return ListTile(
                  leading: Icon(
                    Icons.directions_walk,
                    color: hedefeUlasti ? Colors.orange : Colors.grey,
                  ),
                  title: Text(_tarihYazisi(kayit.tarih)),
                  subtitle: Text(
                    hedefeUlasti ? 'Hedefe ulaşıldı' : 'Hedefe ulaşılmadı',
                  ),
                  trailing: Text(
                    '${kayit.adim} adım',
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
      ),
    );
  }
}
