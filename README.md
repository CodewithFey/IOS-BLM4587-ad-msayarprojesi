# Adım Sayar

Hazırlayanlar: Elif Feyza Güneş, Yusuf Tarlak
https://drive.google.com/drive/folders/1zSl2M00bTJASomJb_jMOkBy8AcSfY7Ns

Adım Sayar, BLM4587 iOS ile Mobil Uygulama Geliştirme I dersi için Flutter ile geliştirdiğimiz dönem projesi. Günlük yürüyüşü daha eğlenceli hale getirmek için sanal kedi temalı bir adım sayar. Kullanıcının bir kedisi var ve kedinin ruh hali atılan adımlara göre değişiyor. Hedefe yaklaştıkça kedi mutlu oluyor.

<img src="ekran_goruntuleri/hafta9_ana.png" width="220">

## Özellikler

- Telefonun hareket sensöründen adım sayma, adımların veritabanına kaydedilmesi
- Görevleri tamamlayınca puan kazanma ve puanla kediye aksesuar alma
- Günlük adım, hedef, kalan adım ve tamamlanma yüzdesi
- Yüzdeye göre değişen kedi görseli ve mesajı
- Günlük hedefi butonlarla değiştirme
- Kediye baş, yüz ve boyun için satın alınan aksesuarları takma
- Kedinin adını ve günlük hedefi değiştirmek için form ekranı
- Adım geçmişi ve mağaza ekranları
- Giriş, kayıt ve profil ekranları
- Alt menü (NavigationBar) ve yan menü (Drawer)
- Uygulamanın API'ye bağlanması: giriş, kayıt, profil ve mağaza API'den çalışıyor, giriş bilgisi telefonda saklanıyor
- Aksesuarları ekleyen, listeleyen, güncelleyen ve silen Web API
- API'de JWT ile giriş, şifrelerin hash'lenmesi ve roller (yönetici, kullanıcı)
- API'yi tarayıcıdan denemek için Swagger sayfası
- Yönetici paneli: yönetici uygulamadan aksesuar ve görev ekleyip düzenleyebiliyor ve silebiliyor
- Girilen bilgilerin hem uygulamada hem API'de kontrol edilmesi

## Kullanılan teknolojiler

| Bölüm | Teknoloji |
|---|---|
| Mobil uygulama | Flutter, Dart, http, shared_preferences, sensors_plus |
| Web API | Node.js, Express, Swagger, JWT (jsonwebtoken), bcryptjs |
| Veritabanı | PostgreSQL, Prisma |
| Testler | flutter_test, node:test |

## Klasörler

```
mobile/              Flutter uygulaması
  lib/main.dart          uygulamanın başlangıcı ve ana sayfa
  lib/iskelet.dart       alt menü ve yan menü
  lib/adim_sayaci.dart   sensör değerlerinden adım bulan sınıf
  lib/api_servisi.dart   API'ye istek atan fonksiyonlar
  lib/giris_sayfasi.dart     giriş ekranı
  lib/kayit_sayfasi.dart     kayıt ekranı
  lib/profil_sayfasi.dart    profil ekranı
  lib/duzenle_sayfasi.dart   kedi adı ve hedef formu
  lib/gecmis_sayfasi.dart    adım geçmişi
  lib/aksesuarlar_sayfasi.dart   mağaza (aksesuar listesi)
  lib/yonetici_sayfasi.dart  yönetici paneli (aksesuar ve görev listeleri)
  lib/aksesuar_formu.dart    aksesuar ekleme ve düzenleme formu
  lib/gorev_formu.dart       görev ekleme ve düzenleme formu
  test/                  mobil testler
  assets/images/         kedi ve aksesuar görselleri
api/                 Web API
  index.js               uç noktalar
  puan.js                görev ve satın alma kuralları
  test/                  API testleri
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

`.env.ornek` dosyasını `.env` adıyla kopyalayıp içine kendi PostgreSQL şifrenizi ve JWT için uzun, rastgele bir gizli anahtar yazın. Sonra:

```
npx prisma migrate deploy
npx prisma db seed
npm start
```

API `http://localhost:3000` adresinde çalışır. Mobil uygulama Android emülatöründe API'ye `http://10.0.2.2:3000` adresinden bağlanır, bu yüzden uygulamayı açmadan önce API çalışıyor olmalı. Uç noktalar `http://localhost:3000/api-docs` adresindeki Swagger sayfasından denenebilir.

Testler:

```
cd mobile
flutter test

cd api
npm test
```

