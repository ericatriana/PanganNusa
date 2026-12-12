@extends('base')
@section('content')
<section class="hero home-hero">
 <div class="hero-photo" role="img" aria-label="Ilustrasi bentang pertanian"></div><div class="hero-shade"></div>
 <div class="hero-content wrap" data-reveal>
  <p class="hero-context"><i class="ph ph-map-pin"></i> Jawa Timur <span></span> Data 2025</p>
  <h1>Menjaga pasokan<br>pangan tetap <em>terhubung.</em></h1>
  <p class="hero-copy">Pahami bagaimana cabai merah dan bawang merah sampai ke berbagai wilayah, kenali risiko distribusi, dan temukan pilihan pasokan saat terjadi gangguan.</p>
  <div class="hero-actions"><a class="btn white" href="/analisis/dashboard">Jelajahi dashboard <i class="ph ph-arrow-up-right"></i></a><a class="hero-link" href="/analisis/simulasi">Simulasikan gangguan <i class="ph ph-arrow-right"></i></a></div>
 </div>
 <div class="wrap hero-bottom"><span>Analisis ketahanan pangan berbasis Knowledge Graph</span><a href="#konteks">Kenali PanganNusa <i class="ph ph-arrow-down"></i></a></div>
</section>
<section class="wrap context-section" id="konteks">
 <div class="context-copy" data-reveal><h2>Pasokan pangan tidak berhenti di batas wilayah.</h2><p>Ketika produksi di satu daerah menurun, dampaknya bisa dirasakan jauh di luar sentra tersebut. PanganNusa memperlihatkan hubungan antarwilayah dan pelaku distribusi agar risiko itu dapat dievaluasi sebelum menentukan alternatif.</p><a class="inline-link" href="/analisis/jaringan">Telusuri jaringan pasok <i class="ph ph-arrow-up-right"></i></a></div>
 <div class="context-stat" data-reveal><span>Kontribusi Nganjuk terhadap produksi bawang merah Jawa Timur</span><strong id="nganjuk-share">—</strong><small>Berdasarkan produksi tahun 2025</small></div>
 <div class="stats context-metrics" data-reveal><div><strong id="stat-regions">—</strong><span>Kabupaten/kota</span></div><div><strong id="stat-nodes">—</strong><span>Simpul pengetahuan</span></div><div><strong id="stat-relationships">—</strong><span>Hubungan dalam jaringan</span></div><p id="health-note" class="small" aria-live="polite">Memuat statistik dari Knowledge Graph.</p></div>
</section>
<section class="feature-section" id="fitur"><div class="wrap feature-layout">
 <div class="feature-intro" data-reveal><h2>Empat cara memahami ketahanan pasokan.</h2><p>Mulai dari kondisi pangan saat ini, telusuri hubungan distribusi, lalu uji respons jaringan terhadap gangguan.</p><div class="photo-frame"><img src="{{ asset('photos/wonderlane-6mCsXm8NL9I-unsplash.jpg') }}" alt="Bawang merah dan cabai" loading="lazy"></div></div>
 <div class="feature-list">
 @foreach([['Kondisi pasokan & harga','Bandingkan produksi, kebutuhan, sumber pasokan, dan harga.','harga','chart-line'],['Jaringan distribusi','Identifikasi ketergantungan wilayah dan pelaku distribusi kritis.','jaringan','graph'],['Simulasi gangguan','Perkirakan wilayah terdampak dan kekurangan pasokan pada skenario risiko.','simulasi','warning-circle'],['Alternatif pasokan','Cari sumber pengganti dan jalur distribusi berbiaya minimum.','alternatif','path']] as $f)
 <a href="/analisis/{{ $f[2] }}" data-reveal><i class="ph ph-{{ $f[3] }} feature-icon"></i><div><h3>{{ $f[0] }}</h3><p>{{ $f[1] }}</p></div><i class="ph ph-arrow-up-right feature-arrow"></i></a>
 @endforeach
 </div>
