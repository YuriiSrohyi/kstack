#!/bin/sh
# Prints kstack's lines for this session: the stack's own lines always, and in a repo that is set up
# for kstack, the index of its Project docs. Run from anywhere inside the repo.
#   scripts/index.sh                  plain text, for the SessionStart hook or a skill's Bash call
#   scripts/index.sh <hook event>     the same text as that hook's additionalContext, in JSON
#   scripts/index.sh --home           only this repo's Local home path, for kstack:setup; creates nothing
# Set up means an index.md in the Local home, or a `## kstack` section in the repo's CLAUDE.md or
# AGENTS.md. In a set-up repo it also makes the Local home folder, and the .scratch link to it in
# this worktree, hidden through .git/info/exclude. In any other repo it creates nothing.
# The Local home is ~/.kstack/projects/<owner>/<repo>/, keyed by the origin remote. A repo with no
# origin uses ~/.kstack/projects/local/<path>/, where <path> is the main checkout's path without its
# leading /, and with each other / made -.
# The output stays under the 10,000 characters a hook can print.
set -u
export LC_ALL=C
event="${1:-}"
max=9000

stack() {
  cat <<'EOF'
## kstack skills

Where work starts:

- **An idea**: `/kstack:scope`.
- **A ready ticket**: `/kstack:implement`.
- **An Effort with every ticket closed**: `/kstack:ship`.
- **The whole run in one command**: `/kstack:effort`.

Prefer `kstack:<skill>` over an Upstream skill of the same name, and call it by its full name: a bare name fails when another plugin has a skill of that name.
EOF
}

# Whether a file has the `## kstack` heading. A file saved with CRLF line ends counts too.
has_section() {
  awk '/^## kstack[ \t\r]*$/ { found = 1; exit } END { exit !found }' "$1"
}

# The `## kstack` section of a file, from its heading to the next heading of level 1 or 2.
section() {
  awk '/^## kstack[ \t\r]*$/ { on = 1; next } on && /^##? / { exit } on' "$1"
}

# The Local home's key: the origin's last two path parts, or the main checkout's path.
key() {
  url="$(git remote get-url origin 2>/dev/null)" || url=""
  if [ -n "$url" ]; then
    p="$(printf '%s' "$url" | sed -e 's#^[a-zA-Z][a-zA-Z0-9+.-]*://[^/]*/##' -e 's#^[^/:]*:##' -e 's#/*$##' -e 's#\.git$##')"
    case "$p" in
      */*)
        repo="${p##*/}"
        owner="${p%/*}"
        owner="${owner##*/}"
        case "$owner/$repo" in
          */ | /* | ./* | ../* | */. | */..) ;;
          *) printf '%s/%s' "$owner" "$repo"; return ;;
        esac ;;
    esac
  fi
  common="$(cd "$(git rev-parse --git-common-dir)" && pwd -P)"
  case "$common" in */.git) common="${common%/.git}" ;; esac
  printf 'local/%s' "$(printf '%s' "${common#/}" | tr '/' '-')"
}

# One line per doc name: the Local line where the Local index has the doc, the Shared line otherwise.
# A Local line marked "(not written yet)" gives way to a Shared line that names a written doc.
merge() {
  awk '
    { sub(/\r$/, ""); src = substr($0, 1, 1); line = substr($0, 3) }
    line !~ /^- \*\*[^*]+\*\*:/ { next }
    {
      name = line; sub(/^- \*\*/, "", name); sub(/\*\*:.*/, "", name)
      if (src == "S") { if (!(name in s)) order[++n] = name; s[name] = line }
      else { if (!(name in s) && !(name in l)) order[++n] = name; l[name] = line }
    }
    END {
      for (i = 1; i <= n; i++) {
        k = order[i]
        if ((k in l) && (!(k in s) || l[k] !~ /\(not written yet\)/ || s[k] ~ /\(not written yet\)/)) print l[k]
        else print s[k]
      }
    }'
}

docs() {
  top="$(git rev-parse --show-toplevel 2>/dev/null)" || return 0
  cd "$top" || return 0
  home="$HOME/.kstack/projects/$(key)"
  shared=""
  for f in CLAUDE.md AGENTS.md; do
    if [ -f "$f" ] && has_section "$f"; then shared="$f"; break; fi
  done
  [ -f "$home/index.md" ] || [ -n "$shared" ] || return 0

  mkdir -p "$home"
  link="\`.scratch\` in this worktree links to it."
  if [ -L .scratch ]; then
    case "$(readlink .scratch)" in
      "$home" | "$home/") ;;
      *) link="\`.scratch\` in this worktree links to \`$(readlink .scratch)\` instead, so read each \`.scratch/\` path below under the Local home." ;;
    esac
  elif [ -e .scratch ]; then
    link="\`.scratch\` in this worktree is not a link to it, so read each \`.scratch/\` path below under the Local home."
  else
    # A session and its subagents can start at once, so another run may have just made the link.
    # -n keeps ln from following that link and making a second one inside the Local home.
    ln -sn "$home" .scratch 2>/dev/null || [ "$(readlink .scratch 2>/dev/null)" = "$home" ] || link="\`.scratch\` could not be made here, so read each \`.scratch/\` path below under the Local home."
  fi
  exclude="$(git rev-parse --git-path info/exclude)"
  mkdir -p "$(dirname "$exclude")"
  if ! grep -qxE '/?\.scratch' "$exclude" 2>/dev/null; then
    if [ -s "$exclude" ] && [ -n "$(tail -c 1 "$exclude")" ]; then echo >> "$exclude"; fi
    echo .scratch >> "$exclude"
  fi

  local_lines=""
  if [ -f "$home/index.md" ]; then
    if has_section "$home/index.md"; then local_lines="$(section "$home/index.md")"
    else local_lines="$(cat "$home/index.md")"; fi
  fi
  shared_lines=""
  [ -n "$shared" ] && shared_lines="$(section "$shared")"

  printf '\n## kstack\n\nThe Project docs. Each line gives the doc'\''s name, its path, and when to read it. This project'\''s Local home is `%s/`, and %s\n' "$home" "$link"
  if [ -n "$local_lines" ] && [ -n "$shared_lines" ]; then
    printf '\nThis list merges the Local home'\''s `index.md` with the `## kstack` section of `%s`. Where a line here differs from that section, follow this list: the Local doc wins.\n' "$shared"
  fi
  echo
  {
    printf '%s\n' "$shared_lines" | sed 's/^/S /'
    printf '%s\n' "$local_lines" | sed 's/^/L /'
  } | merge
}

if [ "$event" = --home ]; then
  top="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "Not inside a git repo." >&2; exit 1; }
  cd "$top" && printf '%s/.kstack/projects/%s\n' "$HOME" "$(key)"
  exit 0
fi

out="$(stack; docs)"
# Cut by the length the JSON form will have: a quote, a backslash or a tab doubles, a newline is \n.
cut="$(printf '%s\n' "$out" | awk -v max="$((max - 300))" '{ n += length($0) + 2 + gsub(/[\\"\t]/, "&"); if (n > max) exit; print }')"
if [ "$cut" != "$out" ]; then
  out="$cut
The index is cut short here, to fit what a hook can print. Read the rest in the Local home's \`index.md\` or the \`## kstack\` section of \`CLAUDE.md\` or \`AGENTS.md\`."
fi

if [ -z "$event" ]; then
  printf '%s\n' "$out"
else
  printf '{"hookSpecificOutput":{"hookEventName":"%s","additionalContext":"' "$event"
  printf '%s' "$out" | tr -d '\000-\010\013-\037' | awk '
    { gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }'
  printf '"}}\n'
fi
