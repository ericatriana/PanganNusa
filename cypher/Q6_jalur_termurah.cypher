// =====================================================================
// Q6 - Rahma - Alternative Supply Recommendation
// Jalur distribusi alternatif mana yang memiliki estimasi biaya terendah
// dengan mempertimbangkan kapasitas dan kondisi jaringan?
//
// Penalaran graph: Dijkstra (plugin Graph Data Science), bobot = biaya Rp/kg.
// Jalankan 3 langkah di bawah secara berurutan.
// Ganti skenario dan wilayah tujuan di langkah 2 dan 3 (harus sama).
// =====================================================================

// Langkah 1. Hapus graph proyeksi lama kalau ada
CALL gds.graph.drop('pn_alternatif', false) YIELD graphName
RETURN graphName;

// Langkah 2. Buat graph proyeksi berisi jalur yang masih muat untuk kekurangan wilayah tujuan
// Hanya relasi komoditas yang sama, menuju grosir/pengecer, dengan sisa kapasitas >= kekurangan.
WITH 'RSK_01' AS skenario, 'Kota Surabaya' AS tujuan
MATCH (w:Wilayah)-[:HAS_RISK]->(x:Risiko {id: skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas: k.id})
MATCH path = (p)-[:SUPPLIES*2..3]->(c:Pengecer {wilayah: tujuan})
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
WITH x, k, c, relationships(path) AS rs, nodes(path) AS ns
WITH x, k, c,
     sum(reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton))
       * x.penurunan_persen / 100.0 AS hilang
MATCH (c)-[:LOCATED_IN]->(:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k)
WITH k, d.kebutuhan_ton - (c['masuk_' + k.id + '_ton'] - hilang) AS butuh
MATCH (a:Pelaku)-[r:SUPPLIES]->(b:Pelaku)
WHERE r.komoditas = k.id
  AND (b:Grosir OR b:Pengecer)
  AND r.kapasitas_ton - r.volume_ton >= butuh
WITH gds.graph.project('pn_alternatif', a, b,
       {relationshipProperties: {biaya: toFloat(r.biaya_rp_per_kg)}}) AS g
RETURN g.graphName AS graph, g.nodeCount AS nodeCount, g.relationshipCount AS relationshipCount;

// Langkah 3. Dijkstra dari setiap pengepul pengganti ke pengecer tujuan
// (kekurangan dihitung ulang supaya hanya pengepul yang ada di graph proyeksi yang dipakai)
WITH 'RSK_01' AS skenario, 'Kota Surabaya' AS tujuan
MATCH (w:Wilayah)-[:HAS_RISK]->(x:Risiko {id: skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas: k.id})
MATCH path = (p)-[:SUPPLIES*2..3]->(t:Pengecer {wilayah: tujuan})
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
WITH w, x, k, t, relationships(path) AS rs, nodes(path) AS ns
WITH w, x, k, t,
     sum(reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton))
       * x.penurunan_persen / 100.0 AS hilang
MATCH (t)-[:LOCATED_IN]->(:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k)
WITH w, k, t, d.kebutuhan_ton - (t['masuk_' + k.id + '_ton'] - hilang) AS butuh
MATCH (g:Pengepul {komoditas: k.id})-[:SUPPLIES {status: 'aktif'}]->(:PasarLuarWilayah)
WHERE g.wilayah <> w.id
  AND EXISTS {
        MATCH (g)-[r:SUPPLIES]->(b)
        WHERE r.komoditas = k.id AND (b:Grosir OR b:Pengecer) AND r.kapasitas_ton - r.volume_ton >= butuh
      }
CALL gds.shortestPath.dijkstra.stream('pn_alternatif', {
       sourceNode: g,
       targetNode: t,
       relationshipWeightProperty: 'biaya'
     })
YIELD totalCost, nodeIds
RETURN g.wilayah AS sentra_alternatif,
       toInteger(totalCost) AS biaya_rp_per_kg,
       round(butuh, 1) AS kekurangan_ton,
       round(totalCost * butuh * 1000 / 1000000, 1) AS estimasi_total_biaya_juta_rp,
       [n IN gds.util.asNodes(nodeIds) | n.nama] AS jalur
ORDER BY biaya_rp_per_kg ASC;

// Hasil seharusnya (RSK_01, tujuan Kota Surabaya, kekurangan 1022.0 ton), 7 baris:
// sentra                | biaya Rp/kg | total (juta Rp) | jalur
// Kabupaten Bojonegoro  | 724         | 739.9           | Pengepul Bojonegoro -> Grosir Kota Surabaya -> Pengecer Kota Surabaya
// Kabupaten Pamekasan   | 1308        | 1336.8          | Pengepul Pamekasan -> Grosir Kota Surabaya -> Pengecer Kota Surabaya
// Kabupaten Probolinggo | 1315        | 1343.9          | Pengepul Probolinggo -> Grosir Kota Surabaya -> Pengecer Kota Surabaya
// Kabupaten Malang      | 1611        | 1646.4          | Pengepul Malang -> Grosir Kota Surabaya -> Pengecer Kota Surabaya
// Kabupaten Sumenep     | 1707        | 1744.6          | Pengepul Sumenep -> Grosir Kota Surabaya -> Pengecer Kota Surabaya
// Kabupaten Banyuwangi  | 1887        | 1928.5          | Pengepul Banyuwangi -> Grosir Kabupaten Jember -> Pengecer Kota Surabaya
// Kabupaten Sampang     | 2068        | 2113.5          | Pengepul Sampang -> Grosir Kota Surabaya -> Pengecer Kota Surabaya
// (total biaya bisa berbeda 0,1 karena pembulatan kekurangan)
//
// Estimasi total biaya = biaya_rp_per_kg x kekurangan (ton) x 1000.
// Contoh Bojonegoro: 724 x 1022.0 x 1000 = Rp 739,9 juta.
