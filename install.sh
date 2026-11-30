#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
addons="${LEGENDARYMIR_ADDONS:-$HOME/.local/share/LegendaryMir/game/etc/addons}"
[ -d "$addons" ] || { echo "No addons folder at $addons (set LEGENDARYMIR_ADDONS)"; exit 1; }
rm -rf "$addons/better_people"
cp -r "$here/better_people" "$addons/better_people"
echo "better_people copied to $addons/better_people (type /reload in the game)"
