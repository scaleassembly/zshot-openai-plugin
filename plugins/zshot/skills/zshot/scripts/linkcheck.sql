-- Link check over a zshot SQLite crawl: every link a captured page offered that leads
-- nowhere good. One row per problem: the page, the link, and what is wrong with it.
WITH RECURSIVE
-- Each offered link, split at its fragment.
link AS (
    SELECT l.page_id, l.position, l.url, l.verdict, l.target_page_id,
           CASE WHEN instr(l.url, '#') > 0 THEN substr(l.url, 1, instr(l.url, '#') - 1) ELSE l.url END AS base,
           CASE WHEN instr(l.url, '#') > 0 THEN substr(l.url, instr(l.url, '#') + 1) END AS fragment
    FROM links l
),
-- Redirects the crawl followed, as absolute URLs, so a link to a moved page reaches it.
redirect AS (
    SELECT r.url AS from_url,
           CASE WHEN h.value LIKE 'http%' THEN h.value
                WHEN h.value LIKE '/%' THEN substr(r.url, 1, instr(substr(r.url, 9), '/') + 7) || h.value
                ELSE h.value END AS to_url
    FROM resources r JOIN headers h ON h.resource_id = r.id AND h.direction = 'response' AND h.name = 'location'
    WHERE r.status BETWEEN 300 AND 399
),
-- A link's URL followed through redirects, up to 10 hops.
hop(page_id, position, at, n) AS (
    SELECT page_id, position, base, 0 FROM link
    UNION ALL
    SELECT hop.page_id, hop.position, redirect.to_url, hop.n + 1
    FROM hop JOIN redirect ON redirect.from_url = hop.at WHERE hop.n < 10
),
landed AS (
    SELECT page_id, position, at FROM hop h
    WHERE n = (SELECT max(n) FROM hop h2 WHERE h2.page_id = h.page_id AND h2.position = h.position)
),
-- The page each link reaches: the crawl's own answer, else the page at its final URL.
target AS (
    SELECT link.*, coalesce(link.target_page_id, (
        SELECT p.id FROM pages p WHERE landed.at IN (p.requested_url, p.url) LIMIT 1)) AS reached
    FROM link JOIN landed USING (page_id, position)
),
-- Each fragment percent-decoded, as the browser matches it against ids.
decode(fragment, rest, hex) AS (
    SELECT DISTINCT fragment, fragment, '' FROM link WHERE fragment IS NOT NULL
    UNION ALL
    SELECT fragment,
           CASE WHEN substr(rest, 1, 1) = '%' THEN substr(rest, 4) ELSE substr(rest, 2) END,
           hex || CASE WHEN substr(rest, 1, 1) = '%' THEN upper(substr(rest, 2, 2)) ELSE hex(substr(rest, 1, 1)) END
    FROM decode WHERE rest <> ''
),
anchor AS (
    SELECT fragment, CAST(unhex(hex) AS TEXT) AS name FROM decode WHERE rest = ''
)
SELECT src.url AS page, t.url AS link,
       CASE
           WHEN t.verdict IN ('robots-disallowed', 'adblocked', 'unchecked') THEN 'not checked: ' || t.verdict
           WHEN t.verdict IN ('queued', 'seen') AND t.reached IS NULL THEN 'not captured'
           WHEN dst.failure IS NOT NULL THEN 'broken: ' || dst.failure
           ELSE 'missing anchor: #' || a.name
       END AS problem
FROM target t
JOIN pages src ON src.id = t.page_id
LEFT JOIN pages dst ON dst.id = t.reached
LEFT JOIN anchor a ON a.fragment = t.fragment
WHERE t.verdict NOT IN ('not-http', 'out-of-scope')
  AND (t.verdict IN ('robots-disallowed', 'adblocked', 'unchecked')
       OR t.reached IS NULL
       OR dst.failure IS NOT NULL
       -- An empty fragment and `#top` scroll to the top of any page.
       OR (a.name IS NOT NULL AND a.name <> '' AND lower(a.name) <> 'top'
           AND instr(dst.html, ' id="' || a.name || '"') = 0
           AND instr(dst.html, ' name="' || a.name || '"') = 0))
ORDER BY t.page_id, t.position;
