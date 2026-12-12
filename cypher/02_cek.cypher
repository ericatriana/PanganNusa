// =====================================================================
// PanganNusa - 02 Cek hasil impor
// Jalankan satu per satu setelah 01_import.cypher.
// Angka "seharusnya" dihitung dari file CSV di GitHub.
// =====================================================================

// Cek 1. Jumlah node per kelas utama
// Seharusnya: Pelaku 172, Produksi 152, Kebutuhan 76, Harga 48, Wilayah 39,
//             Periode 13, Risiko 6, Komoditas 5  (total 511 node)
MATCH (n)
WITH [l IN labels(n) WHERE l IN ['Wilayah','Komoditas','Periode','Pelaku','Produksi','Kebutuhan','Harga','Risiko']][0] AS kelas
RETURN kelas, count(*) AS jumlah
ORDER BY jumlah DESC;

// Cek 2. Jumlah relasi per jenis (ketentuan: minimal 8 jenis, minimal 100 hubungan)
// Seharusnya 11 jenis, total 1838:
//   SUPPLIES 524, FOR_COMMODITY 282, IN_PERIOD 276, HANDLES 173, LOCATED_IN 171,
//   HAS_PRODUCTION 152, HAS_DEMAND 76, CONSUMES 76, PART_OF 54, HAS_PRICE 48, HAS_RISK 6
MATCH ()-[r]->()
RETURN type(r) AS jenis_relasi, count(*) AS jumlah
ORDER BY jumlah DESC;

// Cek 3. Jumlah jenis atribut (ketentuan: minimal 10)
CALL db.propertyKeys() YIELD propertyKey
RETURN count(propertyKey) AS jumlah_jenis_atribut, collect(propertyKey) AS daftar;

// Cek 4. Hierarki label (ketentuan: minimal 2 tingkat)
// Seharusnya ada node dengan 4 label, misalnya Komoditas:Hortikultura:CabaiMerah:CabaiMerahBesar
MATCH (n)
WITH labels(n) AS lbl, count(*) AS jumlah
WHERE size(lbl) >= 3
RETURN lbl AS label_bertingkat, jumlah
ORDER BY size(lbl) DESC, jumlah DESC;

// Cek 5. Total produksi cocok dengan BPS
// Seharusnya: bawang_merah 500301.227, cabai_merah 140200.312
MATCH (p:Produksi)-[:FOR_COMMODITY]->(k:Komoditas)
WHERE k.id IN ['bawang_merah', 'cabai_merah']
RETURN k.id AS komoditas, round(sum(p.produksi_ton), 3) AS total_produksi_ton;

// Cek 6. Barang yang dikirim produsen = produksinya (harus 0 baris)
MATCH (n:Produsen)
WHERE abs(n.volume_keluar_ton - n.kapasitas_ton) > 0.01
RETURN n.id, n.volume_keluar_ton, n.kapasitas_ton;

// Cek 7. Barang masuk = barang keluar di pengepul dan grosir (harus 0 baris)
MATCH (n:PedagangBesar)
WHERE abs(n.volume_masuk_ton - n.volume_keluar_ton) > 0.01
RETURN n.id, n.volume_masuk_ton, n.volume_keluar_ton;

// Cek 8. Barang yang diterima pengecer = kebutuhan wilayahnya (harus 0 baris)
MATCH (n:Pengecer)-[:LOCATED_IN]->(w:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k:Komoditas)
WITH n, k, d,
     CASE k.id WHEN 'bawang_merah' THEN n.masuk_bawang_merah_ton ELSE n.masuk_cabai_merah_ton END AS diterima
WHERE abs(diterima - d.kebutuhan_ton) > 0.01
RETURN n.id, k.id, diterima, d.kebutuhan_ton;

// Cek 9. Node yang tidak punya relasi sama sekali (harus 0 baris)
MATCH (n)
WHERE NOT (n)--()
RETURN labels(n), n.id;
