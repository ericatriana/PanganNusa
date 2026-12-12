# PanganNusa

**Knowledge Graph-Based Food Supply Chain Resilience & Decision Support System**

![Neo4j](https://img.shields.io/badge/Neo4j-4581C3?style=for-the-badge&logo=neo4j&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Laravel](https://img.shields.io/badge/Laravel-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=for-the-badge&logo=typescript&logoColor=white)
![TailwindCSS](https://img.shields.io/badge/Tailwind_CSS-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white)

## Overview

**PanganNusa** merupakan sistem pendukung keputusan ketahanan rantai pasok cabai merah dan bawang merah di Jawa Timur berbasis Knowledge Graph.

Sistem ini mengintegrasikan data produksi, konsumsi, harga, wilayah, pelaku distribusi, dan skenario risiko ke dalam graph database untuk memahami keterkaitan antarwilayah dalam jaringan rantai pasok pangan.

Melalui delapan kueri analitis dan aplikasi web interaktif, PanganNusa membantu mengidentifikasi kerentanan jaringan, menganalisis dampak gangguan produksi, menemukan alternatif pasokan, serta mengevaluasi distribusi dan selisih harga pangan.

## Development Team

| Name | Responsibility | Query |
|---|---|---|
| Erica Triana Widyastuti | Supply Chain Network | Q1 & Q2 |
| Nabila Shafa Rahayu | Disruption Simulation | Q3 & Q4 |
| Rahma Sakinah | Alternative Supply Recommendation | Q5 & Q6 |
| Nasyita Larasati Ertyananda | Supply & Price Analysis | Q7 & Q8 |

## Key Features

| Feature | Description |
|---|---|
| Supply Chain Dashboard | Menampilkan ringkasan produksi, kebutuhan, harga, dan kondisi jaringan pasokan. |
| Supply Chain Network | Mengidentifikasi ketergantungan wilayah terhadap sentra produksi dan pelaku distribusi kritis. |
| Disruption Simulation | Mensimulasikan gangguan produksi serta menghitung dampak dan estimasi kekurangan pasokan. |
| Alternative Supply Recommendation | Mengidentifikasi sentra alternatif dan jalur distribusi dengan biaya terendah. |
| Supply & Price Analysis | Menganalisis defisit produksi lokal, asal pasokan, dan selisih harga antartingkat distribusi. |
| Interactive Knowledge Graph | Memvisualisasikan hubungan antarwilayah dan pelaku distribusi secara interaktif. |
| Data Export | Mengekspor hasil analisis dalam format CSV. |

## Knowledge Graph

Knowledge Graph PanganNusa merepresentasikan entitas dan hubungan dalam jaringan rantai pasok pangan menggunakan Neo4j.

### Graph Statistics

| Component | Total |
|---|---:|
| Kabupaten/Kota | 38 |
| Komoditas utama | 2 |
| Kelas utama | 8 |
| Node | 511 |
| Jenis relasi | 11 |
| Relationship | 1.838 |
| Relasi SUPPLIES | 524 |
| Skenario risiko | 6 |
| Kueri analitis | 8 |

### Main Entities

- Wilayah
- Komoditas
- Periode
- Pelaku
- Produksi
- Kebutuhan
- Harga
- Risiko

### Relationships

`PART_OF` · `HAS_PRODUCTION` · `HAS_DEMAND` · `HAS_PRICE` · `HAS_RISK` · `FOR_COMMODITY` · `IN_PERIOD` · `LOCATED_IN` · `HANDLES` · `CONSUMES` · `SUPPLIES`

## Analytical Queries

PanganNusa menyediakan delapan kueri utama menggunakan Cypher dan Neo4j Graph Data Science.

| Query | Analysis | Objective |
|---|---|---|
| Q1 | Ketergantungan Sentra | Mengidentifikasi wilayah dengan ketergantungan pasokan tertinggi terhadap sentra tertentu. |
| Q2 | Pelaku Kritis | Mengidentifikasi pelaku distribusi kritis berdasarkan dampak gangguan dan Betweenness Centrality. |
| Q3 | Wilayah Terdampak | Menelusuri wilayah yang terdampak akibat gangguan produksi. |
| Q4 | Estimasi Kekurangan | Menghitung estimasi kekurangan pasokan berdasarkan skenario gangguan. |
| Q5 | Sentra Alternatif | Menemukan alternatif pasokan berdasarkan ketersediaan barang dan kapasitas jaringan. |
| Q6 | Jalur Termurah | Mengidentifikasi jalur distribusi alternatif menggunakan algoritma Dijkstra. |
| Q7 | Defisit dan Asal Pasokan | Menganalisis defisit produksi lokal serta ketergantungan terhadap pasokan luar wilayah. |
| Q8 | Selisih Harga dan Jalur | Mengidentifikasi selisih harga positif terbesar serta wilayah penerima dengan volume distribusi tertinggi. |

Seluruh kueri tersedia dalam direktori [`cypher/`](./cypher).

## Dataset

PanganNusa menggunakan kombinasi data riil, estimasi, dan sintetis untuk membangun representasi jaringan rantai pasok pangan Jawa Timur tahun 2025.

| Dataset | Source | Data Type |
|---|---|---|
| Produksi cabai dan bawang merah | BPS Jawa Timur | Riil |
| Jumlah penduduk | BPS Jawa Timur | Riil |
| Konsumsi per kapita | BPS – Statistik Konsumsi 2025 | Riil |
| Harga produsen | PIHPS Bank Indonesia | Riil |
| Harga pedagang besar | PIHPS Bank Indonesia | Riil |
| Harga pasar tradisional | PIHPS Bank Indonesia | Riil |
| Kebutuhan pangan wilayah | Penduduk × konsumsi per kapita | Estimasi |
| Pelaku dan jaringan distribusi | Pemodelan berdasarkan referensi pola distribusi BPS | Sintetis |
| Volume, kapasitas, dan biaya distribusi | Pemodelan jaringan rantai pasok | Sintetis |
| Skenario risiko | Simulasi gangguan produksi | Sintetis |

### Data Preprocessing

Tahapan pengolahan data meliputi:

1. Standardisasi nama wilayah dan komoditas.
2. Penyesuaian satuan produksi dan jumlah penduduk.
3. Penanganan nilai kosong dan tanda strip pada data produksi.
4. Penghapusan data harga yang redundan.
5. Perhitungan estimasi kebutuhan pangan wilayah.
6. Pembentukan jaringan distribusi sintetis.
7. Validasi konsistensi data sebelum diimpor ke Neo4j.

Hasil cleaning mencakup 38 record wilayah, 152 record produksi, dan 48 record harga.

## System Architecture

```mermaid
flowchart TD
    A[BPS & PIHPS Bank Indonesia] --> B[Data Preprocessing]
    B --> C[Clean Dataset]
    C --> D[Synthetic Data Generation]
    C --> E[Neo4j Knowledge Graph]
    D --> E
    E <--> F[Cypher & Graph Data Science]
    F <--> G[Python Flask Graph API]
    G <--> H[Laravel Web Application]
    H --> I[Dashboard & Analytical Features]
    I --> J[Charts, Tables & Interactive Graph]
```

Aplikasi web menjalankan kueri secara langsung terhadap Neo4j melalui layanan internal Flask. Hasil analisis ditampilkan melalui antarmuka Laravel dalam bentuk tabel, grafik, indikator analitis, dan visualisasi Knowledge Graph.

## Technology Stack

| Layer | Technology |
|---|---|
| Graph Database | Neo4j |
| Query Language | Cypher |
| Graph Analytics | Neo4j Graph Data Science |
| Data Processing | Python |
| Backend Service | Flask |
| Web Framework | Laravel 12 |
| Frontend | Blade, TypeScript, Vite |
| Styling | Tailwind CSS |
| Data Visualization | Chart.js |
| Graph Visualization | Cytoscape.js |
| Animation | Motion |
| Deployment Configuration | Docker Compose |

## Getting Started

### 1. Set Up Neo4j

Buat dan jalankan database melalui Neo4j Desktop. Pastikan plugin Graph Data Science (GDS) dan APOC yang kompatibel telah terpasang.

Jalankan statement pada script berikut secara berurutan melalui Neo4j Browser:

| Script | Function |
|---|---|
| [`00_constraint.cypher`](./cypher/00_constraint.cypher) | Membuat uniqueness constraint. |
| [`01_import.cypher`](./cypher/01_import.cypher) | Mengimpor data serta membentuk node dan relationship. |
| [`02_cek.cypher`](./cypher/02_cek.cypher) | Memvalidasi struktur dan konsistensi Knowledge Graph. |

Setelah proses impor berhasil, Knowledge Graph dapat digunakan untuk menjalankan kueri Q1–Q8.

Jika database PanganNusa sudah tersedia, tahap impor tidak perlu diulang.

### 2. Run the Web Application

**Prerequisites:**

- Python 3.11–3.13
- PHP 8.2 atau lebih baru
- Composer 2
- Node.js 22 LTS dan npm
- Neo4j dengan GDS dan APOC yang kompatibel

Pastikan database Neo4j dalam kondisi aktif, kemudian jalankan perintah berikut dari direktori utama repository:

```bash
cd web
python3 start.py
```

Masukkan informasi koneksi Neo4j ketika diminta.

```env
NEO4J_URI=bolt://localhost:7687
NEO4J_USER=neo4j
NEO4J_PASSWORD=your_password
NEO4J_DATABASE=neo4j
```

Launcher akan menyiapkan dependensi, membangun aset frontend, serta menjalankan layanan Flask dan Laravel.

Akses aplikasi melalui:

**http://localhost:8000**

> Jangan memasukkan file `.env`, password, maupun token API ke dalam repository.

### 3. Explore the Application

| Page | Route |
|---|---|
| Home | `/` |
| Dashboard | `/analisis/dashboard` |
| Supply Chain Network | `/analisis/jaringan` |
| Disruption Simulation | `/analisis/simulasi` |
| Alternative Supply Recommendation | `/analisis/alternatif` |
| Supply & Price Analysis | `/analisis/harga` |

Pengguna dapat memilih komoditas, skenario risiko, dan wilayah tujuan sesuai kebutuhan analisis, kemudian menjalankan kueri dan mengeksplorasi hasilnya melalui tabel, grafik, serta Knowledge Graph interaktif.

Panduan instalasi selengkapnya tersedia pada [Web Documentation](./web/README.md).

## Validation & Testing

Validasi sistem mencakup:

- Pemeriksaan jumlah node, relationship, dan atribut.
- Pemeriksaan hierarki label.
- Validasi konsistensi volume distribusi.
- Perbandingan hasil kueri Cypher dengan perhitungan independen menggunakan Python.

Untuk menjalankan perhitungan pembanding:

```bash
python3 scripts/hitung_manual.py
```

Dokumentasi pengujian aplikasi tersedia pada [Test Status](./web/docs/TEST_STATUS.md).

Hasil perhitungan referensi tidak menggantikan pengujian langsung terhadap database dan aplikasi web.

## Limitations

- Jaringan distribusi dan skenario risiko merupakan data sintetis, bukan catatan transaksi distribusi aktual.
- Kebutuhan pangan merupakan estimasi konsumsi rumah tangga.
- Harga PIHPS menggunakan tanggal pertama yang tersedia pada setiap bulan, bukan rata-rata bulanan.
- Selisih harga antartingkat distribusi tidak merepresentasikan keuntungan bersih pelaku distribusi.
- Rekomendasi jalur termurah pada Q6 perlu dievaluasi bersama kecukupan pasokan pada Q5.
- Rekomendasi sistem ditujukan sebagai pendukung analisis dan pengambilan keputusan, bukan prediksi pasti kondisi distribusi aktual.

## Data Sources & References

- [Badan Pusat Statistik Provinsi Jawa Timur](https://jatim.bps.go.id/)
- [Pusat Informasi Harga Pangan Strategis – Bank Indonesia](https://www.bi.go.id/hargapangan)
- BPS – Statistik Konsumsi 2025.
- BPS – Pola Distribusi Perdagangan 4 Komoditas Strategis Provinsi Jawa Timur 2022.
- [Neo4j Documentation](https://neo4j.com/docs/)
- [Neo4j Graph Data Science](https://neo4j.com/docs/graph-data-science/current/)

---

**PanganNusa — Understanding food supply networks through connected data.**