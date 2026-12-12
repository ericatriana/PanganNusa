"""Run Laravel + Flask locally. Existing Neo4j stays under the user's control."""
from pathlib import Path
import os,sys,subprocess,shutil,venv,getpass,secrets,base64,time
ROOT=Path(__file__).resolve().parent
WEB=ROOT/'webapp'

def run(args,cwd=ROOT):
    print('>', ' '.join(map(str,args)),flush=True)
    subprocess.run(list(map(str,args)),cwd=cwd,check=True)

def write_env(path, pairs):
    # dotenv values are single-quoted to preserve whitespace, # and dollar signs.
    path.write_text(''.join(k+"='"+str(v).replace('\\','\\\\').replace("'","\\'")+"'\n" for k,v in pairs.items()),encoding='utf-8')

def read_env(path):
    from dotenv import dotenv_values
    return {k:v or '' for k,v in dotenv_values(path,interpolate=False).items()}

def main():
    tools={k:shutil.which(k) for k in ('php','composer','node','npm')}
    missing=[k for k,v in tools.items() if not v]
    if missing:sys.exit('Instal dulu: '+', '.join(missing)+'. Lihat README_app.md untuk persyaratan.')
    # Composer may be a .bat on Windows: use cmd only for trusted installed command paths.
    def cmd(k,*args):
        v=tools[k]
        return [os.environ.get('COMSPEC','cmd.exe'),'/d','/c',v,*args] if os.name=='nt' and Path(v).suffix.lower() in ('.cmd','.bat') else [v,*args]
    v=ROOT/'.venv'; py=v/('Scripts/python.exe' if os.name=='nt' else 'bin/python')
    if not py.exists():venv.EnvBuilder(with_pip=True).create(v)
    run([py,'-m','pip','install','-r',ROOT/'app/requirements.txt'])
    # Use the installed dotenv in venv (launcher may use a different Python).
    import json
    def dotenv(path):
        if not path.exists():return {}
        code='import sys,json;from dotenv import dotenv_values;print(json.dumps(dotenv_values(sys.argv[1],interpolate=False)))'
        return {k:v or '' for k,v in json.loads(subprocess.check_output([py,'-c',code,str(path)],text=True)).items()}
    env=dotenv(ROOT/'.env')
    if not env.get('NEO4J_PASSWORD'):
        for k,default in [('NEO4J_URI','bolt://localhost:7687'),('NEO4J_USER','neo4j'),('NEO4J_DATABASE','neo4j')]:
            value=env.get(k) or default;env[k]=input(f'{k} [{value}]: ').strip() or value
        env['NEO4J_PASSWORD']=getpass.getpass('Password Neo4j: ')
        if not env['NEO4J_PASSWORD']:sys.exit('Password tidak boleh kosong.')
    env['GRAPH_API_TOKEN']=env.get('GRAPH_API_TOKEN') or secrets.token_urlsafe(32)
    env['LARAVEL_APP_KEY']=env.get('LARAVEL_APP_KEY') or 'base64:'+base64.b64encode(secrets.token_bytes(32)).decode()
    write_env(ROOT/'.env',env)
    php_env=dotenv(WEB/'.env.example');php_env.update(dotenv(WEB/'.env'))
    php_env.update(APP_KEY=env['LARAVEL_APP_KEY'],GRAPH_API_TOKEN=env['GRAPH_API_TOKEN'],GRAPH_API_URL='http://127.0.0.1:5000')
    write_env(WEB/'.env',php_env)
    for d in ['bootstrap/cache','storage/framework/cache/data','storage/framework/sessions','storage/framework/views','storage/logs']:(WEB/d).mkdir(parents=True,exist_ok=True)
    run(cmd('composer','install','--no-interaction','--prefer-dist'),WEB)
    run(cmd('npm','install','--no-audit','--no-fund'),WEB)
    run(cmd('npm','run','build'),WEB)
    processes=[]
    try:
        processes.append(subprocess.Popen([str(py),str(ROOT/'app/app.py')],cwd=ROOT))
        processes.append(subprocess.Popen(cmd('php','artisan','serve','--host=127.0.0.1','--port=8000'),cwd=WEB))
        print('\nBuka http://localhost:8000 — Ctrl+C untuk berhenti. Pastikan Neo4j Desktop menyala.',flush=True)
        while all(p.poll() is None for p in processes):time.sleep(.5)
    except KeyboardInterrupt:pass
    finally:
        for p in processes:
            if p.poll() is None:p.terminate()
        for p in processes:
            try:p.wait(timeout=5)
            except subprocess.TimeoutExpired:p.kill()
if __name__=='__main__':main()
