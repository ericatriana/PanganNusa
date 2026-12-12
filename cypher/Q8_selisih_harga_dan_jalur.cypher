// Q8 - Nasyita: Selisih harga dan jalur prioritas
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
