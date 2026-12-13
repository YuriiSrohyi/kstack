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

# On a ticket whose comments are c1 and c3, the next is c4, appended in the template's layout, and every
# line above it stays as it was.
t="$tracker/k1-effort/k2-ticket.md"
item "$t" k2
printf '\n### c1 · 2026-01-01 10:00 · run\nFirst.\n\n### c3 · 2026-01-01 11:00 · dev\nSecond.\n' >> "$t"
cp "$t" "$tmp/k2.before"
before="$(date '+%Y-%m-%d %H:%M')"
out="$(comment k2 dev "$tmp/text")"
after="$(date '+%Y-%m-%d %H:%M')"
[ "$out" = 'k2 c4' ] || fail "the next comment after c1 and c3 printed '$out', not 'k2 c4'"
lines="$(wc -l < "$tmp/k2.before")"
head -n "$lines" "$t" | cmp -s - "$tmp/k2.before" || fail 'a line above the new comment changed'
tail -n +"$((lines + 1))" "$t" > "$tmp/k2.added"
{ printf '\n### c4 · %s · dev\nLooked at it.\n' "$before" | cmp -s - "$tmp/k2.added" ||
  printf '\n### c4 · %s · dev\nLooked at it.\n' "$after" | cmp -s - "$tmp/k2.added"; } ||
  fail "the appended comment isn't a blank line, the c4 header and the text: $(cat "$tmp/k2.added")"

# The item is found wherever Read finds it: a follow-up in inbox/, a map's ticket, and a closed Effort's
# ticket and spec in done/. An id is matched whole, so k3 isn't k30.
item "$tracker/inbox/k3-follow-up.md" k3
item "$tracker/inbox/k30-other.md" k30
item "$tracker/maps/m/k4-map-ticket.md" k4
item "$tracker/done/k5-old/spec.md" k5
item "$tracker/done/k5-old/k6-old-ticket.md" k6
for x in 'k3 inbox/k3-follow-up.md' 'k4 maps/m/k4-map-ticket.md' 'k5 done/k5-old/spec.md' 'k6 done/k5-old/k6-old-ticket.md'; do
  set -- $x
  out="$(comment "$1" run "$tmp/text")" || fail "no comment on $1, in $2"
  [ "$out" = "$1 c1" ] || fail "$1 printed '$out', not '$1 c1'"
  grep -q '^### c1 · ' "$tracker/$2" || fail "$1's comment isn't in $2"
done
grep -q '^### c' "$tracker/inbox/k30-other.md" && fail 'the comment on k3 went to k30 too'

# Each wrong call exits non-zero and writes nothing.
item "$tracker/inbox/k7-twin.md" k7
item "$tracker/k8-effort/k7-twin.md" k7
printf '# k9: t\n\nState: open\n\n## What to build\n\nNo comments section.\n' > "$tracker/inbox/k9-no-comments.md"
: > "$tmp/empty"
printf 'Quoting the brief:\n### c1 notes from the brief\n' > "$tmp/header"
printf '  \n\n' > "$tmp/blank"
snapshot() { find "$tracker" -type f -exec cksum {} + | sort; }
snapshot > "$tmp/snap.before"
for x in 'k99 run text:no item has the id' 'k7 run text:two items have the id' 'k9 run text:the item has no ## Comments' \
  'k3 bot text:the author is neither run nor dev' 'k3 run missing:the text file is missing' \
  'k3 run empty:the text file is empty' 'k3 run blank:the text file holds only blank lines' '3 run text:the id has no k' \
  'k3x run text:the id is not k and a number' 'k3 run header:a text line reads as a comment header'; do
  call="${x%%:*}" why="${x#*:}"
  set -- $call
  if comment "$1" "$2" "$tmp/$3" < /dev/null > /dev/null 2>&1; then fail "comment-local.sh $call passed, but $why"; fi
  snapshot | cmp -s - "$tmp/snap.before" || fail "comment-local.sh $call wrote, but $why"
done

# A header the dev wrote by hand counts as state-local.sh reads it: no space before the dot, or a CRLF ending.
printf '# k10: t\r\n\r\nState: open\r\n\r\n## Comments\r\n\r\n### c2 · 2026-01-01 10:00 · dev\r\nBy hand.\r\n\r\n### c5· 2026-01-01 11:00 · dev\r\nNo space.\r\n' \
  > "$tracker/inbox/k10-hand.md"
out="$(comment k10 run "$tmp/text")"
[ "$out" = 'k10 c6' ] || fail "after hand-written c2 and c5 the script printed '$out', not 'k10 c6'"

# kstack:effort reads a header the script wrote, through state-local.sh, at the time it shows. gh stands in
# for the Effort branch's merged PRs: there are none. A text with no last newline still ends its line.
printf 'No newline.' > "$tmp/bare"
comment k1 run "$tmp/bare" > /dev/null
tail -n 1 "$tracker/k1-effort/spec.md" | grep -qx 'No newline.' && [ -z "$(tail -c 1 "$tracker/k1-effort/spec.md")" ] ||
  fail 'a text with no last newline left its line open'
mkdir "$tmp/bin"
printf '#!/bin/sh\necho "[]"\n' > "$tmp/bin/gh"
chmod +x "$tmp/bin/gh"
times="$(sed -n 's/^### c[0-9]* · \(.*\) · run$/\1/p' "$tracker/k1-effort/spec.md" | sed 's/ /T/; s/$/:00/')"
read="$(PATH="$tmp/bin:$PATH" sh "$here/../skills/effort/scripts/state-local.sh" k1 |
  jq -r '.data.repository.issue.comments.nodes[] | .createdAt')" || fail 'state-local.sh failed on the comments'
[ "$read" = "$times" ] || fail "state-local.sh read the times '$read', not '$times'"

echo 'ok: comment-local.sh'
