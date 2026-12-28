#!/usr/bin/env bash
set -euo pipefail
test -f public/index.html
grep -Fq 'workshop-app-ready' public/index.html
if [[ -n "$(find public -type l -o -name '.*' -o -name '_worker.js' -o -name '_routes.json' -o -name functions)" ]]; then
  echo "::error::公開フォルダに対象外のファイルがあります。"; exit 1
fi
if [[ -n "$(find public -type f ! \( -iname '*.html' -o -iname '*.css' -o -iname '*.js' -o -iname '*.svg' -o -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.ico' -o -iname '*.woff2' \))" ]]; then
  echo "::error::許可対象外の拡張子です。"; exit 1
fi
while IFS= read -r -d '' file; do
  node --check "$file" || { echo "::error::JavaScript構文エラー: $file"; exit 1; }
done < <(find public -type f -iname '*.js' -print0)
