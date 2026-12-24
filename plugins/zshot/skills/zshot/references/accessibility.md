# Accessibility audit (AXTree and vision simulation)

Export the page's accessibility tree to audit ARIA roles, accessible names,
headings, landmarks, and form labels, or simulate vision deficiencies.

> AXTree output requires a Standard license.

## Quick examples

```sh
zshot https://example.com -f page.axtree.json
zshot https://example.com -f page.json -t axtree_json
zshot https://example.com -f page.axtree.txt
zshot https://example.com -f page.axtree.json --wait-for "css:main"
```

`.axtree.json` selects `axtree_json` and `.axtree.txt` selects `axtree`.
Includes hidden accessibility nodes by default; pass `--axtree-only-visible`
for visible elements only.

## Output structure

`axtree_json` is an object with `page_title`, `url` and `roots`. Each node holds a
`ref` and `role`, and where it has them `name`, `value`, `url`, `state`, `attrs`,
`bounds` and nested `children`.

Audit checklist:
- Interactive controls (`button`, `link`, `textbox`) with empty `name`.
- `heading` hierarchy without skipped levels.
- Landmarks: `navigation`, `main`, `banner`, `contentinfo`.
- `image` nodes missing `name` (alt text).
- Form controls (`textbox`, `checkbox`, `combobox`) with label names.

## Simulating vision deficiencies

Pass `--emulate-vision-deficiency <TYPE>` with a screenshot to check contrast
and color-only indicators:

```sh
zshot https://example.com -f deuteranopia.png \
  --emulate-vision-deficiency deuteranopia
zshot https://example.com -f blurred.png \
  --emulate-vision-deficiency blurredVision
```

Values: `blurredVision`, `reducedContrast`, `achromatopsia`, `deuteranopia`,
`protanopia`, `tritanopia`. Free flag; works with any output type.

## Audit with axe through a navigator

> Navigation requires a Pro license.

A navigator runs the axe-core rules on the page and reports what they find.
Give it the audit script with `--navigator-script` and ask for the violations:

```sh
zshot https://example.com -t goal --navigator-type "$NAVIGATOR" \
  --navigate "Report the accessibility violations on this page" \
  --navigator-script "axe accessibility audit, JSON violations for this page=https://zshot-cli.com/scripts/axe-audit.js"
```

The navigator replies `RUN_SCRIPT 1` and reads the result: `violations` and
`incomplete`, each rule with its `id`, `impact`, `help`, `helpUrl` and up to
five failing nodes as a CSS `target` and a `failureSummary`, plus the count of
rules that `passed`. A goal can send it through a flow first, such as signing
in or opening a dialog, and audit the page it reaches.

When driving the navigator yourself over stdio, add the same flag and reply
`RUN_SCRIPT 1` on the page to audit. See
[agent-navigation.md](agent-navigation.md).

