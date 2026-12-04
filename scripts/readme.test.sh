#!/bin/sh
# Checks that the skill tables under README.md's "## Skills" name exactly the folders under skills/ that hold a SKILL.md.
# Reads both in place. Usage: sh scripts/readme.test.sh
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# The first cell of each table row in the Skills section, header and divider rows aside.
# A cell written `kstack:<name>` or `/kstack:<name>` becomes <name>; any other cell stays as written, so it fails below.
sed -n '/^## Skills$/,/^## /p' "$root/README.md" \
  | grep '^|' \
  | sed 's/^| *\([^|]*[^ |]\) *|.*/\1/' \
  | grep -v -e '^Skill$' -e '^-*$' \
  | sed 's/^`\/\{0,1\}kstack:\([a-z0-9-]*\)`$/\1/' \
  | sort -u > "$tmp/readme"

for f in "$root"/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  basename "$(dirname "$f")"
done | sort -u > "$tmp/skills"

comm -13 "$tmp/readme" "$tmp/skills" | sed 's/^/missing from README: /' > "$tmp/problems"
comm -23 "$tmp/readme" "$tmp/skills" | sed 's/^/no skill folder: /' >> "$tmp/problems"
if [ -s "$tmp/problems" ]; then cat "$tmp/problems"; exit 1; fi
echo "ok: README lists every skill"
