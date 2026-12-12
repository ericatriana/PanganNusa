// =====================================================================
// Q7 - Nasyita - Supply & Price Analysis
// Wilayah mana yang mengalami defisit produksi lokal, berapa porsi kebutuhannya
// yang dipenuhi dari luar wilayah, dan dari sentra mana pasokan tersebut berasal?
//
// Cara kerja:
//   1. Defisit lokal = kebutuhan - produksi wilayah sendiri (hanya yang positif).
//   2. Untuk pengecer di wilayah defisit, telusuri kiriman aktif mundur sampai produsen asal.
//   3. Pisahkan barang dari produsen wilayah sendiri (lokal) dan dari luar wilayah.
//
// Ganti komoditas di baris WITH pertama ('bawang_merah' atau 'cabai_merah').
// =====================================================================

WITH 'bawang_merah' AS komoditas
MATCH (w:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k:Komoditas {id: komoditas})
OPTIONAL MATCH (w)-[:HAS_PRODUCTION]->(pr:Produksi)-[:FOR_COMMODITY]->(k)
WITH w, k, d, coalesce(pr.produksi_ton, 0) AS produksi
WHERE produksi < d.kebutuhan_ton
MATCH (c:Pengecer)-[:LOCATED_IN]->(w)
MATCH path = (p:Produsen {komoditas: k.id})-[:SUPPLIES*2..3]->(c)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
WITH w, d, produksi, p.wilayah AS asal, relationships(path) AS rs, nodes(path) AS ns
WITH w, d, produksi, asal,
     sum(reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton)) AS volume
WITH w, d, produksi,
     sum(volume) AS total,
     sum(CASE WHEN asal = w.id THEN volume ELSE 0 END) AS dari_lokal,
     collect({asal: asal, volume: volume}) AS rincian
UNWIND rincian AS x
WITH w, d, produksi, total, dari_lokal, x
ORDER BY x.volume DESC
WITH w, d, produksi, total, dari_lokal, collect(x)[0] AS utama
RETURN w.id AS wilayah,
       round(produksi, 1) AS produksi_lokal_ton,
       round(d.kebutuhan_ton, 1) AS kebutuhan_ton,
       round(d.kebutuhan_ton - produksi, 1) AS defisit_lokal_ton,
       round(100 * (total - dari_lokal) / total, 1) AS persen_dari_luar_wilayah,
       utama.asal AS sentra_asal_utama,
       round(utama.volume, 1) AS volume_dari_sentra_utama_ton
ORDER BY defisit_lokal_ton DESC;

// Hasil seharusnya (bawang_merah): 24 wilayah, 10 teratas:
// wilayah             | produksi | kebutuhan | defisit  | % dari luar | sentra asal utama
// Kota Surabaya       | 6.1      | 10096.5   | 10090.3  | 100.0       | Kabupaten Bojonegoro
// Kabupaten Jember    | 568.3    | 9023.7    | 8455.4   | 98.9        | Kabupaten Probolinggo
// Kabupaten Sidoarjo  | 238.0    | 7555.1    | 7317.1   | 99.4        | Kabupaten Bojonegoro
// Kabupaten Gresik    | 126.5    | 4743.4    | 4616.9   | 99.8        | Kabupaten Bojonegoro
// Kabupaten Lamongan  | 426.0    | 4774.7    | 4348.7   | 99.5        | Kabupaten Bojonegoro
// Kabupaten Pasuruan  | 1832.1   | 5749.4    | 3917.3   | 98.4        | Kabupaten Probolinggo
// Kabupaten Bangkalan | 11.2     | 3833.0    | 3821.8   | 100.0       | Kabupaten Malang
// Kabupaten Lumajang  | 191.9    | 3968.4    | 3776.5   | 99.8        | Kabupaten Probolinggo
// Kabupaten Jombang   | 1081.7   | 4731.3    | 3649.6   | 98.1        | Kabupaten Bojonegoro
// Kota Malang         | 0.0      | 3030.3    | 3030.3   | 100.0       | Kabupaten Malang
