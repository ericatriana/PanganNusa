// =====================================================================
// PanganNusa - 01 Impor data ke Neo4j
// Jalankan setelah 00_constraint.cypher, di Neo4j Browser (Neo4j 5.x).
// Data dibaca langsung dari GitHub, jadi laptop harus terhubung internet.
// Aman diulang: semua memakai MERGE, tidak membuat node/relasi dobel.
//
// Kalau ingin mengosongkan database dulu, jalankan baris ini terpisah:
//   MATCH (n) DETACH DELETE n;
// =====================================================================


// ---------- 1. WILAYAH (data riil BPS) ----------

// 1a. Provinsi
MERGE (p:Wilayah:Provinsi {id: 'Jawa Timur'})
SET p.nama = 'Jawa Timur', p.jenis_data = 'riil';

// 1b. Kabupaten/Kota + jumlah penduduk, terhubung ke Provinsi (PART_OF)
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/clean/wilayah_penduduk.csv' AS r
MERGE (w:Wilayah {id: r.wilayah})
SET w.nama = r.wilayah,
    w.tipe = r.tipe,
    w.tahun = toInteger(r.tahun),
    w.penduduk_jiwa = toInteger(r.penduduk_jiwa),
    w.sumber_data = r.sumber,
    w.jenis_data = 'riil'
FOREACH (_ IN CASE WHEN r.tipe = 'kabupaten' THEN [1] ELSE [] END | SET w:Kabupaten)
FOREACH (_ IN CASE WHEN r.tipe = 'kota'      THEN [1] ELSE [] END | SET w:Kota)
WITH w
MATCH (p:Provinsi {id: 'Jawa Timur'})
MERGE (w)-[:PART_OF]->(p);


// ---------- 2. PERIODE (tahun 2025 dan 12 bulan) ----------

MERGE (t:Periode:Tahun {id: '2025'})
SET t.tahun = 2025, t.nama = 'Tahun 2025';

MATCH (t:Periode {id: '2025'})
UNWIND range(1, 12) AS m
MERGE (b:Periode:Bulan {id: '2025-' + right('0' + toString(m), 2)})
SET b.tahun = 2025, b.bulan = m
MERGE (b)-[:PART_OF]->(t);


// ---------- 3. KOMODITAS (hierarki 4 tingkat) ----------
// Komoditas > Hortikultura > CabaiMerah > CabaiMerahBesar / CabaiMerahKeriting
// Komoditas > Hortikultura > BawangMerah

MERGE (h:Komoditas:Hortikultura {id: 'hortikultura'})
SET h.nama = 'Hortikultura'
MERGE (b:Komoditas:Hortikultura:BawangMerah {id: 'bawang_merah'})
SET b.nama = 'Bawang Merah'
MERGE (c:Komoditas:Hortikultura:CabaiMerah {id: 'cabai_merah'})
SET c.nama = 'Cabai Merah'
MERGE (cb:Komoditas:Hortikultura:CabaiMerah:CabaiMerahBesar {id: 'cabai_merah_besar'})
SET cb.nama = 'Cabai Merah Besar'
MERGE (ck:Komoditas:Hortikultura:CabaiMerah:CabaiMerahKeriting {id: 'cabai_merah_keriting'})
SET ck.nama = 'Cabai Merah Keriting'
MERGE (b)-[:PART_OF]->(h)
MERGE (c)-[:PART_OF]->(h)
MERGE (cb)-[:PART_OF]->(c)
MERGE (ck)-[:PART_OF]->(c);

// 3b. Konsumsi per kapita (BPS Susenas 2025) sebagai atribut komoditas
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/clean/konsumsi_per_kapita.csv' AS r
MATCH (k:Komoditas {id: r.komoditas})
SET k.konsumsi_kg_orang_bulan = toFloat(r.konsumsi_kg_orang_bulan),
    k.sumber_konsumsi = r.sumber;


// ---------- 4. PRODUKSI (data riil BPS 2025) ----------

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/clean/produksi.csv' AS r
MATCH (w:Wilayah {id: r.wilayah})
MATCH (k:Komoditas {id: r.komoditas})
MATCH (t:Periode {id: r.tahun})
MERGE (p:Produksi {id: r.wilayah + '|' + r.komoditas + '|' + r.tahun})
SET p.produksi_ton = toFloat(r.produksi_ton),
    p.tahun = toInteger(r.tahun),
    p.tingkat = r.tingkat,
    p.jenis_data = r.jenis_data,
    p.sumber_data = r.sumber
