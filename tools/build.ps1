# Builds the static archive site from src\ into site\.
#
#   .\tools\build.ps1                     local build, links start at /
#   .\tools\build.ps1 -BasePath /unitwin2022   for a GitHub project page
#   .\tools\build.ps1 -SiteUrl https://unitwin2022.turistica.si -Strict
#                                         also writes sitemap.xml and robots.txt
#
# Runs on Windows PowerShell 5.1 and on PowerShell 7 (GitHub Actions, Linux).
# This file must stay ASCII: PowerShell 5.1 reads a .ps1 without BOM as ANSI.
#
# Input
#   src\layout.html     page template with {{PLACEHOLDERS}}
#   src\site.json       menu, UI strings, redirects
#   src\pages\<lang>\...\index.html   page bodies; first thing in the file is a
#                       metadata comment:
#                         <!--
#                         title: Page title
#                         key: about/network      (same key in both languages)
#                         parent: news            (optional, for pages not in the menu)
#                         layout: home            (optional; home = no title banner,
#                                                  section = adds tiles to the child pages)
#                         description: ...        (optional)
#                         banner: /assets/img/x.jpg  (optional, own title banner image)
#                         -->
#   src\assets\         copied as is to site\assets\
#
# All internal links in pages are written root-absolute (/en/about/). The build
# prefixes them with -BasePath, so the same source works on a project page and
# later on the custom domain.

param(
  [string]$BasePath = '',
  # -SiteUrl: full public URL of the site (with base path); enables sitemap.xml
  [string]$SiteUrl = '',
  # -Draft: show menu items whose pages do not exist yet (greyed out), for review
  [switch]$Draft,
  # -Strict: links to pages that are not built yet also fail the build
  [switch]$Strict
)

$ErrorActionPreference = 'Stop'
$BasePath = $BasePath.TrimEnd('/')
$root  = Split-Path $PSScriptRoot -Parent
$src   = Join-Path $root 'src'
$out   = Join-Path $root 'site'
$utf8  = New-Object System.Text.UTF8Encoding($false)

function Read-Text([string]$path) { [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8) }
function Write-Text([string]$path, [string]$text) {
  $dir = Split-Path $path -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  [System.IO.File]::WriteAllText($path, $text, $utf8)
}
function Enc([string]$s) { [System.Net.WebUtility]::HtmlEncode($s) }

# --- clean output, copy assets -------------------------------------------------
if (Test-Path $out) { Remove-Item $out -Recurse -Force -Confirm:$false }
New-Item -ItemType Directory -Force -Path $out | Out-Null
Copy-Item (Join-Path $src 'assets') (Join-Path $out 'assets') -Recurse
Write-Text (Join-Path $out '.nojekyll') ''
$static = Join-Path $src 'static'
if (Test-Path $static) { Get-ChildItem $static -Force | Copy-Item -Destination $out -Recurse -Force }

$cfg    = (Read-Text (Join-Path $src 'site.json')) | ConvertFrom-Json
$layout = Read-Text (Join-Path $src 'layout.html')
$langs  = @('si', 'en')

