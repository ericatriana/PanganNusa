// =====================================================================
// Q3 - Nabila - Disruption Simulation
// Kabupaten/kota mana saja yang berpotensi terdampak apabila terjadi gangguan
// pada suatu sentra produksi?
//
// Cara kerja:
//   1. Ambil skenario dari node Risiko (wilayah sentra, komoditas, persen penurunan).
//   2. Mulai dari produsen di sentra itu, telusuri kiriman aktif sampai pengecer.
//   3. Barang yang hilang di setiap jalur = volume yang sampai x persen penurunan.
//      (aturan: setiap pelaku mengurangi kirimannya sebanding dengan barang yang hilang)
//
// Ganti skenario di baris WITH pertama: 'RSK_01' sampai 'RSK_06'.
// =====================================================================

WITH 'RSK_01' AS skenario
MATCH (w:Wilayah)-[:HAS_RISK]->(x:Risiko {id: skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas: k.id})
MATCH path = (p)-[:SUPPLIES*2..3]->(c:Pengecer)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
WITH x, c, [n IN nodes(path) | n.nama] AS jalur, relationships(path) AS rs, nodes(path) AS ns
WITH x, c, jalur,
     reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton) AS volume
WITH x, c, sum(volume) * x.penurunan_persen / 100.0 AS hilang, collect(jalur) AS daftar_jalur
RETURN c.wilayah AS wilayah_terdampak,
       round(hilang, 1) AS pasokan_hilang_ton,
       size(daftar_jalur) AS jumlah_jalur,
       daftar_jalur[0..3] AS contoh_jalur
ORDER BY pasokan_hilang_ton DESC;

// Hasil seharusnya (RSK_01: Kabupaten Nganjuk, bawang merah, turun 50%), 11 wilayah:
// Kota Surabaya 1022.0 | Kabupaten Nganjuk 926.2 | Kabupaten Madiun 884.2 |
// Kabupaten Sampang 835.8 | Kabupaten Magetan 800.9 | Kabupaten Ponorogo 785.8 |
// Kabupaten Ngawi 721.6 | Kabupaten Banyuwangi 615.1 | Kabupaten Pacitan 479.1 |
// Kabupaten Tuban 429.3 | Kota Madiun 236.5
