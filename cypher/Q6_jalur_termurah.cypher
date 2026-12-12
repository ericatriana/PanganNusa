// Q6 - Rahma: Jalur alternatif termurah
// Langkah 1. Hapus graph proyeksi lama
CALL gds.graph.drop('pn_alternatif', false) YIELD graphName
RETURN graphName;

// Langkah 2. Buat graph proyeksi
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

// Langkah 3. Dijkstra ke pengecer tujuan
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
