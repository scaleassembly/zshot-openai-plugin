# Content extraction (Markdown)

Extract rendered page content as Markdown with page chrome stripped.

## Quick examples

```sh
zshot https://example.com -f page.md
zshot https://example.com -t markdown
zshot https://example.com -f article.md --markdown-selector "article"
zshot https://example.com -f page.md --markdown-format gfm
zshot https://example.com -f page.md --markdown-no-title
```

## Useful flags

- `--markdown-selector <CSS>` — convert only the matched subtree such as
  `article` or `#main` to skip nav and footers.
- `--markdown-format <common|gfm>` — `common` default, or `gfm` for tables,
  strikethrough, and task lists.
- `--markdown-no-title` — omit the top-level `<title>` H1 heading.
- `--wait-for <BOUNDARY>` — wait for JS-rendered content such as `networkidle0`
  or `css:.article-body` before extracting, or `notext:Loading` to wait out a placeholder.

A URL that serves Markdown or plain text, such as a raw GitHub file, returns the file's
own text for `-t markdown` or `-t txt`. A Markdown file asked for as an image, PDF or HTML
is rendered as a formatted page.

Run `zshot --help document` for all options.
