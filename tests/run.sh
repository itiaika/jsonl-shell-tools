#!/usr/bin/env bash
# Regression harness for the JSONL shell tools.

set -eu
set -o pipefail

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
count_bin="$repo_root/bin/jsonl-count"
head_bin="$repo_root/bin/jsonl-head"

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

fixture="$tmp_dir/webhook-batch.jsonl"
cat >"$fixture" <<'EOF'
{"id":"evt_1","type":"invoice.paid","amount":1200}
{"id":"evt_2","type":"invoice.paid","amount":900}

{"id":"evt_3","type":"charge.refunded","amount":300}
EOF

failures=0

check() {
    local label=$1 expected=$2 actual=$3
    if [ "$expected" = "$actual" ]; then
        printf 'ok   %s\n' "$label"
    else
        printf 'fail %s (expected %s, got %s)\n' "$label" "$expected" "$actual" >&2
        failures=$((failures + 1))
    fi
}

check "counts non-empty records" 3 "$("$count_bin" -f "$fixture")"
check "counts every key match" 2 "$("$count_bin" -f "$fixture" -k type)"
check "includes blank lines on request" 4 "$("$count_bin" -f "$fixture" --blank)"
check "slices with default start" 1 "$("$head_bin" -n 1 -f "$fixture" | wc -l | tr -d ' ')"
check "skips leading records" 1 "$("$head_bin" -n 2 -s 3 -f "$fixture" | wc -l | tr -d ' ')"
check "reads stdin" 3 "$("$count_bin" -k id < "$fixture")"

status=0
"$head_bin" -n 1 -f "$tmp_dir/missing.jsonl" >/dev/null 2>&1 || status=$?
check "missing file exits 64" 64 "$status"

if [ "$failures" -ne 0 ]; then
    printf '%d check(s) failed\n' "$failures" >&2
    exit 1
fi
printf 'all checks passed\n'
