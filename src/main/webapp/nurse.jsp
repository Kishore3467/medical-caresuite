<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta content="width=device-width, initial-scale=1.0" name="viewport" />
    <title>CareSuite – Healthcare Connected</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet" />
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
    <style>
        :root {
            --primary: #6A9D3F;
            --primary-hover: #588533;
            --primary-glow: rgba(106,157,63,0.35);
            --primary-light: rgba(106,157,63,0.12);
            --bg: #FFFFFF;
            --surface: #F3F8FC;
            --text: #111827;
            --gray-100: #F3F4F6;
            --gray-200: #E5E7EB;
            --gray-300: #D1D5DB;
            --gray-400: #9CA3AF;
            --gray-500: #6B7280;
            --gray-600: #4B5563;
            --gray-700: #374151;
            --gray-800: #1F2937;
            --gray-900: #111827;
            --nav-h: 72px;
        }

        /* ---- Reset ---- */
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        html { scroll-behavior: smooth; }
        body { font-family:'Inter',sans-serif; background:var(--bg); color:var(--text); line-height:1.6; overflow-x:hidden; }
        img { display:block; max-width:100%; }
        a { color:inherit; text-decoration:none; }

        /* ---- Keyframes ---- */
        @keyframes fadeUp   { from{opacity:0;transform:translateY(40px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeLeft { from{opacity:0;transform:translateX(-40px)} to{opacity:1;transform:translateX(0)} }
        @keyframes fadeRight{ from{opacity:0;transform:translateX(40px)}  to{opacity:1;transform:translateX(0)} }
        @keyframes float    { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-14px)} }
        @keyframes blobMorph{
            0%,100%{border-radius:60% 40% 30% 70%/60% 30% 70% 40%}
            50%    {border-radius:30% 60% 70% 40%/50% 60% 30% 60%}
        }
        @keyframes shimmer  { from{background-position:-200% 0} to{background-position:200% 0} }
        @keyframes spin     { to{transform:rotate(360deg)} }
        @keyframes slideDown{ from{opacity:0;transform:translateY(-12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes pulse    { 0%,100%{opacity:.6;transform:scale(.95)} 50%{opacity:1;transform:scale(1.05)} }
        @keyframes navLine  { from{width:0} to{width:100%} }
        @keyframes badgePop { from{opacity:0;transform:scale(.7) translateY(10px)} to{opacity:1;transform:scale(1) translateY(0)} }

        /* ---- Utility ---- */
        .wrap { max-width:1200px; margin:0 auto; padding:0 1.5rem; }
        @media(min-width:1024px){ .wrap{ padding:0 2rem; } }
        .sr-only { position:absolute; width:1px; height:1px; overflow:hidden; clip:rect(0,0,0,0); }

        /* ==============================
           NAVBAR
        ============================== */
        .navbar {
            position:sticky; top:0; z-index:100;
            height:var(--nav-h);
            background:rgba(255,255,255,0.88);
            backdrop-filter:blur(14px);
            border-bottom:1px solid var(--gray-100);
            transition:box-shadow .3s, background .3s;
        }
        .navbar.scrolled {
            box-shadow:0 4px 24px rgba(0,0,0,0.08);
            background:rgba(255,255,255,0.97);
        }
        .nav-inner { display:flex; align-items:center; justify-content:space-between; height:100%; }

        /* Logo */
        .logo { display:flex; align-items:center; gap:.75rem; transition:opacity .2s; }
        .logo:hover { opacity:.8; }
        .logo-icon {
            width:40px; height:40px; border-radius:12px;
            background:linear-gradient(135deg,var(--primary),#8ABF5C);
            display:flex; align-items:center; justify-content:center;
            color:#fff; box-shadow:0 4px 12px var(--primary-glow);
            transition:transform .3s cubic-bezier(.175,.885,.32,1.275),box-shadow .3s;
        }
        .logo:hover .logo-icon { transform:rotate(-8deg) scale(1.1); box-shadow:0 8px 20px var(--primary-glow); }
        .brand { font-size:1.2rem; font-weight:700; letter-spacing:-.02em; color:var(--gray-900); }

        /* Desktop nav links */
        .nav-links { display:none; align-items:center; gap:.25rem; }
        @media(min-width:768px){ .nav-links{ display:flex; } }
        .nav-link {
            padding:.5rem 1rem; font-size:.9rem; font-weight:500;
            color:var(--gray-500); border-radius:8px;
            transition:color .2s, background .2s;
            position:relative;
        }
        .nav-link::after {
            content:''; position:absolute; bottom:4px; left:50%; transform:translateX(-50%);
            height:2px; background:var(--primary); border-radius:2px;
            width:0; transition:width .3s ease;
        }
        .nav-link:hover { color:var(--primary); background:var(--primary-light); }
        .nav-link:hover::after { width:50%; }

        /* CTA button */
        .btn-primary {
            display:inline-flex; align-items:center; gap:.5rem;
            padding:.6rem 1.4rem; border-radius:100px; border:none; cursor:pointer;
            background:var(--primary); color:#fff;
            font-size:.9rem; font-weight:600;
            box-shadow:0 4px 14px var(--primary-glow);
            transition:background .25s, transform .25s cubic-bezier(.175,.885,.32,1.275), box-shadow .25s;
            position:relative; overflow:hidden;
        }
        .btn-primary::before {
            content:''; position:absolute; inset:0;
            background:linear-gradient(90deg, transparent, rgba(255,255,255,.25), transparent);
            transform:translateX(-100%);
            transition:transform .5s ease;
        }
        .btn-primary:hover { background:var(--primary-hover); transform:translateY(-2px); box-shadow:0 8px 24px var(--primary-glow); }
        .btn-primary:hover::before { transform:translateX(100%); }
        .btn-primary:active { transform:scale(.96); }

        .btn-outline {
            display:inline-flex; align-items:center; gap:.5rem;
            padding:.6rem 1.4rem; border-radius:100px;
            border:2px solid var(--primary); color:var(--primary);
            font-size:.9rem; font-weight:600; cursor:pointer; background:transparent;
            transition:all .25s;
        }
        .btn-outline:hover { background:var(--primary-light); transform:translateY(-2px); }

        /* Hamburger */
        .hamburger { display:flex; align-items:center; justify-content:center; width:40px; height:40px; border:1px solid var(--gray-200); border-radius:8px; background:none; cursor:pointer; color:var(--gray-500); transition:color .2s, background .2s; }
        .hamburger:hover { color:var(--primary); background:var(--primary-light); }
        @media(min-width:768px){ .hamburger{ display:none; } }

        /* ==============================
           HERO
        ============================== */
        .hero {
            position:relative; overflow:hidden;
            padding:6rem 0 0;
            background:linear-gradient(160deg, #f8fafc 0%, #edf4f8 100%);
            min-height:calc(100vh - var(--nav-h));
            display:flex; flex-direction:column;
        }

        /* Animated blobs */
        .blob {
            position:absolute; border-radius:50%;
            filter:blur(60px); pointer-events:none;
        }
        .blob-1 {
            width:500px; height:500px; top:-120px; right:-150px;
            background:radial-gradient(circle, rgba(139,191,92,.35) 0%, transparent 70%);
            animation:blobMorph 12s ease-in-out infinite;
        }
        .blob-2 {
            width:400px; height:400px; bottom:-80px; left:-100px;
            background:radial-gradient(circle, rgba(59,130,246,.2) 0%, transparent 70%);
            animation:blobMorph 16s ease-in-out infinite reverse;
        }
        .blob-3 {
            width:250px; height:250px; top:40%; left:40%;
            background:radial-gradient(circle, rgba(106,157,63,.15) 0%, transparent 70%);
            animation:pulse 8s ease-in-out infinite;
        }

        .hero-inner {
            display:grid; grid-template-columns:1fr;
            gap:3rem; align-items:center; position:relative; z-index:2;
        }
        @media(min-width:1024px){ .hero-inner{ grid-template-columns:1fr 1fr; gap:4rem; } }

        .hero-text { text-align:center; }
        @media(min-width:1024px){ .hero-text{ text-align:left; } }

        .hero-badge {
            display:inline-flex; align-items:center; gap:.5rem;
            padding:.35rem 1rem; border-radius:100px;
            background:var(--primary-light); color:var(--primary);
            font-size:.8rem; font-weight:600;
            margin-bottom:1.5rem;
            border:1px solid rgba(106,157,63,.2);
            opacity:0; animation:badgePop .6s ease .1s forwards;
        }
        .badge-dot { width:8px; height:8px; background:var(--primary); border-radius:50%; animation:pulse 2s infinite; }

        .hero-title {
            font-size:clamp(2rem,5vw,3.5rem);
            font-weight:800; letter-spacing:-.03em; line-height:1.1;
            color:var(--gray-900);
            opacity:0; animation:fadeUp .8s ease .2s forwards;
        }
        .hero-title .accent {
            background:linear-gradient(135deg,var(--primary),#3B7E1A);
            -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text;
        }

        .hero-sub {
            margin-top:1.25rem; font-size:1.1rem; color:var(--gray-500); line-height:1.8;
            max-width:30rem; margin-left:auto; margin-right:auto;
            opacity:0; animation:fadeUp .8s ease .35s forwards;
        }
        @media(min-width:1024px){ .hero-sub{ margin-left:0; } }

        .hero-ctas {
            margin-top:2.5rem; display:flex; gap:1rem; flex-wrap:wrap; justify-content:center;
            opacity:0; animation:fadeUp .8s ease .5s forwards;
        }
        @media(min-width:1024px){ .hero-ctas{ justify-content:flex-start; } }

        /* Stats strip */
        .stats-strip {
            margin-top:3rem; display:flex; gap:2rem; flex-wrap:wrap; justify-content:center;
            opacity:0; animation:fadeUp .8s ease .65s forwards;
        }
        @media(min-width:1024px){ .stats-strip{ justify-content:flex-start; } }
        .stat { text-align:center; }
        .stat-num { font-size:1.6rem; font-weight:800; color:var(--primary); display:block; }
        .stat-label { font-size:.78rem; color:var(--gray-400); font-weight:500; }
        .stat-divider { width:1px; background:var(--gray-200); align-self:stretch; }

        /* Hero image side */
        .hero-visual {
            position:relative; display:flex; justify-content:center; align-items:flex-end;
            padding-bottom:0;
            opacity:0; animation:fadeRight .9s ease .3s forwards;
        }

        .hero-img-wrap {
            position:relative; z-index:2;
        }
        .hero-img {
            width:100%; max-width:460px; border-radius:2rem;
            box-shadow:0 30px 80px rgba(0,0,0,0.12);
            animation:float 7s ease-in-out infinite;
        }

        /* Floating info cards on hero */
        .hcard {
            position:absolute; background:#fff; border-radius:1rem;
            box-shadow:0 12px 30px rgba(0,0,0,0.1);
            padding:.85rem 1.1rem;
            border:1px solid var(--gray-100);
            z-index:10;
            opacity:0; animation:badgePop .6s ease forwards;
        }
        .hcard-vitals { bottom:15%; left:-30px; animation-delay:.8s; min-width:160px; }
        .hcard-appt   { top:10%;  right:-20px; animation-delay:1s;   min-width:155px; }

        .hcard-title { font-size:.7rem; font-weight:700; color:var(--gray-400); text-transform:uppercase; letter-spacing:.05em; margin-bottom:.4rem; }
        .hcard-row   { display:flex; align-items:center; gap:.5rem; font-size:.82rem; color:var(--gray-700); font-weight:600; }
        .hcard-dot   { width:8px; height:8px; border-radius:50%; }
        .dot-green   { background:#22C55E; }
        .dot-yellow  { background:#F59E0B; }
        .dot-blue    { background:#3B82F6; }
        .hcard-val   { font-size:1.1rem; font-weight:800; color:var(--gray-900); }

        /* ==============================
           SECTION COMMON
        ============================== */
        .section { padding:6rem 0; }
        .section-alt { background:var(--surface); }

        .section-tag {
            display:inline-block; padding:.25rem .85rem; border-radius:100px;
            background:var(--primary-light); color:var(--primary);
            font-size:.78rem; font-weight:700; letter-spacing:.04em; text-transform:uppercase;
            margin-bottom:1rem;
        }
        .section-title {
            font-size:clamp(1.6rem,3.5vw,2.5rem); font-weight:800;
            letter-spacing:-.02em; color:var(--gray-900); line-height:1.2;
            margin-bottom:1rem;
        }
        .section-sub { font-size:1rem; color:var(--gray-500); max-width:520px; line-height:1.75; }

        /* Reveal classes (JS-controlled) */
        .reveal { opacity:0; transform:translateY(30px); transition:opacity .7s ease, transform .7s ease; }
        .reveal.left  { transform:translateX(-30px); }
        .reveal.right { transform:translateX(30px); }
        .reveal.visible { opacity:1 !important; transform:none !important; }

        /* ==============================
           FEATURE CARDS
        ============================== */
        .features-grid {
            display:grid; grid-template-columns:1fr; gap:1.75rem;
            margin-top:3.5rem;
        }
        @media(min-width:640px)  { .features-grid{ grid-template-columns:repeat(2,1fr); } }
        @media(min-width:1024px) { .features-grid{ grid-template-columns:repeat(3,1fr); } }

        .fcard {
            background:#fff; border-radius:1.25rem;
            border:1px solid var(--gray-100);
            padding:2rem;
            box-shadow:0 2px 8px rgba(0,0,0,0.04);
            transition:transform .35s cubic-bezier(.175,.885,.32,1.275), box-shadow .35s, border-color .35s;
            cursor:default; position:relative; overflow:hidden;
        }
        .fcard::before {
            content:''; position:absolute; inset:0;
            background:linear-gradient(135deg, var(--primary-light) 0%, transparent 60%);
            opacity:0; transition:opacity .35s;
        }
        .fcard:hover { transform:translateY(-8px); box-shadow:0 20px 40px rgba(106,157,63,.12); border-color:rgba(106,157,63,.25); }
        .fcard:hover::before { opacity:1; }

        .fcard-icon {
            width:52px; height:52px; border-radius:14px;
            background:var(--primary-light);
            display:flex; align-items:center; justify-content:center;
            color:var(--primary); margin-bottom:1.25rem;
            transition:transform .3s, background .3s;
        }
        .fcard:hover .fcard-icon { transform:scale(1.1) rotate(-6deg); background:var(--primary); color:#fff; }
        .fcard-title { font-size:1.05rem; font-weight:700; color:var(--gray-900); margin-bottom:.5rem; }
        .fcard-desc  { font-size:.875rem; color:var(--gray-500); line-height:1.65; }

        /* ==============================
           SPLIT SECTIONS
        ============================== */
        .split {
            display:grid; grid-template-columns:1fr;
            gap:4rem; align-items:center;
        }
        @media(min-width:1024px){ .split{ grid-template-columns:1fr 1fr; gap:5rem; } }
        .split.reverse > *:first-child { order:2; }
        .split.reverse > *:last-child  { order:1; }
        @media(min-width:1024px){
            .split.reverse > *:first-child { order:2; }
            .split.reverse > *:last-child  { order:1; }
        }

        .split-visual { position:relative; }
        .split-img {
            width:100%; border-radius:1.5rem;
            box-shadow:0 24px 60px rgba(0,0,0,0.1);
            animation:float 8s ease-in-out infinite;
        }

        /* Floating info overlay on split */
        .split-badge {
            position:absolute; background:#fff; border-radius:1rem;
            box-shadow:0 12px 28px rgba(0,0,0,0.1);
            padding:.9rem 1.1rem; z-index:10;
            border:1px solid var(--gray-100);
            min-width:180px;
        }
        .split-badge.bottom-left { bottom:-20px; left:-20px; animation:badgePop .6s ease .5s both, float 5s 1s ease-in-out infinite; }
        .split-badge.top-right   { top:-10px; right:-10px;   animation:badgePop .6s ease .7s both, float 5s 1.5s ease-in-out infinite; }

        .sb-label { font-size:.68rem; font-weight:700; color:var(--gray-400); text-transform:uppercase; letter-spacing:.05em; margin-bottom:.45rem; }
        .sb-row   { display:flex; align-items:center; gap:.5rem; }
        .sb-text  { font-size:.85rem; font-weight:600; color:var(--gray-800); }

        /* ==============================
           TRUSTED BY
        ============================== */
        .trusted { padding:4rem 0; border-top:1px solid var(--gray-100); border-bottom:1px solid var(--gray-100); }
        .trusted-label { text-align:center; font-size:.78rem; font-weight:700; text-transform:uppercase; letter-spacing:.08em; color:var(--gray-400); margin-bottom:2rem; }
        .logo-row { display:flex; flex-wrap:wrap; justify-content:center; align-items:center; gap:3rem; }
        .logo-item { font-weight:700; color:var(--gray-400); font-size:1rem; letter-spacing:-.01em; transition:color .3s; cursor:default; }
        .logo-item:hover { color:var(--primary); }

        /* ==============================
           FOOTER
        ============================== */
        .footer { background:var(--gray-900); color:#fff; padding:5rem 0 2rem; }
        .footer-grid {
            display:grid; grid-template-columns:1fr;
            gap:3rem; padding-bottom:3rem;
            border-bottom:1px solid var(--gray-700);
        }
        @media(min-width:768px)  { .footer-grid{ grid-template-columns:repeat(2,1fr); } }
        @media(min-width:1024px) { .footer-grid{ grid-template-columns:2fr 1fr 1fr 1fr; } }

        .footer-brand-icon {
            width:44px; height:44px; border-radius:12px;
            background:linear-gradient(135deg,var(--primary),#8ABF5C);
            display:flex; align-items:center; justify-content:center;
            color:#fff; margin-bottom:1rem;
        }
        .footer-brand-name { font-size:1.2rem; font-weight:700; margin-bottom:.75rem; }
        .footer-brand-desc { font-size:.875rem; color:var(--gray-400); line-height:1.7; max-width:22rem; margin-bottom:1.5rem; }
        .socials { display:flex; gap:.75rem; }
        .social-btn {
            width:36px; height:36px; border-radius:50%; background:var(--gray-700);
            display:flex; align-items:center; justify-content:center;
            color:var(--gray-300); font-size:.8rem;
            transition:background .25s, color .25s, transform .25s;
        }
        .social-btn:hover { background:var(--primary); color:#fff; transform:translateY(-3px); }

        .footer-col h4 { font-size:.78rem; font-weight:700; text-transform:uppercase; letter-spacing:.06em; color:var(--gray-300); margin-bottom:1.25rem; }
        .footer-col ul { list-style:none; display:flex; flex-direction:column; gap:.75rem; }
        .footer-col a { font-size:.875rem; color:var(--gray-400); transition:color .2s; }
        .footer-col a:hover { color:var(--primary); }

        .footer-bottom {
            padding-top:2rem; display:flex; flex-wrap:wrap; gap:1rem;
            justify-content:space-between; align-items:center;
        }
        .footer-copy { font-size:.8rem; color:var(--gray-500); }
        .footer-legal { display:flex; gap:1.5rem; }
        .footer-legal a { font-size:.8rem; color:var(--gray-500); transition:color .2s; }
        .footer-legal a:hover { color:#fff; }
    </style>
</head>
<body>

<!-- ======================== NAVBAR ======================== -->
<nav class="navbar" id="navbar">
    <div class="wrap nav-inner">
        <a href="#" class="logo">
            <div class="logo-icon">
                <span class="material-icons-outlined" style="font-size:1.25rem">local_hospital</span>
            </div>
            <span class="brand">CareSuite</span>
        </a>

        <a href="NurseDashboard.jsp" class="btn-primary" id="dashBtn">
            <span class="material-icons-outlined" style="font-size:1rem">dashboard</span>
            My Dashboard
        </a>
    </div>
</nav>

<!-- ======================== HERO ======================== -->
<section class="hero" id="home">
    <div class="blob blob-1"></div>
    <div class="blob blob-2"></div>
    <div class="blob blob-3"></div>

    <div class="wrap hero-inner">
        <!-- Left / Text -->
        <div class="hero-text">
            <div class="hero-badge">
                <span class="badge-dot"></span>
                Live Care Coordination
            </div>
            <h1 class="hero-title">
                Appointments Prepare<br>
                <span class="accent">Every Step of Care</span>
            </h1>
            <p class="hero-sub">
                From scheduling onward, nurses know what to prepare, record, and assist with. Appointments become a clear, calm care flow — nothing rushed, nothing missed.
            </p>
            <div class="hero-ctas">
                <a href="NurseDashboard.jsp" class="btn-primary">
                    <span class="material-icons-outlined" style="font-size:1rem">play_arrow</span>
                    Get Started
                </a>
                <a href="#features" class="btn-outline">Learn More</a>
            </div>
            <div class="stats-strip">
                <div class="stat">
                    <span class="stat-num" data-count="500">0</span>
                    <span class="stat-label">Patients/day</span>
                </div>
                <div class="stat-divider"></div>
                <div class="stat">
                    <span class="stat-num" data-count="98">0</span>
                    <span class="stat-label">% Accuracy</span>
                </div>
                <div class="stat-divider"></div>
                <div class="stat">
                    <span class="stat-num" data-count="40">0</span>
                    <span class="stat-label">Hospitals</span>
                </div>
            </div>
        </div>

        <!-- Right / Visual -->
        <div class="hero-visual">
            <div class="hero-img-wrap">
                <img src="uploads/nurse1.png"
                     onerror="this.src='https://placehold.co/460x520/edf4f8/6A9D3F?text=CareSuite+Nurse&font=Inter'"
                     alt="Nurse at care station" class="hero-img" />

                <!-- Floating cards -->
                <div class="hcard hcard-vitals">
                    <div class="hcard-title">Patient Vitals</div>
                    <div class="hcard-row"><span class="hcard-dot dot-green"></span> BP: <span class="hcard-val">120/80</span></div>
                    <div class="hcard-row" style="margin-top:.3rem"><span class="hcard-dot dot-blue"></span> HR: <span class="hcard-val">72 bpm</span></div>
                </div>
                <div class="hcard hcard-appt">
                    <div class="hcard-title">Next Appointment</div>
                    <div class="hcard-row"><span class="hcard-dot dot-yellow"></span> Emma Roberts</div>
                    <div class="hcard-row" style="margin-top:.25rem;font-size:.78rem;color:var(--gray-400)">10:30 AM · Dr. Johnson</div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- ======================== TRUSTED BY ======================== -->
<section class="trusted" id="trusted">
    <div class="wrap">
        <p class="trusted-label">Trusted by leading healthcare organisations</p>
        <div class="logo-row">
            <span class="logo-item">MedCity Health</span>
            <span class="logo-item">NovaCare</span>
            <span class="logo-item">HealthAxis</span>
            <span class="logo-item">Wellspring Clinics</span>
            <span class="logo-item">PulseNet</span>
        </div>
    </div>
</section>

<!-- ======================== FEATURES ======================== -->
<section class="section" id="features">
    <div class="wrap">
        <div style="text-align:center" class="reveal">
            <span class="section-tag">Features</span>
            <h2 class="section-title">Everything You Need to Stay One Step Ahead</h2>
            <p class="section-sub" style="margin:0 auto">Purpose-built tools that guide nurses through every phase of a patient visit — before, during, and after.</p>
        </div>

        <div class="features-grid">
            <div class="fcard reveal" style="transition-delay:.1s">
                <div class="fcard-icon"><span class="material-icons-outlined" style="font-size:1.5rem">assignment_ind</span></div>
                <h3 class="fcard-title">Prepare Patient</h3>
                <p class="fcard-desc">Check appointment details, confirm patient arrival, and record vitals before the doctor sees them.</p>
            </div>
            <div class="fcard reveal" style="transition-delay:.2s">
                <div class="fcard-icon"><span class="material-icons-outlined" style="font-size:1.5rem">article</span></div>
                <h3 class="fcard-title">Update Records</h3>
                <p class="fcard-desc">Log vitals, symptoms, and notes so the physician has complete clinical context before entering the room.</p>
            </div>
            <div class="fcard reveal" style="transition-delay:.3s">
                <div class="fcard-icon"><span class="material-icons-outlined" style="font-size:1.5rem">medical_services</span></div>
                <h3 class="fcard-title">Assist Doctor</h3>
                <p class="fcard-desc">Support consultations in real time — attach reports, flag concerns, and complete post-visit care tasks.</p>
            </div>
            <div class="fcard reveal" style="transition-delay:.4s">
                <div class="fcard-icon"><span class="material-icons-outlined" style="font-size:1.5rem">notifications_active</span></div>
                <h3 class="fcard-title">Smart Alerts</h3>
                <p class="fcard-desc">Receive instant notifications when a patient arrives, vitals drift out of range, or a task is overdue.</p>
            </div>
            <div class="fcard reveal" style="transition-delay:.5s">
                <div class="fcard-icon"><span class="material-icons-outlined" style="font-size:1.5rem">schedule</span></div>
                <h3 class="fcard-title">Schedule View</h3>
                <p class="fcard-desc">See your full shift lineup at a glance — timeslots, patients, and assigned doctors all in one view.</p>
            </div>
            <div class="fcard reveal" style="transition-delay:.6s">
                <div class="fcard-icon"><span class="material-icons-outlined" style="font-size:1.5rem">analytics</span></div>
                <h3 class="fcard-title">Care Analytics</h3>
                <p class="fcard-desc">Track patient flow efficiency, wait times, and vital trends with clarity that supports better decisions.</p>
            </div>
        </div>
    </div>
</section>

<!-- ======================== SPLIT 1 — Preparation ======================== -->
<section class="section section-alt" id="workflow">
    <div class="wrap split reveal left">
        <div class="split-visual">
            <img src="uploads/nurse1.png"
                 onerror="this.src='https://placehold.co/520x420/dff0d8/6A9D3F?text=Preparation+View&font=Inter'"
                 alt="Care preparation" class="split-img" />

            <div class="split-badge bottom-left">
                <div class="sb-label">Preparation Active</div>
                <div class="sb-row">
                    <span class="hcard-dot dot-green"></span>
                    <span class="sb-text">Vitals recorded ✓</span>
                </div>
                <div class="sb-row" style="margin-top:.35rem">
                    <span class="hcard-dot dot-yellow"></span>
                    <span class="sb-text">Equipment ready</span>
                </div>
            </div>
        </div>

        <div class="reveal right" style="transition-delay:.15s">
            <span class="section-tag">Care Preparation</span>
            <h2 class="section-title">Care Preparation, Made Clear</h2>
            <p class="section-sub">Every appointment tells you exactly what needs doing before the patient is seen. Vitals, equipment readiness, allergy flags — all surfaced automatically, no verbal handoffs needed.</p>
            <div style="margin-top:2rem">
                <a href="NurseDashboard.jsp" class="btn-primary">
                    Start Preparing <span class="material-icons-outlined" style="font-size:1rem">arrow_forward</span>
                </a>
            </div>
        </div>
    </div>
</section>

<!-- ======================== SPLIT 2 — Assistance ======================== -->
<section class="section" id="assist">
    <div class="wrap split reverse reveal right">
        <div>
            <span class="section-tag">Clinical Assistance</span>
            <h2 class="section-title">Seamless Clinical Assistance</h2>
            <p class="section-sub">During consultations nurses can update vitals, attach reports, and assist doctors in real time — all linked to the active appointment. Information flows smoothly without breaking focus.</p>
            <div style="margin-top:2rem">
                <a href="NurseDashboard.jsp" class="btn-primary">
                    Assist Now <span class="material-icons-outlined" style="font-size:1rem">arrow_forward</span>
                </a>
            </div>
        </div>

        <div class="split-visual reveal left" style="transition-delay:.15s">
            <img src="uploads/nurse2.png"
                 onerror="this.src='https://placehold.co/520x420/e8f4fd/3B82F6?text=Assistance+View&font=Inter'"
                 alt="Doctor assisting patient" class="split-img" />

            <div class="split-badge top-right">
                <div class="sb-label">Active Appointment</div>
                <div class="sb-row">
                    <span class="hcard-dot dot-green"></span>
                    <span class="sb-text">Emma Roberts</span>
                </div>
                <div style="font-size:.75rem;color:var(--gray-400);margin-top:.25rem">10:30 AM · Dr. Johnson</div>
            </div>
        </div>
    </div>
</section>



<script>
/* ---- Navbar scroll shadow ---- */
const navbar = document.getElementById('navbar');
window.addEventListener('scroll', () => {
    navbar.classList.toggle('scrolled', window.scrollY > 20);
}, { passive:true });

/* ---- Scroll-reveal (IntersectionObserver) ---- */
const revealEls = document.querySelectorAll('.reveal');
const observer = new IntersectionObserver((entries) => {
    entries.forEach(e => {
        if (e.isIntersecting) {
            e.target.classList.add('visible');
            observer.unobserve(e.target);
        }
    });
}, { threshold: 0.12 });
revealEls.forEach(el => observer.observe(el));

/* ---- Animated stat counters ---- */
function animateCount(el, target, duration=2000) {
    let start = 0; const step = 16;
    const increment = target / (duration / step);
    const timer = setInterval(() => {
        start += increment;
        if (start >= target) { start = target; clearInterval(timer); }
        el.textContent = Math.floor(start) + (el.dataset.count == 98 ? '%' : '+');
    }, step);
}
const statsObs = new IntersectionObserver((entries) => {
    entries.forEach(e => {
        if (e.isIntersecting) {
            document.querySelectorAll('[data-count]').forEach(el => {
                animateCount(el, parseInt(el.dataset.count));
            });
            statsObs.disconnect();
        }
    });
}, { threshold: 0.5 });
const statsEl = document.querySelector('.stats-strip');
if (statsEl) statsObs.observe(statsEl);

/* ---- Feature card tilt effect ---- */
document.querySelectorAll('.fcard').forEach(card => {
    card.addEventListener('mousemove', e => {
        const r = card.getBoundingClientRect();
        const x = (e.clientX - r.left) / r.width  - 0.5;
        const y = (e.clientY - r.top)  / r.height - 0.5;
        card.style.transform = `translateY(-8px) perspective(600px) rotateY(${x*8}deg) rotateX(${-y*8}deg)`;
    });
    card.addEventListener('mouseleave', () => {
        card.style.transform = '';
    });
});

/* ---- Smooth anchor scrolling ---- */
document.querySelectorAll('a[href^="#"]').forEach(a => {
    a.addEventListener('click', e => {
        const target = document.querySelector(a.getAttribute('href'));
        if (target) { e.preventDefault(); target.scrollIntoView({ behavior:'smooth' }); }
    });
});

console.log('CareSuite loaded ✓');
</script>
</body>
</html>
