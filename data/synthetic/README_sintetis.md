# Data sintetis PanganNusa

SEMUA pelaku, aliran, biaya, waktu, dan risiko di folder ini adalah KARANGAN untuk simulasi, bukan data lapangan.

## Cara menjalankan
Dari folder PanganNusa, jalankan:
python scripts/generate_data.py --clean data/clean --out data/synthetic

## Aturan
1. Acuan asli: produksi, penduduk, dan konsumsi per kapita (BPS 2025).
2. Kebutuhan = penduduk x konsumsi per bulan x 12. Hanya konsumsi rumah tangga.
3. Alur mengikuti pola utama BPS (data 2021): cabai Produsen-Pengepul-Pengecer-Konsumen; bawang Produsen-Pengepul-Grosir-Pengecer-Konsumen.
4. Produsen: satu per daerah penghasil per komoditas, seluruh produksinya dikirim ke 1-2 pengepul.
5. Pengepul: di 10 daerah penghasil terbesar per komoditas. Grosir bawang: Surabaya, Kota Malang, Kota Kediri, Kota Madiun, Jember.
6. Pengecer dan konsumen: satu per daerah. Sebagian punya 1 pemasok, sebagian 2.
7. Sisa produksi yang tidak diserap rumah tangga tertahan di pengepul (tidak dimodelkan ke mana perginya).
8. Cabai besar dan keriting digabung menjadi cabai merah untuk aliran, karena data konsumsi tidak memisahkannya.
9. Biaya (Rp/kg) dan waktu (jam) acak menurut kedekatan: satu daerah 200-400, satu zona 500-900, beda zona 1000-2000. Pembagian lima zona adalah asumsi kami, bukan jarak sebenarnya.
10. kapasitas_ton: produsen = produksi; pengepul dan grosir = volume x angka acak 1,05-1,3.
11. risiko.csv berisi 6 skenario simulasi, bukan kejadian nyata.
