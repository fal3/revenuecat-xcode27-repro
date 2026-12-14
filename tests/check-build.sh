#!/usr/bin/env bash
# Exercise the result handling without Xcode, credentials or package downloads.
set -euo pipefail
cd "$(dirname "$0")/.."
fixture=$(mktemp -d "${TMPDIR:-/tmp}/revenuecat-fixture.XXXXXXXX")
trap 'rm -rf "$fixture"' EXIT
cat > "$fixture/xcodebuild" <<'STUB'
#!/usr/bin/env bash
if [[ $1 == -version ]]; then
  echo "Xcode ${VERSION:-27.0}"
  exit 0
fi
echo "$DIAGNOSTIC"
exit "$RESULT"
STUB
chmod +x "$fixture/xcodebuild"
export PATH="$fixture:$PATH"

check() {
  local expected=$1 status=0
  shift
  bash scripts/check-build.sh "$@" >"$fixture/output" 2>&1 || status=$?
  if [[ $status != "$expected" ]]; then
    cat "$fixture/output" >&2
    echo "Expected $expected, got $status for $*" >&2
    exit 1
  fi
}

reason="error: invalid redeclaration of synthesized memberwise 'init(stringRepresentation:)'"
export RESULT=65 DIAGNOSTIC="/path with spaces/PaywallColor.swift:57:12: $reason"
check 0 control macOS
check 1 fixed iOS
DIAGNOSTIC="Other.swift:57:12: $reason" check 1 control iOS
DIAGNOSTIC="PaywallColor.swift:57:12: error: unrelated" check 1 control macOS
DIAGNOSTIC="package resolution failed" check 1 control iOS
RESULT=0 check 1 control iOS
RESULT=0 DIAGNOSTIC="" check 0 fixed macOS
VERSION=26.4 check 1 control macOS
check 2 control tvOS
echo "9 result checks passed."
