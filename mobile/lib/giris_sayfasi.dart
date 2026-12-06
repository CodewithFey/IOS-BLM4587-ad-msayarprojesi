import 'package:flutter/material.dart';

import 'kayit_sayfasi.dart';
import 'main.dart';

class GirisSayfasi extends StatefulWidget {
  const GirisSayfasi({super.key});

  @override
  State<GirisSayfasi> createState() => _GirisSayfasiState();
}

class _GirisSayfasiState extends State<GirisSayfasi> {
  final _formKey = GlobalKey<FormState>();
  final _epostaController = TextEditingController();
  final _sifreController = TextEditingController();
  bool _sifreGizli = true;

  @override
  void dispose() {
    _epostaController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  void _girisYap() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AnaSayfa(eposta: _epostaController.text.trim()),
      ),
    );
  }

  Future<void> _kayitSayfasiniAc() async {
    final String? eposta = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const KayitSayfasi()),
    );
    if (eposta == null) return;

    _epostaController.text = eposta;
    _sifreController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kayıt oldun, şimdi giriş yapabilirsin')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 24),
                Image.asset('assets/images/kedi_mutlu.png', width: 160),
                const Text(
                  'Adım Sayar',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kedinle birlikte yürümeye hazır mısın?',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _epostaController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (deger) {
                    if (deger == null || deger.trim().isEmpty) {
                      return 'E-posta boş olamaz';
                    }
                    if (!deger.contains('@')) {
                      return 'Geçerli bir e-posta yaz';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sifreController,
                  obscureText: _sifreGizli,
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _sifreGizli = !_sifreGizli;
                        });
                      },
                      icon: Icon(
                        _sifreGizli ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                  validator: (deger) {
                    if (deger == null || deger.length < 6) {
                      return 'Şifre en az 6 karakter olmalı';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _girisYap,
                    child: const Text('Giriş yap'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _kayitSayfasiniAc,
                  child: const Text('Hesabın yok mu? Kayıt ol'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
