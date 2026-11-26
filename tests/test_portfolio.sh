#!/bin/zsh
# Static contract checks for yusufterzioglu.com (no build step, no server needed).
# Run: zsh tests/test_portfolio.sh

set -u

repo_root=${0:a:h:h}
failures=0

pass() { print "PASS: $1"; }
fail() { print -u2 "FAIL: $1"; failures=$((failures + 1)); }

check() {
  # check <label> <command...>: passes when the command exits 0
  local label=$1; shift
  if "$@" >/dev/null 2>&1; then pass "$label"; else fail "$label"; fi
}

assert_contains() {
  if rg -q --fixed-strings -- "$2" "$1"; then pass "$3"; else fail "$3"; fi
}

assert_matches() {
  if rg -q -- "$2" "$1"; then pass "$3"; else fail "$3"; fi
}

assert_not_contains() {
  if rg -qi --fixed-strings -- "$2" "$1"; then fail "$3"; else pass "$3"; fi
}

count_of() {
  rg -o -- "$2" "$1" | wc -l | tr -d ' '
}

html="$repo_root/index.html"
css="$repo_root/assets/css/main.css"
js="$repo_root/assets/js/main.js"
robots="$repo_root/robots.txt"
sitemap="$repo_root/sitemap.xml"
llms="$repo_root/llms.txt"
llms_full="$repo_root/llms-full.txt"
design="$repo_root/DESIGN.md"

# ---------- Structure ----------

for section_id in top currently work shipped open-source experience stack contact; do
  assert_contains "$html" "id=\"$section_id\"" "section #$section_id exists"
done

for dependency in bootstrap aos.css aos.js typed.umd.js purecounter waypoints isotope glightbox swiper; do
  assert_not_contains "$html" "$dependency" "old template dependency $dependency is not loaded"
done

for marker in 'class="skip-link"' 'id="main-content"' 'id="nav-toggle"' 'aria-controls="site-nav"' 'id="theme-toggle"' 'aria-label="Toggle color theme"'; do
  assert_contains "$html" "$marker" "accessible marker $marker exists"
done

assert_contains "$html" 'src="assets/img/55751392.jpeg"' "header uses the existing profile photo"

h1_count=$(count_of "$html" '<h1[[:space:]>]')
[[ "$h1_count" == "1" ]] && pass "document has exactly one h1" || fail "document has exactly one h1"

assert_not_contains "$html" ' style="' "document has no inline styles"

time_count=$(count_of "$html" '<time[[:space:]>]')
datetime_count=$(count_of "$html" '<time datetime="[^"]+"')
[[ "$time_count" == "$datetime_count" ]] && pass "every time element has a datetime" || fail "every time element has a datetime"

img_count=$(count_of "$html" '<img ')
img_complete=$(count_of "$html" '<img [^>]*alt="[^"]*"[^>]*width="[0-9]+"[^>]*height="[0-9]+"')
[[ "$img_count" == "$img_complete" ]] && pass "all $img_count images declare alt, width and height" || fail "all images declare alt, width and height ($img_complete/$img_count)"

blank_count=$(count_of "$html" 'target="_blank"')
isolated_count=$(count_of "$html" 'target="_blank" rel="noopener noreferrer"')
[[ "$blank_count" == "$isolated_count" ]] && pass "every blank-target link is isolated" || fail "every blank-target link is isolated ($isolated_count/$blank_count)"

# ---------- Content is visible on first paint ----------

assert_not_contains "$html" 'data-reveal' "no scroll-reveal markers in HTML"
assert_not_contains "$css" 'data-reveal' "no scroll-reveal styles in CSS"
assert_not_contains "$css" 'is-visible' "no JS-gated visibility state in CSS"
assert_not_contains "$js" 'IntersectionObserver' "no IntersectionObserver-driven reveals"

# ---------- Content (mirrors the GitHub profile README) ----------

