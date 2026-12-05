# Structure capture (HTML / MHTML)

Capture the post-JavaScript rendered DOM as standalone HTML or a self-contained
MHTML bundle.

## Formats (chosen by extension)

- `.html` — serialized rendered DOM.
- `.mhtml` / `.mht` — single-file offline bundle with inlined CSS and assets.

## Quick examples

```sh
zshot https://example.com -f page.html
zshot https://example.com -f page.mhtml
zshot https://example.com -f page.html --wait-for "css:#app .ready"
zshot https://example.com -f - -t html
```

## Useful flags

- `--wait-for <BOUNDARY>` — wait for dynamic rendering (`networkidle0`, `css:.sel`, `js:event`).
- `--javascript <CODE>` / `--javascript-file <PATH>` — mutate the DOM before capture.

For a replayable archive with full HTTP metadata, write `.warc.gz` or `.wacz`.
