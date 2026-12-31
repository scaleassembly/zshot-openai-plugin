# Running Playwright, Puppeteer, or WebDriver on zshot

> `--cdp` requires Pro. Replaying a script needs `node`.

`zshot --cdp` exposes zshot's browser over CDP. Passing a command after `--`
runs it with `ZSHOT_CDP_URL` set and exits with its status; passing `HOST:PORT`
alone prints the endpoint and listens.

```sh
zshot --cdp -- npx playwright test
zshot --cdp 127.0.0.1:9222
```

- Playwright: `chromium.connectOverCDP(process.env.ZSHOT_CDP_URL)`.
- Puppeteer: `puppeteer.connect({ browserWSEndpoint: process.env.ZSHOT_CDP_URL })`.
  Clients using `browserURL`, such as Lighthouse, require `--cdp-webdriver`.
- WebDriver: add `--cdp-webdriver` and set `goog:chromeOptions.debuggerAddress`
  to `ZSHOT_DEBUGGER_ADDRESS`. That endpoint is unauthenticated on loopback.

CDP pages inherit `--cdp` render flags, proxy, and IP filter; each client sees
only its own pages, prerendering is off, and WebDriver windows are emulated.
`--cdp-allow-external-attachment` lets a client attach to another's page by ID.

Recorded navigator scripts from `--navigator-captures-playwright` or
`--navigator-captures-puppeteer` connect to `ZSHOT_CDP_URL` when set and exit
non-zero on failure:

```sh
zshot --navigate "Reproduce the checkout bug" --navigator-type stdio \
  --navigator-captures-playwright replay.js https://shop.example
zshot --cdp -- node replay.js
BASE_URL=https://staging.shop.example zshot --cdp -- node replay.js
```
