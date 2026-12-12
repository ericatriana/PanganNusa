"""Parameterize the supplied Cypher without editing the original files."""
from pathlib import Path
import re
ROOT = Path(__file__).resolve().parents[1]

def statements(text):
    # Original files contain no semicolon inside string literals after comments removed.
    return [s.strip() for s in '\n'.join(l for l in text.splitlines() if not l.lstrip().startswith('//')).split(';') if s.strip()]

def source(q):
    return next((ROOT/'cypher').glob(f'{q}_*.cypher')).read_text(encoding='utf-8')

def query_steps(q):
    s=source(q)
    for name in ('komoditas','skenario','tujuan'):
        s=re.sub(r"'(?:bawang_merah|RSK_01|Kota Surabaya)' AS "+name+r'\b', '$'+name+' AS '+name,s)
    s=s.replace("'pn_aktif'",'$projection').replace("'pn_alternatif'",'$projection')
    steps=statements(s)
    return steps

DASHBOARD='''MATCH (w:Wilayah)-[:HAS_DEMAND]->(d:Kebutuhan)-[:FOR_COMMODITY]->(k:Komoditas {id:$komoditas})
OPTIONAL MATCH (w)-[:HAS_PRODUCTION]->(p:Produksi)-[:FOR_COMMODITY]->(k)
RETURN w.id AS wilayah, coalesce(p.produksi_ton,0) AS produksi_ton, d.kebutuhan_ton AS kebutuhan_ton,
coalesce(p.produksi_ton,0)-d.kebutuhan_ton AS selisih_ton ORDER BY wilayah'''
PRICES='''MATCH (h:Harga)-[:FOR_COMMODITY]->(:Komoditas {id:$komoditas}) RETURN h.tanggal AS tanggal,
h.harga_produsen_rp_kg AS produsen, h.harga_pedagang_besar_rp_kg AS pedagang_besar,
h.harga_konsumen_rp_kg AS pasar_tradisional ORDER BY tanggal'''
ORIGIN='''MATCH path=(p:Produsen {komoditas:$komoditas})-[:SUPPLIES*2..3]->(c:Pengecer {wilayah:$wilayah})
WHERE all(r IN relationships(path) WHERE r.status='aktif' AND r.komoditas=$komoditas) RETURN path'''
GRAPH={
'Q1':ORIGIN,'Q7':ORIGIN,
'Q2':'''MATCH path=(:Pelaku)-[:SUPPLIES {status:'aktif'}]-(:Pelaku {nama:$wilayah}) RETURN path''',
'Q3':'''MATCH (w:Wilayah)-[:HAS_RISK]->(x:Risiko {id:$skenario})-[:FOR_COMMODITY]->(k:Komoditas)
MATCH (w)<-[:LOCATED_IN]-(p:Produsen {komoditas:k.id})
MATCH path=(p)-[:SUPPLIES*2..3]->(c:Pengecer)
WHERE all(r IN relationships(path) WHERE r.status='aktif' AND r.komoditas=k.id)
AND ($wilayah='' OR c.wilayah=$wilayah) RETURN path''',
'Q5':'''MATCH path=(g:Pengepul {wilayah:$wilayah,komoditas:$komoditas})-[:SUPPLIES*1..2]->(c:Pengecer {wilayah:$tujuan})
WHERE all(r IN relationships(path) WHERE r.komoditas=$komoditas AND r.kapasitas_ton-r.volume_ton>0)
AND all(n IN nodes(path)[1..-1] WHERE n:Grosir) RETURN path''',
'Q6':'''MATCH path=(g:Pengepul)-[:SUPPLIES*1..2]->(c:Pengecer)
WHERE [n IN nodes(path)|n.nama]=$jalur AND all(r IN relationships(path) WHERE r.komoditas=$komoditas) RETURN path''',
'Q8':'''MATCH path=(a:Pelaku)-[:SUPPLIES*1..2]->(b:Pelaku {wilayah:$wilayah})
WHERE all(r IN relationships(path) WHERE r.status='aktif' AND r.komoditas=$komoditas)
AND (($tingkat='pedagang_besar_ke_pasar' AND length(path)=1 AND b:Pengecer AND (($komoditas='cabai_merah' AND a:Pengepul) OR ($komoditas='bawang_merah' AND a:Grosir)))
OR ($tingkat='produsen_ke_pedagang_besar' AND a:Produsen AND (($komoditas='cabai_merah' AND b:Pengepul AND length(path)=1) OR ($komoditas='bawang_merah' AND b:Grosir AND length(path)=2)))) RETURN path'''
}
GRAPH['Q4']=GRAPH['Q3']
