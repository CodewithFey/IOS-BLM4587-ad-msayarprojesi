import 'package:flutter/material.dart';

class DuzenleSayfasi extends StatefulWidget {
  const DuzenleSayfasi({
    super.key,
    required this.kediAdi,
    required this.gunlukHedef,
  });

  final String kediAdi;
  final int gunlukHedef;

  @override
  State<DuzenleSayfasi> createState() => _DuzenleSayfasiState();
}

class _DuzenleSayfasiState extends State<DuzenleSayfasi> {
  final _formKey = GlobalKey<FormState>();
  final _kediAdiController = TextEditingController();
  final _hedefController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _kediAdiController.text = widget.kediAdi;
    _hedefController.text = widget.gunlukHedef.toString();
  }

  @override
  void dispose() {
    _kediAdiController.dispose();
    _hedefController.dispose();
    super.dispose();
  }

  void _kaydet() {
    final formGecerli = _formKey.currentState!.validate();
    if (!formGecerli) return;

    Navigator.pop(context, {
      'kediAdi': _kediAdiController.text.trim(),
      'gunlukHedef': int.parse(_hedefController.text),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilgileri Düzenle'),
        backgroundColor: Colors.orange[200],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Image.asset('assets/images/kedi_mutlu.png', width: 140),
              const SizedBox(height: 16),
              TextFormField(
                controller: _kediAdiController,
                maxLength: 15,
                decoration: const InputDecoration(
                  labelText: 'Kedinin adı',
                  prefixIcon: Icon(Icons.pets),
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  if (deger == null || deger.trim().isEmpty) {
                    return 'Kedinin adı boş olamaz';
                  }
                  if (deger.trim().length < 2) {
                    return 'En az 2 harf olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _hedefController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Günlük adım hedefi',
                  prefixIcon: Icon(Icons.flag),
                  suffixText: 'adım',
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  final hedef = int.tryParse(deger ?? '');
                  if (hedef == null) {
                    return 'Lütfen bir sayı yaz';
                  }
                  if (hedef < 1000) {
                    return 'Hedef en az 1000 adım olmalı';
                  }
                  if (hedef > 50000) {
                    return 'Hedef en fazla 50000 adım olabilir';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _kaydet,
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
