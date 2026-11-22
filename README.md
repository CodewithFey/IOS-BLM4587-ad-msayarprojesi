Hazırlayanlar: Elif Feyza Güneş, Yusuf Tarlak

Adım Sayar, BLM4587 iOS ile Mobil Uygulama Geliştirme I dersi için Flutter ile geliştirdiğimiz dönem projesi. Uygulamada kullanıcı günlük adımlarını sevimli bir kediyle birlikte takip edecek. Adım sayma, kullanıcı girişi sonraki haftalarda eklenecek.

## Hafta 1

Uygulamanın ilk ekranını hazırladık. Kedi görseli, bugünkü adım sayısı, günlük hedef, kalan adım ve tamamlanma yüzdesi ekranda sabit değerlerle gösteriliyor.

<img src="ekran_goruntuleri/hafta1.png" width="220">

## Hafta 2

Ekranın yerleşimini düzenledik. Adım bilgisi ince bir barla birlikte bir kartta, hedef, kalan ve tamamlanan değerleri de altta yan yana duruyor. Kedinin görseli ve mesajı tamamlanan yüzdeye göre değişiyor.

<img src="ekran_goruntuleri/hafta2.png" width="220">

## Hafta 3

Ana sayfayı StatefulWidget yaptık, artık ekrandaki değerler butonlarla değişiyor. Günlük hedef - ve + butonlarıyla 500'er adım değiştirilebiliyor, +500 adım butonuyla adım eklenebiliyor ve kedi buna göre değişiyor. Hedefe ulaşınca ve hedef 1000'in altına indirilmek istenince SnackBar ile mesaj çıkıyor, adımlar sıfırlanmadan önce onay soruluyor.

Kedimize aksesuar takma ekledik. Baş, yüz ve boyun için ayrı aksesuarlar var, aynı bölgeden yenisi seçilince eskisi çıkıyor ve aksesuarlar Stack ile kedinin üstünde gösteriliyor.

Ayrıca api klasöründe Node.js ve Express ile Web API projesini kurduk. Şimdilik aksesuar listesini ve tek bir aksesuarı döndüren uç noktalar var, aksesuar görselleri de API üzerinden açılabiliyor. Veritabanı bağlantısı gelecek hafta eklenecek.

<img src="ekran_goruntuleri/hafta3.png" width="220">

## Hafta 4

Kedinin adını ve günlük hedefi değiştirmek için bir form ekranı ekledik. Ana sayfadaki kalem simgesiyle açılıyor, Form ve TextFormField ile girişler kontrol ediliyor: kedinin adı boş ya da çok kısa olamıyor, günlük hedef 1000 ile 50000 adım arasında olmalı.

API tarafında PostgreSQL veritabanını Prisma ile bağladık. Kullanıcılar, kediler, adım kayıtları, aksesuarlar, kullanıcı aksesuarları ve görevler tablolarını migration ile oluşturduk. Aksesuarlar ve görevler artık veritabanından geliyor.

<img src="ekran_goruntuleri/hafta4.png" width="220">
