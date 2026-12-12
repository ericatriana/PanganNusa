/** Select the graph target according to the actual column semantics of each query. */
export function graphRequest(q:string,row:Record<string,unknown>,applied:Record<string,string>,priority?:Record<string,unknown>) {
    const str=(v:unknown)=>typeof v==='string'?v.trim():'';
    const target:Record<string,unknown>={Q1:row.wilayah,Q2:row.pelaku,Q3:row.wilayah_terdampak,Q4:row.wilayah,Q5:row.sentra_alternatif,Q6:row.sentra_alternatif,Q7:row.wilayah,Q8:priority?.wilayah};
    const wilayah=str(target[q]);
    const raw:Record<string,string>={...applied,wilayah,komoditas:str(row.komoditas)||applied.komoditas||'',tingkat:q==='Q8'?str(row.tingkat):''};
    const params=Object.fromEntries(Object.entries(raw).filter(([,v])=>typeof v==='string'&&v.trim()!==''));
    return {wilayah,params};
}
