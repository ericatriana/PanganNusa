// =====================================================================
// Q8 - Nasyita - Supply & Price Analysis
// Pada tanggal dan tingkat distribusi mana selisih harga positif terbesar terjadi,
// serta jalur distribusi dan wilayah penerima mana yang menyalurkan volume
// terbesar pada tingkat tersebut?
//
// Cara kerja:
//   1. Dari node Harga (PIHPS, riil), hitung selisih antartingkat yang berdekatan:
//      pedagang besar - produsen, dan pasar tradisional - pedagang besar.
//   2. Ambil selisih positif terbesar per komoditas.
//   3. Petakan tingkat harga ke pelaku di jaringan (keputusan kelompok no. 7):
//      pedagang besar = Pengepul untuk cabai, Grosir untuk bawang.
//   4. Telusuri kiriman aktif pada tingkat itu, urutkan wilayah penerima berdasarkan volume.
//
// Catatan: harga adalah data riil tingkat provinsi; jaringan adalah data sintetis.
// Indikator nilai = volume x selisih harga, hanya untuk prioritas evaluasi,
// BUKAN keuntungan pedagang.
// =====================================================================

MATCH (h:Harga)-[:FOR_COMMODITY]->(k:Komoditas)
WHERE k.id IN ['bawang_merah', 'cabai_merah']
UNWIND [
  ['produsen_ke_pedagang_besar', h.harga_produsen_rp_kg, h.harga_pedagang_besar_rp_kg],
  ['pedagang_besar_ke_pasar', h.harga_pedagang_besar_rp_kg, h.harga_konsumen_rp_kg]
] AS t
WITH k, h, t[0] AS tingkat, t[1] AS harga_awal, t[2] AS harga_akhir, t[2] - t[1] AS selisih
WHERE selisih > 0
WITH k, h, tingkat, harga_awal, harga_akhir, selisih
ORDER BY selisih DESC
WITH k, collect({tanggal: h.tanggal, tingkat: tingkat, awal: harga_awal, akhir: harga_akhir, selisih: selisih})[0] AS top

MATCH path = (a:Pelaku)-[:SUPPLIES*1..2]->(b:Pelaku)
WHERE all(r IN relationships(path) WHERE r.status = 'aktif' AND r.komoditas = k.id)
  AND (
        (top.tingkat = 'pedagang_besar_ke_pasar' AND length(path) = 1 AND b:Pengecer
          AND ((k.id = 'cabai_merah' AND a:Pengepul) OR (k.id = 'bawang_merah' AND a:Grosir)))
     OR (top.tingkat = 'produsen_ke_pedagang_besar' AND a:Produsen
          AND ((k.id = 'cabai_merah' AND b:Pengepul AND length(path) = 1)
            OR (k.id = 'bawang_merah' AND b:Grosir AND length(path) = 2)))
      )
WITH k, top, b.wilayah AS wilayah_penerima, relationships(path) AS rs, nodes(path) AS ns
WITH k, top, wilayah_penerima,
     sum(reduce(v = rs[0].volume_ton, i IN range(1, size(rs) - 1) | v * rs[i].volume_ton / ns[i].volume_keluar_ton)) AS volume
ORDER BY volume DESC
WITH k, top,
     collect({wilayah: wilayah_penerima,
              volume_ton: round(volume, 1),
              indikator_nilai_selisih_juta_rp: round(volume * 1000 * top.selisih / 1000000, 1)})[0..5] AS prioritas
RETURN k.id AS komoditas,
       top.tanggal AS tanggal,
       top.tingkat AS tingkat,
       top.awal AS harga_awal_rp_kg,
       top.akhir AS harga_akhir_rp_kg,
       top.selisih AS selisih_rp_kg,
       prioritas
ORDER BY komoditas;

// Hasil seharusnya:
// bawang_merah | 2025-08-01 | produsen_ke_pedagang_besar | 31550 | 43900 | 12350
//   prioritas: Kota Surabaya 40097.6 | Kabupaten Jember 39172.1 | Kota Malang 29998.5 |
//              Kota Madiun 22929.8 | Kota Kediri 12757.5
// cabai_merah  | 2025-03-03 | pedagang_besar_ke_pasar    | 44700 | 62250 | 17550
//   prioritas: Kota Surabaya 2814.3 | Kabupaten Malang 2645.2 | Kabupaten Jember 2515.3 |
//              Kabupaten Sidoarjo 2105.9 | Kabupaten Banyuwangi 1694.0
