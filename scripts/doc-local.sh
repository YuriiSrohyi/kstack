#!/bin/sh
# Writes one shaped doc into the Local home, for kstack:setup's one-doc form, and only when kstack:setup was
# called for that doc in this session: one call writes one doc.
#   scripts/doc-local.sh <doc> <draft file>              writes the doc and its index line, runs index.sh, and
#                                                        prints the doc's path and its index line, and a
#                                                        note when .scratch can't link to the Local home
#   scripts/doc-local.sh --hooks-off <doc> <draft file>  the same where no hook can record the call
#   scripts/doc-local.sh --called                        the hook: records the call its JSON input shows
# <doc> is tracker, testing, verify, review-and-land or dependencies. Run it inside the repo.
# hooks/hooks.json runs --called after each Skill tool call and on each prompt the dev sends, for the typed slash
# command. UserPromptExpansion fits that better, but an older Claude Code rejects the whole hooks.json over it, the
# index hooks included. The hook ends in || true, since an exit of 2 would block the prompt. A call is a file,
# ~/.kstack/setup-calls/<session id>.<doc>, which the write renames to <session id>.<doc>.used. The session
# id is in the name, so sessions that share a Local home never use up each other's call.
set -eu
export LC_ALL=C
here="$(cd "$(dirname "$0")" && pwd)"
calls="$HOME/.kstack/setup-calls"
docs='tracker testing verify review-and-land dependencies'
# session <id>: sets it, or empty for one that isn't safe in a file name.
session() { case "$1" in *[!A-Za-z0-9_-]*) session="" ;; *) session="$1" ;; esac; }
is_doc() { case " $docs " in *" $1 "*) case "$1" in '' | *' '*) return 1 ;; esac ;; *) return 1 ;; esac; }

if [ "${1:-}" = --called ]; then
  # A quote inside a JSON string is escaped, so these keys never match text the dev or the model typed.
  input="$(tr '\n' ' ')"
  if printf '%s' "$input" | grep -qE '"skill" *: *"/?(kstack:)?setup"'; then
    doc="$(printf '%s' "$input" | sed -nE 's/.*"args" *: *" *([a-z-]+) *".*/\1/p')"
  elif printf '%s' "$input" | grep -qE '"prompt" *: *"/(kstack:)?setup[ "\\]'; then
    doc="$(printf '%s' "$input" | sed -nE 's#.*"prompt" *: *"/(kstack:)?setup +([a-z-]+)( |\\n)*".*#\2#p')"
  else
    exit 0
  fi
  # From the input: some versions give Bash the id and not hooks, and a nested session's hook inherits the outer id.
  session "$(printf '%s' "$input" | sed -nE 's/.*"session_id" *: *"([^"]*)".*/\1/p')"
  [ -n "$session" ] || exit 0
  # A call that names no one doc, such as the full form, still shows that hooks run in this session.
  is_doc "$doc" || doc=other
  # A failed record stays quiet: the write then says how to go on.
  { mkdir -p "$calls" && : > "$calls/$session.$doc"; } 2>/dev/null || exit 0
  # A call that never wrote its doc, such as one whose doc was there already, leaves its file. Drop old ones.
  find "$calls" -type f -mtime +30 -exec rm -f {} + 2>/dev/null || true
  exit 0
fi

# The Bash tool's session id is the one in a hook's input, in a subagent and after a resume too.
session "${CLAUDE_CODE_SESSION_ID:-}"
usage="usage: doc-local.sh [--hooks-off] <doc> <draft file>, where <doc> is one of: $docs"
hooks_off=""
if [ "${1:-}" = --hooks-off ]; then hooks_off=1; shift; fi
[ $# -eq 2 ] || { echo "$usage" >&2; exit 2; }
doc="$1" draft="$2"
is_doc "$doc" || { echo "not a shaped doc: $doc. $usage" >&2; exit 2; }
[ -f "$draft" ] || { echo "no draft file at $draft" >&2; exit 2; }
grep -q '[^[:space:]]' "$draft" || { echo "the draft file $draft holds no text" >&2; exit 2; }
draft="$(cd "$(dirname "$draft")" && pwd)/$(basename "$draft")"
home="$(sh "$here/index.sh" --home)"
cd "$(git rev-parse --show-toplevel)"
file="$home/$doc.md"

# The doc's line in the template, with its Local path, and the doc's name in the index.
title="$(printf '%s' "$doc" | cut -c1 | tr 'a-z' 'A-Z')$(printf '%s' "$doc" | cut -c2-) doc"
template="$here/../templates/index.md"
line="$(grep -F -- "- **$title**: " "$template" | sed "s#<path>#.scratch/$doc.md#")"
[ -n "$line" ] || { echo "no line for the $title in $template" >&2; exit 1; }

there() { echo "refused: the $doc doc is already at $1. The one-doc form never changes a written doc." >&2; exit 1; }
if [ -e "$file" ] || [ -L "$file" ]; then there "$file"; fi
# The doc's line in each home's index, as index.sh finds it: the `## kstack` section of the Local index.md, or all of
# it when it has no such heading, and the section of the first of CLAUDE.md and AGENTS.md that has one.
has_section() { grep -q '^## kstack[[:space:]]*$' "$1" 2>/dev/null; }
section() { tr -d '\r' < "$1" | awk '/^## kstack[ \t]*$/ { on = 1; next } on && /^##? / { exit } on'; }
listed="$({
  if has_section "$home/index.md"; then section "$home/index.md"; else cat "$home/index.md" 2>/dev/null || true; fi
  for f in CLAUDE.md AGENTS.md; do if has_section "$f"; then section "$f"; break; fi; done
} | tr -d '\r' | grep -F -- "- **$title**: " || true)"
# Only the dev marks a doc "not used", so only the dev undoes it.
case "$listed" in *"- **$title**: not used"*)
  echo "refused: the project's index marks the $doc doc \"not used\", and only the dev changes that. Nothing was written." >&2
  exit 1 ;;
