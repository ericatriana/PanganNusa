// =====================================================================
// PanganNusa - Visualisasi graph untuk Q1-Q8
// Kueri di file ini mengembalikan node dan jalur (bukan angka),
// jadi hasilnya bisa dilihat sebagai gambar: View results -> pilih tampilan Graph.
// Jalankan satu blok per Run. Nilai di baris WITH bisa diganti.
// =====================================================================


// ---------- V0a. Skema Knowledge Graph (kelas dan jenis relasi) ----------
CALL db.schema.visualization();

// ---------- V0b. Hierarki komoditas (4 tingkat) ----------
MATCH path = (:Komoditas)-[:PART_OF*]->(:Komoditas {id: 'hortikultura'})
RETURN path;


// ---------- V1. Q1 - Asal pasokan satu wilayah (ketergantungan pada sentra) ----------
// Kabupaten Blitar: 75,3% bawang merahnya berasal dari sentra Kabupaten Malang
WITH 'Kabupaten Blitar' AS wilayah, 'bawang_merah' AS komoditas
MATCH path = (p:Produsen {komoditas: komoditas})-[:SUPPLIES*2..3]->(c:Pengecer {wilayah: wilayah})
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = komoditas)
RETURN path;


// ---------- V2. Q2 - Pelaku paling kritis dan semua hubungannya ----------
// Grosir Kota Surabaya: kekurangan terbesar (±40 ribu ton) jika terganggu
WITH 'GRO_kota_surabaya_bawang' AS pelaku
MATCH path = (x:Pelaku)-[:SUPPLIES {status: 'aktif'}]-(g:Pelaku {id: pelaku})
RETURN path;


// ---------- V3. Q3 - Jalur dampak gangguan sentra ----------
// Skenario RSK_01: banjir di Kabupaten Nganjuk, bawang merah turun 50%
WITH 'RSK_01' AS skenario
MATCH (w:Wilayah)-[hr:HAS_RISK]->(x:Risiko {id: skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas: k.id})
MATCH path = (p)-[:SUPPLIES*2..3]->(c:Pengecer)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
RETURN w, hr, x, path;


// ---------- V4. Q4 - Wilayah yang kekurangan beserta node kebutuhannya ----------
WITH 'RSK_01' AS skenario
MATCH (w:Wilayah)-[:HAS_RISK]->(x:Risiko {id: skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas: k.id})
MATCH path = (p)-[:SUPPLIES*2..3]->(c:Pengecer)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
WITH DISTINCT c, k
MATCH demand = (c)-[:LOCATED_IN]->(:Wilayah)-[:HAS_DEMAND]->(:Kebutuhan)-[:FOR_COMMODITY]->(k)
RETURN demand;


// ---------- V5. Q5 - Sentra pengganti: pengepul yang punya barang ke Pasar Luar Wilayah ----------
WITH 'bawang_merah' AS komoditas
MATCH path = (g:Pengepul {komoditas: komoditas})-[:SUPPLIES {status: 'aktif'}]->(:PasarLuarWilayah)
RETURN path;


// ---------- V6. Q6 - Semua jalur (aktif dan potensial) dari sentra pengganti ke wilayah tujuan ----------
// Jalur termurah hasil Dijkstra: Pengepul Bojonegoro -> Grosir Kota Surabaya -> Pengecer Kota Surabaya
WITH 'PGP_bojonegoro_bawang' AS sumber, 'Kota Surabaya' AS tujuan, 'bawang_merah' AS komoditas
MATCH path = (g:Pelaku {id: sumber})-[:SUPPLIES*1..2]->(c:Pengecer {wilayah: tujuan})
WHERE all(r IN relationships(path) WHERE r.komoditas = komoditas)
RETURN path;


// ---------- V7. Q7 - Wilayah defisit lokal dan asal pasokannya ----------
// Kota Surabaya: produksi bawang 6,1 ton, kebutuhan 10.096,5 ton, 100% dari luar wilayah
WITH 'Kota Surabaya' AS wilayah, 'bawang_merah' AS komoditas
MATCH path = (p:Produsen {komoditas: komoditas})-[:SUPPLIES*2..3]->(c:Pengecer {wilayah: wilayah})
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = komoditas)
MATCH lokal = (c)-[:LOCATED_IN]->(w:Wilayah)-[:HAS_PRODUCTION]->(:Produksi)-[:FOR_COMMODITY]->(:Komoditas {id: komoditas})
MATCH butuh = (w)-[:HAS_DEMAND]->(:Kebutuhan)-[:FOR_COMMODITY]->(:Komoditas {id: komoditas})
RETURN path, lokal, butuh;


// ---------- V8. Q8 - Node harga dengan selisih terbesar dan jalur pada tingkat tersebut ----------
// Cabai merah, 3 Maret 2025: selisih pedagang besar -> pasar tradisional Rp17.550/kg
// Pedagang besar cabai = Pengepul, jadi jalurnya Pengepul -> Pengecer
WITH 'cabai_merah' AS komoditas, '2025-03-03' AS tanggal
MATCH harga = (:Provinsi)-[:HAS_PRICE]->(h:Harga {id: komoditas + '|' + tanggal})-[:IN_PERIOD]->(:Periode)
MATCH jalur = (:Pengepul)-[:SUPPLIES {status: 'aktif', komoditas: komoditas}]->(:Pengecer {wilayah: 'Kota Surabaya'})
RETURN harga, jalur;
