process.loadEnvFile();

const express = require('express');
const { PrismaClient } = require('@prisma/client');
const swaggerUi = require('swagger-ui-express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const swaggerBelgesi = require('./swagger.json');
const { tamamlananGorevler, satinAlmaKontrol } = require('./puan');

const app = express();
const prisma = new PrismaClient();
const port = 3000;
const gizliAnahtar = process.env.JWT_GIZLI_ANAHTAR;

app.use(express.json());
app.use('/resimler', express.static('public/resimler'));
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerBelgesi));

function girisKontrol(req, res, next) {
  const baslik = req.headers.authorization;
  if (!baslik || !baslik.startsWith('Bearer ')) {
    return res.status(401).json({ mesaj: 'Önce giriş yapmalısın' });
  }

  const token = baslik.split(' ')[1];
  try {
    req.kullanici = jwt.verify(token, gizliAnahtar);
    next();
  } catch (hata) {
    return res.status(401).json({ mesaj: 'Token geçersiz ya da süresi dolmuş' });
  }
}

function yoneticiKontrol(req, res, next) {
  if (req.kullanici.rol !== 'yonetici') {
    return res.status(403).json({ mesaj: 'Bu işlem için yönetici olmalısın' });
  }
  next();
}

function aksesuarKontrol(veri) {
  if (!veri) {
    return 'Aksesuar bilgileri gönderilmedi';
  }
  if (typeof veri.ad !== 'string' || veri.ad.trim() === '') {
    return 'Aksesuar adı boş olamaz';
  }
  if (veri.bolge !== 'bas' && veri.bolge !== 'yuz' && veri.bolge !== 'boyun') {
    return 'Bölge bas, yuz ya da boyun olmalı';
  }
  if (!Number.isInteger(veri.fiyat) || veri.fiyat < 0) {
    return 'Fiyat 0 ya da daha büyük bir tam sayı olmalı';
  }
  if (typeof veri.resim !== 'string' || veri.resim.trim() === '') {
    return 'Resim adı boş olamaz';
  }
  return null;
}

function gorevKontrol(veri) {
  if (!veri) {
    return 'Görev bilgileri gönderilmedi';
  }
  if (typeof veri.baslik !== 'string' || veri.baslik.trim().length < 3) {
    return 'Görev başlığı en az 3 harf olmalı';
  }
  if (!Number.isInteger(veri.hedefAdim) || veri.hedefAdim < 1000 || veri.hedefAdim > 50000) {
    return 'Hedef adım 1000 ile 50000 arasında bir tam sayı olmalı';
  }
  if (!Number.isInteger(veri.odulPuani) || veri.odulPuani < 1 || veri.odulPuani > 1000) {
    return 'Ödül puanı 1 ile 1000 arasında bir tam sayı olmalı';
  }
  return null;
}

function bugununTarihi() {
  const simdi = new Date();
  return new Date(Date.UTC(simdi.getFullYear(), simdi.getMonth(), simdi.getDate()));
}

app.get('/', (req, res) => {
  res.send('Adım Sayar API çalışıyor');
});

app.post('/api/kayit', async (req, res) => {
  const { ad, eposta, sifre } = req.body || {};

  if (typeof ad !== 'string' || ad.trim().length < 2) {
    return res.status(400).json({ mesaj: 'Ad en az 2 harf olmalı' });
  }
  if (typeof eposta !== 'string' || !eposta.includes('@')) {
    return res.status(400).json({ mesaj: 'Geçerli bir e-posta yaz' });
  }
  if (typeof sifre !== 'string' || sifre.length < 6) {
    return res.status(400).json({ mesaj: 'Şifre en az 6 karakter olmalı' });
  }

  const kayitliKullanici = await prisma.kullanici.findUnique({
    where: { eposta: eposta },
  });
  if (kayitliKullanici) {
    return res.status(409).json({ mesaj: 'Bu e-posta ile kayıtlı bir kullanıcı var' });
  }

  const sifreHash = await bcrypt.hash(sifre, 10);

  const yeniKullanici = await prisma.kullanici.create({
    data: {
      ad: ad.trim(),
      eposta: eposta,
      sifre: sifreHash,
      kedi: {
        create: { ad: 'Pati' },
      },
    },
  });

  res.status(201).json({
    id: yeniKullanici.id,
    ad: yeniKullanici.ad,
    eposta: yeniKullanici.eposta,
    rol: yeniKullanici.rol,
  });
});

app.post('/api/giris', async (req, res) => {
  const { eposta, sifre } = req.body || {};

  if (!eposta || !sifre) {
    return res.status(400).json({ mesaj: 'E-posta ve şifre gerekli' });
  }

  const kullanici = await prisma.kullanici.findUnique({
    where: { eposta: eposta },
  });
  if (!kullanici) {
    return res.status(401).json({ mesaj: 'E-posta ya da şifre yanlış' });
  }

  const sifreDogru = await bcrypt.compare(sifre, kullanici.sifre);
  if (!sifreDogru) {
    return res.status(401).json({ mesaj: 'E-posta ya da şifre yanlış' });
  }

  const token = jwt.sign(
    { id: kullanici.id, rol: kullanici.rol },
    gizliAnahtar,
    { expiresIn: '1d' },
  );

  res.json({
    token: token,
    kullanici: {
      id: kullanici.id,
      ad: kullanici.ad,
      eposta: kullanici.eposta,
      rol: kullanici.rol,
    },
  });
});

