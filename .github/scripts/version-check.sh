#!/usr/bin/env bash
# Runs on a pull request against its base. Warns when what users run
# (hooks/, types/) changed but the version did not: merged so, nothing is
# released and installed copies stay as they are. Fails a version that went
# down, and a bump the release on main could not ship.
# Usage: version-check.sh <base ref>
set -euo pipefail
cd "$(dirname "$0")/../.."
base=$1

was=$(git show "$base:.claude-plugin/plugin.json" | jq -r .version)
now=$(jq -r .version .claude-plugin/plugin.json)

if [ "$was" = "$now" ]; then
  if [ -n "$(git diff --name-only "$base...HEAD" -- hooks types)" ]; then
    echo "::warning title=버전 그대로::hooks/나 types/가 바뀌었지만 버전이 ${now} 그대로입니다. 이대로 병합하면 릴리스되지 않고, 설치된 사본도 바뀌지 않습니다."
  fi
  exit 0
fi

# Installed copies take any change of version as an update, a lower one too.
# Number order, not text order: 0.6.10 comes after 0.6.9.
if [ "$(printf '%s\n%s\n' "$was" "$now" | sort -V | tail -n 1)" != "$now" ]; then
  echo "::error title=버전이 내려감::버전이 ${was}에서 ${now}(으)로 내려갔습니다. main보다 높은 번호로 올려 주세요."
  exit 1
fi

listed=$(jq -r '.plugins[] | select(.name == "sidecar") | .version' .claude-plugin/marketplace.json)
if [ "$listed" != "$now" ]; then
  echo "::error title=버전이 다름::plugin.json은 ${now}, marketplace.json은 ${listed}입니다. 둘을 같게 올려 주세요."
  exit 1
fi

if ! .github/scripts/changelog-section.sh "$now" >/dev/null 2>&1; then
  echo "::error title=CHANGELOG 칸 없음::CHANGELOG.md에 ${now} 칸이 없습니다. '## 다음 버전'을 '## ${now} — <날짜>'로 바꿔 주세요."
  exit 1
fi
