// =====================================================================
// PanganNusa - 00 Constraint
// Jalankan SEKALI sebelum 01_import.cypher.
// Fungsi: memastikan setiap node punya id unik (tidak dobel saat impor diulang).
// Neo4j 5.x
// =====================================================================

CREATE CONSTRAINT wilayah_id   IF NOT EXISTS FOR (n:Wilayah)   REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT komoditas_id IF NOT EXISTS FOR (n:Komoditas) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT periode_id   IF NOT EXISTS FOR (n:Periode)   REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT pelaku_id    IF NOT EXISTS FOR (n:Pelaku)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT produksi_id  IF NOT EXISTS FOR (n:Produksi)  REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT kebutuhan_id IF NOT EXISTS FOR (n:Kebutuhan) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT harga_id     IF NOT EXISTS FOR (n:Harga)     REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT risiko_id    IF NOT EXISTS FOR (n:Risiko)    REQUIRE n.id IS UNIQUE;
