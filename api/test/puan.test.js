const test = require('node:test');
const assert = require('node:assert');
const { tamamlananGorevler, satinAlmaKontrol } = require('../puan');

const gorevler = [
  { baslik: 'İlk adımlar', hedefAdim: 1000, odulPuani: 10 },
  { baslik: 'Güzel bir yürüyüş', hedefAdim: 5000, odulPuani: 50 },
];

test('hedefe ulaşılınca görev tamamlanır', () => {
  const sonuc = tamamlananGorevler(gorevler, 900, 1000);
  assert.strictEqual(sonuc.length, 1);
  assert.strictEqual(sonuc[0].baslik, 'İlk adımlar');
});

test('hedefe ulaşılmadıysa görev tamamlanmaz', () => {
  assert.strictEqual(tamamlananGorevler(gorevler, 0, 999).length, 0);
});

test('aynı görev aynı gün ikinci kez puan vermez', () => {
  assert.strictEqual(tamamlananGorevler(gorevler, 1000, 1500).length, 0);
});

test('puan yetmiyorsa aksesuar alınamaz', () => {
  assert.strictEqual(
    satinAlmaKontrol(100, 120, false),
    'Puanın yetmiyor, 20 puan daha lazım',
  );
});

test('alınmış aksesuar tekrar alınamaz', () => {
  assert.strictEqual(satinAlmaKontrol(500, 120, true), 'Bu aksesuarı zaten aldın');
});

test('puan yetiyorsa aksesuar alınır', () => {
  assert.strictEqual(satinAlmaKontrol(120, 120, false), null);
});