| Uç nokta | Açıklama | Kimler |
|---|---|---|
| `POST /api/kayit` | Yeni kullanıcı kaydeder | Herkes |
| `POST /api/giris` | Giriş yapar, JWT token döndürür | Herkes |
| `GET /api/profil` | Giriş yapan kullanıcının bilgileri | Giriş yapan |
| `GET /api/adimlar` | Kullanıcının son 7 adım kaydı | Giriş yapan |
| `POST /api/adimlar` | Bugüne adım ekler, tamamlanan görevlerin puanını verir | Giriş yapan |
| `GET /api/aksesuarlar` | Bütün aksesuarlar | Herkes |
| `GET /api/aksesuarlar/:id` | Tek bir aksesuar | Herkes |
| `POST /api/aksesuarlar` | Yeni aksesuar ekler | Yönetici |
| `PUT /api/aksesuarlar/:id` | Aksesuarı günceller | Yönetici |
| `DELETE /api/aksesuarlar/:id` | Aksesuarı siler | Yönetici |
| `POST /api/aksesuarlar/:id/satin-al` | Aksesuarı puanla satın alır | Giriş yapan |
| `GET /api/gorevler` | Görevler | Herkes |
| `POST /api/gorevler` | Yeni görev ekler | Yönetici |
| `PUT /api/gorevler/:id` | Görevi günceller | Yönetici |
| `DELETE /api/gorevler/:id` | Görevi siler | Yönetici |
| `/resimler/...` | Aksesuar görselleri | Herkes |

Seed ile denemek için bir yönetici hesabı oluşuyor: `yonetici@adimsayar.com` / `yonetici123`. Swagger'da önce bu hesapla giriş yapıp dönen token'ı **Authorize** butonuna yazınca yönetici işlemleri denenebiliyor.

## Haftalık ilerleme

| Hafta | Lider | Yapılanlar |
|---|---|---|
| 1 | Elif Feyza Güneş | Proje ve ilk ekran |
| 2 | Elif Feyza Güneş | Ekran yerleşimi, adım barı, kedinin ruh hali |
| 3 | Yusuf Tarlak | Butonlar ve geri bildirimler, aksesuar takma, Web API |
| 4 | Yusuf Tarlak | Form ekranı, veritabanı ve migration |
| 5 | Elif Feyza Güneş | Adım geçmişi ve aksesuar listesi ekranları, aksesuar CRUD, Swagger |
| 6 | Elif Feyza Güneş | Giriş, kayıt ve profil ekranları, sayfalar arası geçiş, JWT ve roller |
| 7 | Yusuf Tarlak | Alt menü ve yan menü, uygulamanın API'ye bağlanması, girişin saklanması |
| 8 | Yusuf Tarlak | Yönetici ekranları, aksesuar ve görev formları, doğrulama, görev CRUD |
| 9 | Elif Feyza Güneş | Sensörden adım sayma, puan kazanma, aksesuar satın alma, testler |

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

### Hafta 6

- Giriş ve kayıt ekranlarını ekledik. Uygulama artık giriş ekranıyla açılıyor. E-posta, şifre ve şifre tekrarı Form ve validator ile kontrol ediliyor, şifre alanı gizli yazılıyor ve göz simgesiyle gösterilebiliyor.
- Sayfalar arası geçişleri düzenledik. Giriş yapınca Navigator.pushReplacement ile ana sayfaya geçiliyor, böylece geri tuşu giriş ekranına dönmüyor. Kayıt ekranı Navigator.pop ile e-postayı giriş ekranına geri gönderiyor.
- Profil ekranı ekledik. Kedinin adı, e-posta, günlük hedef ve rol gösteriliyor. Çıkış yapınca Navigator.pushAndRemoveUntil ile bütün sayfalar kapanıp giriş ekranına dönülüyor.
- Ana sayfanın üst çubuğunda geçmiş, mağaza ve profil simgeleri var. Aksesuar listesi ekranının adı Mağaza oldu.
- API'ye kayıt ve giriş uç noktalarını ekledik. Şifreler bcryptjs ile hash'lenip saklanıyor, giriş yapınca jsonwebtoken ile 1 gün geçerli bir JWT token veriliyor. Kayıt olan kullanıcıya Pati adında bir kedi de oluşturuluyor.
- Rolleri ekledik. Aksesuar ekleme, güncelleme ve silme artık sadece yönetici rolündeki kullanıcılar tarafından yapılabiliyor. Token yoksa 401, yönetici değilse 403 dönüyor. Giriş yapan kullanıcı /api/profil ile kendi bilgilerini görebiliyor.
- Swagger'a kullanıcı uç noktalarını ve token girmek için Authorize butonunu ekledik.
- Mobil uygulamadaki giriş şimdilik sadece ekranlar arası geçişi gösteriyor, API'ye 7. haftada bağlanacak.

<img src="ekran_goruntuleri/hafta6_giris.png" width="220"> <img src="ekran_goruntuleri/hafta6_kayit.png" width="220"> <img src="ekran_goruntuleri/hafta6_profil.png" width="220">

<img src="ekran_goruntuleri/hafta6_swagger.png" width="600">

### Hafta 7

