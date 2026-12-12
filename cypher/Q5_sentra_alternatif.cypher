// Q5 - Rahma: Sentra alternatif
WITH 'RSK_01' AS skenario, 'Kota Surabaya' AS tujuan
MATCH (w:Wilayah)-[:HAS_RISK]->(x:Risiko {id: skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas: k.id})
MATCH path = (p)-[:SUPPLIES*2..3]->(c:Pengecer {wilayah: tujuan})
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
WITH w, x, k, c, relationships(path) AS rs, nodes(path) AS ns
WITH w, x, k, c,
     sum(reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton))
       * x.penurunan_persen / 100.0 AS hilang
MATCH (c)-[:LOCATED_IN]->(:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k)
WITH w, x, k, c, d.kebutuhan_ton - (c['masuk_' + k.id + '_ton'] - hilang) AS selisih
WITH w, x, k, c, CASE WHEN selisih > 0 THEN selisih ELSE 0 END AS butuh

MATCH (g:Pengepul {komoditas: k.id})-[plw:SUPPLIES {status: 'aktif'}]->(:PasarLuarWilayah)
WHERE g.wilayah <> w.id
OPTIONAL MATCH (w)<-[:LOCATED_IN]-(:Produsen {komoditas: k.id})-[rin:SUPPLIES {status: 'aktif'}]->(g)
WITH k, c, butuh, g, plw, x, coalesce(sum(rin.volume_ton), 0) AS masuk_dari_sentra_terganggu
WITH k, c, butuh, g,
     plw.volume_ton * (1 - masuk_dari_sentra_terganggu * x.penurunan_persen / 100.0 / g.volume_masuk_ton) AS bisa_dialihkan

MATCH jp = (g)-[:SUPPLIES*1..2]->(c)
WHERE all(r IN relationships(jp) WHERE r.komoditas = k.id AND r.kapasitas_ton - r.volume_ton > 0)
  AND all(n IN nodes(jp)[1..-1] WHERE n:Grosir)
WITH g, butuh, bisa_dialihkan,
     max(reduce(m = 1.0e12, r IN relationships(jp) |
         CASE WHEN r.kapasitas_ton - r.volume_ton < m THEN r.kapasitas_ton - r.volume_ton ELSE m END)) AS kapasitas_jalur
WITH g, butuh, bisa_dialihkan, kapasitas_jalur,
     reduce(m = butuh, v IN [bisa_dialihkan, kapasitas_jalur] | CASE WHEN v < m THEN v ELSE m END) AS bisa_dikirim
RETURN g.wilayah AS sentra_alternatif,
       round(butuh, 1) AS kekurangan_tujuan_ton,
       round(bisa_dialihkan, 1) AS barang_bisa_dialihkan_ton,
       round(kapasitas_jalur, 1) AS kapasitas_jalur_ton,
       round(bisa_dikirim, 1) AS bisa_dikirim_ton,
       CASE WHEN bisa_dikirim >= butuh - 0.001 THEN 'cukup' ELSE 'sebagian' END AS status
ORDER BY bisa_dikirim_ton DESC, sentra_alternatif;
