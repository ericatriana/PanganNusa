<!doctype html>
<html lang="id">
<head>
 <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
 <meta name="description" content="PanganNusa membantu memahami ketahanan pasokan cabai merah dan bawang merah di Jawa Timur melalui analisis jaringan dan simulasi gangguan.">
 <title>@yield('title','PanganNusa — Analisis ketahanan pangan')</title>
 @vite(['resources/css/app.css','resources/ts/app.ts'])
</head>
<body class="{{ request()->routeIs('home') ? 'is-home' : 'is-workspace' }}">
 <a class="skip" href="#main">Lewati ke konten</a>
 <header class="nav {{ request()->routeIs('home') ? 'nav-home' : '' }}">
  <a class="brand" href="/" aria-label="PanganNusa, beranda"><i class="ph-fill ph-plant" aria-hidden="true"></i>PanganNusa<span>.</span></a>
  <button class="mobile-menu" aria-label="Buka navigasi" aria-expanded="false"><i class="ph ph-list"></i></button>
  <nav class="nav-links" aria-label="Navigasi utama">
   @foreach(['dashboard'=>'Dashboard','jaringan'=>'Jaringan','simulasi'=>'Simulasi','alternatif'=>'Alternatif','harga'=>'Pasokan & harga'] as $slug=>$name)
    <a href="{{ route('analysis',$slug) }}" @if(request()->route('section')===$slug) aria-current="page" @endif>{{ $name }}</a>
   @endforeach
  </nav>
  <a class="nav-action" href="/#tim">Tentang kami <i class="ph ph-arrow-up-right"></i></a>
 </header>
 <main id="main">@yield('content')</main>
 <footer class="site-footer">
  <div class="wrap footer-grid">
   <div class="footer-intro"><a class="brand" href="/"><i class="ph-fill ph-plant" aria-hidden="true"></i>PanganNusa<span>.</span></a><p>Platform eksplorasi jaringan pasok cabai merah dan bawang merah di Jawa Timur, untuk mendukung evaluasi ketahanan pangan daerah.</p></div>
   <nav aria-label="Navigasi footer"><h2>Eksplorasi</h2><a href="/analisis/dashboard">Dashboard</a><a href="/analisis/jaringan">Jaringan distribusi</a><a href="/analisis/simulasi">Simulasi gangguan</a><a href="/analisis/alternatif">Alternatif pasokan</a><a href="/analisis/harga">Pasokan & harga</a></nav>
   <div><h2>Informasi</h2><a href="/#metodologi">Data & metodologi</a><a href="/#teknologi">Teknologi</a><a href="/#tim">Tim pengembang</a><a href="https://github.com/ericatriana/PanganNusa" target="_blank" rel="noopener noreferrer">Repositori <i class="ph ph-arrow-up-right"></i></a></div>
   <div><h2>Sumber data</h2><a href="https://jatim.bps.go.id/" target="_blank" rel="noopener noreferrer">BPS Jawa Timur <i class="ph ph-arrow-up-right"></i></a><a href="https://www.bi.go.id/hargapangan/" target="_blank" rel="noopener noreferrer">PIHPS Bank Indonesia <i class="ph ph-arrow-up-right"></i></a><p>Baseline 2025. Model distribusi sintetis, bukan data transaksi aktual.</p></div>
  </div>
  <div class="wrap footer-bottom"><span>© 2026 PanganNusa</span><span>Institut Teknologi Sepuluh Nopember · Rekayasa Sistem Berbasis Pengetahuan</span><a href="#main">Kembali ke atas <i class="ph ph-arrow-up"></i></a></div>
 </footer>
</body>
</html>