MERGE (w)-[:HAS_PRODUCTION]->(p)
MERGE (p)-[:FOR_COMMODITY]->(k)
MERGE (p)-[:IN_PERIOD]->(t);


// ---------- 5. KEBUTUHAN (estimasi: penduduk x konsumsi x 12 / 1000) ----------

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/synthetic/kebutuhan.csv' AS r
MATCH (w:Wilayah {id: r.wilayah})
MATCH (k:Komoditas {id: r.komoditas})
MATCH (t:Periode {id: r.tahun})
MERGE (d:Kebutuhan {id: r.wilayah + '|' + r.komoditas + '|' + r.tahun})
SET d.kebutuhan_ton = toFloat(r.kebutuhan_ton_per_tahun),
    d.tahun = toInteger(r.tahun),
    d.jenis_data = r.jenis_data,
    d.rumus = r.rumus
MERGE (w)-[:HAS_DEMAND]->(d)
MERGE (d)-[:FOR_COMMODITY]->(k)
MERGE (d)-[:IN_PERIOD]->(t);


// ---------- 6. HARGA (data riil PIHPS, Laporan Bulanan Jawa Timur) ----------

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/clean/harga.csv' AS r
MATCH (w:Wilayah {id: r.wilayah})
MATCH (k:Komoditas {id: r.komoditas})
MATCH (b:Periode {id: substring(r.tanggal, 0, 7)})
MERGE (h:Harga {id: r.komoditas + '|' + r.tanggal})
SET h.tanggal = date(r.tanggal),
    h.tahun = toInteger(r.tahun),
    h.tingkat_komoditas = r.tingkat,
    h.harga_produsen_rp_kg = toInteger(r.harga_produsen_rp_kg),
    h.harga_pedagang_besar_rp_kg = toInteger(r.harga_pedagang_besar_rp_kg),
    h.harga_konsumen_rp_kg = toInteger(r.harga_konsumen_rp_kg),
    h.sumber_data = 'PIHPS Bank Indonesia',
    h.jenis_data = 'riil'
MERGE (w)-[:HAS_PRICE]->(h)
MERGE (h)-[:FOR_COMMODITY]->(k)
MERGE (h)-[:IN_PERIOD]->(b);


// ---------- 7. PELAKU RANTAI PASOK (data sintetis) ----------
// Label bertingkat:
//   Pelaku > Produsen > PetaniBawang / PetaniCabai
//   Pelaku > PedagangBesar > Pengepul / Grosir
//   Pelaku > PedagangEceran > Pengecer
//   Pelaku > Konsumen
//   Pelaku > PasarLuarWilayah

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/synthetic/pelaku.csv' AS r
MERGE (n:Pelaku {id: r.id})
SET n.nama = r.nama,
    n.tipe = r.tipe,
    n.wilayah = r.wilayah,
    n.zona = CASE WHEN r.zona = '' THEN null ELSE r.zona END,
    n.komoditas = CASE WHEN r.komoditas = '' THEN null ELSE r.komoditas END,
    n.kapasitas_ton = toFloat(r.kapasitas_ton),
    n.jenis_data = 'sintetis'
FOREACH (_ IN CASE WHEN r.tipe = 'Produsen' THEN [1] ELSE [] END | SET n:Produsen)
FOREACH (_ IN CASE WHEN r.tipe = 'Produsen' AND r.komoditas = 'bawang_merah' THEN [1] ELSE [] END | SET n:PetaniBawang)
FOREACH (_ IN CASE WHEN r.tipe = 'Produsen' AND r.komoditas = 'cabai_merah'  THEN [1] ELSE [] END | SET n:PetaniCabai)
FOREACH (_ IN CASE WHEN r.tipe = 'Pengepul' THEN [1] ELSE [] END | SET n:PedagangBesar:Pengepul)
FOREACH (_ IN CASE WHEN r.tipe = 'Grosir'   THEN [1] ELSE [] END | SET n:PedagangBesar:Grosir)
FOREACH (_ IN CASE WHEN r.tipe = 'Pengecer' THEN [1] ELSE [] END | SET n:PedagangEceran:Pengecer)
FOREACH (_ IN CASE WHEN r.tipe = 'Konsumen' THEN [1] ELSE [] END | SET n:Konsumen)
FOREACH (_ IN CASE WHEN r.tipe = 'PasarLuarWilayah' THEN [1] ELSE [] END | SET n:PasarLuarWilayah);

