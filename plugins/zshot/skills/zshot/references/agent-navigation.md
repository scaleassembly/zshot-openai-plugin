# Navigator frames and actions

A navigator session shows you the page as a text frame each turn and takes one
action back. This file covers what a frame holds and what you can reply. For how
frames reach you, read [navigation-sessions.md](navigation-sessions.md) with a
zshot MCP or HTTP server, or [navigation-stdio.md](navigation-stdio.md) with the
CLI.

> Requires Pro. Pages opting out of AI via `noai` or `Content-Signal: ai-input=no`
> end the run with exit 18: report the opt-out instead of retrying.

## Contents

- Frames
- Actions
- Filling a form
- Data, credentials, uploads, and downloads
- Scope and goals
- Recording video and replay scripts

## Frames

A frame holds the goal, the URL, the accessibility tree, and the actions
available, with a screenshot attached.

- The accessibility tree lists elements as `@eN [role] "name"`. An element keeps
  its ref from frame to frame while the page has it. Look at the screenshot only
  when pixels are needed.
- A compact frame holds only the sections that changed since the last one, and its
  first line names the sections that did not. `## Page Content Changes` and
  `## Available Action Types Changes` give lines that went as `-` and came as `+`.
  Reply `FULL_FRAME` for every section in full; it spends no step. MCP sessions
  send compact frames; `--navigator-frames compact` asks for them elsewhere, and
  `full` turns them off.
- Reply with **one** action plus a brief rationale. Put the element ref and value
  on the action line to avoid follow-up frames:

```
CLICK @e7
Open the pricing link
```

A reply that does not parse is asked again with the reason appended.

## Actions

- `CLICK @e7`, `CHECK @e7`, `UNCHECK @e7` — activate links/buttons or toggle checkboxes/radios.
- `FILL @e7: text` — types with real key events and blurs the field (comboboxes
  keep focus). Supports `credential:NAME`, `data:NAME`, `unknown: reason`, and
  `FILL_AND_CONFIRM @e7: …` to press Enter. Encode newlines as `\n` and tabs as
  `\t` (only `(multiline)` fields keep newlines).
- `CLEAR @e7` — empties a text field that holds a value.
- `SELECT @e7: Blue` / `MULTI_SELECT @e7: Blue, Red` — pick dropdown options.
- `ATTACH_FILE @e7: file:resume` — attach a `--navigator-file` entry (use
  `@chooser` when a button opened a file chooser).