assert_contains "$html" 'Software engineer focused on <strong>React Native, TypeScript and AI agent systems</strong>' "hero states the README identity line"
assert_contains "$html" '15+ years' "hero states 15+ years"
assert_contains "$html" 'Senior Mobile Developer &amp; Scrum Master' "current Turna role is visible"
assert_contains "$html" 'href="https://www.turna.com/"' "Turna links to the employer"

for url in https://ramorie.com https://cubiclings.com https://kaydur.com https://fleep.live \
  https://github.com/terzigolu/agentrooms https://github.com/terzigolu/warp-lite \
  https://kiryon.com https://sentscan.com https://www.doremusicakademi.com https://rhym.com.tr \
  https://mingapp.co https://www.boyner.com.tr https://40ayak.com \
  https://github.com/terzigolu/react-native-advanced-date-picker https://github.com/terzigolu/ccwatch https://github.com/terzigolu/betterdisplay-tui; do
  assert_contains "$html" "href=\"$url\"" "links $url"
done

for retired in 'AI Software Architect' '500K+' 'comments processed' 'ORKAI' 'Mobile Application Engineer' 'Systems Architect'; do
  assert_not_contains "$html" "$retired" "retired claim '$retired' is absent"
done

assert_contains "$html" 'href="Yusuf_TerziogluCV2025.pdf"' "CV PDF is downloadable"
assert_contains "$html" 'href="Yusuf_Terzioglu_CV2026.docx"' "CV 2026 DOCX is downloadable"
assert_contains "$html" 'href="mailto:terzigolu@gmail.com"' "email contact exists"

# ---------- Local references resolve ----------

missing_refs=0
for ref in $(rg -o --no-filename '(?:src|href)="[^"#][^"]*"' -r '$0' "$html" | sed -E 's/^(src|href)="//; s/"$//' | rg -v '^(https?:|mailto:|tel:)'); do
  [[ -e "$repo_root/${ref%%\?*}" ]] || { print -u2 "  missing: $ref"; missing_refs=$((missing_refs + 1)); }
done
for ref in $(rg -o --no-filename 'srcset="[^"]+"' "$html" | sed -E 's/^srcset="//; s/"$//' | tr ',' '\n' | awk '{print $1}'); do
  [[ -e "$repo_root/$ref" ]] || { print -u2 "  missing: $ref"; missing_refs=$((missing_refs + 1)); }
done
[[ "$missing_refs" == "0" ]] && pass "every local src, srcset and href resolves to a file" || fail "every local src, srcset and href resolves to a file ($missing_refs missing)"

# ---------- SEO ----------

