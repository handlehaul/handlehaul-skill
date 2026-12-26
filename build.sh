#!/usr/bin/env bash
# Builds dist/handlehaul-skill.zip with the skill folder at the root of the zip,
# the layout Claude.ai expects for an uploaded skill.
set -euo pipefail
cd "$(dirname "$0")"

SKILL_DIR="handlehaul"
OUT_DIR="dist"
ZIP="$OUT_DIR/handlehaul-skill.zip"

[ -f "$SKILL_DIR/SKILL.md" ] || { echo "missing $SKILL_DIR/SKILL.md" >&2; exit 1; }
head -1 "$SKILL_DIR/SKILL.md" | grep -qx -- '---' || { echo "SKILL.md must start with YAML frontmatter" >&2; exit 1; }
grep -q '^name: handlehaul$' "$SKILL_DIR/SKILL.md" || { echo "frontmatter name must be 'handlehaul'" >&2; exit 1; }
grep -q '^description: ' "$SKILL_DIR/SKILL.md" || { echo "frontmatter needs a description" >&2; exit 1; }

version=$(sed -n 's/^  version: "\(.*\)"$/\1/p' "$SKILL_DIR/SKILL.md")
[ -n "$version" ] || { echo "frontmatter needs metadata.version" >&2; exit 1; }
grep -q "^## $version " CHANGELOG.md || { echo "CHANGELOG.md has no entry for $version" >&2; exit 1; }

mkdir -p "$OUT_DIR"
rm -f "$ZIP"
zip -r -X -q "$ZIP" "$SKILL_DIR" -x '*.DS_Store'
echo "built $ZIP (version $version)"
unzip -l "$ZIP"
