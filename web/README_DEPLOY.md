# Deployment PanganNusa — Docker Compose + VPS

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
