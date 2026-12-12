# Deployment PanganNusa

## Vercel Multi-Service

Gunakan root repository (`.`) dan [vercel.json](../vercel.json). Biarkan perintah build, direktori output dan port mengikuti Dockerfile. Jangan aktifkan service tambahan hasil deteksi otomatis.

- `webapp` melayani semua URL publik melalui Apache dan Laravel. Node 22 menjalankan `npm ci` dan `npm run build` untuk menghasilkan `public/build/manifest.json` dan aset Blade.
- `graph-api` menjalankan Flask dengan Gunicorn. Root `web` menyertakan `cypher/` untuk Q1–Q8. Hanya Laravel yang memanggilnya melalui binding `GRAPH_API_URL`. Jangan isi variabel ini di Dashboard atau tambahkan rewrite langsung ke Flask.
- Browser memanggil `/api/*` pada domain halaman. Laravel memvalidasi parameter, membatasi permintaan dan mengirim token ke Flask.

### Environment Variables

Gunakan [template root](../.env.example) untuk Production dan Preview. Gunakan database terpisah untuk Preview karena Q2 menulis skor. Jangan unggah file .env ke Git.

1. Atur `APP_ENV=production`, `APP_DEBUG=false`, `APP_URL` sesuai origin HTTPS aplikasi, serta pengaturan proxy, sesi, cache dan log sesuai template. Aktifkan kepercayaan proxy hanya di belakang proxy terkontrol.
2. Buat `APP_KEY` dengan `python -c "import base64,secrets; print('base64:'+base64.b64encode(secrets.token_bytes(32)).decode())"`. Simpan sebagai secret.
3. Buat `GRAPH_API_TOKEN` dengan `python -c "import secrets; print(secrets.token_urlsafe(32))"`. Gunakan nilai yang sama untuk kedua service. Jangan pakai awalan VITE_ untuk secret.
4. Isi `NEO4J_URI`, `NEO4J_USER` (dari `NEO4J_USERNAME`), `NEO4J_PASSWORD` dan `NEO4J_DATABASE` sesuai file kredensial Aura. Jalankan `python web/app/import_local.py` sekali pada database kosong dengan variabel tersebut. Build tidak mengimpor data.
5. Pada AuraDB Free pilih `GRAPH_ENGINE=networkx`. Flask menghitung betweenness Q2 dan jalur Dijkstra Q6 dari data Neo4j tanpa menyimpan skor. Tanpa variabel ini, mode GDS asli tetap digunakan dan perlu izin mengelola proyeksi serta menulis skor.

### Verifikasi

Dari root repository, uji image menggunakan `docker build -f web/app/Dockerfile web` dan `docker build web/webapp`. Untuk pengujian lokal lengkap gunakan Compose di bawah. Gunicorn memakai port 80 secara default dan 5000 melalui Compose.

Setelah deployment disetujui, cek `/up`, `/`, kelima halaman analisis dan aset melalui HTTPS. Cek `/api/health`, `/api/options`, `/api/dashboard`, lalu jalankan Q1–Q8 beserta visualisasinya. Pastikan tidak ada permintaan browser ke localhost. Cache file dan penguncian GDS berlaku per instance atau proses. Untuk batas permintaan global gunakan cache bersama.

## Docker Compose + VPS

Paket ini menyediakan konfigurasi, bukan hosting yang sudah berjalan. Gunakan VPS Linux dengan Docker Engine dan Compose v2; RAM 8 GB disarankan bila Neo4j/GDS ditempatkan bersama web. Sediakan domain, TLS dan akses server. Jangan menyalin .env asli ke repo publik atau membuka port Bolt/Flask ke internet.

## Pilihan A: Neo4j sudah tersedia secara privat
1. Salin `.env.example` ke `.env` pada VPS. Isi URI Neo4j yang dapat dijangkau container, user, password, nama database. `localhost` di container bukan host. Untuk database pada host Docker gunakan `bolt://host.docker.internal:7687` dengan bind/firewall yang tepat. Gunakan `neo4j+s://...` bila server mendukung TLS.
2. Buat secret: `python3 -c 'import secrets;print(secrets.token_urlsafe(32))'` untuk GRAPH_API_TOKEN; `python3 -c 'import secrets,base64;print("base64:"+base64.b64encode(secrets.token_bytes(32)).decode())'` untuk LARAVEL_APP_KEY. Set PUBLIC_URL ke domain HTTPS, WEB_BIND=127.0.0.1.
3. `docker compose up -d --build`. Web tersedia pada host port 8000. Neo4j dan Flask tidak dipublikasikan oleh compose utama.
4. `curl http://127.0.0.1:8000/api/health`, pastikan data 511/1838. Lakukan smoke test via web.

## Pilihan B: Neo4j baru di VPS
Tambahkan override `compose.neo4j.yaml`. Isi NEO4J_IMAGE dengan tag Neo4j Docker yang benar-benar tersedia dan sesuai dengan versi database kelompok/Cypher 25 serta GDS/APOC; jangan menebak tag. Verifikasi dokumentasi Neo4j/GDS dan lisensi sebelum deploy. Gunakan database default neo4j, user neo4j, password yang kuat. Plugin dipasang lewat NEO4J_PLUGINS saat start; periksa log apakah berhasil.

```
docker compose -f compose.yaml -f compose.neo4j.yaml up -d --build
# Tunggu Neo4j siap dan plugin terpasang. Import SEKALI pada DB kosong:
docker compose -f compose.yaml -f compose.neo4j.yaml exec graph-api python app/import_local.py
```

Volume persisten menjaga data ketika container restart; jangan menjalankan `down -v` kecuali memang sengaja menghapus database. Jika startup plugin tidak kompatibel, pakai instalasi plugin yang sesuai versi dan ulangi pengujian. Tidak ada dump database di paket; tersedia script import lokal dan data.

## URL publik dan HTTPS
Gunakan reverse proxy host (misalnya Caddy atau Nginx dengan sertifikat TLS) menuju 127.0.0.1:8000. Contoh konfigurasi Caddy (ganti domain):
```
pangan.example.org {
    reverse_proxy 127.0.0.1:8000
}
```
Atur DNS dan firewall port 80/443, gunakan APP_DEBUG=false. Untuk Caddy, Laravel perlu mempercayai proxy yang dikontrol; lihat bootstrap/app.php. Jangan expose backend internal. GDS workflow Q2/Q6 diserialisasi dalam satu proses Flask; jangan menambah replica sebelum menguji konkurensi dan penggunaan resource. Endpoint dibatasi dan rate limited di Laravel, tetap tambahkan rate limit di reverse proxy jika situs terbuka umum. Pertimbangkan pembatasan akses demo jika beban tinggi.

## Sebelum membagikan URL
Cek GDS dan APOC, hasil Q1–Q8, database persistence, semua filter, timeout, error state, foto/izin, log tanpa secret, konfigurasi backup, dan HTTPS. Jalankan pengujian browser dan ambil screenshot setelah hasil aktual terverifikasi. Deployment belum dilakukan/diuji di lingkungan pembuat paket.
