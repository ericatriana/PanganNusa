// Q4 - Nabila: Estimasi kekurangan pasokan
WITH 'RSK_01' AS skenario
MATCH (w:Wilayah)-[:HAS_RISK]->(x:Risiko {id: skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas: k.id})
MATCH path = (p)-[:SUPPLIES*2..3]->(c:Pengecer)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
WITH x, k, c, relationships(path) AS rs, nodes(path) AS ns
WITH x, k, c,
     sum(reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton))
       * x.penurunan_persen / 100.0 AS hilang
MATCH (c)-[:LOCATED_IN]->(:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k)
WITH c, d.kebutuhan_ton AS kebutuhan, c['masuk_' + k.id + '_ton'] AS pasokan_awal, hilang
WITH c, kebutuhan, pasokan_awal, hilang, pasokan_awal - hilang AS tersisa
WITH c, kebutuhan, pasokan_awal, hilang, tersisa,
     CASE WHEN kebutuhan - tersisa > 0 THEN kebutuhan - tersisa ELSE 0 END AS kekurangan
RETURN c.wilayah AS wilayah,
       round(kebutuhan, 1) AS kebutuhan_ton,
       round(pasokan_awal, 1) AS pasokan_awal_ton,
       round(hilang, 1) AS pasokan_hilang_ton,
       round(tersisa, 1) AS pasokan_tersisa_ton,
       round(kekurangan, 1) AS kekurangan_ton,
       round(100 * kekurangan / kebutuhan, 1) AS kekurangan_persen_kebutuhan
ORDER BY kekurangan_ton DESC;
