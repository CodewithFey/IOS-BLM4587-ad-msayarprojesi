import 'package:adim_sayar/adim_sayaci.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime baslangic = DateTime(2026, 12, 26, 12);

  DateTime sonra(int milisaniye) {
    return baslangic.add(Duration(milliseconds: milisaniye));
  }

  test('telefon dururken adım sayılmaz', () {
    final sayac = AdimSayaci();
    expect(sayac.adimMi(0, 9.8, 0, baslangic), false);
  });

  test('sallanma eşiği geçince bir adım sayılır', () {
    final sayac = AdimSayaci();
    expect(sayac.adimMi(0, 14, 0, baslangic), true);
  });

  test('aynı sallanma iki kez sayılmaz', () {
    final sayac = AdimSayaci();
    sayac.adimMi(0, 14, 0, baslangic);
    expect(sayac.adimMi(0, 14, 0, sonra(400)), false);
  });

  test('300 milisaniyeden kısa sürede ikinci adım sayılmaz', () {
    final sayac = AdimSayaci();
    sayac.adimMi(0, 14, 0, baslangic);
    sayac.adimMi(0, 9.8, 0, sonra(100));
    expect(sayac.adimMi(0, 14, 0, sonra(200)), false);
  });

  test('yürürken her sallanma bir adım sayılır', () {
    final sayac = AdimSayaci();
    int adim = 0;
    for (int i = 0; i < 10; i++) {
      if (sayac.adimMi(0, 14, 0, sonra(i * 500))) adim++;
      sayac.adimMi(0, 9.8, 0, sonra(i * 500 + 250));
    }
    expect(adim, 10);
  });
}
