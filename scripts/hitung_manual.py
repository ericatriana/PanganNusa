"""Hitungan pembanding (manual) untuk kueri Q1-Q8 PanganNusa.

Script ini TIDAK memakai Neo4j. Ia membaca CSV yang sama dengan yang diimpor ke Neo4j,
lalu menghitung jawaban setiap kueri dengan Python biasa. Hasilnya dipakai untuk
mencocokkan keluaran Cypher (bagian "Hasil seharusnya" di setiap file cypher/Qx.cypher).

Jalankan dari folder PanganNusa:  python scripts/hitung_manual.py
"""
import csv, heapq
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
rd = lambda p: list(csv.DictReader(open(ROOT / p, encoding="utf-8")))
P = {r["id"]: r for r in rd("data/synthetic/pelaku.csv")}
S = rd("data/synthetic/pasokan.csv")
for s in S:
    s["volume"] = float(s["volume_ton_per_tahun"]); s["kap"] = float(s["kapasitas_ton_per_tahun"]); s["biaya"] = int(s["biaya_rp_per_kg"])
KEB = {(r["wilayah"], r["komoditas"]): float(r["kebutuhan_ton_per_tahun"]) for r in rd("data/synthetic/kebutuhan.csv")}
PROD = {(r["wilayah"], r["komoditas"]): float(r["produksi_ton"]) for r in rd("data/clean/produksi.csv")}
HARGA = rd("data/clean/harga.csv")
RISIKO = {r["id"]: r for r in rd("data/synthetic/risiko.csv")}

aktif = [s for s in S if s["status"] == "aktif"]
keluar = defaultdict(float)
for s in aktif: keluar[s["dari_id"]] += s["volume"]
dari = defaultdict(list)
for s in aktif: dari[s["dari_id"]].append(s)

def jalur(komoditas):
    """Semua jalur aktif produsen -> pengecer, dengan volume yang sampai (porsi berantai)."""
    hasil = []
    def jalan(node, vol, nodes):
        for s in dari[node]:
            if s["komoditas"] != komoditas: continue
            ke = s["ke_id"]; tipe = P[ke]["tipe"]
            v = s["volume"] if len(nodes) == 1 else vol * s["volume"] / keluar[node]
            if tipe == "Pengecer": hasil.append((nodes + [ke], v))
            elif tipe in ("Pengepul", "Grosir"): jalan(ke, v, nodes + [ke])
    for p in P.values():
        if p["tipe"] == "Produsen" and p["komoditas"] == komoditas: jalan(p["id"], 0, [p["id"]])
    return hasil

def kekurangan(skenario):
    r = RISIKO[skenario]; k, w, persen = r["komoditas"], r["wilayah"], int(r["penurunan_persen"])
    hilang = defaultdict(float)
    for nodes, v in jalur(k):
        if P[nodes[0]]["wilayah"] == w: hilang[P[nodes[-1]]["wilayah"]] += v * persen / 100
    baris = []
    for wil, h in hilang.items():
        keb = KEB[(wil, k)]; awal = keb  # pengecer menerima tepat sebesar kebutuhan
        sisa = awal - h; kur = max(keb - sisa, 0)
        baris.append((wil, keb, awal, h, sisa, kur, 100 * kur / keb))
    return k, w, persen, sorted(baris, key=lambda x: -x[5])

def q1(k="bawang_merah"):
    per = defaultdict(lambda: defaultdict(float))
    for nodes, v in jalur(k): per[P[nodes[-1]]["wilayah"]][P[nodes[0]]["wilayah"]] += v
    rows = []
    for wil, d in per.items():
        tot = sum(d.values()); s, v = max(d.items(), key=lambda x: x[1]); rows.append((wil, s, v, tot, 100 * v / tot))
    return sorted(rows, key=lambda x: (-round(x[4], 1), -x[3]))[:10]

def q2():
    import networkx as nx
    g = nx.DiGraph()
    for s in aktif:
        if P[s["ke_id"]]["tipe"] not in ("Konsumen", "PasarLuarWilayah"): g.add_edge(s["dari_id"], s["ke_id"])
    bc = nx.betweenness_centrality(g, normalized=False)
    rows = defaultdict(lambda: [0.0, set()])
    for k in ("bawang_merah", "cabai_merah"):
        for nodes, v in jalur(k):
            for x in nodes[1:-1]: rows[x][0] += v; rows[x][1].add(nodes[-1])
    out = []
    for x, (kur, wil) in rows.items():
        masuk = sum(s["volume"] for s in aktif if s["ke_id"] == x)
        out.append((P[x]["nama"], kur, len(wil), masuk, bc.get(x, 0)))
    return sorted(out, key=lambda r: -r[1])[:10]

