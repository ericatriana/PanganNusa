"""Membuat data SINTETIS PanganNusa dari data_clean. Semua pelaku, aliran, biaya, dan risiko adalah karangan."""
import argparse, csv, random
from pathlib import Path
from collections import defaultdict

SEED = 42
ZONA = {
 "Madura": "Bangkalan,Sampang,Pamekasan,Sumenep",
 "Timur": "Pasuruan,Probolinggo,Lumajang,Jember,Bondowoso,Situbondo,Banyuwangi,Kota Pasuruan,Kota Probolinggo",
 "Utara": "Kota Surabaya,Sidoarjo,Gresik,Mojokerto,Kota Mojokerto,Jombang,Lamongan,Tuban,Bojonegoro",
 "Barat": "Madiun,Kota Madiun,Magetan,Ngawi,Ponorogo,Pacitan,Nganjuk",
 "Selatan": "Kediri,Kota Kediri,Blitar,Kota Blitar,Tulungagung,Trenggalek,Malang,Kota Malang,Kota Batu",
}
KOMODITAS = ["bawang_merah", "cabai_merah"]
GROSIR = ["Kota Surabaya", "Kota Malang", "Kota Kediri", "Kota Madiun", "Jember"]

def pendek(w): return w.replace("Kabupaten ", "")
def kode(w): return pendek(w).lower().replace(" ", "_")

def main():
    ap = argparse.ArgumentParser()
    here = Path(__file__).resolve().parent
    ap.add_argument("--clean", type=Path, default=here.parent / "data_clean")
    ap.add_argument("--out", type=Path, default=here)
    a = ap.parse_args()
    rng = random.Random(SEED)
    baca = lambda n: list(csv.DictReader(open(a.clean / n, encoding="utf-8-sig")))
    pend = {pendek(r["wilayah"]): int(r["penduduk_jiwa"]) for r in baca("wilayah_penduduk.csv")}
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
        i = f"{tipe[:3].upper()}_{kode(w)}" + (f"_{k.split('_')[0]}" if k else "")
        nama = f"{tipe} {w}" + (f" ({k.replace('_', ' ')})" if k else "")
        pelaku[i] = dict(id=i, tipe=tipe, nama=nama, wilayah=w, zona=zona[w], komoditas=k, kapasitas_ton="")
        return i
    def kirim(dari, ke, k, vol):
        if vol <= 0: return
        x, y = pelaku[dari]["wilayah"], pelaku[ke]["wilayah"]
        if x == y: biaya, jam = rng.randint(200, 400), rng.uniform(1, 2)
        elif zona[x] == zona[y]: biaya, jam = rng.randint(500, 900), rng.uniform(2, 4)
        else: biaya, jam = rng.randint(1000, 2000), rng.uniform(4, 9)
        pasok.append(dict(dari_id=dari, ke_id=ke, komoditas=k, volume_ton_per_tahun=round(vol, 3),
                          biaya_rp_per_kg=biaya, waktu_jam=round(jam, 1)))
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

    ecer = {w: tambah("Pengecer", w) for w in pend}
    kons = {w: tambah("Konsumen", w) for w in pend}
    for k in KOMODITAS:
        pusat = sorted(prod[k], key=prod[k].get, reverse=True)[:10]
        pp = {w: tambah("Pengepul", w, k) for w in pusat}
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
        else:
            for w in pend:
                n = 2 if rng.random() < 0.6 else 1
                for c, q in ambil(butuh[k][w], list(pp.values()), w, sisa, n).items():
                    kirim(c, ecer[w], k, q)
        for w in pend:
            kirim(ecer[w], kons[w], k, butuh[k][w])

    risiko = []
    for i, (w, k, jenis, turun) in enumerate([
            ("Nganjuk", "bawang_merah", "banjir", 50), ("Probolinggo", "bawang_merah", "gagal_panen", 40),
            ("Malang", "cabai_merah", "gagal_panen", 50), ("Kediri", "cabai_merah", "serangan_hama", 30),
            ("Sampang", "bawang_merah", "kekeringan", 30), ("Pasuruan", "cabai_merah", "jalan_terputus", 100)], 1):
        risiko.append(dict(id=f"RSK_{i:02d}", wilayah=w, komoditas=k, jenis=jenis,
                           penurunan_persen=turun, status="skenario_simulasi"))

    for nama, baris in [("pelaku.csv", list(pelaku.values())), ("pasokan.csv", pasok), ("risiko.csv", risiko)]:
        with open(a.out / nama, "w", newline="", encoding="utf-8") as f:
            wr = csv.DictWriter(f, fieldnames=list(baris[0])); wr.writeheader(); wr.writerows(baris)

if __name__ == "__main__":
    main()
