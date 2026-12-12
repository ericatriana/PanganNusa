<?php
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\GraphController;
Route::view('/', 'home')->name('home');
Route::get('/analisis/{section}', function (string $section) {
    $sections = [
        'dashboard'=>['Ikhtisar pangan','PanganNusa','Produksi, kebutuhan rumah tangga dan harga di 38 kabupaten/kota.'],
        'jaringan'=>['Jaringan distribusi','Erica Triana Widyastuti','Ketergantungan sentra dan pelaku kritis berdasarkan dampak gangguan.'],
        'simulasi'=>['Simulasi gangguan','Nabila Shafa Rahayu','Telusuri dampak gangguan dan estimasi kekurangan pasokan.'],
        'alternatif'=>['Alternatif pasokan','Rahma Sakinah','Cari pasokan yang dapat dialihkan dan jalur distribusi berbiaya minimum.'],
        'harga'=>['Pasokan & harga','Nasyita Larasati Ertyananda','Defisit produksi lokal, asal pasokan dan prioritas evaluasi distribusi.'],
    ];
    abort_unless(isset($sections[$section]),404);
    return view('analysis',['section'=>$section,'meta'=>$sections[$section]]);
})->name('analysis');
Route::get('/api/{endpoint}/{query?}', GraphController::class)->where(['endpoint'=>'health|options|dashboard|query|graph','query'=>'Q[1-8]'])->middleware('throttle:60,1');
