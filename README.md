# ZShot plugin for ChatGPT and Codex

The [ZShot](https://zshot-cli.com) plugin for ChatGPT and Codex. It gives the
agent the `zshot` skill for browsing the web and capturing pages with the
`zshot` CLI.

## Install

In the Codex CLI:

```sh
codex plugin marketplace add scaleassembly/zshot-openai-plugin
```

Then install ZShot from `/plugins`.

The plugin requires the `zshot` CLI. Install it with `npm install -g @zshot/cli`,
or see <https://zshot-cli.com> for other platforms. In cloud environments, the
agent installs `zshot` automatically the first time a task needs it; set
`ZSHOT_LICENSE` in the environment variables to license it.

## This repository

`plugins/zshot` is generated from a `zshot` binary and committed on each ZShot
release. Do not edit it directly: the skill comes from `zshot`, and
`plugin.json` is generated from `plugin.template.json`.

Regenerate it from a local `zshot` binary with:

```sh
./update.sh [path/to/zshot]
```

The script also writes `dist/zshot-openai-plugin-VERSION.zip` for the
[plugin submission portal](https://platform.openai.com/plugins).
