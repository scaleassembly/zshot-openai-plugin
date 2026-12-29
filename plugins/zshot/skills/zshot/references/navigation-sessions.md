# Driving a navigator session through MCP or HTTP

Drive a navigator session one call at a time through a zshot server. Read
[agent-navigation.md](agent-navigation.md) first for frames and actions.

> Requires Pro.

Each response returns the frame, any inline screenshot, `session`, and `seq`.

| Step | MCP tool | HTTP |
|------|----------|------|
| Start with `render` parameters plus `navigate` | `zshot:session_start` | `POST /sessions/start` |
| Answer frame `seq` with one action | `zshot:session_act` | `POST /sessions/act` |
| End and get the output | `zshot:session_finish` | `POST /sessions/finish` |

- Pages opened in one session share its cookies. Start with
  `navigator_allows_goto_url: true` when you know the addresses to visit, such as
  several pages of one site, and open each with `GOTO_URL <address>`.
- A page that answers with an HTTP error opens the session, and the frame states the
  status. `fail: true` refuses it instead.
- `session_act` takes `session`, `seq`, and `reply`. Stale `seq` values are
  no-ops returning the current frame.
- An MCP session's frames after the first are compact, so keep each frame you are
  sent. `navigator_frames: "full"` at start sends every section in every frame, and
  `"compact"` gives an HTTP session compact frames. Reply `FULL_FRAME` in
  `session_act` for every section again.
- `session_finish` takes `session`, `outcome` (`done` or `impossible`),
  `statement` for `goal` output, or `discard: true`. Use finish instead of
  `DONE`/`IMPOSSIBLE`.
- Finish returns the session's `output_type`, with `with_*` assets as resource
  links over MCP or `Link` headers over HTTP. If finish returns another frame,
  answer it and finish again.
- Idle sessions close after 5 minutes by default.

## Contents

- Workflow
- Example: fill a PDF form and record it

## Workflow

1. Start the session with the goal in `navigate` and the start `url`. Allow other
   origins the task crosses with `navigator_allow_url`.
2. Read the frame, then act on it with its `seq`. Repeat for each frame.
3. Before finishing, confirm the current frame shows the goal is met.
4. Finish with `outcome: done` and a `statement` of the result. If finish returns
   a frame, answer it and finish again.

## Example: fill a PDF form and record it

Start with `zshot:session_start`. `output_type: "download"` makes finish return
the filled PDF, and `with_navigator_video` records the session:

```json
{
  "url": "https://example.com/forms/w-9.pdf",
  "navigate": "Fill in the form for Ada Lovelace",
  "output_type": "download",
  "with_navigator_video": true
}
```

The frame lists each page's fields as a form. Reply through `zshot:session_act`
with `FILL_FORM FORM0`, then answer the next frame with the labels copied
exactly from its `## Unfilled Fields` list:

```
Name (as shown on your income tax return): Ada Lovelace
Individual/sole proprietor: checked
```

- Match a field by its exact label or its `@eN` ref, never by its position or
  line number: a dollar field and a checkbox can share a line.
- For fields that share a label, use `FILL @e12: 1,200.00` or `CHECK @e13` on
  the ref instead.
- The next frame's `FILL_FORM` line under `## Current State` names any value
  left out. Fix those before finishing.

Finish with `zshot:session_finish` and `outcome: done`. The result links the
filled PDF and the video, and a local server names each file's path on disk.