- Uygulamaya bir iskelet ekledik. Altta NavigationBar ile Ana Sayfa, Geçmiş, Mağaza ve Profil sekmeleri var. Soldaki menü simgesiyle açılan Drawer'da da bu sayfalar, Hakkında ve Çıkış yap var. Sekmeler IndexedStack içinde durduğu için sekme değişince ana sayfadaki adımlar kaybolmuyor.
- Uygulamayı API'ye bağladık. İstekleri http paketiyle atıyoruz, hepsi api_servisi.dart dosyasında. Giriş ve kayıt artık API'den kontrol ediliyor, yanlış şifre ya da kayıtlı e-posta gibi hatalarda API'nin mesajı SnackBar ile gösteriliyor. İstek sürerken butonda yükleniyor simgesi dönüyor.
- Giriş yapınca gelen JWT token'ı shared_preferences ile telefonda saklıyoruz. Uygulama açılırken token varsa doğrudan ana sayfa açılıyor, çıkış yapınca token siliniyor.
- Profil ekranı bilgileri token ile /api/profil'den alıyor. Mağaza ekranı da aksesuarları ve resimlerini /api/aksesuarlar'dan getiriyor. İkisinde de FutureBuilder kullandık; yüklenirken bekleme simgesi, hata olursa Tekrar dene butonu çıkıyor.
- Android'de uygulamanın internete çıkabilmesi için AndroidManifest.xml'e INTERNET izni ekledik.

<img src="ekran_goruntuleri/hafta7_ana.png" width="220"> <img src="ekran_goruntuleri/hafta7_menu.png" width="220"> <img src="ekran_goruntuleri/hafta7_profil.png" width="220">

### Hafta 8

- Yönetici ekranlarını ekledik. Giriş yapınca kullanıcının rolü de telefonda saklanıyor. Rol yönetici ise yan menüde Yönetici Paneli çıkıyor, normal kullanıcılar bu seçeneği görmüyor.
- Yönetici Paneli'nde TabBar ile Aksesuarlar ve Görevler sekmeleri var. Listeler API'den geliyor. Bir satıra dokununca düzenleme formu açılıyor, sağ alttaki + butonuyla yeni kayıt ekleniyor, çöp kutusu simgesiyle silinmeden önce onay soruluyor.
- Aksesuar ve görev formlarını yaptık. Bölge ve resim DropdownButtonFormField ile seçiliyor, seçilen resmin önizlemesi formun üstünde görünüyor. Form kaydedilince Navigator.pop ile listeye dönülüyor ve liste yenileniyor.
- Doğrulama ekledik. Formlarda ad ve başlık en az 3 harf olmalı, fiyat 0 ile 5000, hedef adım 1000 ile 50000, ödül puanı 1 ile 1000 arasında olmalı. Hatalar yazarken anında gösteriliyor. API de aynı kuralları ayrıca kontrol ediyor, hatalı bilgide 400 ve mesajını döndürüyor, bu mesaj uygulamada SnackBar ile çıkıyor.
- API'ye görev ekleme (POST), güncelleme (PUT) ve silme (DELETE) uç noktalarını ekledik. Bunları da sadece yönetici kullanabiliyor. Swagger belgesini yeni uç noktalarla güncelledik.

<img src="ekran_goruntuleri/hafta8_menu.png" width="220"> <img src="ekran_goruntuleri/hafta8_panel.png" width="220"> <img src="ekran_goruntuleri/hafta8_gorevler.png" width="220"> <img src="ekran_goruntuleri/hafta8_form.png" width="220">

<img src="ekran_goruntuleri/hafta8_swagger.png" width="600">

### Hafta 9

- Adımları artık telefonun hareket sensöründen (ivmeölçer) sayıyoruz. sensors_plus paketiyle gelen x, y, z değerlerinden sallanmanın büyüklüğünü hesaplıyoruz, 12'yi geçince bir adım sayılıyor. Aynı sallanma iki kez sayılmasın diye iki adım arasında en az 300 milisaniye olmalı. Sayım uygulama açıkken yapılıyor.
- Adımlar her 10 adımda bir API'ye gönderilip veritabanına kaydediliyor, uygulama kapanınca kaybolmuyor. Geçmiş ekranı da örnek veri yerine bu kayıtları gösteriyor. +500 adım butonunu emülatörde denemek için bıraktık, adımlar puan kazandırdığı için sıfırlama butonunu kaldırdık.
- Puan kazanma ekledik. Bugünkü adım bir görevin hedefine ulaşınca API ödül puanını kullanıcıya ekliyor ve uygulamada mesaj çıkıyor. Her görev günde bir kez puan veriyor. Görevler ve puan profil ekranında görünüyor.
- Mağazadan puanla aksesuar alma ekledik. Almadan önce onay soruluyor, puan yetmiyorsa kaç puan eksik olduğu yazıyor. Ana sayfada artık sadece alınan aksesuarlar takılabiliyor. Satın alınmış bir aksesuarı yönetici silemiyor.
- Testler yazdık. Mobilde adım sayma ve görev formu, API'de görev tamamlama ve satın alma kuralları test ediliyor.

<img src="ekran_goruntuleri/hafta9_ana.png" width="220"> <img src="ekran_goruntuleri/hafta9_magaza.png" width="220"> <img src="ekran_goruntuleri/hafta9_profil.png" width="220"> <img src="ekran_goruntuleri/hafta9_gecmis.png" width="220">

<img src="ekran_goruntuleri/hafta9_swagger.png" width="600">
