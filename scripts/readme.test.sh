#!/bin/sh
# Checks that the skill tables under README.md's "## Skills" name exactly the folders under skills/ that hold a SKILL.md.
# Reads both in place. Usage: sh scripts/readme.test.sh
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# The first cell of each table row in the Skills section, as a bare skill name.
sed -n '/^## Skills$/,/^## /p' "$root/README.md" \
  | grep '^|' \
  | sed -n 's/^| *`\/\{0,1\}kstack:\([a-z0-9-]*\)`.*/\1/p' \
  | sort -u > "$tmp/readme"

for f in "$root"/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  basename "$(dirname "$f")"
done | sort -u > "$tmp/skills"

status=0
for name in $(comm -13 "$tmp/readme" "$tmp/skills"); do
  echo "missing from README: $name"
  status=1
done
for name in $(comm -23 "$tmp/readme" "$tmp/skills"); do
  echo "no skill folder: $name"
  status=1
done
[ "$status" = 0 ] || exit 1
echo "ok: README lists every skill"
