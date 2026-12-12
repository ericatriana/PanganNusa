"""Membuat data SINTETIS PanganNusa dari data/clean. Semua pelaku, aliran, biaya, dan risiko adalah karangan.

Revisi Week 15 (sesuai keputusan kelompok, lihat README_sintetis.md):
- Nama wilayah ditulis lengkap seperti data bersih ("Kabupaten Pacitan", "Kota Surabaya").
- Sisa produksi di pengepul dikirim ke pelaku baru "Pasar Luar Wilayah" (barang masuk = barang keluar).
- Setiap relasi punya status (aktif / potensial) dan kapasitas_ton_per_tahun.
- Relasi potensial ditambahkan sebagai jalur pengganti untuk Q5-Q6.
- RSK_06 diganti menjadi gangguan produksi (gagal_panen).
- File kebutuhan.csv (estimasi) ikut dibuat.
Aliran aktif lama tidak berubah: angka acaknya tetap memakai seed 42 dengan urutan yang sama.
"""
import argparse, csv, random
from pathlib import Path
from collections import defaultdict

SEED = 42          # aliran aktif (sama dengan versi Week 14)
SEED_TAMBAHAN = 43  # kapasitas relasi, pasar luar wilayah, relasi potensial
ZONA = {
 "Madura": "Bangkalan,Sampang,Pamekasan,Sumenep",
 "Timur": "Pasuruan,Probolinggo,Lumajang,Jember,Bondowoso,Situbondo,Banyuwangi,Kota Pasuruan,Kota Probolinggo",
 "Utara": "Kota Surabaya,Sidoarjo,Gresik,Mojokerto,Kota Mojokerto,Jombang,Lamongan,Tuban,Bojonegoro",
 "Barat": "Madiun,Kota Madiun,Magetan,Ngawi,Ponorogo,Pacitan,Nganjuk",
 "Selatan": "Kediri,Kota Kediri,Blitar,Kota Blitar,Tulungagung,Trenggalek,Malang,Kota Malang,Kota Batu",
}
KOMODITAS = ["bawang_merah", "cabai_merah"]
GROSIR = ["Kota Surabaya", "Kota Malang", "Kota Kediri", "Kota Madiun", "Jember"]
PLW_ID, PLW_WILAYAH = "PLW_luar_wilayah", "Luar Jawa Timur"
PREFIX = {"Produsen": "PRO", "Pengepul": "PGP", "Grosir": "GRO", "Pengecer": "PGC", "Konsumen": "KON"}

def pendek(w): return w.replace("Kabupaten ", "")
def kode(w): return pendek(w).lower().replace(" ", "_")

