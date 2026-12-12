// Q1 - Erica: Ketergantungan wilayah pada satu sentra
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
