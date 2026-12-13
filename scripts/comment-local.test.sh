#!/bin/sh
# Proves comment-local.sh on a throwaway repo whose .scratch links to a temp Local home. Needs jq and git.
# Usage: sh comment-local.test.sh
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tmp="$(cd "$tmp" && pwd -P)"
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
# A zone far from UTC proves the header is stamped in local time.
export TZ=JST-9
fail() { echo "FAIL: $1" >&2; exit 1; }
git init -q "$tmp/repo"
cd "$tmp/repo"
git commit -q --allow-empty -m base
tracker="$tmp/home/tracker"
mkdir -p "$tracker/inbox" "$tracker/done" "$tracker/maps"
ln -s "$tmp/home" .scratch
printf 'Looked at it.\n' > "$tmp/text"

comment() { sh "$here/comment-local.sh" "$@"; }
# item <file> <id>: a tracker file with an empty ## Comments, as Create writes it.
item() {
  mkdir -p "$(dirname "$1")"
  printf '# %s: t\n\nState: open\nLabel: needs-triage\nParked: no\nClaim: none\nBlocked by: none\n\n## What to build\n\nA line.\n\n## Comments\n' "$2" > "$1"
}

# The first comment on an Effort's spec.md is c1, stamped with the local time.
item "$tracker/k1-effort/spec.md" k1
before="$(date '+%Y-%m-%d %H:%M')"
out="$(comment k1 run "$tmp/text")"
after="$(date '+%Y-%m-%d %H:%M')"
[ "$out" = 'k1 c1' ] || fail "the first comment on k1 printed '$out', not 'k1 c1'"
header="$(grep '^### c' "$tracker/k1-effort/spec.md")"
case "$header" in
  "### c1 · $before · run" | "### c1 · $after · run") ;;
  *) fail "the header is '$header', not c1 at $before or $after" ;;
esac

echo 'ok: comment-local.sh'
