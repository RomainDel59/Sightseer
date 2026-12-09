#!/usr/bin/env bash
# Copies the addon into the game's AddOns folder set in .env
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "$ROOT/.env" ]]; then
  echo "Missing .env file: copy .env.example to .env and set WOW_ADDONS_DIR." >&2
  exit 1
fi
# shellcheck source=/dev/null
source "$ROOT/.env"

if [[ -z "${WOW_ADDONS_DIR:-}" || ! -d "$WOW_ADDONS_DIR" ]]; then
  echo "WOW_ADDONS_DIR is not set or does not exist." >&2
  exit 1
fi

TARGET="$WOW_ADDONS_DIR/Sightseer"
rm -rf "$TARGET"
mkdir -p "$TARGET"
cp -r "$ROOT"/Sightseer.toc "$ROOT"/*.lua "$ROOT"/Bindings.xml "$ROOT"/Locales "$ROOT"/LICENSE "$TARGET"/

# The release packager fills in the version; a working copy is named after its last tag
VERSION="$(git -C "$ROOT" describe --tags --always --dirty 2>/dev/null || echo dev)"
sed -i "s/@project-version@/$VERSION/" "$TARGET/Sightseer.toc"

echo "Sightseer deployed."