assert_contains "$html" '<title>Yusuf Terzioğlu — Software Engineer, React Native &amp; AI Agents</title>' "title matches the new identity"
description=$(rg -o --no-filename '<meta name="description" content="[^"]+"' "$html" | sed -E 's/.*content="//; s/"$//')
desc_len=${#description}
(( desc_len >= 120 && desc_len <= 160 )) && pass "meta description is 120-160 chars ($desc_len)" || fail "meta description is 120-160 chars ($desc_len)"
assert_contains "$html" 'rel="canonical" href="https://yusufterzioglu.com/"' "canonical URL is declared"
assert_contains "$html" 'property="og:type" content="profile"' "Open Graph identifies a profile"
assert_contains "$html" 'property="og:image" content="https://yusufterzioglu.com/assets/img/og.png"' "Open Graph uses the generated card"
assert_contains "$html" 'property="og:image:width" content="1200"' "OG image width is declared"
assert_contains "$html" 'property="og:image:height" content="630"' "OG image height is declared"
assert_contains "$html" 'name="twitter:card" content="summary_large_image"' "Twitter uses a large image card"
check "og.png exists" test -f "$repo_root/assets/img/og.png"
assert_contains "$html" 'rel="me" href="https://github.com/terzigolu"' "GitHub identity link is declared"
assert_contains "$html" 'rel="me" href="https://www.linkedin.com/' "LinkedIn identity link is declared"
assert_contains "$html" 'rel="alternate" type="text/plain" href="https://yusufterzioglu.com/llms.txt"' "llms.txt is discoverable"
assert_not_contains "$html" 'fonts.googleapis.com' "no Google Fonts request"
assert_not_contains "$css" 'https://' "CSS loads nothing remote"

json_ld_count=$(count_of "$html" 'type="application/ld\+json"')
[[ "$json_ld_count" == "1" ]] && pass "document exposes one JSON-LD block" || fail "document exposes one JSON-LD block"
json_ld=$(sed -n '/<script type="application\/ld+json">/,/<\/script>/p' "$html" | sed '1d;$d')
if print -r -- "$json_ld" | python3 -c 'import json,sys; d=json.load(sys.stdin); t={n["@type"] for n in d["@graph"]}; sys.exit(0 if {"ProfilePage","Person","WebSite","ItemList"} <= t else 1)'; then
  pass "JSON-LD parses and contains ProfilePage, Person, WebSite, ItemList"
else
  fail "JSON-LD parses and contains ProfilePage, Person, WebSite, ItemList"
fi

for ai_file in "$llms" "$llms_full"; do
  assert_contains "$ai_file" 'https://yusufterzioglu.com/' "${ai_file:t} declares the canonical site"
  assert_contains "$ai_file" 'https://ramorie.com' "${ai_file:t} links Ramorie"
  assert_contains "$ai_file" 'https://www.turna.com/' "${ai_file:t} links Turna"
  assert_contains "$ai_file" 'Senior Mobile Developer & Scrum Master' "${ai_file:t} names the current Turna role"
  assert_contains "$ai_file" 'React Native, TypeScript and AI agent systems' "${ai_file:t} states the identity line"
  assert_not_contains "$ai_file" 'AI Software Architect' "${ai_file:t} drops the retired title"
  assert_not_contains "$ai_file" '500,000' "${ai_file:t} drops the retired comment count"
done
assert_contains "$llms_full" 'Okan University — Mobile Technologies, 2017.' "AI profile matches visible Okan education"
assert_contains "$llms_full" 'Anadolu University — History, undergraduate, ongoing.' "AI profile matches visible Anadolu education"

for crawler in OAI-SearchBot ChatGPT-User GPTBot Claude-SearchBot Claude-User ClaudeBot PerplexityBot Google-Extended; do
  assert_contains "$robots" "User-agent: $crawler" "robots.txt addresses $crawler"
done
assert_contains "$robots" 'Sitemap: https://yusufterzioglu.com/sitemap.xml' "robots.txt points to the sitemap"
assert_not_contains "$sitemap" '#' "sitemap lists only canonical URLs"
[[ "$(count_of "$sitemap" '<loc>')" == "1" ]] && pass "sitemap exposes one canonical URL" || fail "sitemap exposes one canonical URL"

for legacy_page in portfolio-details.html service-details.html starter-page.html; do
  check "obsolete template route $legacy_page is absent" test ! -e "$repo_root/$legacy_page"
done

# ---------- Design tokens (DESIGN.md is normative) ----------

for token in '--bg: #0b0c0f' '--accent: #f5a524' '--text: #eef0f3' 'html[data-theme="light"]' '--accent-text: #9a5700' '--font-sans' '--font-mono'; do
  assert_contains "$css" "$token" "CSS token $token exists"
done
assert_contains "$design" 'version: alpha' "DESIGN.md uses the google-labs-code format"
assert_contains "$design" 'primary: "#f5a524"' "DESIGN.md primary matches the CSS accent"
assert_matches "$css" ':focus-visible' "visible focus styles exist"
assert_matches "$css" 'prefers-reduced-motion:[[:space:]]*reduce' "reduced motion is respected"

for marker in 'const STORAGE_KEY = "yt-theme"' 'setAttribute("aria-expanded"' 'root.dataset.theme'; do
  assert_contains "$js" "$marker" "JavaScript behavior $marker exists"
done

if (( failures > 0 )); then
  print -u2 "\n$failures portfolio contract check(s) failed."
  exit 1
fi

print "\nAll portfolio contract checks passed."
