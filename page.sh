#!/usr/bin/env bash
# Print a web page as short text for exhibition collection. Usage: ./page.sh URL [chars]
tmp=$(mktemp); curl -sL -m 30 -A "Mozilla/5.0" "$1" -o "$tmp"
echo "OG-IMAGE: $(grep -oE '(property|name)="og:image" content="[^"]+' "$tmp" | head -1 | sed 's/.*content="//')"
echo "IMGS: $(grep -oiE '(data-src|src)="[^"]+\.(jpe?g|webp)[^"]*' "$tmp" | sed -E 's/^[^"]*"//' | grep -viE 'logo|icon' | awk '!s[$0]++' | head -6 | tr '\n' ' ')"
echo "LINKS: $(grep -oE 'href="[^"]*(exhibition|%d7%aa%d7%a2%d7%a8|%D7%AA%D7%A2%D7%A8|תערוכ)[^"]*' "$tmp" | sed 's/href="//' | awk '!s[$0]++' | head -20 | tr '\n' ' ')"
echo -n "TEXT: "
tr '\n\r\t' '   ' < "$tmp" | sed -E 's/<script/\n<script/g; s/<\/script>/<\/script>\n/g; s/<style/\n<style/g; s/<\/style>/<\/style>\n/g' | grep -vE '^<(script|style)' | sed -E 's/<[^>]*>/ /g; s/&nbsp;/ /g; s/&amp;/\&/g; s/&#8211;/-/g; s/&#8217;/’/g; s/&quot;/"/g' | tr '\n' ' ' | tr -s ' ' | head -c "${2:-3500}"
echo; rm -f "$tmp"
