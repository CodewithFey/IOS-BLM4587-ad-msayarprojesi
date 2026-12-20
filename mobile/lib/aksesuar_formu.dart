import 'package:flutter/material.dart';

import 'api_servisi.dart';

class AksesuarFormu extends StatefulWidget {
  const AksesuarFormu({super.key, this.aksesuar});

  final Map<String, dynamic>? aksesuar;

  @override
  State<AksesuarFormu> createState() => _AksesuarFormuState();
}

class _AksesuarFormuState extends State<AksesuarFormu> {
  final _formKey = GlobalKey<FormState>();
  final _adController = TextEditingController();
  final _fiyatController = TextEditingController();
  String? _bolge;
  String? _resim;
  bool _yukleniyor = false;

  final List<String> _resimler = const [
    'parti_sapkasi.png',
    'uyku_sapkasi.png',
    'cicek_tac.png',
    'gozluk.png',
    'kirmizi_fular.png',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.aksesuar != null) {
      _adController.text = widget.aksesuar!['ad'];
      _fiyatController.text = widget.aksesuar!['fiyat'].toString();
      _bolge = widget.aksesuar!['bolge'];
      _resim = widget.aksesuar!['resim'];
    }
  }

  @override
  void dispose() {
    _adController.dispose();
    _fiyatController.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _yukleniyor = true;
    });
    final String? hata = await aksesuarKaydet({
      'ad': _adController.text.trim(),
      'bolge': _bolge,
      'fiyat': int.parse(_fiyatController.text),
      'resim': _resim,
    }, widget.aksesuar?['id']);
    if (!mounted) return;
    setState(() {
      _yukleniyor = false;
    });

    if (hata != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hata)));
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.aksesuar == null ? 'Aksesuar Ekle' : 'Aksesuarı Düzenle',
        ),
        backgroundColor: Colors.orange[200],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              if (_resim != null)
                Image.network('$apiAdresi/resimler/$_resim', height: 90),
              const SizedBox(height: 16),
              TextFormField(
                controller: _adController,
                decoration: const InputDecoration(
                  labelText: 'Aksesuarın adı',
                  prefixIcon: Icon(Icons.label),
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  if (deger == null || deger.trim().isEmpty) {
                    return 'Ad boş olamaz';
                  }
                  if (deger.trim().length < 3) {
                    return 'Ad en az 3 harf olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _bolge,
                decoration: const InputDecoration(
                  labelText: 'Bölge',
                  prefixIcon: Icon(Icons.pets),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'bas', child: Text('Baş')),
                  DropdownMenuItem(value: 'yuz', child: Text('Yüz')),
                  DropdownMenuItem(value: 'boyun', child: Text('Boyun')),
                ],
                onChanged: (deger) {
                  setState(() {
                    _bolge = deger;
                  });
                },
                validator: (deger) {
                  if (deger == null) {
                    return 'Bir bölge seç';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fiyatController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Fiyat (puan)',
                  prefixIcon: Icon(Icons.star),
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  final int? fiyat = int.tryParse(deger ?? '');
                  if (fiyat == null) {
                    return 'Fiyat bir sayı olmalı';
                  }
                  if (fiyat < 0 || fiyat > 5000) {
                    return 'Fiyat 0 ile 5000 arasında olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _resim,
                decoration: const InputDecoration(
                  labelText: 'Resim',
                  prefixIcon: Icon(Icons.image),
                  border: OutlineInputBorder(),
                ),
                items: _resimler
                    .map(
                      (resim) =>
                          DropdownMenuItem(value: resim, child: Text(resim)),
                    )
                    .toList(),
                onChanged: (deger) {
                  setState(() {
                    _resim = deger;
                  });
                },
                validator: (deger) {
                  if (deger == null) {
                    return 'Bir resim seç';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _yukleniyor ? null : _kaydet,
                  child: _yukleniyor
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
