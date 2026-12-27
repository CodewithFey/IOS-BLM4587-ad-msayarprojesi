import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'adim_sayaci.dart';
import 'api_servisi.dart';
import 'duzenle_sayfasi.dart';
import 'giris_sayfasi.dart';
import 'iskelet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final String? token = await kayitliToken();
  runApp(MyApp(girisYapildi: token != null));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.girisYapildi});

  final bool girisYapildi;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adım Sayar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.orange),
      home: girisYapildi ? const Iskelet() : const GirisSayfasi(),
    );
  }
}

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key, required this.aksesuarlar});

  final List<dynamic> aksesuarlar;

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  String _kediAdi = 'Pati';
  int _adimSayisi = 0;
  int _gunlukHedef = 5000;
  int _bekleyenAdim = 0;
  bool _kaydediliyor = false;
  final Map<String, dynamic> _takilanlar = {};
  final AdimSayaci _adimSayaci = AdimSayaci();
  StreamSubscription<AccelerometerEvent>? _sensor;

  @override
  void initState() {
    super.initState();
    _bugunkuAdimiGetir();
    _sensoruDinle();
  }

  @override
  void dispose() {
    _sensor?.cancel();
    super.dispose();
  }

  Future<void> _bugunkuAdimiGetir() async {
    try {
      final Map<String, dynamic> profil = await profilGetir();
      if (!mounted) return;
      setState(() {
        _adimSayisi = profil['bugunkuAdim'] + _bekleyenAdim;
      });
    } catch (hata) {
      if (!mounted) return;
      _mesajGoster('Bugünkü adımlar yüklenemedi');
    }
  }

  void _sensoruDinle() {
    _sensor =
        accelerometerEventStream(
          samplingPeriod: SensorInterval.uiInterval,
        ).listen(
          (olay) {
            if (_adimSayaci.adimMi(olay.x, olay.y, olay.z, DateTime.now())) {
              _adimEkle(1);
            }
          },
          onError: (hata) => _mesajGoster('Bu telefonda hareket sensörü yok'),
          cancelOnError: true,
        );
  }

  Future<void> _adimlariKaydet() async {
    if (_kaydediliyor) return;
    _kaydediliyor = true;

    final int gonderilen = _bekleyenAdim;
    final Map<String, dynamic>? sonuc = await adimKaydet(gonderilen);
    _kaydediliyor = false;
    if (!mounted || sonuc == null) return;

    setState(() {
      _bekleyenAdim = _bekleyenAdim - gonderilen;
      _adimSayisi = sonuc['bugunkuAdim'] + _bekleyenAdim;
    });
    for (final gorev in sonuc['tamamlananGorevler']) {
      _mesajGoster(
        'Görev tamamlandı: ${gorev['baslik']}, +${gorev['odulPuani']} puan',
      );
    }
    if (_bekleyenAdim >= 10) {
      _adimlariKaydet();
    }
  }

  String _kediResmi(int yuzde) {
    if (yuzde == 0) {
      return 'assets/images/kedi_uykulu.png';
    } else if (yuzde < 100) {
      return 'assets/images/kedi_mutlu.png';
    } else {
      return 'assets/images/kedi_heyecanli.png';
    }
  }

  String _kediMesaji(int yuzde) {
    if (yuzde == 0) {
      return 'Bugün yeni başlıyoruz, hoş geldin!';
    } else if (yuzde < 50) {
      return 'Güzel başladık, devam edelim!';
    } else if (yuzde < 100) {
      return 'Az kaldı, hadi biraz daha!';
    } else {
      return 'Tebrikler, hedefe ulaştın!';
    }
  }

  void _mesajGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mesaj), duration: const Duration(seconds: 2)),
    );
  }

  void _hedefiArttir() {
    if (_gunlukHedef >= 50000) {
      _mesajGoster('Günlük hedef 50000 adımdan fazla olamaz');
      return;
    }
    setState(() {
      _gunlukHedef = _gunlukHedef + 500;
    });
  }

  void _hedefiAzalt() {
    if (_gunlukHedef <= 1000) {
      _mesajGoster('Günlük hedef 1000 adımdan az olamaz');
      return;
    }
    setState(() {
      _gunlukHedef = _gunlukHedef - 500;
    });
  }

  void _adimEkle(int adet) {
    bool hedefeUlasmadi = _adimSayisi < _gunlukHedef;
    setState(() {
      _adimSayisi = _adimSayisi + adet;
      _bekleyenAdim = _bekleyenAdim + adet;
    });
    if (hedefeUlasmadi && _adimSayisi >= _gunlukHedef) {
      _mesajGoster('Tebrikler, bugünkü hedefine ulaştın!');
    }
    if (_bekleyenAdim >= 10) {
      _adimlariKaydet();
    }
  }

  bool _takiliMi(dynamic aksesuar) {
    final takilan = _takilanlar[aksesuar['bolge']];
    return takilan != null && takilan['id'] == aksesuar['id'];
  }

  void _aksesuarSec(dynamic aksesuar) {
    setState(() {
      if (_takiliMi(aksesuar)) {
        _takilanlar.remove(aksesuar['bolge']);
      } else {
        _takilanlar[aksesuar['bolge']] = aksesuar;
      }
    });
  }

  Future<void> _duzenlemeSayfasiniAc() async {
    final Map<String, dynamic>? sonuc = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DuzenleSayfasi(kediAdi: _kediAdi, gunlukHedef: _gunlukHedef),
      ),
    );
    if (sonuc == null) return;

    setState(() {
      _kediAdi = sonuc['kediAdi'];
      _gunlukHedef = sonuc['gunlukHedef'];
    });
    _mesajGoster('Bilgiler kaydedildi');
  }

  @override
  Widget build(BuildContext context) {
    int kalanAdim = _gunlukHedef - _adimSayisi;
    if (kalanAdim < 0) {
      kalanAdim = 0;
    }

    int yuzde = _adimSayisi * 100 ~/ _gunlukHedef;
    if (yuzde > 100) {
      yuzde = 100;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Adım Sayar'),
        backgroundColor: Colors.orange[200],
        actions: [
          IconButton(
            onPressed: _duzenlemeSayfasiniAc,
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      children: [
                        Image.asset(_kediResmi(yuzde)),
                        for (String bolge in ['boyun', 'yuz', 'bas'])
                          if (_takilanlar[bolge] != null)
                            Image.asset(
                              'assets/images/aksesuar_${_takilanlar[bolge]['resim']}',
                            ),
                      ],
                    ),
                  ),
                  Text(
                    'Merhaba, ben $_kediAdi!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _kediMesaji(yuzde),
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          _mesajGoster(
                            '$_kediAdi: Miyav! Hadi biraz yürüyelim.',
                          );
                        },
                        child: const Text('Merhaba de'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => _adimEkle(500),
                        child: const Text('+500 adım'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (widget.aksesuarlar.isEmpty)
                    const Text('Mağazadan aldığın aksesuarlar burada görünür'),
                  Wrap(
                    children: [
                      for (final aksesuar in widget.aksesuarlar)
                        IconButton(
                          onPressed: () => _aksesuarSec(aksesuar),
                          tooltip: aksesuar['ad'],
                          style: IconButton.styleFrom(
                            backgroundColor: _takiliMi(aksesuar)
                                ? Colors.orange.shade200
                                : Colors.grey.shade100,
                          ),
                          icon: Image.asset(
                            'assets/images/ikon_${aksesuar['resim']}',
                            width: 32,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    '$_adimSayisi / $_gunlukHedef adım',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: yuzde / 100,
                      minHeight: 5,
                      backgroundColor: const Color(0xFFEDE8E3),
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonal(
                  onPressed: _hedefiAzalt,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 16),
                Text(
                  'Günlük hedef: $_gunlukHedef',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 16),
                FilledButton.tonal(
                  onPressed: _hedefiArttir,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: BilgiKutusu(baslik: 'Kalan', deger: '$kalanAdim'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BilgiKutusu(baslik: 'Tamamlanan', deger: '%$yuzde'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BilgiKutusu extends StatelessWidget {
  const BilgiKutusu({super.key, required this.baslik, required this.deger});

  final String baslik;
  final String deger;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              deger,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(baslik, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