app.get('/api/profil', girisKontrol, async (req, res) => {
  const kullanici = await prisma.kullanici.findUnique({
    where: { id: req.kullanici.id },
    include: {
      kedi: true,
      aksesuarlar: { include: { aksesuar: true } },
    },
  });
  if (!kullanici) {
    return res.status(404).json({ mesaj: 'Kullanıcı bulunamadı' });
  }

  const bugunkuKayit = await prisma.adimKaydi.findFirst({
    where: { kullaniciId: kullanici.id, tarih: bugununTarihi() },
  });

  res.json({
    id: kullanici.id,
    ad: kullanici.ad,
    eposta: kullanici.eposta,
    rol: kullanici.rol,
    gunlukHedef: kullanici.gunlukHedef,
    puan: kullanici.puan,
    bugunkuAdim: bugunkuKayit ? bugunkuKayit.adimSayisi : 0,
    kedi: kullanici.kedi,
    aksesuarlar: kullanici.aksesuarlar.map((kayit) => kayit.aksesuar),
  });
});

app.get('/api/adimlar', girisKontrol, async (req, res) => {
  const kayitlar = await prisma.adimKaydi.findMany({
    where: { kullaniciId: req.kullanici.id },
    orderBy: { tarih: 'desc' },
    take: 7,
  });
  res.json(kayitlar);
});

app.post('/api/adimlar', girisKontrol, async (req, res) => {
  const { adim } = req.body || {};
  if (!Number.isInteger(adim) || adim < 1 || adim > 50000) {
    return res.status(400).json({ mesaj: 'Adım 1 ile 50000 arasında bir tam sayı olmalı' });
  }

  const kullaniciId = req.kullanici.id;
  const tarih = bugununTarihi();
  const kayit = await prisma.adimKaydi.findFirst({
    where: { kullaniciId: kullaniciId, tarih: tarih },
  });

  const eskiAdim = kayit ? kayit.adimSayisi : 0;
  const yeniAdim = eskiAdim + adim;

  if (kayit) {
    await prisma.adimKaydi.update({
      where: { id: kayit.id },
      data: { adimSayisi: yeniAdim },
    });
  } else {
    await prisma.adimKaydi.create({
      data: { tarih: tarih, adimSayisi: yeniAdim, kullaniciId: kullaniciId },
    });
  }

  const gorevler = await prisma.gorev.findMany({ orderBy: { hedefAdim: 'asc' } });
  const tamamlananlar = tamamlananGorevler(gorevler, eskiAdim, yeniAdim);

  let kazanilanPuan = 0;
  for (const gorev of tamamlananlar) {
    kazanilanPuan = kazanilanPuan + gorev.odulPuani;
  }

  const kullanici = await prisma.kullanici.update({
    where: { id: kullaniciId },
    data: { puan: { increment: kazanilanPuan } },
  });

  res.json({
    bugunkuAdim: yeniAdim,
    puan: kullanici.puan,
    tamamlananGorevler: tamamlananlar,
  });
});

app.get('/api/aksesuarlar', async (req, res) => {
  const aksesuarlar = await prisma.aksesuar.findMany({
    orderBy: { id: 'asc' },
  });
  res.json(aksesuarlar);
});

app.get('/api/aksesuarlar/:id', async (req, res) => {
  const id = Number(req.params.id);
  if (Number.isNaN(id)) {
    return res.status(400).json({ mesaj: 'Geçersiz id' });
  }

  const aksesuar = await prisma.aksesuar.findUnique({
    where: { id: id },
  });

  if (!aksesuar) {
    return res.status(404).json({ mesaj: 'Aksesuar bulunamadı' });
  }

  res.json(aksesuar);
});

app.post('/api/aksesuarlar', girisKontrol, yoneticiKontrol, async (req, res) => {
  const hata = aksesuarKontrol(req.body);
  if (hata) {
    return res.status(400).json({ mesaj: hata });
  }

  const yeniAksesuar = await prisma.aksesuar.create({
    data: {
      ad: req.body.ad,
      bolge: req.body.bolge,
      fiyat: req.body.fiyat,
      resim: req.body.resim,
    },
  });

  res.status(201).json(yeniAksesuar);
});

