import os, uuid, threading, hmac
from flask import Flask, jsonify, request
from neo4j.exceptions import Neo4jError, ServiceUnavailable, AuthError
from db import session, run, rows, graph
from queries import query_steps, GRAPH, DASHBOARD, PRICES
app=Flask(__name__)
app.json.sort_keys=False
# Q2 writes centrality; serialize GDS workflows within this process.
gds_lock=threading.Lock()
COMMODITIES={'bawang_merah','cabai_merah'}

def params():
    p={'komoditas':request.args.get('komoditas','bawang_merah'),'skenario':request.args.get('skenario','RSK_01'),'tujuan':request.args.get('tujuan','Kota Surabaya'),'wilayah':request.args.get('wilayah',''),'tingkat':request.args.get('tingkat',''),'projection':'pn_web_'+uuid.uuid4().hex}
    if p['komoditas'] not in COMMODITIES or p['skenario'] not in {f'RSK_{i:02}' for i in range(1,7)} or any(len(str(v))>200 for v in p.values()):raise ValueError('Parameter tidak valid.')
    return p

def use_networkx(q):
    return q in ('Q2','Q6') and os.getenv('GRAPH_ENGINE') == 'networkx'

def active_steps(q):
    steps=query_steps(q)
    if use_networkx(q):
        from free_graph import free_steps
        return free_steps(q, steps)
    return steps

def execute(s,q,p,computed=None):
    steps=active_steps(q)
    if q not in ('Q2','Q6'):return rows(s,steps[0],p)
    if use_networkx(q):
        from free_graph import calculate
        return calculate(s, q, p, steps, computed if computed is not None else {})
    with gds_lock:
        try:
            for step in steps[:-1]:run(s,step,p)
            return rows(s,steps[-1],p)
        finally:
            try:run(s,'CALL gds.graph.drop($projection,false) YIELD graphName RETURN graphName',p)
            except Exception:pass

@app.errorhandler(Exception)
def error(e):
    if isinstance(e,ValueError):return jsonify(error=str(e)),400
    if isinstance(e,AuthError):msg='Autentikasi Neo4j gagal. Periksa user dan password di .env.'
    elif isinstance(e,ServiceUnavailable):msg='Neo4j belum dapat dihubungi. Pastikan instance aktif dan URI benar.'
    elif isinstance(e,Neo4jError):
        msg='Kueri Neo4j gagal. Periksa data, versi Neo4j dan plugin GDS. '+str(getattr(e,'code',''))
        app.logger.warning('Neo4j error: %s',getattr(e,'code','unknown'))
    elif isinstance(e,RuntimeError):msg=str(e)
    elif hasattr(e,'code') and isinstance(e.code,int):return jsonify(error='Endpoint tidak tersedia.'),e.code
    else:msg='Terjadi kesalahan server. Periksa terminal Flask.';app.logger.exception('Request failed')
    return jsonify(error=msg),503

@app.before_request
def authorize():
    token=os.getenv('GRAPH_API_TOKEN','')
    if not token and os.getenv('APP_ENV') == 'production':
        return jsonify(error='Konfigurasi layanan graph belum lengkap.'),503
    if token and not hmac.compare_digest(request.headers.get('X-Graph-Token',''),token):
        return jsonify(error='Akses layanan graph ditolak.'),401

@app.get('/api/health')
def health():
    with session() as s:
        stats=rows(s,'MATCH (n) WITH count(n) AS nodes MATCH ()-[r]->() RETURN nodes,count(r) AS relationships,count(DISTINCT type(r)) AS relationship_types')[0]
        context=rows(s,"""MATCH (w:Wilayah)-[:HAS_PRODUCTION]->(p:Produksi)-[:FOR_COMMODITY]->(:Komoditas {id:'bawang_merah'})
        RETURN count(DISTINCT w) AS production_regions, round(100*sum(CASE WHEN w.id='Kabupaten Nganjuk' THEN p.produksi_ton ELSE 0 END)/sum(p.produksi_ton),2) AS nganjuk_share""")[0]
        context['regions']=rows(s,'MATCH (w:Wilayah) WHERE NOT w:Provinsi RETURN count(w) AS n')[0]['n']
        return jsonify(status='live',**stats,**context)