def main():
    ap = argparse.ArgumentParser()
    here = Path(__file__).resolve().parent
    ap.add_argument("--clean", type=Path, default=here.parent / "data" / "clean")
    ap.add_argument("--out", type=Path, default=here.parent / "data" / "synthetic")
    a = ap.parse_args()
    rng = random.Random(SEED)
    baca = lambda n: list(csv.DictReader(open(a.clean / n, encoding="utf-8-sig")))
    pend, lengkap = {}, {}
    for r in baca("wilayah_penduduk.csv"):
        pend[pendek(r["wilayah"])] = int(r["penduduk_jiwa"]); lengkap[pendek(r["wilayah"])] = r["wilayah"]
    zona = {w: z for z, s in ZONA.items() for w in s.split(",")}
    assert set(zona) == set(pend), set(zona) ^ set(pend)
    prod = {k: {} for k in KOMODITAS}
    for r in baca("produksi.csv"):
        if r["komoditas"] in prod:
            prod[r["komoditas"]][pendek(r["wilayah"])] = float(r["produksi_ton"])
    kpc = {r["komoditas"]: float(r["konsumsi_kg_orang_bulan"]) for r in baca("konsumsi_per_kapita.csv")}
    butuh = {k: {w: round(n * kpc[k] * 12 / 1000, 3) for w, n in pend.items()} for k in KOMODITAS}

    pelaku, pasok = {}, []
    def tambah(tipe, w, k=""):
        i = f"{PREFIX[tipe]}_{kode(w)}" + (f"_{k.split('_')[0]}" if k else "")
        nama = f"{tipe} {w}" + (f" ({k.replace('_', ' ')})" if k else "")
        pelaku[i] = dict(id=i, tipe=tipe, nama=nama, wilayah=w, zona=zona[w], komoditas=k, kapasitas_ton="")
        return i
    def ongkos(x, y, r):
        if x == y: return r.randint(200, 400), r.uniform(1, 2)
        if zona[x] == zona[y]: return r.randint(500, 900), r.uniform(2, 4)
        return r.randint(1000, 2000), r.uniform(4, 9)
    def kirim(dari, ke, k, vol):
        if vol <= 0: return
        biaya, jam = ongkos(pelaku[dari]["wilayah"], pelaku[ke]["wilayah"], rng)
        pasok.append(dict(dari_id=dari, ke_id=ke, komoditas=k, status="aktif", volume_ton_per_tahun=round(vol, 3),
                          kapasitas_ton_per_tahun="", biaya_rp_per_kg=biaya, waktu_jam=round(jam, 1)))
    def urut(cands, w):
        return sorted(cands, key=lambda c: (zona[pelaku[c]["wilayah"]] != zona[w], pelaku[c]["wilayah"] != w, rng.random()))
    def ambil(total, cands, w, sisa, n):
        hasil, kurang = defaultdict(float), total
        daftar = urut(cands, w)
        porsi = [total] if n == 1 else [total * 0.7, total * 0.3]
        for c, p in zip(daftar, porsi):
            t = min(p, sisa[c]); hasil[c] += t; sisa[c] -= t; kurang -= t
        for c in daftar:
            t = min(kurang, sisa[c]); hasil[c] += t; sisa[c] -= t; kurang -= t
        assert kurang < 1e-6, "pasokan tidak cukup"
        return hasil

    # ---- Aliran aktif (logika dan urutan acak sama dengan versi Week 14) ----
    ecer = {w: tambah("Pengecer", w) for w in pend}
    kons = {w: tambah("Konsumen", w) for w in pend}
    sisa_pengepul, pengepul, minta_grosir = {}, {}, {}
    for k in KOMODITAS:
        pusat = sorted(prod[k], key=prod[k].get, reverse=True)[:10]
        pp = {w: tambah("Pengepul", w, k) for w in pusat}
        pengepul[k] = pp
        masuk = defaultdict(float)
        for w, v in prod[k].items():
            if v <= 0: continue
            p = tambah("Produsen", w, k)
            pelaku[p]["kapasitas_ton"] = round(v, 3)
            cands = urut(list(pp.values()), w)
            if w in pp:
                utama = pp[w]
                lain = [c for c in cands if c != utama and pelaku[c]["zona"] == zona[w]]
                tujuan = [(utama, 0.75), (lain[0], 0.25)] if lain and rng.random() < 0.5 else [(utama, 1.0)]
            else:
                tujuan = [(cands[0], 0.7), (cands[1], 0.3)] if rng.random() < 0.4 else [(cands[0], 1.0)]
            sisa_v = round(v, 3)
            for i, (c, share) in enumerate(tujuan):
                q = sisa_v if i == len(tujuan) - 1 else round(v * share, 3)
                sisa_v = round(sisa_v - q, 3)
                kirim(p, c, k, q); masuk[c] += q
        for c in pp.values():
            pelaku[c]["kapasitas_ton"] = round(masuk[c] * rng.uniform(1.05, 1.3), 3)
        sisa = dict(masuk)
        for c in pp.values(): sisa.setdefault(c, 0.0)
        if k == "bawang_merah":
            gr = {w: tambah("Grosir", w, k) for w in GROSIR}
            minta = defaultdict(float)
            for w in pend:
                cands = urut(list(gr.values()), w)
                n = 2 if rng.random() < 0.6 else 1
                bagian = [butuh[k][w]] if n == 1 else [round(butuh[k][w] * 0.7, 3)]
                if n == 2: bagian.append(round(butuh[k][w] - bagian[0], 3))
                for c, q in zip(cands, bagian):
                    kirim(c, ecer[w], k, q); minta[c] += q
            for w, g in gr.items():
                for c, q in ambil(minta[g], list(pp.values()), w, sisa, 2).items():
                    kirim(c, g, k, q)
                pelaku[g]["kapasitas_ton"] = round(minta[g] * rng.uniform(1.05, 1.3), 3)
            minta_grosir = {g: minta[g] for g in gr.values()}
        else:
            for w in pend:
                n = 2 if rng.random() < 0.6 else 1
                for c, q in ambil(butuh[k][w], list(pp.values()), w, sisa, n).items():
                    kirim(c, ecer[w], k, q)
        sisa_pengepul[k] = sisa
        for w in pend:
            kirim(ecer[w], kons[w], k, butuh[k][w])

    # ---- Tambahan revisi Week 15 (seed terpisah, aliran aktif di atas tidak berubah) ----
    r2 = random.Random(SEED_TAMBAHAN)
    aktif = {(s["dari_id"], s["ke_id"], s["komoditas"]) for s in pasok}
    for s in pasok:  # kapasitas relasi aktif
        if pelaku[s["ke_id"]]["tipe"] == "Konsumen":
            s["kapasitas_ton_per_tahun"] = s["volume_ton_per_tahun"]
        else:
            s["kapasitas_ton_per_tahun"] = round(s["volume_ton_per_tahun"] * r2.uniform(1.05, 1.3), 3)

    # Keputusan 1B: sisa produksi pengepul dikirim ke Pasar Luar Wilayah.
    pelaku[PLW_ID] = dict(id=PLW_ID, tipe="PasarLuarWilayah", nama="Pasar Luar Wilayah", wilayah=PLW_WILAYAH,
                          zona="", komoditas="", kapasitas_ton="")
    for k in KOMODITAS:
        for c, v in sisa_pengepul[k].items():
            if v > 1e-6:
                pasok.append(dict(dari_id=c, ke_id=PLW_ID, komoditas=k, status="aktif",
                                  volume_ton_per_tahun=round(v, 3), kapasitas_ton_per_tahun=round(v, 3),
                                  biaya_rp_per_kg=r2.randint(1500, 2500), waktu_jam=round(r2.uniform(8, 14), 1)))

    # Keputusan 6A: relasi potensial (jalur pengganti, volume 0).
    def potensial(dari, ke, k, kap):
        if (dari, ke, k) in aktif: return
        aktif.add((dari, ke, k))
        biaya, jam = ongkos(pelaku[dari]["wilayah"], pelaku[ke]["wilayah"], r2)
        pasok.append(dict(dari_id=dari, ke_id=ke, komoditas=k, status="potensial", volume_ton_per_tahun=0,
                          kapasitas_ton_per_tahun=round(kap, 3), biaya_rp_per_kg=biaya, waktu_jam=round(jam, 1)))
    def pilih_lintas(cands, w, n, ke, k):
        luar = sorted(c for c in cands if pelaku[c]["zona"] != zona[w] and (c, ke, k) not in aktif)
        return r2.sample(luar, min(n, len(luar)))
    pp_c = sorted(pengepul["cabai_merah"].values())
    for w in pend:  # cabai: pengepul -> pengecer
        satu_zona = [c for c in pp_c if pelaku[c]["zona"] == zona[w]]
        for c in satu_zona + pilih_lintas(pp_c, w, 2, ecer[w], "cabai_merah"):
            potensial(c, ecer[w], "cabai_merah", butuh["cabai_merah"][w] * r2.uniform(0.3, 0.8))
    pp_b = sorted(pengepul["bawang_merah"].values())
    for g in sorted(minta_grosir):  # bawang: pengepul -> grosir
        for c in pp_b:
            potensial(c, g, "bawang_merah", minta_grosir[g] * r2.uniform(0.2, 0.5))
    gr_b = sorted(minta_grosir)
    for w in pend:  # bawang: grosir -> pengecer
        satu_zona = [g for g in gr_b if pelaku[g]["zona"] == zona[w]]
        for g in satu_zona + pilih_lintas(gr_b, w, 1, ecer[w], "bawang_merah"):
            potensial(g, ecer[w], "bawang_merah", butuh["bawang_merah"][w] * r2.uniform(0.3, 0.8))

    # Keputusan 8A: semua skenario adalah gangguan produksi.
    risiko = []
    for i, (w, k, jenis, turun) in enumerate([
            ("Nganjuk", "bawang_merah", "banjir", 50), ("Probolinggo", "bawang_merah", "gagal_panen", 40),
            ("Malang", "cabai_merah", "gagal_panen", 50), ("Kediri", "cabai_merah", "serangan_hama", 30),
            ("Sampang", "bawang_merah", "kekeringan", 30), ("Pasuruan", "cabai_merah", "gagal_panen", 100)], 1):
        risiko.append(dict(id=f"RSK_{i:02d}", wilayah=lengkap[w], komoditas=k, jenis=jenis,
                           penurunan_persen=turun, status="skenario_simulasi"))

    kebutuhan = [dict(wilayah=lengkap[w], komoditas=k, tahun=2025, kebutuhan_ton_per_tahun=butuh[k][w],
                      jenis_data="estimasi", rumus="penduduk_jiwa x konsumsi_kg_orang_bulan x 12 / 1000")
                 for k in KOMODITAS for w in pend]

    for p in pelaku.values():  # nama wilayah lengkap sesuai data bersih
        if p["wilayah"] in lengkap:
            w = p["wilayah"]
            p["nama"] = p["nama"].replace(f" {w}", f" {lengkap[w]}", 1) if not w.startswith("Kota ") else p["nama"]
            p["wilayah"] = lengkap[w]

    a.out.mkdir(parents=True, exist_ok=True)
    for nama, baris in [("pelaku.csv", list(pelaku.values())), ("pasokan.csv", pasok),
                        ("risiko.csv", risiko), ("kebutuhan.csv", kebutuhan)]:
        with open(a.out / nama, "w", newline="", encoding="utf-8") as f:
            wr = csv.DictWriter(f, fieldnames=list(baris[0])); wr.writeheader(); wr.writerows(baris)

if __name__ == "__main__":
    main()
