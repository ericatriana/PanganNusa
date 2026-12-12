# PanganNusa — Web V2 Laravel

Website utama Laravel 12 + Blade + Vite, TypeScript, Tailwind, Motion, Phosphor, Chart.js, Cytoscape.js. Layanan graph internal Python Flask + driver resmi Neo4j. Tidak menggunakan Next.js, React, Jinja2, atau CSV untuk menjawab kueri web. Semua query Q1–Q8 memakai file asli; nilai contoh pada WITH dan nama proyeksi GDS dijadikan parameter. Proyeksi unik dan dibersihkan setelah selesai. Q2 menulis skor betweenness sesuai Cypher asli. Q6 dikembalikan ke logika asli; periksa kecukupan pasokan melalui Q5. Q3/Q4 dan dashboard memiliki kueri tambahan untuk ringkasan; Q4 membulatkan per baris sebelum penjumlahan ringkasan, sehingga total dapat berbeda 0,1 ton dari hitungan tanpa pembulatan.

## Jalankan lokal

Persyaratan: PHP >=8.2 (disarankan 8.3/8.4 dengan ext-mbstring, openssl, pdo, tokenizer, xml/dom, ctype, curl, fileinfo, session), Composer 2, Python 3.11–3.13, Node.js 22 LTS dan npm. Internet diperlukan untuk Composer/npm/pip. Neo4j Desktop dengan graph PanganNusa 2025 dan GDS/APOC yang kompatibel sudah menyala. Cek PHP `php -v`, `php -m`, Composer `composer --version`, Node `node -v`, Python `python --version`.

1. Ekstrak ZIP dan buka folder PanganNusa-main (root) di VS Code.
2. Nyalakan database kelompok di Neo4j Desktop; jangan impor ulang jika graph sudah tersedia.
3. Jalankan `python start.py` (Windows `py start.py`). Launcher meminta URI, username, nama database dan password bila belum ada. Default bolt://localhost:7687, neo4j, neo4j. Password tidak dicetak; file `.env` lokal diabaikan Git. Launcher membuat app key dan token internal, memasang dependensi dan membangun aset, lalu menjalankan Flask dan Laravel.
4. Buka http://localhost:8000. Flask internal di 127.0.0.1:5000. Jika Neo4j tidak menyala, website menampilkan pesan error, bukan hasil palsu.
5. Buka halaman fitur, pilih tab Q dan filter, klik Jalankan analisis. Q2 menggunakan tombol Hitung pelaku kritis. Klik Lihat pada baris tabel untuk menelusuri graph. Lihat kueri Cypher menampilkan statement aktual dan parameter. Export CSV mengambil hasil live.

### Manual
- Root: `python -m venv .venv`; aktifkan venv (`.venv\Scripts\activate` pada Windows, `source .venv/bin/activate` pada Linux/macOS); `python -m pip install -r app/requirements.txt`.
- Salin `.env.example` ke `.env`, isi koneksi Neo4j dan token acak `GRAPH_API_TOKEN`. Jalankan `python app/app.py`.
- Terminal lain: `cd webapp`, `composer install`, salin `.env.example` ke `.env`, `php artisan key:generate`, isi `GRAPH_API_TOKEN` sama persis dengan root; `npm install`, `npm run build`, `php artisan serve --host=127.0.0.1 --port=8000`.
- Jika menggunakan PHP manual, pastikan direktori storage/framework/{cache/data,sessions,views}, storage/logs dan bootstrap/cache tersedia dan writable. Jangan mengaktifkan debug di produksi.

### Jika database belum diimpor
Set `.env` ke database khusus yang kosong dan gunakan `python app/import_local.py` setelah dependency tersedia. Script memakai constraint dan impor asli dengan CSV lokal (menggantikan LOAD CSV remote di runtime). Script menolak database berisi node; tidak ada penghapusan otomatis. Pastikan plugin dan versi Neo4j sesuai, lalu jalankan `cypher/02_cek.cypher` di Browser. Jika impor terputus, cek kondisi database sebelum menjalankan ulang. Hasil target: 511 node, 1.838 relasi, 524 SUPPLIES; hasil aktual di homepage berasal dari Neo4j.

## Halaman
| URL | Isi |
|---|---|
| `/` | Beranda editorial, pangsa Nganjuk live, statistik graph, empat fitur, sumber, animasi warna |
| `/analisis/dashboard` | Produksi/kebutuhan, tabel 38 kab/kota, Chart.js harga 12 tanggal |
| `/analisis/jaringan` | Erica Q1 dan Q2, graph ketergantungan/pelaku kritis |
| `/analisis/simulasi` | Nabila Q3 dan Q4, skenario, dampak, warna tingkat kekurangan |
| `/analisis/alternatif` | Rahma Q5 dan Q6, wilayah yang kekurangan, jalur potensial & Dijkstra |
| `/analisis/harga` | Nasyita Q7 dan Q8, asal pasokan dan prioritas evaluasi |

## Validasi sebelum laporan
`python scripts/test_reference.py` (install networkx bila belum): pembanding hitungan manual vs CSV, bukan pengujian web. Setelah web berjalan `python scripts/smoke_live.py` menguji delapan API melalui Laravel dengan referensi CSV. Cek hasil visual di browser: laptop 1366x768, ponsel, pilih semua tab, skenario, komoditas, target, empty state, error. Ambil screenshot hanya dari web aktual. Jangan menggunakan screenshot atau CSV referensi sebagai hasil live. Lihat `docs/TEST_STATUS.md`.

## Desain & sumber
Manrope Variable, Geist Mono untuk kode, palet hijau hutan, Tailwind, Motion scroll reveal, animasi canvas berbasis scroll dan marquee teknologi, Phosphor, layout editorial dan dashboard. Nexcent hanya acuan komponen. Foto dari ZIP referensi sebelumnya, hanya ilustrasi pertanian (bukan foto sentra Nganjuk yang terverifikasi). Periksa izin pemakaian foto sebelum publikasi, atau ganti dengan aset berlisensi. Font diinstal melalui npm; paket tidak membundel file font.

## Catatan metode
Harga PIHPS Jawa Timur 2025: tanggal pertama yang tersedia pada tiap bulan, bukan rata-rata bulanan. Harga riil dan distribusi sintetis berbeda; selisih harga bukan keuntungan. Baseline kebutuhan adalah estimasi rumah tangga; Q7 memakai alokasi pasokan. Q5/Q6 kandidat dihitung independen, bukan optimasi alokasi semua wilayah secara bersamaan. Q6 asli memfilter kapasitas jalur tetapi tidak memfilter kecukupan barang yang dialihkan dari pasar luar wilayah; Q5 harus menjadi pemeriksaan pendamping sebelum mengambil keputusan. Tidak ada perubahan file `data/` atau `cypher/`.

Deployment: `README_DEPLOY.md`. Tidak ada URL publik aktif di paket ini.
