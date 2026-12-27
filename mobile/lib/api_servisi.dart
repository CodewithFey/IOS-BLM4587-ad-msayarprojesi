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
    await hafiza.setString('rol', veri['kullanici']['rol']);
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
  await hafiza.remove('rol');
}

Future<bool> yoneticiMi() async {
  final SharedPreferences hafiza = await SharedPreferences.getInstance();
  return hafiza.getString('rol') == 'yonetici';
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

Future<List<dynamic>> adimlariGetir() async {
  final String? token = await kayitliToken();
  final cevap = await http.get(
    Uri.parse('$apiAdresi/api/adimlar'),
    headers: {'Authorization': 'Bearer $token'},
  );

  if (cevap.statusCode != 200) {
    throw Exception('Adımlar alınamadı');
  }
  return jsonDecode(cevap.body);
}

Future<Map<String, dynamic>?> adimKaydet(int adim) async {
  try {
    final String? token = await kayitliToken();
    final cevap = await http.post(
      Uri.parse('$apiAdresi/api/adimlar'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'adim': adim}),
    );

    if (cevap.statusCode != 200) return null;
    return jsonDecode(cevap.body);
  } catch (hata) {
    return null;
  }
}

Future<List<dynamic>> aksesuarlariGetir() async {
  final cevap = await http.get(Uri.parse('$apiAdresi/api/aksesuarlar'));

  if (cevap.statusCode != 200) {
    throw Exception('Aksesuarlar alınamadı');
  }
  return jsonDecode(cevap.body);
}

Future<List<dynamic>> gorevleriGetir() async {
  final cevap = await http.get(Uri.parse('$apiAdresi/api/gorevler'));

  if (cevap.statusCode != 200) {
    throw Exception('Görevler alınamadı');
  }
  return jsonDecode(cevap.body);
}

Future<String?> tokenliIstek(
  String yontem,
  String yol, [
  Map<String, dynamic>? bilgiler,
]) async {
  try {
    final String? token = await kayitliToken();
    final istek = http.Request(yontem, Uri.parse('$apiAdresi$yol'));
    istek.headers['Authorization'] = 'Bearer $token';
    if (bilgiler != null) {
      istek.headers['Content-Type'] = 'application/json';
      istek.body = jsonEncode(bilgiler);
    }

    final cevap = await http.Response.fromStream(await istek.send());
    if (cevap.statusCode != 200 && cevap.statusCode != 201) {
      return jsonDecode(cevap.body)['mesaj'];
    }
    return null;
  } catch (hata) {
    return 'Sunucuya bağlanılamadı';
  }
}

Future<String?> aksesuarSatinAl(int id) {
  return tokenliIstek('POST', '/api/aksesuarlar/$id/satin-al');
}

Future<String?> aksesuarKaydet(Map<String, dynamic> bilgiler, int? id) {
  if (id == null) {
    return tokenliIstek('POST', '/api/aksesuarlar', bilgiler);
  }
  return tokenliIstek('PUT', '/api/aksesuarlar/$id', bilgiler);
}

Future<String?> aksesuarSil(int id) {
  return tokenliIstek('DELETE', '/api/aksesuarlar/$id');
}

Future<String?> gorevKaydet(Map<String, dynamic> bilgiler, int? id) {
  if (id == null) {
    return tokenliIstek('POST', '/api/gorevler', bilgiler);
  }
  return tokenliIstek('PUT', '/api/gorevler/$id', bilgiler);
}

Future<String?> gorevSil(int id) {
  return tokenliIstek('DELETE', '/api/gorevler/$id');
}