app.put('/api/aksesuarlar/:id', girisKontrol, yoneticiKontrol, async (req, res) => {
  const id = Number(req.params.id);
  if (Number.isNaN(id)) {
    return res.status(400).json({ mesaj: 'Geçersiz id' });
  }

  const hata = aksesuarKontrol(req.body);
  if (hata) {
    return res.status(400).json({ mesaj: hata });
  }

  const aksesuar = await prisma.aksesuar.findUnique({
    where: { id: id },
  });
  if (!aksesuar) {
    return res.status(404).json({ mesaj: 'Aksesuar bulunamadı' });
  }

  const guncelAksesuar = await prisma.aksesuar.update({
    where: { id: id },
    data: {
      ad: req.body.ad,
      bolge: req.body.bolge,
      fiyat: req.body.fiyat,
      resim: req.body.resim,
    },
  });

  res.json(guncelAksesuar);
});

app.post('/api/aksesuarlar/:id/satin-al', girisKontrol, async (req, res) => {
  const id = Number(req.params.id);
  if (Number.isNaN(id)) {
    return res.status(400).json({ mesaj: 'Geçersiz id' });
  }

  const aksesuar = await prisma.aksesuar.findUnique({
    where: { id: id },
  });
  if (!aksesuar) {
    return res.status(404).json({ mesaj: 'Aksesuar bulunamadı' });
  }

  const kullanici = await prisma.kullanici.findUnique({
    where: { id: req.kullanici.id },
    include: { aksesuarlar: true },
  });
  if (!kullanici) {
    return res.status(404).json({ mesaj: 'Kullanıcı bulunamadı' });
  }

  const alinmisMi = kullanici.aksesuarlar.some((kayit) => kayit.aksesuarId === id);
  const hata = satinAlmaKontrol(kullanici.puan, aksesuar.fiyat, alinmisMi);
  if (hata) {
    return res.status(400).json({ mesaj: hata });
  }

  await prisma.$transaction([
    prisma.kullanici.update({
      where: { id: kullanici.id },
      data: { puan: { decrement: aksesuar.fiyat } },
    }),
    prisma.kullaniciAksesuar.create({
      data: { kullaniciId: kullanici.id, aksesuarId: id },
    }),
  ]);

  res.status(201).json({ mesaj: 'Aksesuar alındı' });
});

app.delete('/api/aksesuarlar/:id', girisKontrol, yoneticiKontrol, async (req, res) => {
  const id = Number(req.params.id);
  if (Number.isNaN(id)) {
    return res.status(400).json({ mesaj: 'Geçersiz id' });
  }

  const aksesuar = await prisma.aksesuar.findUnique({
    where: { id: id },
  });
  if (!aksesuar) {
    return res.status(404).json({ mesaj: 'Aksesuar bulunamadı' });
  }

  const alanSayisi = await prisma.kullaniciAksesuar.count({
    where: { aksesuarId: id },
  });
  if (alanSayisi > 0) {
    return res.status(409).json({ mesaj: 'Bu aksesuarı alan kullanıcılar var, silinemez' });
  }

  await prisma.aksesuar.delete({
    where: { id: id },
  });

  res.json({ mesaj: 'Aksesuar silindi' });
});

app.get('/api/gorevler', async (req, res) => {
  const gorevler = await prisma.gorev.findMany({
    orderBy: { hedefAdim: 'asc' },
  });
  res.json(gorevler);
});

app.post('/api/gorevler', girisKontrol, yoneticiKontrol, async (req, res) => {
  const hata = gorevKontrol(req.body);
  if (hata) {
    return res.status(400).json({ mesaj: hata });
  }

  const yeniGorev = await prisma.gorev.create({
    data: {
      baslik: req.body.baslik.trim(),
      hedefAdim: req.body.hedefAdim,
      odulPuani: req.body.odulPuani,
    },
  });

  res.status(201).json(yeniGorev);
});

app.put('/api/gorevler/:id', girisKontrol, yoneticiKontrol, async (req, res) => {
  const id = Number(req.params.id);
  if (Number.isNaN(id)) {
    return res.status(400).json({ mesaj: 'Geçersiz id' });
  }

  const hata = gorevKontrol(req.body);
  if (hata) {
    return res.status(400).json({ mesaj: hata });
  }

  const gorev = await prisma.gorev.findUnique({
    where: { id: id },
  });
  if (!gorev) {
    return res.status(404).json({ mesaj: 'Görev bulunamadı' });
  }

  const guncelGorev = await prisma.gorev.update({
    where: { id: id },
    data: {
      baslik: req.body.baslik.trim(),
      hedefAdim: req.body.hedefAdim,
      odulPuani: req.body.odulPuani,
    },
  });

  res.json(guncelGorev);
});

app.delete('/api/gorevler/:id', girisKontrol, yoneticiKontrol, async (req, res) => {
  const id = Number(req.params.id);
  if (Number.isNaN(id)) {
    return res.status(400).json({ mesaj: 'Geçersiz id' });
  }

  const gorev = await prisma.gorev.findUnique({
    where: { id: id },
  });
  if (!gorev) {
    return res.status(404).json({ mesaj: 'Görev bulunamadı' });
  }

  await prisma.gorev.delete({
    where: { id: id },
  });

  res.json({ mesaj: 'Görev silindi' });
});

app.listen(port, () => {
  console.log(`API ${port} portunda çalışıyor`);
});
