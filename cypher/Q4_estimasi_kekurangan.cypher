// =====================================================================
// Q4 - Nabila - Disruption Simulation
// Berapa estimasi kekurangan pasokan setiap wilayah akibat gangguan produksi,
// dihitung dari volume yang tersisa pada setiap relasi pasokan setelah
// gangguan merambat?
//
// Cara kerja:
//   1. Hitung barang yang hilang per pengecer (sama seperti Q3).
//   2. Pasokan tersisa = pasokan awal pengecer - barang yang hilang.
//   3. Kekurangan = kebutuhan - pasokan tersisa (kalau minus, ditulis 0).
//
// Ganti skenario di baris WITH pertama: 'RSK_01' sampai 'RSK_06'.
// =====================================================================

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

// Hasil seharusnya (RSK_01: Kabupaten Nganjuk, bawang merah, turun 50%):
// wilayah              | kebutuhan | awal    | hilang | tersisa | kekurangan | %
// Kota Surabaya        | 10096.5   | 10096.5 | 1022.0 | 9074.5  | 1022.0     | 10.1
// Kabupaten Nganjuk    | 3921.4    | 3921.4  | 926.2  | 2995.2  | 926.2      | 23.6
// Kabupaten Madiun     | 2620.7    | 2620.7  | 884.2  | 1736.5  | 884.2      | 33.7
// Kabupaten Sampang    | 3538.8    | 3538.8  | 835.8  | 2703.0  | 835.8      | 23.6
// Kabupaten Magetan    | 2373.6    | 2373.6  | 800.9  | 1572.8  | 800.9      | 33.7
// Kabupaten Ponorogo   | 3327.3    | 3327.3  | 785.8  | 2541.4  | 785.8      | 23.6
// Kabupaten Ngawi      | 3055.4    | 3055.4  | 721.6  | 2333.8  | 721.6      | 23.6
// Kabupaten Banyuwangi | 6077.1    | 6077.1  | 615.1  | 5461.9  | 615.1      | 10.1
// Kabupaten Pacitan    | 2028.6    | 2028.6  | 479.1  | 1549.5  | 479.1      | 23.6
// Kabupaten Tuban      | 4240.9    | 4240.9  | 429.3  | 3811.6  | 429.3      | 10.1
// Kota Madiun          | 701.0     | 701.0   | 236.5  | 464.5   | 236.5      | 33.7
// Total: 11 wilayah, kekurangan 7736.6 ton
//
// Catatan: pasokan awal = kebutuhan karena data sintetis mengirim tepat sebesar
// kebutuhan ke setiap pengecer (keputusan kelompok no. 2).
