#!/usr/bin/env bash
# Edge-case checks for the JSONL shell tools.

set -eu
set -o pipefail

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
count_bin="$repo_root/bin/jsonl-count"
head_bin="$repo_root/bin/jsonl-head"

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

fixture="$tmp_dir/edge.jsonl"
printf '%s\n' '{"id":"a","type":"ping"}' '{"id":"b"}' '{"id":"c","type":"ping"}' >"$fixture"

status=0
"$head_bin" -n 0 -f "$fixture" >"$tmp_dir/empty.out" || status=$?
if [ "$status" -ne 0 ]; then
    printf 'expected zero-length slice to succeed\n' >&2
    exit 1
fi
if [ -s "$tmp_dir/empty.out" ]; then
    printf 'expected no output for a zero-length slice\n' >&2
    exit 1
fi

bad=0
"$head_bin" -n x -f "$fixture" >/dev/null 2>&1 || bad=$?
if [ "$bad" -ne 64 ]; then
    printf 'expected exit 64 for a non-numeric count, got %s\n' "$bad" >&2
    exit 1
fi

if [ "$("$count_bin" -f "$fixture" -k type)" -ne 2 ]; then
    printf 'expected two key matches\n' >&2
    exit 1
fi

printf 'edge checks passed\n'
