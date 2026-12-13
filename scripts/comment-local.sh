#!/bin/sh
# Posts a comment on an item of the local tracker, as the local-files tracker doc's Comment says. It owns the
# comment's number and its time, so no session types either. Usage: comment-local.sh <id> <run|dev> <text file>,
# such as k14 run notes.md. Run it in a worktree whose .scratch links to the Local home. Prints the comment's
# reference, such as k14 c3.
set -eu
id="${1:?usage: comment-local.sh <id, such as k14> <run|dev> <text file>}"
by="${2:?usage: comment-local.sh <id> <run|dev> <text file>}"
text="${3:?usage: comment-local.sh <id> <run|dev> <text file>}"
tracker="$(git rev-parse --show-toplevel)/.scratch/tracker"

file=''
for f in $(find -H "$tracker" -name "$id-*"); do
  [ -d "$f" ] && f="$f/spec.md"
  file="$f"
done

n="$(awk '/^## Comments$/ { on = 1; next } on && /^### c[0-9]+ / { k = substr($2, 2) + 0; if (k > max) max = k } END { print max + 1 }' "$file")"
printf '\n### c%s · %s · %s\n' "$n" "$(date '+%Y-%m-%d %H:%M')" "$by" >> "$file"
cat "$text" >> "$file"
echo "$id c$n"
