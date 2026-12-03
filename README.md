# Adım Sayar

Hazırlayanlar: Elif Feyza Güneş, Yusuf Tarlak
https://drive.google.com/drive/folders/1zSl2M00bTJASomJb_jMOkBy8AcSfY7Ns

Adım Sayar, BLM4587 iOS ile Mobil Uygulama Geliştirme I dersi için Flutter ile geliştirdiğimiz dönem projesi. Günlük yürüyüşü daha eğlenceli hale getirmek için sanal kedi temalı bir adım sayar. Kullanıcının bir kedisi var ve kedinin ruh hali atılan adımlara göre değişiyor. Hedefe yaklaştıkça kedi mutlu oluyor.

<img src="ekran_goruntuleri/hafta4.png" width="220">

## Özellikler

Şu an olanlar:

- Günlük adım, hedef, kalan adım ve tamamlanma yüzdesi
- Yüzdeye göre değişen kedi görseli ve mesajı
- Günlük hedefi butonlarla değiştirme, adım ekleme ve sıfırlama
- Kediye baş, yüz ve boyun için aksesuar takma
- Kedinin adını ve günlük hedefi değiştirmek için form ekranı
- Adım geçmişi ve aksesuar listesi ekranları
- Aksesuarları ekleyen, listeleyen, güncelleyen ve silen Web API
- API'yi tarayıcıdan denemek için Swagger sayfası

Sonraki haftalarda eklenecekler:

- Kayıt olma, giriş yapma ve roller (yönetici, kullanıcı)
- Mağaza ve profil sayfaları
- Telefonun sensöründen gerçek adım okuma
- Yürüdükçe puan kazanma ve puanla kediye aksesuar alma
- Yöneticinin aksesuar ve görevleri ekleyip düzenleyebilmesi

## Kullanılan teknolojiler

| Bölüm | Teknoloji |
|---|---|
| Mobil uygulama | Flutter, Dart |
| Web API | Node.js, Express, Swagger |
| Veritabanı | PostgreSQL, Prisma |

## Klasörler

```
mobile/              Flutter uygulaması
  lib/main.dart          ana sayfa
  lib/duzenle_sayfasi.dart   kedi adı ve hedef formu
  lib/gecmis_sayfasi.dart    adım geçmişi
  lib/aksesuarlar_sayfasi.dart   aksesuar listesi
  assets/images/         kedi ve aksesuar görselleri
api/                 Web API
  index.js               uç noktalar
  swagger.json           Swagger belgesi
  prisma/schema.prisma   tablolar
  prisma/seed.js         başlangıç verileri
ekran_goruntuleri/   haftalık ekran görüntüleri
```

## Çalıştırma

Mobil uygulama:

```
cd mobile
flutter pub get
flutter run
```

Web API (PostgreSQL kurulu olmalı):

```
cd api
npm install
```

`.env.ornek` dosyasını `.env` adıyla kopyalayıp içine kendi PostgreSQL şifrenizi yazın. Sonra:

```
npx prisma migrate deploy
npx prisma db seed
npm start
```

API `http://localhost:3000` adresinde çalışır. Uç noktalar `http://localhost:3000/api-docs` adresindeki Swagger sayfasından denenebilir.

| Uç nokta | Açıklama |
|---|---|
| `GET /api/aksesuarlar` | Bütün aksesuarlar |
| `GET /api/aksesuarlar/:id` | Tek bir aksesuar |
| `POST /api/aksesuarlar` | Yeni aksesuar ekler |
| `PUT /api/aksesuarlar/:id` | Aksesuarı günceller |
| `DELETE /api/aksesuarlar/:id` | Aksesuarı siler |
| `GET /api/gorevler` | Görevler |
| `/resimler/...` | Aksesuar görselleri |

## Haftalık ilerleme

| Hafta | Lider | Yapılanlar |
|---|---|---|
| 1 | Elif Feyza Güneş | Proje ve ilk ekran |
| 2 | Elif Feyza Güneş | Ekran yerleşimi, adım barı, kedinin ruh hali |
| 3 | Yusuf Tarlak | Butonlar ve geri bildirimler, aksesuar takma, Web API |
| 4 | Yusuf Tarlak | Form ekranı, veritabanı ve migration |
| 5 | Elif Feyza Güneş | Adım geçmişi ve aksesuar listesi ekranları, aksesuar CRUD, Swagger |

