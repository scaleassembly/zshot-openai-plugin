# Content extraction (Markdown)

To read an article, documentation or a post, add `--reader-mode`: the output is the article with
its title, byline and date, in about half the tokens of the whole page.

## Quick examples

```sh
zshot https://example.com/post -t markdown --reader-mode
zshot https://example.com -f page.md
zshot https://example.com -t markdown
zshot https://example.com -f article.md --markdown-selector "article"
zshot https://example.com -f page.md --markdown-format gfm
zshot https://example.com -f page.md --markdown-no-title
```

## Reader mode or the whole page

- `--reader-mode` finds the article itself. When it finds none it gives the page's main
  element, and when there is no main element, the whole page. `--log-level info` says which.
- Take the whole page, without the flag, for search results, product grids, front pages, apps and
  forms, and to list a page's links or every comment of a thread.
- `--markdown-selector "article"` converts exactly the element you name. Use it when you know the
  page's markup or want a part that is not the article. Give one of the two.
- Reader mode leaves out embedded frames, videos in them included. For a missing
  part, run again without the flag.

## Useful flags

- `--reader-mode` — the article alone. It works for `markdown`, `txt`, `html`, `axtree`,
  `llm_text`, `llm_json`, images, video and `pdf`. In a navigation it makes `READ` give the
  article, and in an archive it makes each page's text the article's.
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
