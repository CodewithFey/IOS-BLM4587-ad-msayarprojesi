function tamamlananGorevler(gorevler, eskiAdim, yeniAdim) {
  return gorevler.filter(
    (gorev) => gorev.hedefAdim > eskiAdim && gorev.hedefAdim <= yeniAdim,
  );
}

function satinAlmaKontrol(puan, fiyat, alinmisMi) {
  if (alinmisMi) {
    return 'Bu aksesuarı zaten aldın';
  }
  if (puan < fiyat) {
    return `Puanın yetmiyor, ${fiyat - puan} puan daha lazım`;
  }
  return null;
}

module.exports = { tamamlananGorevler, satinAlmaKontrol };
