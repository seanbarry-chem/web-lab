#!/usr/bin/env bash
# Build one branch of a site into the lab.
#   tools/stage.sh <name> <git-url> [branch] [type]
#   type: quarto (default if _quarto.yml exists) | python (tools/build.py exists)
#         | src (src/index.html exists) | static (copy as-is)
# Example: tools/stage.sh alp-text https://github.com/seanbarry-chem/alp-text.git my-draft
set -euo pipefail
NAME=$1; URL=$2; BRANCH=${3:-main}; TYPE=${4:-auto}
LAB=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
git clone -q --depth=1 --branch "$BRANCH" "$URL" "$WORK/src"
cd "$WORK/src"
SHA=$(git rev-parse --short HEAD)
if [[ $TYPE == auto ]]; then
  if [[ -f _quarto.yml ]]; then TYPE=quarto
  elif [[ -f tools/build.py ]]; then TYPE=python
  elif [[ -f src/index.html ]]; then TYPE=src
  else TYPE=static; fi
fi
if [[ $TYPE == quarto ]]; then
  quarto render >/dev/null 2>&1
  OUT=$(sed -n 's/^ *output-dir: *//p' _quarto.yml | head -1); OUT=${OUT:-_site}
elif [[ $TYPE == python ]]; then
  python3 tools/build.py >/dev/null; OUT=_site
elif [[ $TYPE == src ]]; then
  OUT=src
else
  OUT=.; rm -rf .git .github
fi
# Lab hygiene: no custom domain, no crawler/sitemap files, no analytics,
# noindex on every page, and a banner so a preview is never mistaken for the live site.
rm -f "$OUT/CNAME" "$OUT/robots.txt" "$OUT/sitemap.xml"
STAMP="LAB PREVIEW · $NAME @ $BRANCH ($SHA) · built $(date -u +'%Y-%m-%d %H:%M UTC') · not live"
find "$OUT" -name '*.html' -print0 | xargs -0 perl -0pi -e '
  s{<!--\s*GoatCounter.*?</script>}{}gs;
  s{<script[^>]*goatcounter.*?</script>}{}gs;
  s{<head>}{<head>\n<meta name="robots" content="noindex, nofollow">}i;
  s{(<body[^>]*>)}{$1\n<div style="position:sticky;top:0;z-index:99999;background:#fff3a0;color:#000;font:600 13px/1.6 system-ui,sans-serif;text-align:center;padding:2px 8px;border-bottom:1px solid #c9b800">'"$STAMP"'</div>}i;
'
rm -rf "$LAB/$NAME"; mkdir -p "$LAB/$NAME"
cp -r "$OUT"/. "$LAB/$NAME"/
echo "$NAME|$BRANCH|$SHA|$(date -u +'%Y-%m-%d %H:%M UTC')|$URL" > "$LAB/$NAME/.lab-info"
cd "$LAB"; rm -rf "$WORK"
"$LAB/tools/index.sh"
echo "Staged $NAME @ $BRANCH ($SHA)"
