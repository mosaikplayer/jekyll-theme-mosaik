#!/bin/sh
# Automated part of the acceptance checklist. Run after a build:
# bundle exec jekyll build && scripts/check.sh
# Optional argument: the built site (default _site), also of another repository.
set -u
case "${1:-}" in
  "") SITE=_site ;;
  /*) SITE="$1" ;;
  *) SITE="$PWD/$1" ;;
esac
cd "$(dirname "$0")/.." || exit 1
fail=0
bad() { echo "FAIL: $1"; fail=1; }
ok() { echo "ok:   $1"; }

# 1. Nothing moves. These words must not appear in theme files, comments included.
if grep -rnEi 'transition|animation|@keyframes|scroll-behavior|scroll-snap|position:[[:space:]]*fixed|requestAnimationFrame|setInterval|setTimeout|\.animate\(|scrollIntoView|autoplay|<video|<marquee|\.gif' assets/theme _layouts _includes; then
  bad "motion-related code in the theme"
else ok "no motion-related code"; fi

# 2. The two dark token blocks are identical.
blocks=$(awk '/dark:start/{n++; next} /dark:end/{f=0; next} n{print n": "$0}' assets/theme/theme.css | awk '{$1=$1; print}')
one=$(awk '/dark:start/{n++; f=1; next} /dark:end/{f=0} f && n==1' assets/theme/theme.css | awk '{$1=$1; print}')
two=$(awk '/dark:start/{n++; f=1; next} /dark:end/{f=0} f && n==2' assets/theme/theme.css | awk '{$1=$1; print}')
count=$(grep -c 'dark:start' assets/theme/theme.css)
if [ "$count" = 2 ] && [ -n "$one" ] && [ "$one" = "$two" ]; then ok "dark blocks identical"; else bad "dark token blocks differ or are missing"; fi

# 3. Liquid 4.0.4 subset and no shorthand left over.
if grep -rnE '\{%-? *(render|liquid|echo|#)|allow_false|\| *(find|find_index|has|reject|sum)([^a-z_]|$)' _layouts _includes; then
  bad "Liquid 5 feature used"
else ok "Liquid 4 subset"; fi
if grep -rn '{{ strings\.' _layouts _includes; then bad "strings shorthand in code"; else ok "no strings shorthand"; fi
if grep -rnE '(badge|frame|heading) *\| *default' _layouts _includes; then bad "true-by-default boolean read through default"; else ok "boolean defaults"; fi

# 4. Storage: two keys, nothing else.
if grep -rnE 'document\.cookie|sessionStorage|indexedDB|fetch\(|XMLHttpRequest|sendBeacon' assets/theme/theme.js _includes _layouts; then
  bad "unexpected storage or network call"
else ok "no cookies, no network calls"; fi
keys=$(grep -rohE "(getItem|setItem|removeItem)\([^,)]*" assets/theme/theme.js _includes _layouts | sed -E "s/.*\(//" | sort -u | tr '\n' ' ')
if [ "$keys" = "'language' 'theme' KEY " ] && grep -q "var KEY = 'theme'" assets/theme/theme.js; then ok "only the keys 'theme' and 'language'"; else bad "storage keys: $keys"; fi

# 5. No stylesheet imports or remote urls in the CSS.
if grep -nE 'url\((https?:)?//|@import' assets/theme/theme.css; then bad "remote reference in CSS"; else ok "CSS is self-contained"; fi

if [ ! -d "$SITE" ]; then echo "skip: $SITE not built"; exit $fail; fi

# 6. Built pages load nothing from other hosts (canonical, alternate and social meta are not loads).
if grep -rnE '<(link|script|img|source|iframe|video|audio|embed|object)[^>]*(src|href|srcset)="(https?:)?//' "$SITE" --include='*.html' | grep -vE 'rel="(canonical|alternate)"'; then
  bad "a page loads from another host"
else ok "no loads from other hosts"; fi

# 7. The inline script comes before the stylesheet on every page.
for f in $(find "$SITE" -name '*.html'); do
  s=$(grep -n "localStorage.getItem('theme')" "$f" | head -1 | cut -d: -f1)
  c=$(grep -n 'rel="stylesheet"' "$f" | head -1 | cut -d: -f1)
  if [ -z "$s" ] || [ -z "$c" ] || [ "$s" -ge "$c" ]; then bad "script order in $f"; fi
done
ok "inline script order checked"

# 8. With BASEURL set (the --baseurl the site was built with), every internal URL starts with it.
if [ -n "${BASEURL:-}" ]; then
  if grep -rnoE '(href|src)="/[^"]*"' "$SITE" --include='*.html' | grep -v "=\"$BASEURL/" ; then
    bad "internal URL without $BASEURL"
  else ok "all internal URLs start with $BASEURL"; fi
fi

# 9. Internal links and anchors exist, and links stay in the language of their page.
#    With ALL_LANGUAGES=1, every page must also exist in every language.
if ruby scripts/check-links.rb "$SITE" "${BASEURL:-}"; then ok "links, anchors and languages"; else bad "links, anchors or languages"; fi

exit $fail
