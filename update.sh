#!/bin/bash -e
# Regenerates plugins/zshot and the OpenAI plugin submission ZIP from a zshot
# binary.
#
#   ./update.sh [path/to/zshot]     defaults to the zshot on PATH
#
# plugins/zshot/skills/zshot comes from that binary (`zshot --install-skill
# zshot.skill`); change it in zshot, not here. plugins/zshot/plugin.json is
# generated from plugin.template.json with the binary's version.
#
# The plugin ships only the skill. OpenAI's public directory does not accept
# lifecycle hooks, and only approved partners can list plugins with a local MCP
# server.
#
# Leaves committing and pushing to the caller.
cd "$(dirname "${BASH_SOURCE[0]}")"
ZSHOT_BIN="${1:-zshot}"
PLUGIN=plugins/zshot

VERSION="$("$ZSHOT_BIN" --version | sed -n '1s/^zshot //p')"
if [ -z "$VERSION" ]; then
  echo "error: $ZSHOT_BIN --version did not report a version" >&2
  exit 1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

"$ZSHOT_BIN" --install-skill "$WORK/zshot.skill"
unzip -q "$WORK/zshot.skill" -d "$WORK/skill"

rm -rf "$PLUGIN"
mkdir -p "$PLUGIN/skills"
mv "$WORK/skill/zshot" "$PLUGIN/skills/zshot"
sed "s/@VERSION@/$VERSION/" plugin.template.json > "$PLUGIN/plugin.json"
# Bundle this repo's license and icons; zshot ships its own license.
cp LICENSE "$PLUGIN/LICENSE"
mkdir -p "$PLUGIN/assets"
cp assets/icon.png "$PLUGIN/assets/icon.png"
cp assets/icon.png "$PLUGIN/assets/logo.png"

mkdir -p dist
ZIP="$PWD/dist/zshot-openai-plugin-$VERSION.zip"
rm -f "$ZIP"
( cd "$PLUGIN" && zip -q -r -X "$ZIP" . )

echo "zshot plugin $VERSION written to $PLUGIN"
echo "submission ZIP: $ZIP"
