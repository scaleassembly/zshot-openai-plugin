# Site archival (WARC / WACZ / SQLite)

Archive a page or crawl a site with full HTTP request/response bodies for
replay or SQL analysis.

> WARC requires Standard; WACZ, SQLite, and crawling require Pro.

## Formats and additional assets

- `.warc` / `.warc.gz` — gzipped WARC records with bodies, screenshot, and metadata.
- `.wacz` — replay-ready zip bundling WARC, CDXJ index, and page list for ReplayWeb.page.
- `.sqlite` — searchable SQLite database with HTML, text, screenshots, HTTP
  exchanges, revisit status, and discovered links.
- `--archive-cdx <PATH>` — write a CDXJ index alongside a WARC for pywb.
- `--warc <PATH>` / `--sqlite <PATH>` — write an archive alongside another output.
- `--reader-mode` — keep each page's article as its text, without navigation, ads and
  sidebars, to search or read a crawl of articles or documentation. The HTML,
  screenshot, links and responses stay the page's own.

## Quick examples

```sh
zshot https://example.com -f page.warc.gz
zshot https://example.com -f site.wacz
zshot https://example.com -f site.wacz --crawl-links --crawl-link-depth 2
zshot https://example.com/sitemap.xml -f site.warc.gz --crawl-url-is-sitemap

zshot https://example.com -f site.sqlite --crawl-links --reader-mode
sqlite3 site.sqlite "SELECT p.url, snippet(pages_fts, 1, '[', ']', '…', 10)
  FROM pages_fts JOIN pages p ON p.id = pages_fts.rowid WHERE pages_fts MATCH 'text:pricing'"
```

## Querying a SQLite archive

Tables: `pages`, `resources`, `payloads`, `page_resources`, `links`, `headers`
(lowercased names), plus FTS tables `pages_fts` and `payloads_fts`. Views:
`page_summary`, `page_resources_v`, `revisits_v`, `link_problems`. Full schema:
https://zshot-cli.com/schemas/sqlite/latest.sql.

## Crawling flags (Pro)

- `--crawl-links` — follow same-site links; bound with `--crawl-link-depth <N>`
  and `--crawl-max-links <N>`.
- `--crawl-allow-url <GLOB>` / `--crawl-deny-url <GLOB>` — filter discovered URLs.
- `--crawl-url-is-sitemap` — crawl every URL in an XML or text sitemap.
- `--crawl-concurrency <N>` — parallel browsers sharing cache and cookies; defaults to CPU count.
- `--crawl-delay <SECS>` — minimum delay between loads on one host; default `1`,
  or a longer `robots.txt` `Crawl-delay`. A given value overrides robots.txt.
- Honors `robots.txt`, `nofollow`, `noindex`, and `noarchive`; linked downloads
  are captured into the archive. A refusal names `--skip-robot-instructions`; pass
  it only when the user asks to continue.
- Text, Markdown, image and PDF pages are archived as pages with their own
  response as the document; links in a Markdown page are followed.

Run `zshot --help archive` for all options.