# --- read pages ------------------------------------------------------------------
$pagesDir = Join-Path $src 'pages'
$pages = @()
foreach ($f in Get-ChildItem $pagesDir -Recurse -File -Filter '*.html') {
  $rel = $f.FullName.Substring($pagesDir.Length).TrimStart('\', '/') -replace '\\', '/'
  if ($rel -notmatch '(^|/)index\.html$') { throw "Page files must be named index.html: $rel" }
  $url = '/' + ($rel -replace 'index\.html$', '')
  $lang = $rel.Split('/')[0]
  if ($langs -notcontains $lang) { throw "Unknown language folder in $rel" }

  $text = Read-Text $f.FullName
  $m = [regex]::Match($text, '^\s*<!--(?<meta>.*?)-->', 'Singleline')
  if (-not $m.Success) { throw "Missing metadata comment in $rel" }
  $meta = @{}
  foreach ($line in $m.Groups['meta'].Value -split "`n") {
    $kv = [regex]::Match($line, '^\s*([a-z]+)\s*:\s*(.*?)\s*$')
    if ($kv.Success) { $meta[$kv.Groups[1].Value] = $kv.Groups[2].Value }
  }
  if (-not $meta['title']) { throw "Missing title in $rel" }

  $pages += [pscustomobject]@{
    Url = $url; Lang = $lang; File = $rel
    Title = $meta['title']; Key = $meta['key']; Parent = $meta['parent']
    Layout = $(if ($meta['layout']) { $meta['layout'] } else { 'page' })
    Description = $meta['description']; Banner = $meta['banner']
    Body = $text.Substring($m.Index + $m.Length).Trim()
  }
}

$byUrl = @{}; $byKey = @{}
foreach ($p in $pages) {
  $byUrl[$p.Url] = $p
  if ($p.Key) {
    $k = "$($p.Lang)|$($p.Key)"
    if ($byKey.ContainsKey($k)) { throw "Duplicate key '$($p.Key)' in language $($p.Lang)" }
    $byKey[$k] = $p
  }
}

# --- menu helpers --------------------------------------------------------------------
function Get-Trail([string]$key) {
  # returns the menu nodes from the top level down to the node with this key
  foreach ($top in $cfg.nav) {
    if ($top.key -eq $key) { return , @($top) }
    foreach ($ch in @($top.children)) {
      if ($ch -and $ch.key -eq $key) { return , @($top, $ch) }
    }
  }
  return , @()
}

function Get-ActiveKey($page) {
  if ($page.Key -and (Get-Trail $page.Key).Count) { return $page.Key }
  if ($page.Parent) { return $page.Parent }
  return $null
}

function Build-Nav([string]$lang, $page) {
  $active = Get-ActiveKey $page
  $activeTop = $null
  if ($active) { $t = Get-Trail $active; if ($t.Count) { $activeTop = $t[0].key } }
  $sb = New-Object System.Text.StringBuilder
  foreach ($top in $cfg.nav) {
    $item = $top.$lang
    if (-not $item) { continue }
    $kids = @()
    foreach ($ch in @($top.children)) {
      if ($ch -and $ch.$lang -and ($Draft -or $byUrl.ContainsKey($ch.$lang.url))) { $kids += $ch }
    }
    if (-not $Draft -and -not $byUrl.ContainsKey($item.url) -and $kids.Count -eq 0) { continue }
    $cls = @()
    if ($kids.Count) { $cls += 'has-sub' }
    if ($top.key -eq $activeTop) { $cls += 'active' }
    $clsAttr = $(if ($cls.Count) { " class=`"$($cls -join ' ')`"" } else { '' })
    $href = $(if ($byUrl.ContainsKey($item.url)) { $item.url } elseif ($kids.Count -and $byUrl.ContainsKey($kids[0].$lang.url)) { $kids[0].$lang.url } else { '#' })
    $miss = $(if ($href -eq '#') { ' class="missing" aria-disabled="true"' } else { '' })
    [void]$sb.Append("<li$clsAttr><a href=`"$href`"$miss>$(Enc $item.title)</a>")
    if ($kids.Count) {
      [void]$sb.Append('<ul class="sub">')
      foreach ($ch in $kids) {
        $c = $(if ($ch.key -eq $active) { ' class="active"' } else { '' })
        if ($byUrl.ContainsKey($ch.$lang.url)) { $h = $ch.$lang.url; $mm = '' } else { $h = '#'; $mm = ' class="missing" aria-disabled="true"' }
        [void]$sb.Append("<li$c><a href=`"$h`"$mm>$(Enc $ch.$lang.title)</a></li>")
      }
      [void]$sb.Append('</ul>')
    }
    [void]$sb.Append('</li>')
  }
  return $sb.ToString()
}

function Build-Crumbs($page) {
  $s = $cfg.strings.($page.Lang)
  $parts = @("<li><a href=`"/$($page.Lang)/`">$(Enc $s.home)</a></li>")
  $trail = @()
  if ($page.Key) { $trail = Get-Trail $page.Key }
  $selfInMenu = $trail.Count -gt 0
  if (-not $selfInMenu -and $page.Parent) { $trail = Get-Trail $page.Parent }
  foreach ($node in $trail) {
    $n = $node.($page.Lang)
    if (-not $n) { continue }
    if ($selfInMenu -and $node.key -eq $page.Key) { continue }
    if ($byUrl.ContainsKey($n.url)) { $parts += "<li><a href=`"$($n.url)`">$(Enc $n.title)</a></li>" }
    else { $parts += "<li>$(Enc $n.title)</li>" }
  }
  $parts += "<li aria-current=`"page`">$(Enc $page.Title)</li>"
  return '<ol class="crumbs">' + ($parts -join '') + '</ol>'
}

function Get-Counterpart($page) {
  $other = $(if ($page.Lang -eq 'si') { 'en' } else { 'si' })
  if ($page.Key -and $byKey.ContainsKey("$other|$($page.Key)")) { return $byKey["$other|$($page.Key)"].Url }
  return "/$other/"
}

function Build-Social {
  $icons = @{
    'Facebook'  = '<svg viewBox="0 0 24 24" width="16" height="16" aria-hidden="true"><path fill="currentColor" d="M13.5 22v-8.2h2.8l.4-3.2h-3.2V8.5c0-.9.3-1.6 1.6-1.6h1.7V4.1c-.3 0-1.3-.1-2.5-.1-2.5 0-4.2 1.5-4.2 4.3v2.4H7.3v3.2h2.8V22h3.4z"/></svg>'
    'Instagram' = '<svg viewBox="0 0 24 24" width="16" height="16" aria-hidden="true"><path fill="currentColor" d="M12 7.3a4.7 4.7 0 1 0 0 9.4 4.7 4.7 0 0 0 0-9.4zm0 7.7a3 3 0 1 1 0-6 3 3 0 0 1 0 6zm6-7.9a1.1 1.1 0 1 1-2.2 0 1.1 1.1 0 0 1 2.2 0zM21.9 8c-.1-1.6-.4-3-1.6-4.2S17.6 2.2 16 2.1C14.4 2 9.6 2 8 2.1c-1.6.1-3 .4-4.2 1.6S2.2 6.4 2.1 8C2 9.6 2 14.4 2.1 16c.1 1.6.4 3 1.6 4.2s2.6 1.5 4.2 1.6c1.6.1 6.4.1 8 0 1.6-.1 3-.4 4.2-1.6s1.5-2.6 1.6-4.2c.1-1.6.1-6.4.2-8zM19.8 18a3.2 3.2 0 0 1-1.8 1.8c-1.3.5-4.3.4-5.9.4s-4.6.1-5.9-.4A3.2 3.2 0 0 1 4.4 18c-.5-1.3-.4-4.3-.4-5.9s-.1-4.6.4-5.9A3.2 3.2 0 0 1 6.2 4.4C7.5 3.9 10.5 4 12 4s4.6-.1 5.9.4a3.2 3.2 0 0 1 1.8 1.8c.5 1.3.4 4.3.4 5.9s.2 4.6-.3 5.9z"/></svg>'
  }
  ($cfg.social | ForEach-Object { "<li><a href=`"$($_.url)`" aria-label=`"$($_.name)`" rel=`"noopener`">$($icons[$_.name])</a></li>" }) -join ''
}
$socialHtml = Build-Social

# --- link check and prefixing -------------------------------------------------------
$script:brokenLinks = @()   # missing files - always an error
$script:pendingLinks = @()  # links to /si/... or /en/... pages not built yet - error only with -Strict

function Resolve-Links([string]$html, [string]$where) {
  # href="/..."  src="/..."  url('/...')  url("/...")
  $rx = '(?<pre>\b(?:href|src)="|url\([''"]?)(?<url>/(?!/)[^"''#?)]*)(?<rest>[^"'')]*)'
  return [regex]::Replace($html, $rx, {
    param($m)
    $u = $m.Groups['url'].Value
    if ($u -notmatch '/$' -and $byUrl.ContainsKey("$u/")) { $u = "$u/" }   # /en/news/x -> /en/news/x/
    $ok = $u -eq '/' -or $byUrl.ContainsKey($u) -or $cfg.redirects.PSObject.Properties.Name -contains $u -or
          (Test-Path -LiteralPath (Join-Path $out ($u.TrimStart('/') -replace '/', [IO.Path]::DirectorySeparatorChar)) -PathType Leaf)
    if (-not $ok) {
      if ($u -match '^/(si|en)/[^.]*$') { $script:pendingLinks += "$where -> $u" }
      else { $script:brokenLinks += "$where -> $u" }
    }
    return $m.Groups['pre'].Value + $BasePath + $u + $m.Groups['rest'].Value
  })
}

function Build-SectionTiles($page) {
  # layout: section -> tiles linking to the existing child pages of this menu item
  $trail = Get-Trail $page.Key
  if (-not $trail.Count) { return '' }
  $node = $trail[$trail.Count - 1]
  $links = @()
  foreach ($ch in @($node.children)) {
    if ($ch -and $ch.($page.Lang) -and ($byUrl.ContainsKey($ch.($page.Lang).url))) {
      $links += "<a href=`"$($ch.($page.Lang).url)`">$(Enc $ch.($page.Lang).title)</a>"
    }
  }
  if (-not $links.Count) { return '' }
  return '<nav class="section-tiles">' + ($links -join '') + '</nav>'
}

function Render([hashtable]$v) {
  $html = $layout
  foreach ($k in $v.Keys) { $html = $html.Replace('{{' + $k + '}}', [string]$v[$k]) }
  return $html
}

# --- render pages ---------------------------------------------------------------------
foreach ($p in $pages) {
  $s = $cfg.strings.($p.Lang)
  $siteTitle = $cfg.siteTitle.($p.Lang)
  $isHome = $p.Layout -eq 'home'
  $title = $(if ($isHome) { $siteTitle } else { "$($p.Title) | $siteTitle" })

  $banner = ''
  if (-not $isHome) {
    $bstyle = $(if ($p.Banner) { " style=`"background-image: url('$($p.Banner)')`"" } else { '' })
    $banner = "<section class=`"page-banner`"$bstyle><div class=`"container`"><h1>$(Enc $p.Title)</h1>$(Build-Crumbs $p)</div></section>"
  }

  $other = Get-Counterpart $p
  $otherLang = $(if ($p.Lang -eq 'si') { 'en' } else { 'si' })
  $langSwitch = "<span class=`"current`" aria-current=`"true`">$($p.Lang)</span> <a href=`"$other`" hreflang=`"$(if ($otherLang -eq 'si') { 'sl' } else { 'en' })`" title=`"$($s.otherLang)`">$otherLang</a>"

  $alt = @()
  if ($p.Key -and $byKey.ContainsKey("$otherLang|$($p.Key)")) {
    $alt += "<link rel=`"alternate`" hreflang=`"$(if ($p.Lang -eq 'si') { 'sl' } else { 'en' })`" href=`"$($p.Url)`">"
    $alt += "<link rel=`"alternate`" hreflang=`"$(if ($otherLang -eq 'si') { 'sl' } else { 'en' })`" href=`"$other`">"
  }

  $html = Render @{
    LANG = $(if ($p.Lang -eq 'si') { 'sl' } else { 'en' })
    TITLE = Enc $title
    DESCRIPTION = Enc $(if ($p.Description) { $p.Description } else { $title })
    ALTERNATES = $alt -join "`n"
    BODYCLASS = "layout-$($p.Layout)"
    MAINCLASS = $(if ($isHome) { 'home' } else { 'container content' })
    SKIP = $s.skip; MENU = $s.menu; ARCHIVE = $s.archive
    SOCIAL = $socialHtml; LANGSWITCH = $langSwitch
    SITE_TITLE = Enc $siteTitle; HOME_URL = "/$($p.Lang)/"
    NAV = Build-Nav $p.Lang $p
    BANNER = $banner
    CONTENT = $(if ($p.Layout -eq 'section') { $p.Body + "`n" + (Build-SectionTiles $p) } else { $p.Body })
    ADDRESS = $s.address; CREDIT = $s.credit
  }
  $html = Resolve-Links $html $p.Url
  Write-Text (Join-Path $out (($p.Url.TrimStart('/') + 'index.html') -replace '/', [IO.Path]::DirectorySeparatorChar)) $html
}

# --- 404 page (bilingual, absolute links because it is served at any path) -----------
$nf = [pscustomobject]@{ Url = '/404'; Lang = 'en'; Title = 'Page not found'; Key = $null; Parent = $null; Layout = 'page' }
$si = $cfg.strings.si; $en = $cfg.strings.en
$nfBody = @"
<div class="notfound">
  <p lang="sl"><strong>$($si.notFoundTitle).</strong> $($si.notFoundText) <a href="/si/">$($si.notFoundBack)</a></p>
  <p><strong>$($en.notFoundTitle).</strong> $($en.notFoundText) <a href="/en/">$($en.notFoundBack)</a></p>
</div>
"@
$html = Render @{
  LANG = 'en'; TITLE = "$($en.notFoundTitle) | $($cfg.siteTitle.en)"; DESCRIPTION = $en.notFoundTitle; ALTERNATES = ''
  BODYCLASS = 'layout-page'; MAINCLASS = 'container content'
  SKIP = $en.skip; MENU = $en.menu; ARCHIVE = $en.archive; SOCIAL = $socialHtml
  LANGSWITCH = '<a href="/si/" hreflang="sl">si</a> <a href="/en/" hreflang="en">en</a>'
  SITE_TITLE = Enc $cfg.siteTitle.en; HOME_URL = '/en/'; NAV = Build-Nav 'en' $nf
  BANNER = "<section class=`"page-banner`"><div class=`"container`"><h1>$($si.notFoundTitle) / $($en.notFoundTitle)</h1></div></section>"
  CONTENT = $nfBody; ADDRESS = $en.address; CREDIT = $en.credit
}
Write-Text (Join-Path $out '404.html') (Resolve-Links $html '/404')

# --- root: send visitors to their language ------------------------------------------
$slovenian = 'Sloven' + [char]0x0161 + [char]0x010D + 'ina'
$rootHtml = @"
<!DOCTYPE html>
<html lang="sl">
<head>
<meta charset="utf-8">
<title>$($cfg.siteTitle.en)</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<script>
  var en = !/^sl\b/i.test(navigator.language || '');
  location.replace('$BasePath/' + (en ? 'en/' : 'si/'));
</script>
<noscript><meta http-equiv="refresh" content="0; url=$BasePath/si/"></noscript>
</head>
<body>
<p><a href="$BasePath/si/">$slovenian</a> |<a href="$BasePath/en/">English</a></p>
</body>
</html>
"@
Write-Text (Join-Path $out 'index.html') $rootHtml

# --- redirects for pages that were not archived --------------------------------------
$nRedirects = 0
foreach ($r in $cfg.redirects.PSObject.Properties) {
  $from = $r.Name; $to = $BasePath + $r.Value
  $target = Join-Path $out ($r.Value.TrimStart('/') -replace '/', [IO.Path]::DirectorySeparatorChar)
  if (-not ((Test-Path $target -PathType Leaf) -or (Test-Path (Join-Path $target 'index.html')))) {
    $script:brokenLinks += "redirect $from -> $($r.Value)"
  }
  $stub = "<!DOCTYPE html><html><head><meta charset=`"utf-8`"><title>Redirect</title><link rel=`"canonical`" href=`"$to`"><meta http-equiv=`"refresh`" content=`"0; url=$to`"></head><body><a href=`"$to`">$to</a></body></html>"
  Write-Text (Join-Path $out (($from.TrimStart('/').TrimEnd('/') + '/index.html') -replace '/', [IO.Path]::DirectorySeparatorChar)) $stub
  $nRedirects++
}

# --- sitemap.xml and robots.txt (only when the public URL is known) -------------------
if ($SiteUrl) {
  $base = $SiteUrl.TrimEnd('/')
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
  [void]$sb.AppendLine('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">')
  foreach ($p in ($pages | Sort-Object Url)) {
    [void]$sb.AppendLine("  <url><loc>$(Enc ($base + $p.Url))</loc></url>")
  }
  [void]$sb.AppendLine('</urlset>')
  Write-Text (Join-Path $out 'sitemap.xml') $sb.ToString()
  Write-Text (Join-Path $out 'robots.txt') "User-agent: *`nAllow: /`n`nSitemap: $base/sitemap.xml`n"
  "Sitemap: $($pages.Count) URLs ($base)"
}

# --- report -----------------------------------------------------------------------------
$si = @($pages | Where-Object Lang -eq 'si').Count
$en = @($pages | Where-Object Lang -eq 'en').Count
"Built $($pages.Count) pages (si: $si, en: $en), $nRedirects redirects -> $out"
if ($BasePath) { "Base path: $BasePath" }
$fail = $false
if ($script:pendingLinks.Count) {
  $u = @($script:pendingLinks | ForEach-Object { ($_ -split ' -> ')[1] } | Sort-Object -Unique)
  "Links to pages not built yet: $($u.Count)"
  $u | ForEach-Object { "  $_" }
  if ($Strict) { $fail = $true }
}
if ($script:brokenLinks.Count) {
  Write-Warning "$($script:brokenLinks.Count) broken internal links:"
  $script:brokenLinks | Sort-Object -Unique | ForEach-Object { "  $_" }
  $fail = $true
}
if ($fail) { exit 1 }
'Internal links: OK'
