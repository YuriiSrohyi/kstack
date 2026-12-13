#!/bin/sh
# Posts a comment on an item of the local tracker, as the local-files tracker doc's Comment says. It owns the
# comment's number and its time, so no session types either. Usage: comment-local.sh <id> <run|dev> <text file>,
# such as k14 run notes.md. Run it in a worktree whose .scratch links to the Local home. Prints the comment's
# reference, such as k14 c3.
set -eu
usage='usage: comment-local.sh <id, such as k14> <run|dev> <text file>'
[ $# -eq 3 ] || { echo "$usage" >&2; exit 2; }
id="$1" by="$2" text="$3"
case "$id" in k | k*[!0-9]* | [!k]*) echo "not an id such as k14: $id" >&2; exit 2 ;; esac
case "$by" in run | dev) ;; *) echo "the author is run or dev, not $by" >&2; exit 2 ;; esac
[ -f "$text" ] || { echo "no text file at $text" >&2; exit 2; }
grep -q '[^[:space:]]' "$text" || { echo "the text file $text holds no text" >&2; exit 2; }
# A line that starts like a header would read as a comment of its own, or stop state-local.sh.
! grep -q '^### c[0-9]' "$text" || { echo "a line of $text starts like a comment header: ### c<n>" >&2; exit 2; }
tracker="$(git rev-parse --show-toplevel)/.scratch/tracker"
[ -d "$tracker" ] || { echo "no local tracker at $tracker" >&2; exit 1; }

# The item, as Read finds it: a file named <id>-*.md, or an Effort's folder, whose item is its spec.md.
found="$(find -H "$tracker" -name "$id-*" \( -name '*.md' -type f -o -type d \))"
[ -n "$found" ] || { echo "no item $id in $tracker" >&2; exit 1; }
[ "$(printf '%s\n' "$found" | wc -l)" -eq 1 ] || { printf 'more than one item %s:\n%s\n' "$id" "$found" >&2; exit 1; }
file="$found"
[ -d "$file" ] && file="$file/spec.md"
[ -f "$file" ] || { echo "no $file" >&2; exit 1; }
awk '{ sub(/\r$/, "") } $0 == "## Comments" { found = 1 } END { exit !found }' "$file" || { echo "$file has no ## Comments line" >&2; exit 1; }

# The next number is the highest c<n> under ## Comments, plus one.
# A header counts as state-local.sh reads it, a hand-written one with no space before the dot or a CRLF included.
n="$(awk '{ sub(/\r$/, "") } /^## Comments$/ { on = 1; next }
  on && match($0, /^### c[0-9]+ *·/) { k = substr($0, 6) + 0; if (k > max) max = k } END { print max + 1 }' "$file")"
# A blank line, the header, then the text, each on lines of their own. Nothing above them changes.
{
  [ -z "$(tail -c 1 "$file")" ] || echo
  printf '\n### c%s · %s · %s\n' "$n" "$(date '+%Y-%m-%d %H:%M')" "$by"
  cat "$text"
  [ -z "$(tail -c 1 "$text")" ] || echo
} >> "$file"
echo "$id c$n"
