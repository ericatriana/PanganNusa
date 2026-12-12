"""Run after starting Flask. No mock results; checks the real API."""
import csv,json,re,sys,urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
base='http://127.0.0.1:8000/api'
def get(path):
    with urllib.request.urlopen(base+path,timeout=180) as r:return json.load(r)
print('Graph:',get('/health')); options=get('/options');assert len(options['wilayah'])==38 and len(options['risiko'])==6
keys=['wilayah','pelaku','wilayah_terdampak','wilayah','sentra_alternatif','sentra_alternatif','wilayah','komoditas']
for i,key in enumerate(keys,1):
    q=f'Q{i}';actual=get('/query/'+q)['rows'];p=next((ROOT/'reference_outputs').glob(q+'*.csv'))
    with p.open(encoding='utf-8-sig',newline='') as h:expected={r[key]:r for r in csv.DictReader(h)}
    assert {r[key] for r in actual}==set(expected),f'{q}: different row keys'
    for row in actual:
        for k,v in row.items():
            if k not in expected[row[key]]:continue
            ref=expected[row[key]][k]
            if isinstance(v,(int,float)):assert abs(v-float(ref))<=0.12,(q,k,v,ref)
            elif isinstance(v,str):assert v==ref,(q,k,v,ref)
            elif k=='prioritas':
                items=re.findall(r'volume_ton:\s*([\d.]+),\s*wilayah:\s*([^,]+),',ref)
                assert len(items)==len(v)
                for (volume,w),item in zip(items,v):assert w==item['wilayah'] and abs(float(volume)-item['volume_ton'])<=0.12
            elif k=='jalur':assert '['+', '.join(v)+']'==ref
    print(q,'PASS',len(actual),'rows')
print('Live checks passed. Nested Q3 path examples are not compared (order may vary).')
print('Checking dashboard and graph endpoints...')
d=get('/dashboard?komoditas=bawang_merah');assert len(d['rows'])==38 and len(d['harga'])==12
assert abs(d['summary']['produksi_ton']-500301.227)<=0.15
from urllib.parse import urlencode
cases={1:{'wilayah':'Kabupaten Blitar'},2:{'wilayah':'Grosir Kota Surabaya (bawang merah)'},3:{'skenario':'RSK_01','wilayah':'Kota Surabaya'},4:{'skenario':'RSK_01','wilayah':'Kota Surabaya'},5:{'skenario':'RSK_01','tujuan':'Kota Surabaya','wilayah':'Kabupaten Bojonegoro'},6:{'skenario':'RSK_01','tujuan':'Kota Surabaya','wilayah':'Kabupaten Bojonegoro'},7:{'wilayah':'Kota Surabaya'},8:{'komoditas':'bawang_merah','wilayah':'Kota Surabaya','tingkat':'produsen_ke_pedagang_besar'}}
for i,p in cases.items():
    g=get('/graph/Q'+str(i)+'?'+urlencode(p))['elements'];assert any('source' in e['data'] for e in g),f'Q{i}: no edges'
    if i in (3,4):assert any(e['data'].get('shortage_pct',0)>0 for e in g),f'Q{i}: shortage colors missing'
    print('Graph Q'+str(i),'PASS',len(g),'elements')
