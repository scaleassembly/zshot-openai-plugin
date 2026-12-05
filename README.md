# ZShot plugin for ChatGPT and Codex

The [ZShot](https://zshot-cli.com) plugin for ChatGPT and Codex. It gives the
agent the zshot skill, which drives the `zshot` CLI.

## Install

In the Codex CLI:

```
codex plugin marketplace add scaleassembly/zshot-openai-plugin
```

Then install ZShot from `/plugins`.

The skill drives the `zshot` CLI. Install it with `npm install -g @zshot/cli`,
or see <https://zshot-cli.com> for other platforms. In a cloud environment the
agent installs it when a task first needs it; to license it there, set
`ZSHOT_LICENSE` in the environment's variables.

## This repository

`plugins/zshot` is generated from a zshot binary and committed on each ZShot
release. Do not edit it here: the skill comes from zshot, and `plugin.json` from
`plugin.template.json`.

```sh
./update.sh [path/to/zshot]
```

The script also writes `dist/zshot-openai-plugin-VERSION.zip`, the archive the
[plugin submission portal](https://platform.openai.com/plugins) takes.