def q5_q6(skenario="RSK_01", tujuan="Kota Surabaya"):
    k, w, persen, rows = kekurangan(skenario)
    butuh = next(r[5] for r in rows if r[0] == tujuan)
    target = next(i for i, p in P.items() if p["tipe"] == "Pengecer" and p["wilayah"] == tujuan)
    hilang_masuk = defaultdict(float)
    for s in aktif:
        if s["komoditas"] == k and P[s["dari_id"]]["tipe"] == "Produsen" and P[s["dari_id"]]["wilayah"] == w:
            hilang_masuk[s["ke_id"]] += s["volume"] * persen / 100
    jalan_bisa = [s for s in S if s["komoditas"] == k and s["kap"] - s["volume"] > 0]
    out = []
    for g in P.values():
        if g["tipe"] != "Pengepul" or g["komoditas"] != k or g["wilayah"] == w: continue
        plw = next((s for s in aktif if s["dari_id"] == g["id"] and s["ke_id"] == "PLW_luar_wilayah"), None)
        if not plw: continue
        masuk = sum(s["volume"] for s in aktif if s["ke_id"] == g["id"])
        spare = plw["volume"] * (1 - hilang_masuk[g["id"]] / masuk)
        best = 0; caps = []
        for s1 in jalan_bisa:
            if s1["dari_id"] != g["id"]: continue
            if s1["ke_id"] == target: caps.append((s1["kap"] - s1["volume"], s1["biaya"], [g["id"], target]))
            elif P[s1["ke_id"]]["tipe"] == "Grosir":
                for s2 in jalan_bisa:
                    if s2["dari_id"] == s1["ke_id"] and s2["ke_id"] == target:
                        caps.append((min(s1["kap"] - s1["volume"], s2["kap"] - s2["volume"]), s1["biaya"] + s2["biaya"], [g["id"], s1["ke_id"], target]))
        if not caps: continue
        best = max(c[0] for c in caps)
        kirim = min(spare, best, butuh)
        out.append((g["wilayah"], spare, best, kirim, "cukup" if kirim >= butuh - 1e-6 else "sebagian"))
    out.sort(key=lambda r: (-r[3], r[0]))
    # Q6: Dijkstra biaya dari setiap pengepul kandidat, hanya relasi yang sisa kapasitasnya >= kebutuhan tambahan
    g2 = defaultdict(list)
    for s in S:
        if s["komoditas"] == k and s["kap"] - s["volume"] >= butuh and P[s["ke_id"]]["tipe"] in ("Grosir", "Pengecer"):
            g2[s["dari_id"]].append((s["ke_id"], s["biaya"]))
    jalur6 = []
    for r in out:
        src = next(i for i, p in P.items() if p["tipe"] == "Pengepul" and p["komoditas"] == k and p["wilayah"] == r[0])
        dist = {src: 0}; prev = {}; pq = [(0, src)]
        while pq:
            d, u = heapq.heappop(pq)
            if u == target: break
            if d > dist[u]: continue
            for v, c in g2[u]:
                if d + c < dist.get(v, 1e18): dist[v] = d + c; prev[v] = u; heapq.heappush(pq, (d + c, v))
        if target in dist:
            p, n = [target], target
            while n != src: n = prev[n]; p.append(n)
            jalur6.append((dist[target], [P[x]["nama"] for x in reversed(p)]))
    jalur6.sort()
    return butuh, out, jalur6

def q7(k="bawang_merah"):
    per = defaultdict(lambda: defaultdict(float))
    for nodes, v in jalur(k): per[P[nodes[-1]]["wilayah"]][P[nodes[0]]["wilayah"]] += v
    rows = []
    for wil, d in per.items():
        prod = PROD.get((wil, k), 0); keb = KEB[(wil, k)]
        if prod >= keb: continue
        tot = sum(d.values()); lokal = d.get(wil, 0); s, v = max(d.items(), key=lambda x: x[1])
        rows.append((wil, prod, keb, keb - prod, 100 * (tot - lokal) / tot, s))
    return sorted(rows, key=lambda r: -r[3])

