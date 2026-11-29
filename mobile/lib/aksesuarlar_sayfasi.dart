import 'package:flutter/material.dart';

import 'main.dart';

class AksesuarlarSayfasi extends StatelessWidget {
  const AksesuarlarSayfasi({super.key});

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
        title: const Text('Aksesuarlar'),
        backgroundColor: Colors.orange[200],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: aksesuarlar.length,
        itemBuilder: (context, index) {
          final Aksesuar aksesuar = aksesuarlar[index];

          return Card(
            child: ListTile(
              leading: Image.asset(aksesuar.ikon, width: 40),
              title: Text(aksesuar.ad),
              subtitle: Text('Bölge: ${_bolgeAdi(aksesuar.bolge)}'),
              trailing: Text(
                '${aksesuar.fiyat} puan',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
