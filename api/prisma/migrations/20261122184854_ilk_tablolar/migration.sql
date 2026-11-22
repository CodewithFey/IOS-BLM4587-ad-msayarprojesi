-- CreateTable
CREATE TABLE "Kullanicilar" (
    "id" SERIAL NOT NULL,
    "ad" TEXT NOT NULL,
    "eposta" TEXT NOT NULL,
    "sifre" TEXT NOT NULL,
    "rol" TEXT NOT NULL DEFAULT 'kullanici',
    "gunlukHedef" INTEGER NOT NULL DEFAULT 5000,
    "puan" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "Kullanicilar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Kediler" (
    "id" SERIAL NOT NULL,
    "ad" TEXT NOT NULL,
    "ruhHali" TEXT NOT NULL DEFAULT 'uykulu',
    "kullaniciId" INTEGER NOT NULL,

    CONSTRAINT "Kediler_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AdimKayitlari" (
    "id" SERIAL NOT NULL,
    "tarih" DATE NOT NULL,
    "adimSayisi" INTEGER NOT NULL,
    "kullaniciId" INTEGER NOT NULL,

    CONSTRAINT "AdimKayitlari_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Aksesuarlar" (
    "id" SERIAL NOT NULL,
    "ad" TEXT NOT NULL,
    "bolge" TEXT NOT NULL,
    "fiyat" INTEGER NOT NULL,
    "resim" TEXT NOT NULL,

    CONSTRAINT "Aksesuarlar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "KullaniciAksesuarlari" (
    "id" SERIAL NOT NULL,
    "alinmaTarihi" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "kullaniciId" INTEGER NOT NULL,
    "aksesuarId" INTEGER NOT NULL,

    CONSTRAINT "KullaniciAksesuarlari_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Gorevler" (
    "id" SERIAL NOT NULL,
    "baslik" TEXT NOT NULL,
    "hedefAdim" INTEGER NOT NULL,
    "odulPuani" INTEGER NOT NULL,

    CONSTRAINT "Gorevler_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Kullanicilar_eposta_key" ON "Kullanicilar"("eposta");

-- CreateIndex
CREATE UNIQUE INDEX "Kediler_kullaniciId_key" ON "Kediler"("kullaniciId");

-- AddForeignKey
ALTER TABLE "Kediler" ADD CONSTRAINT "Kediler_kullaniciId_fkey" FOREIGN KEY ("kullaniciId") REFERENCES "Kullanicilar"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AdimKayitlari" ADD CONSTRAINT "AdimKayitlari_kullaniciId_fkey" FOREIGN KEY ("kullaniciId") REFERENCES "Kullanicilar"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "KullaniciAksesuarlari" ADD CONSTRAINT "KullaniciAksesuarlari_kullaniciId_fkey" FOREIGN KEY ("kullaniciId") REFERENCES "Kullanicilar"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "KullaniciAksesuarlari" ADD CONSTRAINT "KullaniciAksesuarlari_aksesuarId_fkey" FOREIGN KEY ("aksesuarId") REFERENCES "Aksesuarlar"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
