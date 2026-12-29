#!/usr/bin/env bash
# RUN upstream's doctest suite (built by mayhem/build.sh) and report CTRF counts.
set -uo pipefail
[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH
cd "$SRC"

emit_ctrf() {
  local tool="$1" passed="$2" failed="$3" skipped="${4:-0}" pending="${5:-0}" other="${6:-0}"
  local tests=$(( passed + failed + skipped + pending + other ))
  cat > "${CTRF_REPORT:-$SRC/ctrf-report.json}" <<JSON
{
  "results": {
    "tool": { "name": "$tool" },
    "summary": {
      "tests": $tests,
      "passed": $passed,
      "failed": $failed,
      "pending": $pending,
      "skipped": $skipped,
      "other": $other
    }
  }
}
JSON
  printf 'CTRF {"results":{"tool":{"name":"%s"},"summary":{"tests":%d,"passed":%d,"failed":%d,"pending":%d,"skipped":%d,"other":%d}}}\n' \
    "$tool" "$tests" "$passed" "$failed" "$pending" "$skipped" "$other"
  [ "$failed" -eq 0 ]
}

runner=build/test/tests
[ -x "${runner:-}" ] || { echo "doctest runner missing (build.sh bug)" >&2; emit_ctrf doctest 0 1; exit 1; }
out=$("$runner" 2>&1); echo "$out" | tail -5
line=$(echo "$out" | grep -E '^\[doctest\] test cases:' | head -1)
total=$(echo "$line" | sed -E 's/.*test cases: *([0-9]+).*/\1/')
passed=$(echo "$line" | sed -E 's/.*\| *([0-9]+) passed.*/\1/')
failed=$(echo "$line" | sed -E 's/.*\| *([0-9]+) failed.*/\1/')
skipped=$(echo "$line" | sed -E 's/.*\| *([0-9]+) skipped.*/\1/')
if [ -z "$line" ] || [ -z "$total" ] || [ "$total" -lt 1 ]; then emit_ctrf doctest 0 1; exit 1; fi
emit_ctrf doctest "$passed" "$failed" "$skipped"
