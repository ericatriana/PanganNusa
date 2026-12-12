// =====================================================================
// Q2 - Erica - Supply Chain Network
// Pelaku distribusi mana yang paling kritis, diukur dari tambahan kekurangan
// pasokan wilayah jika pelaku tersebut terganggu, dengan volume yang ditangani
// dan Betweenness Centrality sebagai indikator pendukung?
//
// Jalankan 4 langkah di bawah secara berurutan.
// Penalaran graph: Betweenness Centrality (plugin Graph Data Science).
// =====================================================================

// Langkah 1. Hapus graph proyeksi lama kalau ada (aman walau belum ada)
CALL gds.graph.drop('pn_aktif', false) YIELD graphName
RETURN graphName;

// Langkah 2. Buat graph proyeksi: hanya kiriman aktif antarpelaku distribusi
// (kiriman ke konsumen dan ke pasar luar wilayah tidak diikutkan)
// Seharusnya: nodeCount 133, relationshipCount 228
MATCH (a:Pelaku)-[r:SUPPLIES]->(b:Pelaku)
WHERE r.status = 'aktif' AND NOT b:Konsumen AND NOT b:PasarLuarWilayah
WITH gds.graph.project('pn_aktif', a, b) AS g
RETURN g.graphName AS graph, g.nodeCount AS nodeCount, g.relationshipCount AS relationshipCount;

// Langkah 3. Hitung Betweenness Centrality dan simpan sebagai atribut skor_betweenness
CALL gds.betweenness.write('pn_aktif', {writeProperty: 'skor_betweenness'})
YIELD nodePropertiesWritten
RETURN nodePropertiesWritten;

// Langkah 4. Kueri utama: ganggu setiap pengepul/grosir 100%, hitung kekurangan yang muncul
// Karena setiap pengecer menerima tepat sebesar kebutuhannya, semua barang yang
// lewat pelaku tersebut menjadi kekurangan di wilayah penerima.
MATCH path = (p:Produsen)-[:SUPPLIES*2..3]->(c:Pengecer)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = p.komoditas)
WITH c, relationships(path) AS rs, nodes(path) AS ns
WITH c, ns,
     reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton) AS volume
UNWIND ns[1..size(ns) - 1] AS x
WITH x, count(DISTINCT c) AS wilayah_terdampak, sum(volume) AS kekurangan
RETURN x.nama AS pelaku,
       x.tipe AS tipe,
       round(kekurangan, 1) AS kekurangan_jika_terganggu_ton,
       wilayah_terdampak,
       round(x.volume_masuk_ton, 1) AS volume_ditangani_ton,
       round(coalesce(x.skor_betweenness, 0), 1) AS betweenness
ORDER BY kekurangan_jika_terganggu_ton DESC
LIMIT 10;

// Hasil seharusnya:
// pelaku                                        | kekurangan | wilayah | volume ditangani | betweenness
// Grosir Kota Surabaya (bawang merah)           | 40097.6    | 14      | 40097.6          | 140.0
// Grosir Kabupaten Jember (bawang merah)        | 39172.1    | 16      | 39172.1          | 189.0
// Grosir Kota Malang (bawang merah)             | 29998.5    | 13      | 29998.5          | 85.5
// Pengepul Kabupaten Probolinggo (bawang merah) | 27420.4    | 16      | 57781.9          | 83.5
// Pengepul Kabupaten Bojonegoro (bawang merah)  | 25957.8    | 14      | 41899.6          | 37.5
// Grosir Kota Madiun (bawang merah)             | 22929.8    | 11      | 22929.8          | 129.0
// Pengepul Kabupaten Malang (bawang merah)      | 21714.6    | 17      | 43332.8          | 76.0
// Pengepul Kabupaten Kediri (bawang merah)      | 21041.4    | 17      | 21041.4          | 57.0
// Pengepul Kabupaten Nganjuk (bawang merah)     | 16050.8    | 11      | 231421.8         | 69.0
// Pengepul Kabupaten Mojokerto (bawang merah)   | 14139.8    | 14      | 14139.8          | 82.5
//
// Catatan: Pengepul Nganjuk menangani volume terbesar, tetapi hanya ~16 ribu ton yang
// dikirim ke pasar Jawa Timur; sisanya ke Pasar Luar Wilayah. Karena itu volume besar
// tidak otomatis berarti paling kritis bagi Jawa Timur.
