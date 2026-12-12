# Pemeriksaan paket Laravel V2

**Sudah dijalankan di lingkungan pembuatan:**
- Perbandingan byte asli seluruh file di data/, cypher/, dan scripts/ yang berasal dari PanganNusa-main.zip. Nama CSV produksi yang sebelumnya terdampak encoding ekstraksi sudah disamakan dengan nama dari arsip asli. Tidak ada perubahan isi asli.
- PHP lint pada artisan, bootstrap, konfigurasi, route, controller, public/index.php: lulus. Belum termasuk kompilasi Blade oleh Laravel.
- Python compileall (launcher, API, script): lulus.
- TypeScript transpileModule pada app.ts dan vite.config.ts: lulus. Ini pemeriksaan sintaks, bukan typecheck dengan dependency lengkap.
- Hitungan manual dari script asli dibandingkan 8 ekspor Neo4j: lulus untuk kolom utama dan prioritas Q8 pada parameter referensi. Ini bukan hasil API live; script pembanding Q6 tidak membuktikan semua skenario Q6 asli layak secara pasokan.
- Q1: 10 baris; Q2: 10; Q3: 11; Q4: 11; Q5: 7; Q6: 7; Q7: 24; Q8: 2 (5 prioritas tiap komoditas).

**Belum diuji:** Composer/npm/pip install, kompilasi Blade dan Vite, typecheck lengkap, rendering browser/1366×768, API Laravel/Flask terhadap database aktual, GDS/APOC live, Docker build dan deployment. Composer tidak terpasang dan DNS registry tidak tersedia di lingkungan pembuatan; Neo4j milik kelompok tidak dapat diakses. Tidak ada screenshot hasil web aktual atau URL publik dalam paket. Jangan menyatakan pengujian ini lulus sebelum dijalankan.

**Uji di laptop:** `python start.py`, `python scripts/smoke_live.py` (web harus menyala), `cd webapp && npm run typecheck` dan `npm run build`. Verifikasi semua tab, parameter, kondisi kosong/error, graph Q3/Q4 dan Dijkstra, serta tampilan di browser. Untuk Docker, verifikasi tag Neo4j serta plugin sesuai versi sebelum menjalankan compose.

**Keputusan implementasi:** Laravel menjadi framework utama; Python Flask hanya graph service. Semua file Q1–Q8 asli dipertahankan; perubahan runtime terbatas pada parameter/nama proyeksi, pembersihan GDS dan kueri ringkasan tambahan. Q6 runtime tidak lagi memakai filter Q5 tambahan. Q6 asli perlu dibaca bersama Q5 agar kecukupan barang benar-benar diperiksa. Q3/Q4 memakai warna tingkat kekurangan dari Q4, bukan perhitungan ulang Python. File CSV referensi tidak digunakan sebagai fallback.

## Revisi desain dan perbaikan graph
- Controller Laravel: parameter opsional null/kosong dilewati; tipe bukan string tetap ditolak. PHP lint lulus.
- Pembentukan parameter graph: uji unit Q1–Q8 dan graph seluruh wilayah Q4 lulus. Q2 menggunakan kolom pelaku, bukan wilayah_terdampak numerik.
- Sintaks TypeScript app, brand-motion, graph-request lulus. Pemeriksaan manual pembanding CSV Q1–Q8 dijalankan ulang dan lulus.
- File Flask, data dan Cypher identik dengan ZIP Laravel sebelumnya. Tidak ada perubahan kueri analisis.
- Build dependency lengkap, browser aplikasi Laravel dan Neo4j live belum diuji di lingkungan ini; jalankan smoke_live.py di laptop. Uji parameter bukan uji render graph aktual.
- Font Manrope dipilih sebagai pendekatan estetika Taste Skill, bukan font yang diklaim sama persis. Foto tim berupa inisial sampai foto asli disediakan.
