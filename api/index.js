const express = require('express');
const { PrismaClient } = require('@prisma/client');
const swaggerUi = require('swagger-ui-express');
const swaggerBelgesi = require('./swagger.json');

const app = express();
const prisma = new PrismaClient();
const port = 3000;

app.use(express.json());
app.use('/resimler', express.static('public/resimler'));
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerBelgesi));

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

app.get('/', (req, res) => {
  res.send('Adım Sayar API çalışıyor');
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

app.post('/api/aksesuarlar', async (req, res) => {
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

app.put('/api/aksesuarlar/:id', async (req, res) => {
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

app.delete('/api/aksesuarlar/:id', async (req, res) => {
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

app.listen(port, () => {
  console.log(`API ${port} portunda çalışıyor`);
});
