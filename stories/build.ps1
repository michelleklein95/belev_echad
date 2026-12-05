# Builds the stories pages from stories\stories.json:
#   stories.html            -> the gallery   (https://blev-echad.netlify.app/stories)
#   stories\<slug>.html     -> one page per story (https://blev-echad.netlify.app/stories/<slug>)
# Run from anywhere:  powershell -ExecutionPolicy Bypass -File stories\build.ps1
# NOTE: this file contains Hebrew, so it must stay saved as UTF-8 *with BOM* (Windows PowerShell 5.1 needs it).

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$data = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'stories.json') | ConvertFrom-Json
$base = $data.baseUrl.TrimEnd('/')
$utf8 = New-Object System.Text.UTF8Encoding $false

function HtmlEnc([string]$s) { if ($null -eq $s) { return '' }; $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;') }

function Get-Size([string]$file) {
  $img = [System.Drawing.Image]::FromFile((Join-Path $root "assets\stories\$file"))
  $size = @($img.Width, $img.Height); $img.Dispose(); return $size
}

$newWin = '<span class="visually-hidden"> (נפתח בחלון חדש)</span>'
$waLink = 'https://wa.me/972503478599?text=%D7%94%D7%99%D7%99%2C%20%D7%90%D7%A0%D7%99%20%D7%A4%D7%95%D7%A0%D7%94%20%D7%91%D7%A0%D7%95%D7%92%D7%A2%20%D7%9C%D7%99%D7%A8%D7%99%D7%93%20%D7%94%D7%AA%D7%A2%D7%A1%D7%95%D7%A7%D7%94%20%D7%95%D7%94%D7%9C%D7%99%D7%9E%D7%95%D7%93%D7%99%D7%9D%20%D7%A9%D7%9C%20%D7%91%D7%9C%D7%91%20%D7%90%D7%97%D7%93'
$arrow = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><path d="M15 6l-6 6 6 6"/></svg>'
$backArrow = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><path d="M9 6l6 6-6 6"/></svg>'

function Head([string]$title, [string]$desc, [string]$url, [string]$image, [string]$prefix) {
@"
<!doctype html>
<html lang="he" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$(HtmlEnc $title)</title>
  <meta name="description" content="$(HtmlEnc $desc)">
  <link rel="canonical" href="$url">
  <meta property="og:type" content="article">
  <meta property="og:locale" content="he_IL">
  <meta property="og:title" content="$(HtmlEnc $title)">
  <meta property="og:description" content="$(HtmlEnc $desc)">
  <meta property="og:url" content="$url">
  <meta property="og:image" content="$image">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Rubik:wght@400;500;700;800;900&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${prefix}styles.css">
</head>
<body>
  <a class="skip-link" href="#main">דלג לתוכן הראשי</a>
"@
}

function Topbar([string]$prefix, [string]$backHref, [string]$backText) {
@"

  <header class="topbar">
    <div class="container">
      <a class="logo" href="${prefix}index.html">
        <img src="${prefix}assets/logo.png" alt="בלב אחד – belev echad, לדף היריד" width="194" height="76">
      </a>
      <a class="back-link" href="$backHref">$backArrow $backText</a>
    </div>
  </header>
"@
}

function Closing([string]$prefix) {
@"

    <section class="closing">
      <div class="container">
        <h2>יריד תעסוקה ולימודים לחברי ״בלב אחד״</h2>
        <p>24.12.2026 | אולם קסאנאדו, פתח תקווה</p>
        <p class="closing-cta"><a class="btn btn-primary" href="${prefix}index.html">לפרטים והרשמה ליריד $arrow</a></p>
      </div>
      <svg class="wave" viewBox="0 0 1440 140" preserveAspectRatio="none" aria-hidden="true" focusable="false">
        <path d="M0 60 C 260 10, 520 10, 760 50 S 1220 110, 1440 40 V140 H0 Z" fill="#c5e2fb"/>
        <path d="M0 90 C 300 40, 560 50, 820 80 S 1240 120, 1440 70 V140 H0 Z" fill="#2f8fe6" opacity=".55"/>
        <path d="M0 110 C 320 80, 620 90, 880 108 S 1260 126, 1440 96 V140 H0 Z" fill="#14224b"/>
        <path d="M0 126 C 360 104, 700 118, 960 124 S 1300 120, 1440 112 V140 H0 Z" fill="#f9c623"/>
      </svg>
    </section>
  </main>

  <footer class="site-footer">
    <div class="footer-links">
      <a href="$waLink" target="_blank" rel="noopener">שאלות? כתבו לנו בוואטסאפ$newWin</a>
    </div>
    <p>בהפקת מיכל קלינבוים, עודד כהן ונירית שוקר כחלק מפרויקט גמר בקורס הפקת אירועים בהנחייתו של אודי שחר, מכללת רמת גן.</p>
  </footer>
"@
}

function Card($s, [string]$href, [string]$prefix, [string]$tag) {
  $size = Get-Size $s.photo.file
@"
          <li>
            <a class="story-card" href="$href">
              <span class="story-card-photo"><img src="${prefix}assets/stories/$($s.photo.file)" alt="" width="$($size[0])" height="$($size[1])" loading="lazy" style="object-position: $($s.photo.position)"></span>
              <span class="story-card-body">
                <$tag class="story-card-name">$(HtmlEnc $s.name)</$tag>
                <span class="story-card-role">$(HtmlEnc $s.short)</span>
                <span class="story-card-quote">״$(HtmlEnc $s.quote)״</span>
                <span class="btn btn-dark story-card-btn">לסיפור המלא $arrow</span>
              </span>
            </a>
          </li>
"@
}

$stories = @($data.stories)

# ---------- Gallery ----------
$cards = ($stories | ForEach-Object { Card $_ "stories/$($_.slug).html" '' 'h2' }) -join "`n"
$galleryDesc = 'חברי עמותת בלב אחד משתפים בדרך שעברו, במה שעוזר להם להמשיך, ובמסר שלהם למי שנמצא בתחילת הדרך.'
$gallery = (Head 'סיפורים שנותנים כוח | בלב אחד' $galleryDesc "$base/stories" "$base/assets/stories/$($stories[0].photo.file)" '') +
  (Topbar '' 'index.html' 'לדף היריד') + @"

  <main id="main" tabindex="-1">
    <div class="container page-head stories-head">
      <span class="eyebrow">קיר ההשראה | יריד תעסוקה ולימודים 24.12.2026</span>
      <h1>סיפורים שנותנים כוח</h1>
      <p>חברי עמותת ״בלב אחד״ משתפים בדרך שעברו, במה שעוזר להם להמשיך, ובמסר שלהם למי שנמצא בתחילת הדרך.</p>
    </div>

    <section class="section stories-gallery" aria-label="כל הסיפורים">
      <div class="container">
        <ul class="story-cards">
$cards
        </ul>
      </div>
    </section>
"@ + (Closing '') + @"

</body>
</html>
"@
[IO.File]::WriteAllText((Join-Path $root 'stories.html'), $gallery, $utf8)
"stories.html"

# ---------- One page per story ----------
foreach ($s in $stories) {
  $url = "$base/stories/$($s.slug)"
  $size = Get-Size $s.photo.file

  $body = ($s.body | ForEach-Object {
    $out = ''
    if ($_.h) { $out += "          <h2 class=`"story-q`">$(HtmlEnc $_.h)</h2>`n" }
    $out + "          <p>$(HtmlEnc $_.p)</p>"
  }) -join "`n"

  $extra = ''
  if ($s.extraPhoto) {
    $es = Get-Size $s.extraPhoto.file
    $extra = "`n          <figure class=`"story-figure`"><img src=`"../assets/stories/$($s.extraPhoto.file)`" alt=`"$(HtmlEnc $s.extraPhoto.alt)`" width=`"$($es[0])`" height=`"$($es[1])`" loading=`"lazy`"></figure>"
  }

  $others = ($stories | Where-Object { $_.slug -ne $s.slug } | ForEach-Object { Card $_ "$($_.slug).html" '../' 'h3' }) -join "`n"

  $page = (Head "$($s.name) | סיפור שנותן כוח – בלב אחד" "״$($s.quote)״ – $($s.name). $($s.short)." $url "$base/assets/stories/$($s.photo.file)" '../') +
    (Topbar '../' '../stories.html' 'לכל הסיפורים') + @"

  <main id="main" tabindex="-1">
    <article class="story">
      <div class="container story-hero">
        <div class="story-photo">
          <img src="../assets/stories/$($s.photo.file)" alt="$(HtmlEnc $s.name)" width="$($size[0])" height="$($size[1])" style="object-position: $($s.photo.position)">
        </div>
        <div class="story-intro">
          <span class="eyebrow">סיפור שנותן כוח</span>
          <h1>$(HtmlEnc $s.name)</h1>
          <p class="story-bio">$(HtmlEnc $s.bio)</p>
          <p class="story-stat"><span class="stat-value" dir="auto">$(HtmlEnc $s.stat.value)</span> <span class="stat-label">$(HtmlEnc $s.stat.label)</span></p>
        </div>
      </div>

      <div class="container">
        <div class="story-body">
          <blockquote class="story-quote"><p>״$(HtmlEnc $s.quote)״</p></blockquote>
$body$extra
          <aside class="story-message" aria-labelledby="message-title">
            <h2 id="message-title">המסר שלי למי שבתחילת הדרך</h2>
            <p>$(HtmlEnc $s.message)</p>
          </aside>

          <div class="story-actions">
            <button type="button" class="btn btn-primary" id="shareBtn" data-url="$url" data-title="$(HtmlEnc $s.name) | סיפור שנותן כוח">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><path d="M8.6 13.5l6.8 4M15.4 6.5l-6.8 4"/></svg>
              שיתוף הסיפור
            </button>
            <a class="btn btn-ghost" href="../stories.html">לכל הסיפורים</a>
          </div>
          <p class="share-status" id="shareStatus" role="status"></p>
        </div>
      </div>
    </article>

    <section class="section more-stories" aria-labelledby="more-title">
      <div class="container">
        <h2 class="section-title" id="more-title">סיפורים נוספים</h2>
        <ul class="story-cards">
$others
        </ul>
      </div>
    </section>
"@ + (Closing '../') + @"

  <script src="../story.js"></script>
</body>
</html>
"@
  [IO.File]::WriteAllText((Join-Path $root "stories\$($s.slug).html"), $page, $utf8)
  "stories\$($s.slug).html"
}
