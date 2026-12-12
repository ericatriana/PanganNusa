// =====================================================================
// Q5 - Rahma - Alternative Supply Recommendation
// Sentra produksi alternatif mana yang masih memiliki kapasitas tersisa dan
// terhubung ke wilayah yang kekurangan melalui jaringan distribusi?
//
// Cara kerja:
//   1. Hitung kekurangan wilayah tujuan pada skenario (sama seperti Q4).
//   2. Calon sentra = pengepul komoditas yang sama di luar wilayah terganggu.
//      Barang yang bisa dialihkan = kirimannya ke Pasar Luar Wilayah,
//      dikurangi bagian yang ikut hilang kalau ia juga menerima dari sentra terganggu.
//   3. Cari jalur (aktif atau potensial) dari calon sentra ke pengecer tujuan,
//      langsung atau lewat grosir, yang masih punya sisa kapasitas.
//      Kapasitas jalur = sisa kapasitas terkecil di sepanjang jalur.
//   4. Bisa dikirim = nilai terkecil dari: barang yang bisa dialihkan,
//      kapasitas jalur, dan kekurangan.
//
// Ganti skenario dan wilayah tujuan di baris WITH pertama.
// =====================================================================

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

// calon sentra pengganti
MATCH (g:Pengepul {komoditas: k.id})-[plw:SUPPLIES {status: 'aktif'}]->(:PasarLuarWilayah)
WHERE g.wilayah <> w.id
OPTIONAL MATCH (w)<-[:LOCATED_IN]-(:Produsen {komoditas: k.id})-[rin:SUPPLIES {status: 'aktif'}]->(g)
WITH k, c, butuh, g, plw, x, coalesce(sum(rin.volume_ton), 0) AS masuk_dari_sentra_terganggu
WITH k, c, butuh, g,
     plw.volume_ton * (1 - masuk_dari_sentra_terganggu * x.penurunan_persen / 100.0 / g.volume_masuk_ton) AS bisa_dialihkan

// jalur ke pengecer tujuan yang masih punya sisa kapasitas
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

// Hasil seharusnya (RSK_01, tujuan Kota Surabaya, kekurangan 1022.0 ton), 7 baris:
// sentra                | bisa dialihkan | kapasitas jalur | bisa dikirim | status
// Kabupaten Banyuwangi  | 4001.5         | 2088.4          | 1022.0       | cukup
// Kabupaten Bojonegoro  | 15941.8        | 3745.1          | 1022.0       | cukup
// Kabupaten Malang      | 21618.1        | 3745.1          | 1022.0       | cukup
// Kabupaten Pamekasan   | 18223.7        | 3745.1          | 1022.0       | cukup
// Kabupaten Probolinggo | 30361.4        | 3745.1          | 1022.0       | cukup
// Kabupaten Sampang     | 38722.9        | 3745.1          | 1022.0       | cukup
// Kabupaten Sumenep     | 11105.3        | 3745.1          | 1022.0       | cukup
