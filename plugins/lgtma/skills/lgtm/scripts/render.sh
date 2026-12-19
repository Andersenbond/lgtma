#!/usr/bin/env bash
# LGTM, Actually: render a Markdown file (tour.md, review-plan.md) as a styled HTML page
# next to it: same name, .html. Diagrams are drawn in the browser (needs internet; without
# it the page shows the plain text). Prints the HTML path and a link to open it.
# Usage: bash render.sh <file.md>

src="$1"
if [ -z "$src" ] || [ ! -f "$src" ]; then
  echo "render: file not found: $src" >&2
  exit 1
fi

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tpl="$here/../view.html"
dir="$(cd "$(dirname "$src")" && pwd)"
name="$(basename "$src" .md)"
out="$dir/$name.html"

# Embed the Markdown at the marker line. "</script" would end the embedding <script>
# element early, so it is written as "<\/script"; the page turns it back.
awk -v md="$dir/$name.md" '
  index($0, "<!--LGTM-CONTENT-->") {
    while ((getline line < md) > 0) {
      while ((i = index(tolower(line), "</script")) > 0) {
        printf "%s<\\/", substr(line, 1, i - 1)
        line = substr(line, i + 2)
      }
      print line
    }
    next
  }
  { print }
' "$tpl" > "$out" || { echo "render: could not write $out" >&2; exit 1; }

p="$out"
command -v cygpath >/dev/null 2>&1 && p="$(cygpath -m "$out")"
case "$p" in
  /*) url="file://$p" ;;
  *)  url="file:///$p" ;;
esac
echo "HTML view: $p"
echo "Open: $url"
