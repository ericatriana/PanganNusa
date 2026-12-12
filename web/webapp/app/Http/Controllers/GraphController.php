<?php
namespace App\Http\Controllers;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Http\Client\ConnectionException;
class GraphController {
    public function __invoke(Request $request, string $endpoint, ?string $query = null) {
        if (in_array($endpoint,['query','graph'],true) !== ($query !== null)) return response()->json(['error'=>'Endpoint tidak tersedia.'],404);
        $allowed=['komoditas','skenario','tujuan','wilayah','tingkat'];
        $params=[];
        // Laravel normalizes empty query strings to null. Optional blanks are absent,
        // not malformed values; Flask supplies the defaults. Reject arrays explicitly.
        foreach ($request->only($allowed) as $key=>$value) {
            if ($value === null || $value === '') continue;
            if (!is_string($value) || strlen($value)>200) return response()->json(['error'=>'Parameter '.$key.' tidak valid.'],400);
            $params[$key]=$value;
        }
        if (!config('graph.url') || (app()->environment('production') && !config('graph.token'))) {
            return response()->json(['error'=>'Konfigurasi layanan graph belum lengkap.'],503);
        }
        try {
            $response=Http::acceptJson()->withHeaders(['X-Graph-Token'=>config('graph.token')])->connectTimeout(5)->timeout(180)->get(rtrim(config('graph.url'),'/').'/api/'.$endpoint.($query?'/'.$query:''),$params);
            return response()->json($response->json() ?? ['error'=>'Respons layanan graph tidak valid.'],$response->status())->header('Cache-Control','no-store');
        } catch (ConnectionException $e) {
            return response()->json(['error'=>'Layanan graph belum dapat dihubungi. Pastikan Flask dan Neo4j berjalan.'],503);
        }
    }
}
