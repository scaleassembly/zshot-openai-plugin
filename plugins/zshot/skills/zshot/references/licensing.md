# Licensing, leases, and installing in a workspace

## Tiers

Still images, HTML, MHTML, Markdown, text, downloads, and skill installation are
free. Paid tiers are marked in `zshot --help`: PDF, animated images, video, HAR,
AXTree, and WARC require Standard; traces, pprof, navigation, `llm_text`,
`llm_json`, crawling, WACZ, SQLite, and server/`--cdp` modes require Pro.

- **Pro trial**: run `zshot --trial`, give the user the URL, then activate the
  emailed key with `zshot --license-key KEY`.
- **Cloud workspace lease**: borrows the user's license for 30 days without
  storing a key or consuming a machine slot:
  1. Run `zshot --license-lease`. It prints a code and waits one minute.
  2. Have the user run `zshot --license-lease-confirm CODE` on a licensed machine.
  3. Exit 21 means unconfirmed; re-run `zshot --license-lease` in the same
     workspace and home directory within 10 minutes to resume waiting. Exit 0
     means licensed.
- **Offline workspace lease**: when `zshot-licensing.com` is unreachable,
  `zshot --license-lease` prints a `ZLR1.…` request and exits 21. Give the user
  the printed `zshot --license-lease-confirm ZLR1.…` command, then run the
  `zshot --license-lease-accept …` command they return.
- **Ephemeral sessions**: have the user run `zshot --license-lease-export` once
  and set the printed `ZSHOT_LICENSE_JSON_BASE64` as a workspace secret.

If you have shell access to a licensed machine, run `--license-lease-confirm`
there directly. A license allows 10 active 30-day leases.

## Installing in a container or cloud workspace

```sh
npm install -g @zshot/cli
zshot --container https://example.com -f shot.png
```

`npx @zshot/cli` runs zshot without installing it.

Give sandboxes full outbound network access so zshot can load target pages.
If the sandbox routes traffic through an HTTP proxy, page loads pick it up
from `HTTPS_PROXY`, `HTTP_PROXY`, `ALL_PROXY`, and `NO_PROXY`; also pass
`--proxy-non-browser-requests` so license checks and `robots.txt` fetches
use the proxy too. "The proxy refused the connection to HOST" means the
sandbox's proxy does not allow that host: tell the user instead of retrying.

Setting `ZSHOT_CONTAINER=1` and `ZSHOT_PROXY_NON_BROWSER_REQUESTS=1` in the
workspace environment replaces `--container` and
`--proxy-non-browser-requests` on every run and applies to host-started
zshot MCP servers as well.

A sandbox has its own timezone and locale, often UTC and `C`, and pages render
dates, numbers, and language by them. Unless the user says otherwise, give the
workspace the user's own: set `TZ`, `LANG`, and any `LC_*` the user has when
you create it, and pass `--emulate-timezone` and `--accept-language` on zshot
runs. Read the values from the user's machine, or ask.

Other platform downloads: <https://zshot-cli.com/download/>.