- `FILL_FORM FORM0` — fills several fields at once, then clicks the form's
  submit button. See [Filling a form](#filling-a-form).
- `REQUEST_CREDENTIALS FORM0`, or `REQUEST_CREDENTIALS @e21` naming one of the
  form's fields — asks the user's query helper for the form's credentials;
  zshot types what is granted without submitting. Offered only when a query
  helper is configured. Split one-time code boxes are one field, and a granted
  code goes one character to each box. See
  [Data, credentials, uploads, and downloads](#data-credentials-uploads-and-downloads).
- `PRESS_KEY Key` — sends a key or combo (`Tab`, `Shift+Tab`, `Enter`, `Escape`,
  `Control+A`) to the focused element.
- `KEY_DOWN Key` / `KEY_UP Key` — hold a modifier across clicks/keys; released
  on navigation. `FILL` is withheld while keys are held.
- `NOTE text` — persists up to 20 notes (max 2,000 chars each) across frames
  and into `--llm-format-model` extraction. Costs no step.
- `READ` — the page's text as Markdown, for the next frame. With `--reader-mode` it is
  the page's article alone.
- `READ_REFERENCE N` / `ADD_REFERENCE @e7` — inspect or save references (costs
  no step, up to 4 per step; after 3 consecutive reading steps, pauses 5 steps).
  Reply `NOTE …` or `SKIP_NOTE` after reading.
- `RUN_SCRIPT N` — run a `--navigator-script` entry on the current page; its
  result comes back as JSON under `## Script Result` for that step only, so
  `NOTE` what you need (costs no step, up to 4 per step).
- `SCROLL UP|DOWN|LEFT|RIGHT <px> [@eN]` / `SCROLL TO @e7` — scroll page,
  element, or bring ref into view. A panel marked `rows loaded` or `only partly
  loaded` holds more than the frame lists: scroll it before deciding that a row
  is missing.
- `POINTER_DOWN` / `POINTER_MOVE` / `POINTER_UP` with `@eN` or `x:y` — hover
  and drag; use `WAIT` between down and up to hold.
- `GOTO_URL https://example.com/page` — open an address in place of the page.
  Offered only with `--navigator-allows-goto-url`, for addresses in scope.
- `NAVIGATE_TO_TAB N` / `NAVIGATE_TO_WINDOW N` — switch to an opened tab/window.
- `DONE` — finish navigation and capture. `IMPOSSIBLE` — abort when the goal
  cannot be met. A session over MCP or HTTP ends with its finish call instead.
- `RESTART` — reload the start URL.

Unparseable replies are re-asked a few times with the error reason appended
rather than immediately failing the run.

## Filling a form

`FILL_FORM FORM0` names the form by the ID the frame gives it. Without an ID, a
page with several forms asks which one first. The next frame lists the form's
unfilled fields:

```
## Unfilled Fields
- Full name
- Email
- Single (radio)
- Digital assets (checkbox)
```

Reply with one `label: value` line per field to fill, and leave out the rest:

```
Full name: Ada Lovelace
Email: data:email
Single: checked
Digital assets: unchecked
```

- A value is literal text, `credential:NAME`, `data:NAME`, or `file:NAME`.
- A checkbox, radio or switch takes `checked` or `unchecked`.
- zshot fills the fields, then clicks the form's submit button. To fill without
  submitting, use `FILL` and `CHECK` on each field.
- The next frame confirms the fill under `## Current State`, naming each line it
  left out and why:

```
- Your last action, FILL_FORM, filled 4 of 5; not filled: "Country" (no field has this label).
```

## Data, credentials, uploads, and downloads

Applies to all navigator types:

- `--navigator-data "k=v"` / `--navigator-data-json <JSON|PATH|URL>` — non-secret
  task facts shown in every frame under `## Your Data`; reference exact values
  with `data:NAME` (nested JSON uses dot notation). Names are case-insensitive and
  shown in lowercase: `Release.EN-US` is listed, and filled, as `release.en-us`.
- Credentials are secrets zshot types for you; you see `credential:NAME`, never
  the value. They are scoped to the start site unless
  `--navigator-credential-origin "k=glob"` widens them. Four sources:
  - `--navigator-credential "k=v"` — a value given up front.
  - `--navigator-credential-env "k=ENV"` (CLI only) — read from an environment
    variable.
  - `--navigator-credential-helper "k=CMD|URL"` (CLI only) — a command or URL that
    provides a credential when requested, such as `op read`.
  - `--navigator-credential-query-helper "CMD|URL"` (CLI only) — a command or URL
    queried for the credentials a page needs, such as a password manager's autofill. `REQUEST_CREDENTIALS` sends it the
    form's site, page, submit URL and fields; it answers with values for any of
    them, and may hold the call while a person approves
    (`--navigator-credential-query-timeout`, default 120 s).
- `--navigator-passkey-helper "CMD|URL"` (CLI only) — one helper that answers
  the page's passkey requests as the authenticator, on the start URL's site or
  the sites of a `--navigator-credential-origin "glob"` rule. Choose the page's
  passkey sign-in and the helper signs; your next frame says how the request
  ended, with the helper's message when it declined.
- When a page needs a credential you were not given: choose
  `REQUEST_CREDENTIALS` if it is offered. Otherwise ask the user to supply it
  through one of the sources above.
- `--navigator-file "name=PATH|data:…|https://…"` — files for `ATTACH_FILE`.
- `--navigator-reference "Title=PATH|URL|data:…"` — reference documents for
  `READ_REFERENCE`.
- `--navigator-script "Title=PATH|URL|data:…"` — JavaScript for `RUN_SCRIPT`,
  the body of an async function whose return value is the result. The title
  is free text telling the navigator what the script gives it.
- Signed-in sites: use `--storage-*-profile`, described under "Signed-in sites
  and storage" in SKILL.md.
- Pages that are not HTML: a Markdown file is a formatted page with links to follow, a
  text or JSON file is read as its text, and an image page says so and is shown to a
  model that sees pictures.
- PDF forms & downloads: navigated PDFs render as fillable forms, each page's
  fields one form for `FILL_FORM`; use `-t download -f out.pdf` to save filled
  PDFs or triggered file downloads (`--pdf-password` opens locked PDFs), and
  `-t txt` on a filled PDF to read its values back.

## Scope and goals

Scope defaults to the start origin; widen with `--navigator-initial-scope domain`
or `--navigator-allow-url <GLOB>`. `--navigator-allows-goto-url` lets the navigator
open an address in scope without a link to it; add `--navigator-allow-url '*'` for
research across sites. `--navigator-goal` (`url:`, `css:`, `text:`,
`notext:`, `regex:`, `js:`) ends the session automatically when matched.

## Recording video and replay scripts

- **Video**: `--navigator-captures-video PATH` records actions without decision
  pauses. Add `--navigator-video-shows-captions`, `--navigator-video-shows-pointer`,
  and `--navigator-video-captions-position` (`top`, `center`, or CSS `inset()`/`rect()`).
  Use `.mp4` on macOS for live playback; `.webm` on Linux.
- **Script**: `--navigator-captures-playwright PATH` or
  `--navigator-captures-puppeteer PATH` exports a standalone replay script (typed values,
  including credentials, in plain text; supports `BASE_URL` override; `--navigator-goal` becomes the final
  wait). Replay with `zshot --cdp -- node script.js`.
