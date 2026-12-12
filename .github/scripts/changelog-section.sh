#!/usr/bin/env bash
# Prints the body of CHANGELOG.md's section for a version (`## 0.6.1` or
# `## 0.6.1 — <date>`), without its heading and the blank lines around it:
# the GitHub Release body. Fails when the section is missing or empty.
# Usage: changelog-section.sh <version>
set -euo pipefail
cd "$(dirname "$0")/../.."
version=$1

body=$(awk -v v="$version" '
  /^## / {
    if (on) exit
    on = ($0 == "## " v || index($0, "## " v " ") == 1)
    next
  }
  on { lines[++n] = $0 }
  END {
    s = 1; while (s <= n && lines[s] == "") s++
    e = n; while (e >= s && lines[e] == "") e--
    for (i = s; i <= e; i++) print lines[i]
  }
' CHANGELOG.md)

if [ -z "$body" ]; then
  echo "CHANGELOG.md has no section for $version" >&2
  exit 1
fi
printf '%s\n' "$body"