</div></section>
<section class="wrap methodology" id="metodologi"><div data-reveal><h2>Ketahui apa yang ada di balik angka.</h2><p>Data resmi dan asumsi model dibedakan agar hasil analisis dapat ditafsirkan dengan tepat. Simulasi bukan prediksi kejadian ataupun rekomendasi operasional otomatis.</p><div class="source-links"><a class="pill-link" href="https://jatim.bps.go.id/" target="_blank" rel="noopener noreferrer">BPS Jawa Timur <i class="ph ph-arrow-up-right"></i></a><a class="pill-link" href="https://www.bi.go.id/hargapangan/" target="_blank" rel="noopener noreferrer">PIHPS Bank Indonesia <i class="ph ph-arrow-up-right"></i></a></div></div><div class="method-list" data-reveal><div><span class="data-tag real">Riil</span><h3>Produksi, penduduk, konsumsi & harga</h3><p>Data bersumber dari BPS dan PIHPS Bank Indonesia.</p></div><div><span class="data-tag estimate">Estimasi</span><h3>Kebutuhan rumah tangga</h3><p>Dihitung menggunakan jumlah penduduk dan konsumsi per kapita.</p></div><div><span class="data-tag synthetic">Sintetis</span><h3>Model jaringan distribusi</h3><p>Pelaku, jalur, volume, kapasitas dan biaya dimodelkan; bukan catatan transaksi aktual.</p></div></div></section>
<section class="technology" id="teknologi"><div class="wrap tech-header" data-reveal><div><h2>Teknologi di balik PanganNusa.</h2><p>Antarmuka web, layanan analisis, dan basis data graf bekerja bersama untuk menjawab pertanyaan tentang jaringan pasok.</p></div></div>
 @php($languageItems = [
   ['https://cdn.simpleicons.org/php/777BB4','PHP','Laravel'],
   ['https://cdn.simpleicons.org/python/3776AB','Python','Flask'],
   ['https://cdn.simpleicons.org/typescript/3178C6','TypeScript','Antarmuka'],
   ['https://cdn.simpleicons.org/html5/E34F26','HTML5','Struktur halaman'],
   ['https://cdn.simpleicons.org/css/1572B6','CSS3','Presentasi visual'],
   ['https://cdn.simpleicons.org/neo4j/4581C3','Cypher','Kueri graf']
 ])
 @php($toolItems = [
   ['https://cdn.simpleicons.org/laravel/FF2D20','Laravel','Aplikasi web'],
   ['/logos/flask.svg','Flask','Layanan graf'],
   ['https://cdn.simpleicons.org/neo4j/4581C3','Neo4j','Knowledge Graph'],
   ['https://cdn.simpleicons.org/chartdotjs/FF6384','Chart.js','Grafik data'],
   ['/logos/cytoscapedotjs.svg','Cytoscape.js','Visualisasi jaringan'],
   ['https://cdn.simpleicons.org/vite/646CFF','Vite','Build frontend'],
   ['https://cdn.simpleicons.org/npm/CB3837','NPM','Package manager'],
   ['/logos/github.svg','GitHub','Version control']
 ])
 <div class="wrap tech-caption">Bahasa pemrograman & kueri</div><div class="marquee" aria-label="Bahasa pemrograman"><div class="marquee-track">@for($copy=0;$copy<2;$copy++)<div class="marquee-set" @if($copy) aria-hidden="true" @endif>@foreach($languageItems as $t)<div class="tech-item"><img class="tool-logo" src="{{ $t[0] }}" alt="{{ $t[1] }}"><div><strong>{{ $t[1] }}</strong><small>{{ $t[2] }}</small></div></div>@endforeach</div>@endfor</div></div>
 <div class="wrap tech-caption">Framework, library & tools</div><div class="marquee reverse" aria-label="Framework dan tools"><div class="marquee-track">@for($copy=0;$copy<2;$copy++)<div class="marquee-set" @if($copy) aria-hidden="true" @endif>@foreach($toolItems as $t)<div class="tech-item"><img class="tool-logo" src="{{ $t[0] }}" alt="{{ $t[1] }}"><div><strong>{{ $t[1] }}</strong><small>{{ $t[2] }}</small></div></div>@endforeach</div>@endfor</div></div>
</section>
<section class="wrap team-section" id="tim"><div class="team-heading" data-reveal><h2>Tim di balik PanganNusa.</h2><p class="typing-line" data-typing="Berfokus pada pemodelan pengetahuan dan analisis ketahanan pangan.">Berfokus pada pemodelan pengetahuan dan analisis ketahanan pangan.</p></div>
 <div class="team-grid">
 @foreach([
 ['Erica Triana Widyastuti','5025241069','Jaringan distribusi','erica','jaringan'],
 ['Nabila Shafa Rahayu','5025241150','Simulasi gangguan','nabila','simulasi'],
 ['Rahma Sakinah','5025241222','Alternatif pasokan','rahma','alternatif'],
 ['Nasyita Larasati Ertyananda','5025241201','Pasokan & harga','nasyita','harga']
 ] as $member)
 <article class="team-member" data-reveal><div class="team-portrait portrait-{{ $member[3] }}">@if(is_file(public_path('photos/team/'.$member[3].'.jpg')))<img src="{{ asset('photos/team/'.$member[3].'.jpg') }}" alt="{{ $member[0] }}" loading="lazy">@else<span aria-label="Foto belum tersedia">{{ strtoupper(substr($member[0],0,1).substr(explode(' ',$member[0])[1]??'',0,1)) }}</span>@endif</div><h3>{{ $member[0] }}</h3><p class="team-id">{{ $member[1] }}</p><p class="team-role">{{ $member[2] }}</p></article>
 @endforeach
 </div>
</section>
<section class="fluid-section" id="explore-end"><div class="flow-landscape" aria-hidden="true"></div><div class="wrap fluid-content"><h2>Telusuri jaringan.<br>Temukan pilihan pasokan.</h2><p>Lihat bagaimana perubahan pada satu sentra dapat memengaruhi wilayah lain.</p><a class="btn white" href="/analisis/simulasi">Coba simulasi <i class="ph ph-arrow-up-right"></i></a></div></section>
@endsection
