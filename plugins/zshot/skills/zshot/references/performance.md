# Performance profiling (HAR, traces, pprof, console)

Capture network waterfalls, Chrome traces, JS CPU/memory profiles, and page
console output.

> HAR requires Standard; traces and pprof profiles require Pro.

## Outputs

- **HAR** (`.har`) — HTTP waterfall with timings, sizes, status codes, and headers.
- **Trace** (`.trace.json`) — Chrome DevTools timeline, frames, and screenshot filmstrip.
- **pprof** (`.cpu.pprof`, `.mem.pprof`) — JS sampling profiles for the main frame
  and same-origin iframes (workers and cross-origin iframes are excluded). Capture
  `.mem.pprof` at two `--wait-for` points to locate memory leaks.

## Quick examples

```sh
zshot https://example.com -f load.har
zshot https://example.com -f load.har --har-capture-bodies
zshot https://example.com -f page.trace.json
zshot https://example.com -f run.cpu.pprof
zshot https://example.com -f run.mem.pprof
```

## Additional assets

Record diagnostics alongside any primary output:

```sh
zshot https://example.com -f shot.png --har load.har --trace page.trace.json
zshot https://example.com -f clip.webm \
  --pprof-cpu run.cpu.pprof --pprof-memory run.mem.pprof
```

## Useful flags

- `--har-capture-bodies` — embed response bodies; `--archive-body-size-limit <BYTES>` caps size.
- `--har <PATH>`, `--trace <PATH>`, `--pprof-cpu <PATH>`, `--pprof-memory <PATH>` — additional assets.
- `--trace-no-screenshots`, `--trace-no-gzip`, `--trace-captures-navigation`.
- `--pprof-cpu-interval-us <US>` (default 1000), `--pprof-memory-interval-bytes <N>` (default 32768), `--pprof-no-gzip`.
- `--wait-for <BOUNDARY>` — `networkidle0`, `networkidle0:2`, or seconds.

## Reading the output

- **HAR**: standard HAR 1.2 JSON.
- **Trace**: open in `chrome://tracing` or https://ui.perfetto.dev.
- **pprof**: inspect with `go tool pprof run.cpu.pprof`, which needs Go. Memory profiles label
  their sample type `alloc_space` but count live retained bytes at stop time.

## Console messages

Page `console.log`/`warn`/`error` lines print to stderr at `--log-level info`
or higher (hidden at default `error`):

```sh
zshot https://example.com -f shot.png --wait-for 5 -l info 2>&1 | grep "CONSOLE LOG"
```

`--log-chrome-to-stderr` adds Chromium's own internal logs. Run
`zshot --help archive` and `zshot --help diagnostics` for all options.
