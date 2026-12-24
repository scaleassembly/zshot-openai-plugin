# QA testing a site

Run a flow once with a navigator to produce a replayable regression script and
an annotated video, then replay the script on future changes via `--cdp`.

> Navigation and `--cdp` require Pro. Replay needs `node`. SKILL.md names the
> navigator references to read first.

## 1. Run and record the flow

```sh
zshot --navigate "Add the blue mug to the cart and check out as the test user" \
  --navigator-type stdio \
  --navigator-credential username=qa@example.com \
  --navigator-credential-env password=QA_PASSWORD \
  --navigator-goal 'css:#order-confirmation' \
  --navigator-captures-playwright checkout.spec.js \
  --navigator-captures-video checkout.mp4 \
  --navigator-video-shows-captions --navigator-video-shows-pointer \
  -t goal -f checkout.goal.txt \
  https://staging.shop.example
```

- `--navigator-type stdio` lets you drive; pass a model connection such as
  `anthropic` to delegate.
- `--navigator-goal` (`url:`, `css:`, `text:`, `notext:`, `regex:`, `js:`) sets an
  objective pass/fail check and becomes the script's final assertion.
- `--navigator-captures-puppeteer` generates a Puppeteer script instead.
- Recorded scripts store typed values, including credentials, in plain text; use
  test accounts.
- Exit code `0` means passed; `9` means failed with the reason on stderr. Failed
  runs omit `-f` output but still write the video.

## 2. Replay via `--cdp`

```sh
zshot --cdp -- node checkout.spec.js
BASE_URL=https://pr-142.shop.example zshot --cdp -- node checkout.spec.js
```

- Scripts exit non-zero on step or assertion failure for CI integration.
- `BASE_URL` retargets the script to another environment.
- Pass runtime flags (`--device`, `--user-agent`, `--proxy-server`) to
  `zshot --cdp`; the script header records the original command line.
- Existing suites run the same way: `zshot --cdp -- npx playwright test`.

When UI changes break replay, re-run step 1 to regenerate the script and compare
the videos.

## 3. Video evidence

`--navigator-captures-video PATH` records actions without decision pauses:
- `--navigator-video-shows-captions` overlays the navigator's reasoning.
- `--navigator-video-shows-pointer` highlights click and tap coordinates.
- Use `.mp4` on macOS for incremental playback while recording; use `.webm` on Linux.

## 4. Report the run

Include in your report:
- Verdict, exit code, and failure reason if failed.
- Video path, script path, and replay command.
- Any steps requiring retries or workarounds.
