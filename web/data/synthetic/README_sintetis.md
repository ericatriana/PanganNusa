# Data sintetis PanganNusa

SEMUA pelaku, aliran, biaya, waktu, kapasitas, dan risiko di folder ini adalah KARANGAN untuk simulasi, bukan data lapangan.
Yang riil hanya produksi, penduduk, dan konsumsi per kapita (BPS 2025) yang menjadi acuannya.

## Cara menjalankan
Dari folder PanganNusa, jalankan:

    python scripts/generate_data.py --clean data/clean --out data/synthetic

Hasilnya selalu sama setiap kali dijalankan (seed 42 dan 43).

## File
| File | Isi |
|---|---|
| pelaku.csv | 172 pelaku: 70 produsen, 20 pengepul, 5 grosir, 38 pengecer, 38 konsumen, 1 Pasar Luar Wilayah |
| pasokan.csv | 524 relasi kiriman: 322 aktif, 202 potensial |
| kebutuhan.csv | 76 estimasi kebutuhan rumah tangga (38 wilayah x 2 komoditas) |
| risiko.csv | 6 skenario gangguan produksi |

Kolom pasokan.csv: dari_id, ke_id, komoditas, status (aktif/potensial), volume_ton_per_tahun, kapasitas_ton_per_tahun, biaya_rp_per_kg, waktu_jam.

## Aturan
1. Acuan asli: produksi, penduduk, dan konsumsi per kapita (BPS 2025).
2. Kebutuhan = penduduk x konsumsi per bulan x 12 / 1000 (ton/tahun). Hanya konsumsi rumah tangga.
3. Alur mengikuti pola utama BPS Pola Distribusi Perdagangan 2022 (data 2021): cabai Produsen-Pengepul-Pengecer-Konsumen; bawang Produsen-Pengepul-Grosir-Pengecer-Konsumen.
4. Produsen: satu per daerah penghasil per komoditas, seluruh produksinya dikirim ke 1-2 pengepul.
5. Pengepul: di 10 daerah penghasil terbesar per komoditas. Grosir bawang: Kota Surabaya, Kota Malang, Kota Kediri, Kota Madiun, Kabupaten Jember.
6. Satu node pelaku mewakili semua pedagang sejenis di satu wilayah, bukan satu orang.
7. Pengecer dan konsumen: satu per daerah. Sebagian pengecer punya 1 pemasok, sebagian 2. Pengecer menerima tepat sebesar kebutuhan wilayahnya.
8. Sisa produksi pengepul yang tidak diserap rumah tangga Jawa Timur dikirim ke "Pasar Luar Wilayah" (luar provinsi, industri, dan lainnya). Barang masuk = barang keluar di setiap pengepul, grosir, dan pengecer.
9. Saat simulasi gangguan, setiap pelaku mengurangi semua kirimannya dengan persentase yang sama dengan penurunan barang yang ia terima (dibagi rata ke semua pembeli).
10. Cabai besar dan keriting digabung menjadi cabai merah untuk aliran, karena data konsumsi tidak memisahkannya.
11. Biaya (Rp/kg) dan waktu (jam) acak menurut kedekatan: satu daerah 200-400, satu zona 500-900, beda zona 1000-2000, ke Pasar Luar Wilayah 1500-2500. Pembagian lima zona adalah asumsi, bukan jarak sebenarnya.
12. kapasitas_ton (node): produsen = produksi; pengepul dan grosir = volume masuk x angka acak 1,05-1,3.
13. kapasitas_ton_per_tahun (relasi aktif) = volume x angka acak 1,05-1,3; relasi ke konsumen dan ke Pasar Luar Wilayah = volume.
14. Relasi potensial = jalur pengganti yang belum dipakai (volume 0):
    - cabai: pengepul -> pengecer di zona yang sama, ditambah 2 pengepul lintas zona per pengecer;
    - bawang: pengepul -> semua grosir, serta grosir -> pengecer di zona yang sama ditambah 1 grosir lintas zona per pengecer.
    Kapasitasnya: ke pengecer = kebutuhan wilayah x 0,3-0,8; pengepul -> grosir = permintaan grosir x 0,2-0,5.
15. Barang yang bisa dialihkan saat gangguan = kiriman pengepul ke Pasar Luar Wilayah.
16. risiko.csv berisi 6 skenario gangguan produksi untuk simulasi, bukan kejadian nyata.
17. Awalan ID pelaku: PRO = produsen, PGP = pengepul, GRO = grosir, PGC = pengecer, KON = konsumen, PLW = Pasar Luar Wilayah.
18. Nama wilayah ditulis lengkap sama dengan data bersih (contoh: "Kabupaten Pacitan", "Kota Surabaya").

## Perubahan dari versi Week 14
- Aliran aktif lama tidak berubah (angka volume, biaya, dan waktu sama persis).
- Ditambah: node Pasar Luar Wilayah, kolom status dan kapasitas relasi, 202 relasi potensial, kebutuhan.csv.
- Nama wilayah ditulis lengkap.
- Awalan ID pengecer dan pengepul dibedakan (PGC_ dan PGP_), sebelumnya sama-sama PEN_.
- RSK_06 (Kabupaten Pasuruan, cabai) diganti dari jalan_terputus menjadi gagal_panen.
