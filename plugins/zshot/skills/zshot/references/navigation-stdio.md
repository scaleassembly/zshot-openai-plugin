# Driving a navigator session from the CLI (stdio)

The `stdio` navigator sends each frame over an fd or FIFO and reads your action
back. Read [agent-navigation.md](agent-navigation.md) first for frames and
actions.

> Requires Pro. Unix-only and CLI-only.

## Contents

- Quick start
- Endpoints
- Frame protocol
- Driving from shell commands
- `goal` output and `stdio` extraction
- Your tokens in the user's history

## Quick start

```sh
zshot --navigate "Find the pricing page" \
  --navigator-type stdio \
  --navigator-max-steps 20 \
  -f result.png \
  https://example.com
```

Bare `stdio` reads stdin and writes stdout, with logs on stderr, so capture to
`-f`. From shell tool calls, use named pipes as "Driving from shell commands"
shows.

## Endpoints

- `stdio` — stdin/stdout.
- `stdio://3` — single bidirectional fd such as a `socketpair`.
- `stdio://?rfd=3&wfd=4` — separate inherited fds.
- `stdio://?read=/in.fifo&write=/out.fifo` — named pipes.

Requires exactly one URL. If both navigator and formatter use `stdio`, they
share the channel. Append `?timeout=<secs>` to configure reply timeout (default
60s; `0` disables).

## Frame protocol

Each frame ends with `<<END>>`, and its screenshot is a temporary file:

```
<prompt: goal, URL, accessibility tree, available actions>
<img src="file:///tmp/.../screenshot-3.png">
<<END>>
```

`--navigator-frames compact` sends, after the first frame, only the sections that
changed; reply `FULL_FRAME` for every section again.

End your reply with `<<END>>` or a blank line:

```
CLICK @e7
Open the pricing link
<<END>>
```

## Driving from shell commands

Use two FIFOs with a background `sleep` holding the input pipe open so zshot
does not hit EOF between turns:

```sh
nav=$(mktemp -d) && mkfifo "$nav/in" "$nav/out" && echo "$nav"
sleep 86400 > "$nav/in" & echo $! > "$nav/holder"
cat "$nav/out" >> "$nav/frames.txt" &
(zshot --navigate "Find the pricing page" \
   --navigator-type "stdio://?read=$nav/in&write=$nav/out&timeout=600" \
   -t goal -f "$nav/result.txt" https://example.com \
   > "$nav/zshot.log" 2>&1; echo $? > "$nav/exit") &
```

Wait for and read each frame:

```sh
until grep -qx '<<END>>' "$nav/frames.txt" || [ -f "$nav/exit" ]; do sleep 1; done
cat "$nav/frames.txt"; : > "$nav/frames.txt"
```

Send your reply:

```sh
printf '%s\n' 'CLICK @e7' "Open the pricing link" '<<END>>' > "$nav/in"
```

When `$nav/exit` appears, kill the holder with `kill "$(cat "$nav/holder")"`.
Exit `0` follows `DONE`, `9` follows `IMPOSSIBLE` (or `0` with
`--navigator-renders-when-impossible`). Check `$nav/zshot.log` on errors.

## `goal` output and `stdio` extraction

- Omitting `-t`/`-f` on a navigation writes `goal` text: your lines after `DONE`,
  or `OK` if empty. Under bare `stdio`, stdout carries protocol frames, so the text
  goes to a `zshot-*.goal.txt` file, or to the path `-f` names.
- `--llm-format-model stdio` (inferred automatically when using a stdio navigator
  with `llm_text`/`llm_json`) sends a final extraction frame on the same channel
  so you can format the result with full session context.

## Your tokens in the user's history

When history recording is enabled via `--history` or `zshot.toml`, zshot cannot observe the
tokens you spend driving a `stdio` run and prints the recorded row to stderr on exit:

```
History: row 42 in /home/me/.local/state/zshot/history.sqlite
```

If your harness exposes exact token usage for the run, update that row once after zshot exits.
Fill in `VALUES` and `WHERE id = ...` from the stderr line; `input` includes both cache
counts:

```sql
WITH mine(provider, model, calls, input, output, cache_read, cache_write) AS (
  VALUES ('anthropic', 'claude-fable-5-2', 6, 48210, 1930, 41000, 5200)
)
UPDATE history SET
  input_tokens       = COALESCE(input_tokens, 0)       + (SELECT input FROM mine),
  output_tokens      = COALESCE(output_tokens, 0)      + (SELECT output FROM mine),
  cache_read_tokens  = COALESCE(cache_read_tokens, 0)  + (SELECT cache_read FROM mine),
  cache_write_tokens = COALESCE(cache_write_tokens, 0) + (SELECT cache_write FROM mine),
  llm_usage = json_insert(COALESCE(llm_usage, '[]'), '$[#]', json((
    SELECT json_object(
      'source', 'agent', 'provider', provider, 'model', model, 'calls', calls,
      'input_tokens', input, 'output_tokens', output,
      'cache_read_tokens', cache_read, 'cache_write_tokens', cache_write)
    FROM mine)))
WHERE id = 42;
```

Pipe the statement to `sqlite3 -cmd '.timeout 2000' PATH`. Only record real counts from your
harness—skip the update if exact usage is unavailable or no `History:` line was printed.
