// 02 - Cek hasil impor
// Cek 1. Jumlah node per kelas utama
MATCH (n)
WITH [l IN labels(n) WHERE l IN ['Wilayah','Komoditas','Periode','Pelaku','Produksi','Kebutuhan','Harga','Risiko']][0] AS kelas
RETURN kelas, count(*) AS jumlah
ORDER BY jumlah DESC;

// Cek 2. Jumlah relasi per jenis
MATCH ()-[r]->()
RETURN type(r) AS jenis_relasi, count(*) AS jumlah
ORDER BY jumlah DESC;

// Cek 3. Jumlah jenis atribut
CALL db.propertyKeys() YIELD propertyKey
RETURN count(propertyKey) AS jumlah_jenis_atribut, collect(propertyKey) AS daftar;

// Cek 4. Hierarki label
MATCH (n)
WITH labels(n) AS lbl, count(*) AS jumlah
WHERE size(lbl) >= 3
RETURN lbl AS label_bertingkat, jumlah
ORDER BY size(lbl) DESC, jumlah DESC;

// Cek 5. Total produksi cocok dengan BPS
MATCH (p:Produksi)-[:FOR_COMMODITY]->(k:Komoditas)
WHERE k.id IN ['bawang_merah', 'cabai_merah']
RETURN k.id AS komoditas, round(sum(p.produksi_ton), 3) AS total_produksi_ton;

// Cek 6. Barang yang dikirim produsen = produksinya
MATCH (n:Produsen)
WHERE abs(n.volume_keluar_ton - n.kapasitas_ton) > 0.01
RETURN n.id, n.volume_keluar_ton, n.kapasitas_ton;

// Cek 7. Barang masuk = barang keluar di pengepul dan grosir
MATCH (n:PedagangBesar)
WHERE abs(n.volume_masuk_ton - n.volume_keluar_ton) > 0.01
RETURN n.id, n.volume_masuk_ton, n.volume_keluar_ton;

// Cek 8. Barang yang diterima pengecer = kebutuhan wilayahnya
MATCH (n:Pengecer)-[:LOCATED_IN]->(w:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k:Komoditas)
WITH n, k, d,
     CASE k.id WHEN 'bawang_merah' THEN n.masuk_bawang_merah_ton ELSE n.masuk_cabai_merah_ton END AS diterima
WHERE abs(diterima - d.kebutuhan_ton) > 0.01
RETURN n.id, k.id, diterima, d.kebutuhan_ton;

// Cek 9. Node yang tidak punya relasi sama sekali
MATCH (n)
WHERE NOT (n)--()
RETURN labels(n), n.id;
