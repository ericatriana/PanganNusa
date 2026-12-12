# PanganNusa — Cleaning saja

Jalankan `python -m pip install -r requirements.txt` lalu `python clean_dataset.py`.
Jika tiga ekspor PIHPS sudah dipastikan Jawa Timur, gunakan `python clean_dataset.py --wilayah-harga "Jawa Timur"`.

Output data_clean: wilayah_penduduk.csv, produksi.csv, konsumsi_per_kapita.csv, harga.csv, audit_tanda_strip.csv, laporan_validasi.json. Tidak ada hasil kueri atau jaringan sintetis. Data asli tidak diubah.

Harga bawang ukuran sedang dihapus setelah diuji identik dengan agregat. Harga menjadi 48 baris (144 observasi), bukan 60. Produksi 152 baris mencakup agregat cabai serta dua subkategori. Poldis tetap referensi PDF. Konsumsi diekstrak manual. Satuan penduduk dan tanda strip perlu konfirmasi BPS; cakupan harga belum terkonfirmasi.