// 7b. Lokasi pelaku (LOCATED_IN). Pasar Luar Wilayah tidak punya wilayah di Jawa Timur.
MATCH (n:Pelaku)
MATCH (w:Wilayah {id: n.wilayah})
MERGE (n)-[:LOCATED_IN]->(w);

// 7c. Zona (asumsi pembagian 5 zona) disalin ke wilayah
MATCH (n:Pelaku)-[:LOCATED_IN]->(w:Wilayah)
WHERE n.zona IS NOT NULL
SET w.zona = n.zona;


// ---------- 8. KIRIMAN BARANG (SUPPLIES, data sintetis) ----------
// status 'aktif' = kiriman yang berjalan, 'potensial' = jalur pengganti (volume 0)

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/synthetic/pasokan.csv' AS r
MATCH (a:Pelaku {id: r.dari_id})
MATCH (b:Pelaku {id: r.ke_id})
MERGE (a)-[s:SUPPLIES {komoditas: r.komoditas}]->(b)
SET s.status = r.status,
    s.volume_ton = toFloat(r.volume_ton_per_tahun),
    s.kapasitas_ton = toFloat(r.kapasitas_ton_per_tahun),
    s.biaya_rp_per_kg = toInteger(r.biaya_rp_per_kg),
    s.waktu_jam = toFloat(r.waktu_jam),
    s.jenis_data = 'sintetis';


// ---------- 9. KOMODITAS YANG DITANGANI / DIKONSUMSI ----------

// 9a. Produsen, pengepul, grosir: dari kolom komoditas
MATCH (n:Pelaku)
WHERE n.komoditas IS NOT NULL
MATCH (k:Komoditas {id: n.komoditas})
MERGE (n)-[:HANDLES]->(k);

// 9b. Pengecer dan Pasar Luar Wilayah: dari kiriman yang mereka terima
MATCH ()-[s:SUPPLIES {status: 'aktif'}]->(n:Pelaku)
WHERE n:Pengecer OR n:PasarLuarWilayah
MATCH (k:Komoditas {id: s.komoditas})
MERGE (n)-[:HANDLES]->(k);

// 9c. Konsumen mengonsumsi komoditas
MATCH ()-[s:SUPPLIES {status: 'aktif'}]->(n:Konsumen)
MATCH (k:Komoditas {id: s.komoditas})
MERGE (n)-[:CONSUMES]->(k);


// ---------- 10. VOLUME MASUK DAN KELUAR TIAP PELAKU ----------
// Dipakai Q1, Q4, Q7 untuk menghitung porsi kiriman di setiap langkah jalur.

// 10a. Pelaku satu komoditas (produsen, pengepul, grosir)
MATCH (n:Pelaku)
WHERE n.komoditas IS NOT NULL
OPTIONAL MATCH (n)-[o:SUPPLIES {status: 'aktif'}]->()
WITH n, coalesce(sum(o.volume_ton), 0) AS keluar
OPTIONAL MATCH ()-[i:SUPPLIES {status: 'aktif'}]->(n)
WITH n, keluar, coalesce(sum(i.volume_ton), 0) AS masuk
SET n.volume_keluar_ton = keluar, n.volume_masuk_ton = masuk;

// 10b. Pengecer, konsumen, pasar luar wilayah menangani dua komoditas: dipisah per komoditas
MATCH (n:Pelaku)
WHERE n.komoditas IS NULL
OPTIONAL MATCH ()-[ib:SUPPLIES {status: 'aktif', komoditas: 'bawang_merah'}]->(n)
WITH n, coalesce(sum(ib.volume_ton), 0) AS masuk_bawang
OPTIONAL MATCH ()-[ic:SUPPLIES {status: 'aktif', komoditas: 'cabai_merah'}]->(n)
WITH n, masuk_bawang, coalesce(sum(ic.volume_ton), 0) AS masuk_cabai
SET n.masuk_bawang_merah_ton = masuk_bawang,
    n.masuk_cabai_merah_ton = masuk_cabai;


// ---------- 11. SKENARIO RISIKO (sintetis) ----------

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/data/synthetic/risiko.csv' AS r
MATCH (w:Wilayah {id: r.wilayah})
MATCH (k:Komoditas {id: r.komoditas})
MERGE (x:Risiko {id: r.id})
SET x.jenis = r.jenis,
    x.penurunan_persen = toInteger(r.penurunan_persen),
    x.status = r.status,
    x.jenis_data = 'sintetis'
MERGE (w)-[:HAS_RISK]->(x)
MERGE (x)-[:FOR_COMMODITY]->(k);
