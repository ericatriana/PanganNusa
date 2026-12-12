import os
from pathlib import Path
from dotenv import load_dotenv
from neo4j import GraphDatabase, Query
ROOT=Path(__file__).resolve().parents[1]
load_dotenv(ROOT/'.env', interpolate=False)
_driver=None

def driver():
    global _driver
    if _driver is None:
        password=os.getenv('NEO4J_PASSWORD')
        if not password: raise RuntimeError('Isi NEO4J_PASSWORD di file .env terlebih dahulu.')
        uri=os.getenv('NEO4J_URI')
        if not uri and os.getenv('APP_ENV') == 'production':
            raise RuntimeError('NEO4J_URI wajib diatur pada production.')
        _driver=GraphDatabase.driver(uri or 'bolt://localhost:7687',auth=(os.getenv('NEO4J_USER','neo4j'),password),connection_timeout=5, max_connection_pool_size=10)
    return _driver

def session(): return driver().session(database=os.getenv('NEO4J_DATABASE','neo4j'))

def run(s,cypher,params=None):
    return list(s.run(Query(cypher,timeout=90),params or {}))

def jsonable(v):
    if v is None or isinstance(v,(str,int,float,bool)): return v
    if isinstance(v,dict):return {k:jsonable(x) for k,x in v.items()}
    if isinstance(v,(list,tuple)):return [jsonable(x) for x in v]
    if hasattr(v,'iso_format'):return v.iso_format()
    if hasattr(v,'isoformat'):return v.isoformat()
    return str(v)

def rows(s,q,p=None):return [jsonable(dict(r)) for r in run(s,q,p)]

def graph(records):
    ns={}; es={}
    def node(n):
        i=n.element_id; p=jsonable(dict(n)); ns[i]={'data':{'id':i,'label':p.get('nama',p.get('id',i)),'kind':p.get('tipe',next(iter(n.labels),'Node')),'properties':p}}
    for record in records:
        for value in record.values():
            if not hasattr(value,'relationships'):continue
            for n in value.nodes:node(n)
            for r in value.relationships:
                p=jsonable(dict(r)); es[r.element_id]={'data':{'id':r.element_id,'source':r.start_node.element_id,'target':r.end_node.element_id,'label':r.type,'status':p.get('status',''),'properties':p}}
    return list(ns.values())+list(es.values())
