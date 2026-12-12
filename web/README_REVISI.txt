PANGANNUSA — REVISI TAMPILAN

Paket ini mempertahankan Laravel, Flask, Neo4j, dataset, dan seluruh kueri asli. Perubahan berfokus pada tampilan, navigasi, dan motion. Font Manrope Variable adalah pilihan baru yang mendekati karakter visual Taste Skill, bukan klaim bahwa font tersebut identik dengan situs referensi.

Jika menggunakan folder baru: ekstrak ZIP, buka PanganNusa-main, pastikan Neo4j menyala, jalankan python start.py, lalu buka http://localhost:8000. Jangan menjalankan dua server bersamaan.

Jika ingin memperbarui instalasi yang sudah berhasil: hentikan server dengan Ctrl+C. Salin webapp/resources, webapp/package.json, webapp/app/Http/Controllers/GraphController.php, webapp/routes/web.php, dan webapp/public/photos/team dari paket ini ke lokasi yang sama di folder webapp lama (jangan hapus file .env atau vendor/node_modules). Jalankan python start.py kembali; npm akan memasang font baru dan Vite membangun ulang aset. Flask dan Neo4j lama tidak perlu diganti. Controller Laravel wajib diperbarui untuk memperbaiki graph.

Foto anggota belum disertakan karena foto asli belum diberikan. Simpan erica.jpg, nabila.jpg, rahma.jpg, nasyita.jpg di webapp/public/photos/team. Foto tampil otomatis ketika halaman dimuat. Gunakan foto dengan izin anggota. Tidak perlu mengubah kode.

Motion: animasi teknologi berjalan dua arah dan dapat dijeda; bagian sebelum footer mempunyai transisi warna berbasis posisi scroll serta cahaya bergerak di canvas. Ada kontrol jeda dan dukungan prefers-reduced-motion.

Catatan: aset pertanian lama tetap dipertahankan; cek izin publikasinya. Perubahan belum diuji dengan database Neo4j lokal pengguna atau build npm di laptop pengguna.

PERBAIKAN GRAPH
Laravel kini mengabaikan parameter opsional kosong (termasuk null akibat middleware), bukan menolaknya. Frontend hanya mengirim parameter berisi nilai dan memilih nama pelaku untuk Q2, bukan jumlah wilayah terdampak. Q3/Q4 semua wilayah tidak perlu parameter wilayah.
Setelah restart, buka halaman Jaringan, jalankan analisis, klik Lihat pada hasil, lalu cek Q2, Simulasi, Alternatif, dan Pasokan & harga. Untuk uji live seluruh API dan graph, buka terminal kedua di root dan jalankan python scripts/smoke_live.py.
Jika gagal, kirim pesan error graph, nama tab, serta log Flask/Laravel (jangan kirim .env/password). Tidak ada data graph palsu.
