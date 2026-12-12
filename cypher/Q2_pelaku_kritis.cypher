// Q2 - Erica: Pelaku distribusi paling kritis
// Langkah 1. Hapus graph proyeksi lama
CALL gds.graph.drop('pn_aktif', false) YIELD graphName
RETURN graphName;

// Langkah 2. Buat graph proyeksi
MATCH (a:Pelaku)-[r:SUPPLIES]->(b:Pelaku)
WHERE r.status = 'aktif' AND NOT b:Konsumen AND NOT b:PasarLuarWilayah
WITH gds.graph.project('pn_aktif', a, b) AS g
RETURN g.graphName AS graph, g.nodeCount AS nodeCount, g.relationshipCount AS relationshipCount;

// Langkah 3. Hitung Betweenness Centrality
CALL gds.betweenness.write('pn_aktif', {writeProperty: 'skor_betweenness'})
YIELD nodePropertiesWritten
RETURN nodePropertiesWritten;

// Langkah 4. Kueri utama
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
