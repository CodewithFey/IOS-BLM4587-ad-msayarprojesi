import 'package:adim_sayar/gorev_formu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('boş görev formu kaydedilmez, hatalar görünür', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GorevFormu()));

    await tester.tap(find.text('Kaydet'));
    await tester.pump();

    expect(find.text('Başlık boş olamaz'), findsOneWidget);
    expect(find.text('Hedef adım bir sayı olmalı'), findsOneWidget);
    expect(find.text('Ödül puanı bir sayı olmalı'), findsOneWidget);
  });
}