def q8():
    top = {}
    for h in HARGA:
        if h["tingkat"] != "utama": continue
        p, g, e = int(h["harga_produsen_rp_kg"]), int(h["harga_pedagang_besar_rp_kg"]), int(h["harga_konsumen_rp_kg"])
        for tingkat, sel in (("produsen_ke_pedagang_besar", g - p), ("pedagang_besar_ke_pasar", e - g)):
            if sel > 0 and sel > top.get(h["komoditas"], (0,))[0]: top[h["komoditas"]] = (sel, h["tanggal"], tingkat)
    hasil = {}
    for k, (sel, tgl, tingkat) in top.items():
        if tingkat == "pedagang_besar_ke_pasar":
            asal = "Pengepul" if k == "cabai_merah" else "Grosir"
            per = defaultdict(float)
            for s in aktif:
                if s["komoditas"] == k and P[s["dari_id"]]["tipe"] == asal and P[s["ke_id"]]["tipe"] == "Pengecer":
                    per[P[s["ke_id"]]["wilayah"]] += s["volume"]
        else:
            per = defaultdict(float)
            for nodes, v in [(n, v) for n, v in jalur(k)]:
                pass
            akhir = "Pengepul" if k == "cabai_merah" else "Grosir"
            for s in aktif:
                if s["komoditas"] != k or P[s["dari_id"]]["tipe"] != "Produsen": continue
                if akhir == "Pengepul": per[P[s["ke_id"]]["wilayah"]] += s["volume"]
                else:
                    for s2 in dari[s["ke_id"]]:
                        if s2["komoditas"] == k and P[s2["ke_id"]]["tipe"] == "Grosir":
                            per[P[s2["ke_id"]]["wilayah"]] += s["volume"] * s2["volume"] / keluar[s["ke_id"]]
        hasil[k] = (sel, tgl, tingkat, sorted(per.items(), key=lambda x: -x[1])[:5])
    return hasil

if __name__ == "__main__":
    f = lambda x: f"{x:,.1f}"
    print("Q1 (bawang_merah, 10 teratas): wilayah | sentra dominan | volume | total | persen")
    for r in q1(): print(" ", r[0], "|", r[1], "|", f(r[2]), "|", f(r[3]), "|", f(r[4]))
    print("\nQ2 (10 teratas): pelaku | kekurangan jika terganggu | wilayah terdampak | volume ditangani | betweenness")
    for r in q2(): print(" ", r[0], "|", f(r[1]), "|", r[2], "|", f(r[3]), "|", f(r[4]))
    k, w, persen, rows = kekurangan("RSK_01")
    print(f"\nQ3/Q4 (RSK_01: {w}, {k}, -{persen}%): wilayah | kebutuhan | pasokan awal | hilang | tersisa | kekurangan | % kebutuhan")
    for r in rows: print(" ", r[0], "|", " | ".join(f(x) for x in r[1:]))
    print(f"  Total: {len(rows)} wilayah, kekurangan {f(sum(r[5] for r in rows))} ton")
    butuh, alt, jalur6 = q5_q6()
    print(f"\nQ5 (RSK_01, tujuan Kota Surabaya, butuh {f(butuh)} ton): sentra | bisa dialihkan | kapasitas jalur | bisa dikirim | status")
    for r in alt: print(" ", r[0], "|", f(r[1]), "|", f(r[2]), "|", f(r[3]), "|", r[4])
    print("\nQ6 (jalur termurah ke Pengecer Kota Surabaya): biaya Rp/kg | jalur")
    for c, p in jalur6[:5]: print(" ", c, "|", " -> ".join(p))
    print("\nQ7 (bawang_merah, wilayah defisit lokal): wilayah | produksi | kebutuhan | defisit | % dari luar | sentra asal utama")
    for r in q7(): print(" ", r[0], "|", f(r[1]), "|", f(r[2]), "|", f(r[3]), "|", f(r[4]), "|", r[5])
    print("\nQ8: komoditas | selisih | tanggal | tingkat | 5 wilayah penerima volume terbesar")
    for k, (sel, tgl, tingkat, per) in q8().items():
        print(" ", k, "|", sel, "|", tgl, "|", tingkat)
        for wil, v in per: print("     ", wil, f(v))
