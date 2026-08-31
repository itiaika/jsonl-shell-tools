# jsonl-shell-tools

Two small wrappers around `awk` for newline-delimited JSON, built for webhook
payload archives where one line is one delivery event. Counting and slicing
stay streaming: nothing is buffered beyond a single line.

## Quick start

```sh
git clone https://github.com/itiaika/jsonl-shell-tools
cd jsonl-shell-tools
./bin/jsonl-count -f batch.jsonl
./bin/jsonl-head -n 2 -f batch.jsonl
```

Sample input (`batch.jsonl`):

```json
{"id":"evt_1","type":"invoice.paid","amount":1200}
{"id":"evt_2","type":"charge.refunded","amount":300}
```

Sample output:

```sh
$ ./bin/jsonl-count -f batch.jsonl
2
$ ./bin/jsonl-head -n 1 -f batch.jsonl
{"id":"evt_1","type":"invoice.paid","amount":1200}
```

## Flags

`bin/jsonl-count`

| flag | value | default | behaviour |
| --- | --- | --- | --- |
| `-f, --file` | path or `-` | `-` | input stream |
| `-k, --key` | key name | unset | count lines where the quoted key appears |
| `--blank` | none | off | include empty lines in the total |
| `-h, --help` | none | | print usage |

`bin/jsonl-head`

| flag | value | default | behaviour |
| --- | --- | --- | --- |
| `-n, --lines` | integer | `10` | records to print |
| `-s, --skip` | integer, at least 1 | `1` | records to discard first |
| `-f, --file` | path or `-` | `-` | input stream |
| `-h, --help` | none | | print usage |

## Exit codes

| code | meaning |
| --- | --- |
| `0` | output written |
| `64` | bad flag, bad number, or unreadable input |

## Notes and limits

The `--key` match is a literal search for a quoted key on the line, not a
parser; nested objects and escaped quotes can mislead it. Each record is
assumed to be one JSON object per line, and blank lines are skipped unless
`--blank` is given.

## Tests

```sh
./tests/run.sh
```
