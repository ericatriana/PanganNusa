"""Optional: seed a dedicated empty database from the included local files."""
import csv,re,sys
from db import ROOT,session,run
from queries import statements

def main():
    with session() as s:
        if run(s,'MATCH (n) RETURN count(n) AS n')[0]['n']:
            sys.exit('Database tidak kosong. Impor dibatalkan untuk melindungi data yang sudah ada.')
        for name in ['00_constraint','01_import']:
            for q in statements((ROOT/'cypher'/f'{name}.cypher').read_text(encoding='utf-8')):
                params={}
                m=re.search(r"LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/ericatriana/PanganNusa/main/([^']+)' AS r",q)
                if m:
                    with (ROOT/m.group(1)).open(encoding='utf-8-sig',newline='') as f:params['records']=list(csv.DictReader(f))
                    q=q[:m.start()]+'UNWIND $records AS r'+q[m.end():]
                run(s,q,params)
        print(dict(run(s,'MATCH (n) WITH count(n) AS nodes MATCH ()-[r]->() RETURN nodes,count(r) AS relationships')[0]))
if __name__=='__main__':main()
