#!/usr/bin/env bash
# Rebuild the lab's landing page from each site's .lab-info.
set -euo pipefail
LAB=$(cd "$(dirname "$0")/.." && pwd)
ROWS=""
for f in "$LAB"/*/.lab-info; do
  [[ -e $f ]] || continue
  IFS='|' read -r n b s d u < "$f"
  ROWS+="<tr><td><a href=\"$n/\">$n</a></td><td>$b</td><td><code>$s</code></td><td>$d</td></tr>"
done
cat > "$LAB/index.html" <<HTML
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="robots" content="noindex, nofollow">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Web lab</title>
<style>body{font:15px/1.5 system-ui,sans-serif;max-width:720px;margin:3rem auto;padding:0 1rem;color:#222}
h1{color:#c8102e;margin-bottom:.2rem}table{border-collapse:collapse;width:100%;margin-top:1.5rem}
td,th{border-bottom:1px solid #ddd;padding:.4rem .5rem;text-align:left}th{background:#f2f2f2}a{color:#c8102e}</style></head>
<body><h1>Web lab</h1><p>Preview builds for review before anything goes to <code>main</code>. Nothing here is live, and pages are marked noindex.</p>
<table><tr><th>Site</th><th>Branch</th><th>Commit</th><th>Built</th></tr>${ROWS:-<tr><td colspan=4>No sites staged yet.</td></tr>}</table></body></html>
HTML
