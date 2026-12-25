#!/usr/bin/env bash
# web.sh - open the browser version of Kernel Quest.
page="$(cd "$(dirname "$0")" && pwd)/web.html"
if command -v xdg-open >/dev/null 2>&1 && xdg-open "$page" >/dev/null 2>&1; then
  echo "Kernel Quest opened in your browser."
else
  echo "Open this file in your browser: $page"
fi
