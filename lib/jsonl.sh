#!/usr/bin/env bash
# Shared helpers for the JSONL shell tools.
# Sourced by bin/jsonl-count, bin/jsonl-head and the test harness.

set -o pipefail

jsonl_usage_error() {
    printf 'error: %s\n' "$1" >&2
    printf 'run with -h for usage\n' >&2
    return 64
}

jsonl_require_readable() {
    if [ ! -e "$1" ]; then
        jsonl_usage_error "no such file: $1"
        return 64
    fi
    if [ ! -r "$1" ]; then
        jsonl_usage_error "cannot read file: $1"
        return 64
    fi
    return 0
}

jsonl_is_uint() {
    case "$1" in
        ''|*[!0-9]*) return 1 ;;
        *) return 0 ;;
    esac
}

# jsonl_count_records FILE KEY INCLUDE_BLANK
# FILE is a path or - for stdin. KEY, when set, must appear quoted on the line.
jsonl_count_records() {
    local file=$1
    local key=$2
    local include_blank=$3
    local program='
        length($0) == 0 { if (blanks == 0) next }
        key != "" && index($0, "\"" key "\"") == 0 { next }
        { n += 1 }
        END { print n + 0 }
    '
    if [ "$file" = "-" ]; then
        awk -v key="$key" -v blanks="$include_blank" "$program"
    else
        awk -v key="$key" -v blanks="$include_blank" "$program" "$file"
    fi
}

# jsonl_slice_records FILE START COUNT
# START is 1-based; COUNT records are printed in input order.
jsonl_slice_records() {
    local file=$1
    local start=$2
    local count=$3
    local program='
        length($0) == 0 { next }
        { n += 1 }
        n < start { next }
        n >= start + count { exit }
        { print }
    '
    if [ "$count" -eq 0 ]; then
        return 0
    fi
    if [ "$file" = "-" ]; then
        awk -v start="$start" -v count="$count" "$program"
    else
        awk -v start="$start" -v count="$count" "$program" "$file"
    fi
}
