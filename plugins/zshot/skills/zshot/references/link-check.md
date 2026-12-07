# Link check (SQLite crawl)

Find broken pages, unreached URLs, and missing anchors by crawling a site into
SQLite and reading its `link_problems` view.

> Crawling and SQLite output require a Pro license.

## 1. Crawl the site

```sh
zshot https://docs.example.com/ -t sqlite -f site.sqlite \
  --crawl-links --crawl-link-depth 20 --crawl-max-links 5000
```

Pages at the max `--crawl-link-depth` do not record outgoing links; verify
`SELECT max(depth) FROM pages` is below the configured depth. Use
`--crawl-allow-url` to include additional hosts such as a docs subdomain.

## 2. Find broken links

Read the `link_problems` view with any SQLite 3.41 or later client:

```sh
sqlite3 -header -column site.sqlite "SELECT * FROM link_problems"
```

Each row reports `(page, link, problem)`:

- `broken: HTTP 404` or other failure — target failed after redirects.
- `missing anchor: #name` — target lacks an `id` or `name` matching the fragment post-JS.
- `not captured` — admitted link skipped because `--crawl-max-links` was reached.
- `not checked: robots-disallowed`, `adblocked`, or `unchecked` — skipped by crawl policy.

Off-host and non-HTTP links (`mailto:`, etc.) are excluded. Empty fragments and
`#top` always match.

## Other questions

```sql
-- Links to other sites, which the crawl did not load.
SELECT DISTINCT url FROM links WHERE verdict = 'out-of-scope' ORDER BY url;

-- Which pages link to a given page.
SELECT p.url FROM links l JOIN pages p ON p.id = l.page_id
WHERE l.target_page_id = (SELECT id FROM pages WHERE requested_url = 'https://docs.example.com/old');
```

## Schema and crawl flags

Tables: `pages`, `resources`, `payloads`, `page_resources`, `links`, `headers`.
Views include `link_problems`.
Full schema: https://zshot-cli.com/schemas/sqlite/latest.sql.

- `--crawl-allow-url <GLOB>` / `--crawl-deny-url <GLOB>` — filter discovered URLs.
- `--crawl-concurrency <N>` — parallel browsers; defaults to CPU count.
- `--crawl-delay <SECS>` — minimum delay between loads on one host; default `1`.