### Hafta 1

- Flutter projesini ve GitHub deposunu oluşturduk.
- Uygulamanın ilk ekranını hazırladık. Kedi görseli, bugünkü adım sayısı, günlük hedef, kalan adım ve tamamlanma yüzdesi ekranda sabit değerlerle gösteriliyor.

<img src="ekran_goruntuleri/hafta1.png" width="220">

### Hafta 2

- Ekranın yerleşimini düzenledik. Adım bilgisi ince bir barla birlikte bir kartta, kalan ve tamamlanan değerleri altta yan yana kutularda duruyor.
- Kedinin görseli ve mesajı tamamlanan yüzdeye göre değişiyor.

<img src="ekran_goruntuleri/hafta2.png" width="220">

### Hafta 3

- Ana sayfayı StatefulWidget yaptık, ekrandaki değerler artık butonlarla değişiyor.
- Günlük hedef - ve + butonlarıyla 500'er adım değiştirilebiliyor, +500 adım butonuyla adım eklenebiliyor ve kedi buna göre değişiyor.
- Hedefe ulaşınca ve hedef 1000'in altına indirilmek istenince SnackBar ile mesaj çıkıyor, adımlar sıfırlanmadan önce onay soruluyor.
- Kediye aksesuar takma ekledik. Baş, yüz ve boyun için ayrı aksesuarlar var, aynı bölgeden yenisi seçilince eskisi çıkıyor. Aksesuarlar Stack ile kedinin üstünde gösteriliyor.
- api klasöründe Node.js ve Express ile Web API projesini kurduk. Aksesuar listesini ve tek bir aksesuarı döndüren uç noktalar var, aksesuar görselleri de API üzerinden açılabiliyor.

<img src="ekran_goruntuleri/hafta3.png" width="220">

### Hafta 4

- Kedinin adını ve günlük hedefi değiştirmek için bir form ekranı ekledik. Ana sayfadaki kalem simgesiyle açılıyor.
- Form ve TextFormField ile girişler kontrol ediliyor: kedinin adı boş ya da çok kısa olamıyor, günlük hedef 1000 ile 50000 adım arasında olmalı.
- API tarafında PostgreSQL veritabanını Prisma ile bağladık. Kullanıcılar, kediler, adım kayıtları, aksesuarlar, kullanıcı aksesuarları ve görevler tablolarını migration ile oluşturduk.
- Aksesuarlar ve görevler artık veritabanından geliyor.

<img src="ekran_goruntuleri/hafta4.png" width="220">

### Hafta 5

- Adım geçmişi ekranı ekledik. Son 7 günün adımları ListView ile alt alta listeleniyor, hedefe ulaşılan günler turuncu gösteriliyor ve üstte haftanın ortalaması var. Veriler şimdilik örnek, uygulama API'ye bağlanınca veritabanından gelecek.
- Aksesuar listesi ekranı ekledik. Aksesuarlar resmi, bölgesi ve fiyatıyla ListView içinde kartlar halinde gösteriliyor.
- İki ekran da ana sayfanın üst çubuğundaki geçmiş ve mağaza simgeleriyle açılıyor.
- Ana sayfadaki + butonuna da formdaki gibi 50000 adım sınırı ekledik.
- API'ye aksesuar ekleme (POST), güncelleme (PUT) ve silme (DELETE) uç noktalarını ekledik. Gönderilen bilgiler kontrol ediliyor: ad ve resim boş olamıyor, bölge bas, yuz ya da boyun olmalı, fiyat 0 ya da daha büyük bir tam sayı olmalı. Hatalı bilgide 400, bulunamayan aksesuarda 404 dönüyor.
- Swagger ile API belgesi hazırladık. `/api-docs` adresinden bütün uç noktalar görülüp denenebiliyor.

<img src="ekran_goruntuleri/hafta5_gecmis.png" width="220"> <img src="ekran_goruntuleri/hafta5_aksesuarlar.png" width="220">

<img src="ekran_goruntuleri/hafta5_swagger.png" width="600">
