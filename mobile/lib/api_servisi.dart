import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String apiAdresi = 'http://10.0.2.2:3000';

Future<String?> kayitliToken() async {
  final SharedPreferences hafiza = await SharedPreferences.getInstance();
  return hafiza.getString('token');
}

Future<String?> girisYap(String eposta, String sifre) async {
  try {
    final cevap = await http.post(
      Uri.parse('$apiAdresi/api/giris'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'eposta': eposta, 'sifre': sifre}),
    );
    final veri = jsonDecode(cevap.body);

    if (cevap.statusCode != 200) {
      return veri['mesaj'];
    }

    final SharedPreferences hafiza = await SharedPreferences.getInstance();
    await hafiza.setString('token', veri['token']);
    return null;
  } catch (hata) {
    return 'Sunucuya bağlanılamadı';
  }
}

Future<String?> kayitOl(String ad, String eposta, String sifre) async {
  try {
    final cevap = await http.post(
      Uri.parse('$apiAdresi/api/kayit'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'ad': ad, 'eposta': eposta, 'sifre': sifre}),
    );

    if (cevap.statusCode != 201) {
      return jsonDecode(cevap.body)['mesaj'];
    }
    return null;
  } catch (hata) {
    return 'Sunucuya bağlanılamadı';
  }
}

Future<void> oturumuKapat() async {
  final SharedPreferences hafiza = await SharedPreferences.getInstance();
  await hafiza.remove('token');
}

Future<Map<String, dynamic>> profilGetir() async {
  final String? token = await kayitliToken();
  final cevap = await http.get(
    Uri.parse('$apiAdresi/api/profil'),
    headers: {'Authorization': 'Bearer $token'},
  );
  final veri = jsonDecode(cevap.body);

  if (cevap.statusCode != 200) {
    throw Exception(veri['mesaj']);
  }
  return veri;
}

Future<List<dynamic>> aksesuarlariGetir() async {
  final cevap = await http.get(Uri.parse('$apiAdresi/api/aksesuarlar'));

  if (cevap.statusCode != 200) {
    throw Exception('Aksesuarlar alınamadı');
  }
  return jsonDecode(cevap.body);
}
