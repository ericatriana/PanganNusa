import {graphRequest} from '../resources/ts/graph-request';
const applied={komoditas:'bawang_merah',skenario:'RSK_01',tujuan:'Kota Surabaya'};
const cases:[string,Record<string,unknown>,string,Record<string,unknown>?][]=[
 ['Q1',{wilayah:'Kabupaten Blitar'},'Kabupaten Blitar'],
 ['Q2',{pelaku:'Grosir Kota Surabaya (bawang merah)',wilayah_terdampak:14},'Grosir Kota Surabaya (bawang merah)'],
 ['Q3',{wilayah_terdampak:'Kota Surabaya'},'Kota Surabaya'],['Q4',{wilayah:'Kota Surabaya'},'Kota Surabaya'],
 ['Q5',{sentra_alternatif:'Kabupaten Banyuwangi'},'Kabupaten Banyuwangi'],['Q6',{sentra_alternatif:'Kabupaten Bojonegoro'},'Kabupaten Bojonegoro'],
 ['Q7',{wilayah:'Kota Surabaya'},'Kota Surabaya'],['Q8',{komoditas:'cabai_merah',tingkat:'pedagang_besar_ke_pasar'},'Kota Surabaya',{wilayah:'Kota Surabaya'}]
];
for(const [q,row,w,priority] of cases){const r=graphRequest(q,row,applied,priority);if(r.params.wilayah!==w||Object.values(r.params).includes('')||r.params.tingkat!==(q==='Q8'?'pedagang_besar_ke_pasar':undefined)||(q==='Q8'&&r.params.komoditas!=='cabai_merah'))throw new Error(q+' parameter salah');console.log(q+' PASS');}
if('wilayah' in graphRequest('Q4',{},applied).params)throw new Error('Parameter wilayah kosong harus dihilangkan');console.log('Semua wilayah PASS');
