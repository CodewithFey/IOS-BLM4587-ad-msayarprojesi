const express = require('express');
const { PrismaClient } = require('@prisma/client');

const app = express();
const prisma = new PrismaClient();
const port = 3000;

app.use(express.json());
app.use('/resimler', express.static('public/resimler'));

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

app.get('/api/gorevler', async (req, res) => {
  const gorevler = await prisma.gorev.findMany({
    orderBy: { hedefAdim: 'asc' },
  });
  res.json(gorevler);
});

app.listen(port, () => {
  console.log(`API ${port} portunda çalışıyor`);
});
