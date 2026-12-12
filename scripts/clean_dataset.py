"""PanganNusa 2025: clean only selected source data; no business-query calculations."""
import argparse, csv, re, json
from pathlib import Path
from decimal import Decimal as D
from datetime import datetime
from openpyxl import load_workbook

YEAR=2025

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--input',type=Path,default=Path(__file__).resolve().parent.parent/'data'/'raw')
    p.add_argument('--output',type=Path,default=Path(__file__).resolve().parent.parent/'data'/'clean')
    p.add_argument('--wilayah-harga',default='Jawa Timur',help='Isi Jawa Timur hanya jika filter ketiga ekspor telah dipastikan.')
    a=p.parse_args(); src=a.input; out=a.output
    def find(pattern):
        files=list(src.glob(pattern))
        if len(files)!=1: raise ValueError(f'Harus ada tepat 1 file {pattern}: {files}')
        return files[0]
    def read(p):
        with p.open(encoding='utf-8-sig',newline='') as f: return list(csv.DictReader(f))
    def write(name, rows):
        if not rows: raise ValueError(f'{name} kosong')
        with (out/name).open('w',encoding='utf-8',newline='') as f:
            w=csv.DictWriter(f,fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
    def region(s):
        s=' '.join(s.split()); return s if s.startswith('Kota ') else 'Kabupaten '+s
    popfile=find('Jumlah Penduduk*2025.csv'); prodfile=find('Produksi*2025.csv'); pdf=find('*konsumsi_rumah_tangga*2025.pdf')
    rows=read(popfile); pop={}; total=None
    for r in rows:
        n=r['Kabupaten/Kota'].strip(); v=r['Jumlah Penduduk (Ribu)'].strip()
        if n=='Jawa Timur': total=int(v); break
        if not n or not v.isdigit(): raise ValueError(f'Baris penduduk tidak valid: {r}')
        if region(n) in pop: raise ValueError('Wilayah duplikat')
        pop[region(n)]=int(v)
    assert len(pop)==38 and sum(pop.values())==total, 'Cakupan/total penduduk tidak cocok'
    # Header menyatakan ribu, tetapi nilai mentah dan total menunjukkan jiwa.
    # Interpretasi ini harus dikonfirmasi dengan metadata BPS.
    cols={'bawang_merah':'Produksi Bawang Merah (kuintal) (Kw)','cabai_merah_besar':'Produksi Cabai Besar/TW/Teropong (kuintal) (Kw)','cabai_merah_keriting':'Produksi Cabai Keriting(kuintal) (Kw)'}
    prod={}; prov=None; missing=[]
    for r in read(prodfile):
        n=r['Kabupaten/Kota'].strip()
        if not n: continue
        vals={}
        for k,c in cols.items():
            v=r[c].strip()
            if v=='-': missing.append({'wilayah':region(n),'komoditas':k,'nilai_asli':v,'perlakuan':'asumsi_nol_perlu_konfirmasi'}); vals[k]=D(0)
            else: vals[k]=D(v)/10
        if n=='Jawa Timur': prov=vals; continue
        if region(n) in prod: raise ValueError('Wilayah produksi duplikat')
        prod[region(n)]=vals
    assert set(prod)==set(pop) and prov is not None
    sums={k:sum(v[k] for v in prod.values()) for k in cols}
    # Pembulatan BPS dapat menyebabkan selisih kecil antara total dan jumlah wilayah.
    for k in cols: assert abs(sums[k]-prov[k])<=D('0.1'), (k,sums[k],prov[k])
    # Ekstraksi manual yang diverifikasi dari PDF yang dilampirkan: hlm 34-36.
    # Tabel 22 mencantumkan satuan bawang tidak konsisten; gunakan narasi 2,87 ons.
    rates={'bawang_merah':D('0.287'),'cabai_merah':D('0.08')}
    cons=[dict(komoditas=k,tahun=YEAR,konsumsi_kg_orang_bulan=v,sumber=pdf.name,halaman='34' if k=='bawang_merah' else '35-36',jenis_data='riil_rata_rata_provinsi') for k,v in rates.items()]
    production=[]
    for n,vals in prod.items():
        vals={**vals,'cabai_merah':vals['cabai_merah_besar']+vals['cabai_merah_keriting']}
        for k,v in vals.items():
            production.append(dict(wilayah=n,komoditas=k,tahun=YEAR,produksi_ton=v,tingkat='subkategori' if k in ('cabai_merah_besar','cabai_merah_keriting') else 'utama',jenis_data='agregasi' if k=='cabai_merah' else 'riil',sumber=prodfile.name))
    price_names={'Bawang Merah':'bawang_merah','Bawang Merah Ukuran Sedang':'bawang_merah_sedang','Cabai Merah':'cabai_merah','Cabai Merah Besar':'cabai_merah_besar','Cabai Merah Keriting':'cabai_merah_keriting'}
    def price(pattern,stage):
        f=find(pattern); wb=load_workbook(f,read_only=False,data_only=True); raw=[tuple(r[:14]) for r in wb.active.values if r[1] is not None]; wb.close()
        dates=[datetime.strptime(str(v).replace(' ',''),'%d/%m/%Y').date() for v in raw[0][2:]]
        assert len(dates)==12 and {d.month for d in dates}==set(range(1,13)) and all(d.year==YEAR for d in dates)
        result={}
        for row in raw[1:]:
            k=price_names.get(str(row[1]).strip())
            if not k: continue
            for d,v in zip(dates,row[2:]):
                key=(k,d.isoformat()); assert key not in result
                if v is None or str(v).strip() in ('','-'): raise ValueError(f'Harga kosong: {stage} {key}')
                result[key]=int(str(v).replace(',','').strip()); assert result[key]>0
        assert len(result)==60
        return result,f.name
    pp,pname=price('*Produsen(1).xlsx','produsen')
    pg,gname=price('*Pedagang Besar.xlsx','pedagang besar')
    pc,cname=price('*Pasar Tradisional(1).xlsx','pasar tradisional')
    if not pp.keys()==pg.keys()==pc.keys(): raise ValueError('Komoditas/tanggal ketiga file harga tidak cocok')
    # Drop the redundant medium-size onion series only after verifying equality.
    for series in (pp,pg,pc):
        for k,d in list(series):
            if k=='bawang_merah_sedang':
                if series[k,d]!=series['bawang_merah',d]:
                    raise ValueError('Harga bawang sedang berbeda dari agregat; tinjau sebelum menghapus.')
                del series[k,d]
    prices=[]
    for (k,d),v in sorted(pp.items()):
        prices.append(dict(komoditas=k,tanggal=d,tahun=YEAR,wilayah=a.wilayah_harga,
            tingkat='utama' if k in rates else 'subkategori',harga_produsen_rp_kg=v,
            harga_pedagang_besar_rp_kg=pg[k,d],harga_konsumen_rp_kg=pc[k,d],
            sumber_produsen=pname,sumber_pedagang_besar=gname,sumber_konsumen=cname))
    out.mkdir(parents=True,exist_ok=True)
    write('wilayah_penduduk.csv',[dict(wilayah=n,tipe='kota' if n.startswith('Kota ') else 'kabupaten',provinsi='Jawa Timur',tahun=YEAR,penduduk_jiwa=v,sumber=popfile.name) for n,v in pop.items()])
    write('produksi.csv',production)
    write('konsumsi_per_kapita.csv',cons)
    write('harga.csv',prices)
    if missing: write('audit_tanda_strip.csv',missing)
    report={'tahun':YEAR,'jumlah_baris':{'wilayah_penduduk':len(pop),'produksi':len(production),'konsumsi_per_kapita':len(cons),'harga':len(prices)},'total_penduduk_jiwa':total,'total_produksi_ton':{**prov,'cabai_merah':prov['cabai_merah_besar']+prov['cabai_merah_keriting']},'asumsi':['Header penduduk menyebut ribu, tetapi nilainya jiwa: total Jawa Timur 42.089.271 dengan persentase 100% dan setiap wilayah sesuai kolom persentase.','Tanda strip produksi = nol: jumlah 38 wilayah dengan strip = 0 sama persis dengan baris total Jawa Timur BPS untuk bawang merah, cabai besar, dan cabai keriting.','Konsumsi diekstrak manual dari narasi dan tabel PDF halaman 34–36: bawang 0.287 dan cabai 0.08 kg/orang/bulan.','Harga bawang ukuran sedang identik dengan agregat pada semua tanggal dan tiga tingkat; baris redundan dihapus.','Harga dari PIHPS Laporan Bulanan Jawa Timur (dicocokkan manual di situs PIHPS, 12 Des 2026); nilai tiap bulan = harga tanggal pertama yang tercatat, bukan rerata bulanan.','Wilayah harga: '+a.wilayah_harga,'Produksi agregat cabai tidak boleh dijumlahkan ulang dengan subkategori.','Tidak menghitung kebutuhan, surplus/defisit, selisih harga atau hasil kueri.','Poldis 2022 hanya referensi historis, bukan tabel transaksi.']}
    (out/'laporan_validasi.json').write_text(json.dumps(report,ensure_ascii=False,indent=2,default=str),encoding='utf-8')
    print(json.dumps(report,ensure_ascii=False,indent=2,default=str)); print('Output:',out.resolve())
if __name__=='__main__': main()
