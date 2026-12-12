#!/usr/bin/env bash
# Runs on main after a merge: tags the version plugin.json names and makes
# its GitHub Release, once. A merge that keeps a tagged version releases
# nothing. Needs git's user set, a remote it may push tags to, and GH_TOKEN.
set -euo pipefail
cd "$(dirname "$0")/../.."

version=$(jq -r .version .claude-plugin/plugin.json)
tag="sidecar--v$version"

git fetch --quiet --tags origin
if git rev-parse --quiet --verify "refs/tags/$tag" >/dev/null; then
  echo "$tag is tagged already: nothing to release."
  exit 0
fi

notes=$(mktemp)
if ! .github/scripts/changelog-section.sh "$version" >"$notes"; then
  echo "::error title=CHANGELOG::CHANGELOG.md에 ${version} 칸이 없어 릴리스하지 못했습니다."
  exit 1
fi

# Checks that plugin.json and marketplace.json agree before it tags.
claude plugin tag . --message "sidecar %s" --push
gh release create "$tag" --verify-tag --title "sidecar $version" --notes-file "$notes"
