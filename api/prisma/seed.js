const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  const yonetici = await prisma.kullanici.findUnique({
    where: { eposta: 'yonetici@adimsayar.com' },
  });
  if (!yonetici) {
    await prisma.kullanici.create({
      data: {
        ad: 'Yönetici',
        eposta: 'yonetici@adimsayar.com',
        sifre: await bcrypt.hash('yonetici123', 10),
        rol: 'yonetici',
        kedi: { create: { ad: 'Pati' } },
      },
    });
  }

  const aksesuarSayisi = await prisma.aksesuar.count();
  if (aksesuarSayisi === 0) {
    await prisma.aksesuar.createMany({
      data: [
        { ad: 'Parti Şapkası', bolge: 'bas', fiyat: 300, resim: 'parti_sapkasi.png' },
        { ad: 'Uyku Şapkası', bolge: 'bas', fiyat: 120, resim: 'uyku_sapkasi.png' },
        { ad: 'Çiçek Taç', bolge: 'bas', fiyat: 250, resim: 'cicek_tac.png' },
        { ad: 'Gözlük', bolge: 'yuz', fiyat: 400, resim: 'gozluk.png' },
        { ad: 'Kırmızı Fular', bolge: 'boyun', fiyat: 700, resim: 'kirmizi_fular.png' },
      ],
    });
  }

  const gorevSayisi = await prisma.gorev.count();
  if (gorevSayisi === 0) {
    await prisma.gorev.createMany({
      data: [
        { baslik: 'İlk adımlar', hedefAdim: 1000, odulPuani: 10 },
        { baslik: 'Güzel bir yürüyüş', hedefAdim: 5000, odulPuani: 50 },
        { baslik: 'Uzun yol', hedefAdim: 10000, odulPuani: 120 },
      ],
    });
  }

  console.log('Örnek veriler eklendi');
}

main()
  .catch((hata) => {
    console.error(hata);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
