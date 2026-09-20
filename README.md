# trace-tail

JSONL traces are easy to store and awkward to skim. This repo keeps a small
shell entry point, `bin/trace-tail`, that prints one aligned row per event so
you can follow a session without opening a log viewer or installing jq.

## Why it exists

Most trace dumps are flat JSONL: a timestamp, a level, an event name and a
message. Reading them raw means re-parsing quotes with your eyes. The helper
here pulls those four fields out with sed and lines them up in columns.

## Behaviour

- reads JSONL from a file or from stdin, one object per line
- pulls `ts`, `level`, `event` and `msg` with plain sed helpers
- pads the level column to five characters and the event column to thirteen
- truncates long messages at `max_message` from the config file
- adds a short note for ssh connect, auth and channel events
- prints the original line when `--raw` is passed
- counts filtered rows and reports them on stderr at the end

## Usage

```sh
./bin/trace-tail -f session.jsonl
./bin/trace-tail -f session.jsonl --level warn --limit 20
cat session.jsonl | ./bin/trace-tail --raw
```

Rows look like this:

```text
12:04:01  INFO   ssh.connect   alias=bastion ready
12:04:02  WARN   ssh.auth      retry 2 for alias=edge   [auth edge]
```

## Config

`config/trace-tail.json` holds the message width, the level aliases and the
ssh aliases worth naming. Missing keys fall back to defaults in
`lib/render.sh`, so a partial file is fine.

## Caveats

- sed extraction assumes flat objects; nested values come back empty
- long lines are truncated, never wrapped
- the level filter only knows the ranks defined in `lib/render.sh`

## Tests

```sh
./tests/run.sh
```