@app.get('/api/options')
def options():
    with session() as s:return jsonify(wilayah=rows(s,'MATCH (w:Wilayah) WHERE NOT w:Provinsi RETURN w.id AS id ORDER BY id'),komoditas=rows(s,"MATCH (k:Komoditas) WHERE k.id IN ['bawang_merah','cabai_merah'] RETURN k.id AS id,k.nama AS nama ORDER BY nama"),risiko=rows(s,'MATCH (w:Wilayah)-[:HAS_RISK]->(r:Risiko)-[:FOR_COMMODITY]->(k:Komoditas) RETURN r.id AS id,w.id AS wilayah,k.id AS komoditas,r.jenis AS jenis,r.penurunan_persen AS persen ORDER BY id'))

@app.get('/api/dashboard')
def dashboard():
    p=params()
    with session() as s:
        summary=rows(s,'CALL () { '+DASHBOARD+' } RETURN count(*) AS jumlah, sum(produksi_ton) AS produksi_ton, sum(kebutuhan_ton) AS kebutuhan_ton',p)[0]
        return jsonify(rows=rows(s,DASHBOARD,p),harga=rows(s,PRICES,p),summary=summary,mode='live')

@app.get('/api/query/<q>')
def query(q):
    q=q.upper()
    if q not in {f'Q{i}' for i in range(1,9)}:raise ValueError('Kueri tidak ditemukan.')
    p=params()
    with session() as s:
        computed={}
        result=execute(s,q,p,computed)
        steps=active_steps(q)
        payload=dict(rows=result,cypher=';\n\n'.join(steps)+';',parameters={k:v for k,v in p.items() if k!='projection' or q in ('Q2','Q6')},mode='live')
        if q in ('Q3','Q4'):
            field='pasokan_hilang_ton' if q=='Q3' else 'kekurangan_ton'
            summary_query='CALL () { '+steps[0]+' } RETURN count(*) AS jumlah, round(coalesce(sum('+field+'),0),1) AS total_ton'
            payload['summary']=rows(s,summary_query,p)[0]
            payload['cypher']+='\n\n// Ringkasan untuk tampilan web\n'+summary_query+';'
        if q=='Q6':
            payload['note']='Q6 asli menilai jalur dan biaya; cek Q5 untuk memastikan barang dapat dialihkan mencukupi. Tidak ada penyaringan tambahan pada Q6.'
        if use_networkx(q):
            payload['parameters'].pop('projection',None)
            payload['parameters'].update(computed)
            payload['cypher']='// NetworkX menghitung '+('betweenness ($scores)' if q=='Q2' else 'jalur Dijkstra ($paths)')+' dari data Neo4j.\n'+payload['cypher']
        elif q in ('Q2','Q6'):
            payload['cypher']+='\n\n// Bersihkan proyeksi sementara\nCALL gds.graph.drop($projection,false) YIELD graphName RETURN graphName;' 
        if q=='Q8':payload['harga']={k:rows(s,PRICES,{**p,'komoditas':k}) for k in sorted(COMMODITIES)}
        return jsonify(**payload)

@app.get('/api/graph/<q>')
def visualization(q):
    q=q.upper();p=params()
    if q not in GRAPH:raise ValueError('Visualisasi tidak ditemukan.')
    with session() as s:
        if q in ('Q5','Q6'):
            risk=rows(s,'MATCH (r:Risiko {id:$skenario})-[:FOR_COMMODITY]->(k:Komoditas) RETURN k.id AS id',p)
            if not risk:return jsonify(elements=[])
            p['komoditas']=risk[0]['id']
        if q=='Q6':
            # Select the actual Dijkstra result, not an arbitrary possible path.
            candidates=execute(s,'Q6',p)
            selected=next((r for r in candidates if r['sentra_alternatif']==p['wilayah']),None)
            if selected is None:return jsonify(elements=[])
            p['jalur']=selected['jalur']
        if q=='Q8' and p['tingkat'] not in ('produsen_ke_pedagang_besar','pedagang_besar_ke_pasar'):raise ValueError('Pilih tingkat harga yang valid.')
        elements=graph(run(s,GRAPH[q],p))
        if q in ('Q3','Q4'):
            severity={r['wilayah']:r['kekurangan_persen_kebutuhan'] for r in execute(s,'Q4',p)}
            for e in elements:
                d=e['data']
                if d.get('kind')=='Pengecer':d['shortage_pct']=severity.get(d['properties'].get('wilayah'),0)
        return jsonify(elements=elements,mode='live')

if __name__=='__main__':app.run(host=os.getenv('HOST','127.0.0.1'),port=int(os.getenv('PORT','5000')),debug=False)
