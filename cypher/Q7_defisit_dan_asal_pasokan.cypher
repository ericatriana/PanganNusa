// Q7 - Nasyita: Defisit lokal dan asal pasokan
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