esac
while IFS= read -r path; do
  case "$path" in .scratch/*) path="$home/${path#.scratch/}" ;; esac
  if [ -n "$path" ] && [ -e "$path" ]; then there "$path"; fi
done <<PATHS
$(printf '%s\n' "$listed" | sed -n 's/^[^`]*`\([^`]*\)`.*/\1/p')
PATHS

# Whether a hook recorded any setup call of this session, used or not: hooks then work here.
recorded() { [ -n "$session" ] && [ -n "$(find "$calls" -name "$session.*" 2>/dev/null)" ]; }
refuse() {
  echo "refused: this session has no unused kstack:setup call for the $doc doc, and one call writes one doc. Nothing was written." >&2
  echo "Call the Skill tool with skill \`kstack:setup\` and args \`$doc\`, follow it from its first step, then run this again." >&2
  if recorded; then echo "If this refuses again right after that call, hooks have stopped in this session: tell the dev that a new session is needed." >&2
  else echo "If you did just call it with exactly those args, hooks don't run on this machine: run this again with --hooks-off before the doc's name, and say so in your report." >&2
  fi
  exit 1
}
if [ -n "$hooks_off" ]; then
  ! recorded || refuse
else
  [ -n "$session" ] && [ -f "$calls/$session.$doc" ] || refuse
fi

mkdir -p "$home"
new="$home/.$doc.$$"
trap 'rm -f "$new"' EXIT
# The whole doc first, so a full disk leaves no half doc and no used call.
{ cat "$draft" > "$new"; } 2>/dev/null || { echo "could not write in $home. Nothing was written." >&2; exit 1; }
[ -z "$(tail -c 1 "$new")" ] || echo >> "$new"
# The rename uses the call up, so of two writes on one call, one goes on.
[ -n "$hooks_off" ] || mv -f "$calls/$session.$doc" "$calls/$session.$doc.used" 2>/dev/null || {
  [ ! -f "$calls/$session.$doc" ] || { echo "could not use up the setup call: $calls is not writable. Nothing was written. Run this again with permission to write in ~/.kstack." >&2; exit 1; }
  refuse
}
# A link fails where a file exists, so a doc that another session wrote just now stays as it is. On a disk with no
# links, an empty file made under -C, which fails the same way, holds the name for the copy.
hold() { (set -C; : > "$file") 2>/dev/null; }
ln "$new" "$file" 2>/dev/null || { hold && { cat "$new" > "$file" || { rm -f "$file"; false; }; }; } 2>/dev/null || {
  [ ! -e "$file" ] || there "$file"
  # Nothing was written, so the call is unused again.
  [ -n "$hooks_off" ] || mv -f "$calls/$session.$doc.used" "$calls/$session.$doc"
  echo "could not write $file" >&2
  exit 1
}

# The index line. An append keeps a line that another session adds at the same moment.
index="$home/index.md"
# $new is the doc itself under a second name, so drop that name before the next write to it.
rm -f "$new"
awk '/^## kstack$/ { on = 1 } on && /^- / { exit } on' "$template" > "$new"
# A link puts the whole opening there at once, and fails where another session has just made the file.
[ -e "$index" ] || ln "$new" "$index" 2>/dev/null || [ -e "$index" ] || cp "$new" "$index"
# A line whose file was gone may be there already. When it gives another path, the new line still wins: index.sh
# takes a doc's last line.
if ! tr -d '\r' < "$index" | grep -qxF -- "$line"; then
  [ -z "$(tail -c 1 "$index")" ] || echo >> "$index"
  printf '%s\n' "$line" >> "$index"
fi

out="$(sh "$here/index.sh")"
printf '%s\n%s\n' "$file" "$line"
printf '%s\n' "$out" | grep -qF 'in this worktree links to it.' || printf '%s\n' "$out" | grep -F "Local home is" || true
printf '%s\n' "$out" | grep -qxF -- "$line" || {
  echo "$file is written, but scripts/index.sh doesn't print its index line. Put the line under ## kstack in $index." >&2
  exit 1
}
