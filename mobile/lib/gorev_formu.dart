import 'package:flutter/material.dart';

import 'api_servisi.dart';

class GorevFormu extends StatefulWidget {
  const GorevFormu({super.key, this.gorev});

  final Map<String, dynamic>? gorev;

  @override
  State<GorevFormu> createState() => _GorevFormuState();
}

class _GorevFormuState extends State<GorevFormu> {
  final _formKey = GlobalKey<FormState>();
  final _baslikController = TextEditingController();
  final _hedefController = TextEditingController();
  final _puanController = TextEditingController();
  bool _yukleniyor = false;

  @override
  void initState() {
    super.initState();
    if (widget.gorev != null) {
      _baslikController.text = widget.gorev!['baslik'];
      _hedefController.text = widget.gorev!['hedefAdim'].toString();
      _puanController.text = widget.gorev!['odulPuani'].toString();
    }
  }

  @override
  void dispose() {
    _baslikController.dispose();
    _hedefController.dispose();
    _puanController.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _yukleniyor = true;
    });
    final String? hata = await gorevKaydet({
      'baslik': _baslikController.text.trim(),
      'hedefAdim': int.parse(_hedefController.text),
      'odulPuani': int.parse(_puanController.text),
    }, widget.gorev?['id']);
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
        title: Text(widget.gorev == null ? 'Görev Ekle' : 'Görevi Düzenle'),
        backgroundColor: Colors.orange[200],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              TextFormField(
                controller: _baslikController,
                decoration: const InputDecoration(
                  labelText: 'Görevin başlığı',
                  prefixIcon: Icon(Icons.flag),
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  if (deger == null || deger.trim().isEmpty) {
                    return 'Başlık boş olamaz';
                  }
                  if (deger.trim().length < 3) {
                    return 'Başlık en az 3 harf olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hedefController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Hedef adım',
                  prefixIcon: Icon(Icons.directions_walk),
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  final int? hedef = int.tryParse(deger ?? '');
                  if (hedef == null) {
                    return 'Hedef adım bir sayı olmalı';
                  }
                  if (hedef < 1000 || hedef > 50000) {
                    return 'Hedef 1000 ile 50000 adım arasında olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _puanController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Ödül puanı',
                  prefixIcon: Icon(Icons.star),
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  final int? puan = int.tryParse(deger ?? '');
                  if (puan == null) {
                    return 'Ödül puanı bir sayı olmalı';
                  }
                  if (puan < 1 || puan > 1000) {
                    return 'Ödül puanı 1 ile 1000 arasında olmalı';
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
