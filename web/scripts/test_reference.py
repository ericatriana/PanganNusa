"""Independent CSV comparison; does not run Neo4j or test web runtime."""
import csv, re
from pathlib import Path
from hitung_manual import q1,q2,kekurangan,q5_q6,q7,q8
ROOT=Path(__file__).resolve().parents[1]
def ref(q):
    f=next((ROOT/'reference_outputs').glob(q+'*.csv'))
    with f.open(encoding='utf-8-sig',newline='') as h:return list(csv.DictReader(h))
def check(a,b):
    assert len(a)==len(b),(len(a),len(b))
    for x,y in zip(a,b):
        if isinstance(x,(int,float)):assert abs(x-float(y))<=0.12,(x,y)
        else:assert x==y,(x,y)
def compare(q,computed,cols,key):
    expected={r[key]:r for r in ref(q)}
    assert len(computed)==len(expected),(q,len(computed),len(expected))
    for r in computed:check(r,[expected[r[0]][c] for c in cols])
    print(q,'PASS',len(computed),'rows')
compare('Q1',q1(),['wilayah','sentra_dominan','volume_dari_sentra_ton','total_pasokan_ton','ketergantungan_persen'],'wilayah')
compare('Q2',q2(),['pelaku','kekurangan_jika_terganggu_ton','wilayah_terdampak','volume_ditangani_ton','betweenness'],'pelaku')
_,_,_,r=kekurangan('RSK_01')
compare('Q3',[(x[0],x[3]) for x in r],['wilayah_terdampak','pasokan_hilang_ton'],'wilayah_terdampak')
compare('Q4',r,['wilayah','kebutuhan_ton','pasokan_awal_ton','pasokan_hilang_ton','pasokan_tersisa_ton','kekurangan_ton','kekurangan_persen_kebutuhan'],'wilayah')
butuh,alt,routes=q5_q6()
compare('Q5',alt,['sentra_alternatif','barang_bisa_dialihkan_ton','kapasitas_jalur_ton','bisa_dikirim_ton','status'],'sentra_alternatif')
expected={r['jalur']:r for r in ref('Q6')};assert len(expected)==len(routes)
for cost,path in routes:
    r=expected['['+', '.join(path)+']'];check([cost,butuh,cost*butuh/1000],[r['biaya_rp_per_kg'],r['kekurangan_ton'],r['estimasi_total_biaya_juta_rp']])
print('Q6 PASS',len(routes),'rows')
compare('Q7',q7(),['wilayah','produksi_lokal_ton','kebutuhan_ton','defisit_lokal_ton','persen_dari_luar_wilayah','sentra_asal_utama'],'wilayah')
for r in ref('Q8'):
    sel,date,stage,rank=q8()[r['komoditas']];check([sel,date,stage],[r['selisih_rp_kg'],r['tanggal'],r['tingkat']]); matches=re.findall(r'volume_ton:\s*([\d.]+),\s*wilayah:\s*([^,]+),',r['prioritas']);assert len(matches)==len(rank)
    for (w,v),(vv,ww) in zip(rank,matches):check([w,v],[ww,vv])
print('Q8 PASS 2 rows with 5 priority regions each')
