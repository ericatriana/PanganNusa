// =====================================================================
// Q1 - Erica - Supply Chain Network
// Kabupaten/kota mana yang memiliki tingkat ketergantungan pasokan tertinggi
// terhadap satu sentra produksi?
//
// Cara kerja:
//   1. Telusuri semua jalur kiriman aktif dari produsen sampai pengecer.
//   2. Volume yang sampai = kiriman pertama x porsi kiriman di setiap perantara
//      (porsi = volume relasi / total kiriman keluar perantara).
//   3. Jumlahkan per wilayah pengecer dan per wilayah asal (sentra).
//   4. Ketergantungan = volume dari sentra terbesar / total pasokan wilayah.
//
// Ganti komoditas di baris WITH pertama ('bawang_merah' atau 'cabai_merah').
// =====================================================================

WITH 'bawang_merah' AS komoditas
MATCH path = (p:Produsen {komoditas: komoditas})-[:SUPPLIES*2..3]->(c:Pengecer)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = komoditas)
WITH c, p.wilayah AS sentra, relationships(path) AS rs, nodes(path) AS ns
WITH c, sentra,
     reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton) AS volume
WITH c, sentra, sum(volume) AS volume_sentra
WITH c, sum(volume_sentra) AS total, collect({sentra: sentra, volume: volume_sentra}) AS rincian
UNWIND rincian AS x
WITH c, total, x
ORDER BY x.volume DESC
WITH c, total, collect(x)[0] AS dominan
RETURN c.wilayah AS wilayah,
       dominan.sentra AS sentra_dominan,
       round(dominan.volume, 1) AS volume_dari_sentra_ton,
       round(total, 1) AS total_pasokan_ton,
       round(100 * dominan.volume / total, 1) AS ketergantungan_persen
ORDER BY ketergantungan_persen DESC, total_pasokan_ton DESC
LIMIT 10;

// Hasil seharusnya (bawang_merah):
// wilayah               | sentra_dominan     | volume  | total   | persen
// Kabupaten Blitar      | Kabupaten Malang   | 3302.6  | 4385.8  | 75.3
// Kota Kediri           | Kabupaten Malang   | 781.2   | 1037.3  | 75.3
// Kabupaten Malang      | Kabupaten Malang   | 6477.2  | 9489.7  | 68.3
// Kabupaten Kediri      | Kabupaten Malang   | 4001.5  | 5862.6  | 68.3
// Kabupaten Tulungagung | Kabupaten Malang   | 2631.8  | 3855.9  | 68.3
// Kabupaten Trenggalek  | Kabupaten Malang   | 1757.4  | 2574.8  | 68.3
// Kota Batu             | Kabupaten Malang   | 529.2   | 775.3   | 68.3
// Kabupaten Madiun      | Kabupaten Nganjuk  | 1768.5  | 2620.7  | 67.5
// Kabupaten Magetan     | Kabupaten Nganjuk  | 1601.7  | 2373.6  | 67.5
// Kota Madiun           | Kabupaten Nganjuk  | 473.1   | 701.0   | 67.5
