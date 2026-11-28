#!/bin/sh
# Proves index.sh on throwaway repos, with HOME in a temp folder. Needs jq and git. Usage: sh index.test.sh
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tmp="$(cd "$tmp" && pwd -P)"
export HOME="$tmp/home" GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
mkdir -p "$HOME"
projects="$HOME/.kstack/projects"
fail() { echo "FAIL: $1" >&2; exit 1; }
index() { sh "$here/index.sh" "$@"; }
# repo <folder> <origin url or "">: a repo with one commit.
repo() {
  git init -q "$1"
  [ -z "$2" ] || git -C "$1" remote add origin "$2"
  git -C "$1" commit -q --allow-empty -m base
}
section='## kstack

The Project docs.

- **Testing doc**: `docs/agents/testing.md`. Read before you write or run a test.
- **Glossary**: `GLOSSARY.md`. Read before you name a concept.
- **ADRs**: `docs/adr/` (not written yet). Read the ADRs that touch the area.

## Other

- **Coding standards**: `elsewhere.md`. Not in the section.'
stack_only() {
  printf '%s\n' "$1" | grep -q '/kstack:scope' || fail "$2: no routing lines"
  printf '%s\n' "$1" | grep -q 'Prefer `kstack:<skill>`' || fail "$2: no prefer line"
  ! printf '%s\n' "$1" | grep -q '^## kstack$' || fail "$2: printed an index"
}

# Never set up: the stack's lines, and nothing created. A heading that only starts with "## kstack" isn't the section.
repo "$tmp/never" https://github.com/acme/never.git
printf '# Never\n\nNo kstack here.\n\n## kstackt\n\n- **Testing doc**: `t.md`. Read before you run a test.\n' > "$tmp/never/CLAUDE.md"
before="$(cat "$tmp/never/.git/info/exclude")"
out="$(cd "$tmp/never" && index)"
stack_only "$out" never
[ ! -e "$projects" ] || fail "never: made a Local home"
[ ! -e "$tmp/never/.scratch" ] && [ ! -L "$tmp/never/.scratch" ] || fail "never: made .scratch"
[ "$(cat "$tmp/never/.git/info/exclude")" = "$before" ] || fail "never: changed info/exclude"

# --home prints the Local home and creates nothing, before setup and in a child worktree; outside a repo it fails.
[ "$(cd "$tmp/never" && index --home)" = "$projects/acme/never" ] || fail "--home: wrong path"
[ ! -e "$projects" ] || fail "--home: made a Local home"
[ ! -e "$tmp/never/.scratch" ] && [ ! -L "$tmp/never/.scratch" ] || fail "--home: made .scratch"

# Outside a repo: the stack's lines.
mkdir "$tmp/plain"
stack_only "$(cd "$tmp/plain" && index)" plain
! (cd "$tmp/plain" && index --home 2>/dev/null) || fail "--home outside a repo: exit 0"

# A dev who joins a Shared-home project: the Local home and the link are made, git stays clean.
repo "$tmp/shared" git@github.com:acme/shared.git
printf '# Shared\n\n%s\n' "$section" > "$tmp/shared/CLAUDE.md"
git -C "$tmp/shared" add CLAUDE.md && git -C "$tmp/shared" commit -q -m kstack
out="$(cd "$tmp/shared" && index)"
home="$projects/acme/shared"
[ -d "$home" ] || fail "joiner: no Local home"
[ "$(readlink "$tmp/shared/.scratch")" = "$home" ] || fail "joiner: .scratch doesn't link to the Local home"
[ -z "$(git -C "$tmp/shared" status --porcelain)" ] || fail "joiner: git status isn't clean"
printf '%s\n' "$out" | grep -qF "Local home is \`$home/\`" || fail "joiner: Local home not named"
lines="$(printf '%s\n' "$out" | grep '^- \*\*' | grep -v kstack:)"
[ "$lines" = "$(printf '%s\n' "$section" | sed -n '5,7p')" ] || fail "joiner: index isn't the Shared section: $lines"
stack_only "$(printf '%s\n' "$out" | sed '/^## kstack$/,$d')" joiner
! printf '%s\n' "$out" | grep -q 'follow this list' || fail "joiner: says the list was merged"

# Run twice: one line in info/exclude, same output.
[ "$(cd "$tmp/shared" && index)" = "$out" ] || fail "rerun: output changed"
[ "$(grep -cx '.scratch' "$tmp/shared/.git/info/exclude")" = 1 ] || fail "rerun: info/exclude has the line twice"

# A subfolder, a child worktree and a second clone print the same index and resolve the same Local home.
mkdir "$tmp/shared/sub"
[ "$(cd "$tmp/shared/sub" && index)" = "$out" ] || fail "subfolder: output differs"
git -C "$tmp/shared" worktree add -q "$tmp/child" -b child
[ "$(cd "$tmp/child" && index)" = "$out" ] || fail "child worktree: output differs"
[ "$(readlink "$tmp/child/.scratch")" = "$home" ] || fail "child worktree: no .scratch link"
[ -z "$(git -C "$tmp/child" status --porcelain)" ] || fail "child worktree: git status isn't clean"
[ "$(grep -cx '.scratch' "$tmp/shared/.git/info/exclude")" = 1 ] || fail "child worktree: info/exclude has the line twice"
git clone -q "$tmp/shared" "$tmp/clone"
git -C "$tmp/clone" remote set-url origin https://github.com/acme/shared
[ "$(cd "$tmp/clone" && index)" = "$out" ] || fail "second clone: output differs"

# The JSON form carries the same text as additionalContext.
json="$(cd "$tmp/shared" && index SubagentStart)"
[ "$(printf '%s' "$json" | jq -r .hookSpecificOutput.hookEventName)" = SubagentStart ] || fail "json: wrong event"
[ "$(printf '%s' "$json" | jq -r .hookSpecificOutput.additionalContext)" = "$out" ] || fail "json: text differs"

# Local wins: a doc in both homes gives the Local line. A Local doc not written yet gives way.
mkdir -p "$home"
cat > "$home/index.md" <<'MD'
## kstack

- **Testing doc**: `.scratch/testing.md`. Read before you write or run a test.
- **Glossary**: `.scratch/GLOSSARY.md` (not written yet). Read before you name a concept.
- **ADRs**: `.scratch/adr/`. Read the ADRs that touch the area.
- **Local notes**: `.scratch/local-notes.md`. Read before you start work in this project.
MD
lines="$(cd "$tmp/shared" && index | grep '^- \*\*' | grep -v kstack:)"
want='- **Testing doc**: `.scratch/testing.md`. Read before you write or run a test.
- **Glossary**: `GLOSSARY.md`. Read before you name a concept.
- **ADRs**: `.scratch/adr/`. Read the ADRs that touch the area.
- **Local notes**: `.scratch/local-notes.md`. Read before you start work in this project.'
[ "$lines" = "$want" ] || fail "local wins: got $lines"
(cd "$tmp/shared" && index) | grep -q 'follow this list: the Local doc wins' || fail "local wins: no line saying the merged list wins over CLAUDE.md"

# AGENTS.md holds the section when the project has no CLAUDE.md.
repo "$tmp/agents" ssh://git@github.com:22/acme/agents.git
printf '# Agents\n\n%s\n' "$section" > "$tmp/agents/AGENTS.md"
out="$(cd "$tmp/agents" && index)"
printf '%s\n' "$out" | grep -qF '**Testing doc**: `docs/agents/testing.md`' || fail "AGENTS.md: section not read"
[ -L "$tmp/agents/.scratch" ] && [ -d "$projects/acme/agents" ] || fail "AGENTS.md: no Local home or link"

# Another run makes the .scratch link just before this run's ln: the link stands, and the Local home stays empty.
repo "$tmp/race" https://github.com/acme/race.git
printf '%s\n' "$section" > "$tmp/race/CLAUDE.md"
mkdir "$tmp/race-bin"
printf '#!/bin/sh\n"%s" -s "$2" "$3"\nexec "%s" "$@"\n' "$(command -v ln)" "$(command -v ln)" > "$tmp/race-bin/ln"
chmod +x "$tmp/race-bin/ln"
out="$(cd "$tmp/race" && PATH="$tmp/race-bin:$PATH" index)"
printf '%s\n' "$out" | grep -qF '`.scratch` in this worktree links to it.' || fail "race: says the link wasn't made: $out"
[ "$(readlink "$tmp/race/.scratch")" = "$projects/acme/race" ] || fail "race: .scratch doesn't link to the Local home"
[ -z "$(ls -A "$projects/acme/race")" ] || fail "race: ln made a link inside the Local home: $(ls -A "$projects/acme/race")"

# A repo name that starts with a dot is still keyed by its origin; a ".." part never is.
repo "$tmp/dotgithub" https://github.com/acme/.github.git
printf '%s\n' "$section" > "$tmp/dotgithub/CLAUDE.md"
(cd "$tmp/dotgithub" && index) | grep -qF "Local home is \`$projects/acme/.github/\`" || fail "dot name: not keyed by origin"
repo "$tmp/dotdot" https://github.com/acme/..
printf '%s\n' "$section" > "$tmp/dotdot/CLAUDE.md"
(cd "$tmp/dotdot" && index) | grep -qF "Local home is \`$projects/local/" || fail "dot dot: keyed by origin"

# A ".scratch/" line in info/exclude hides only a folder, so the link still gets its own line.
repo "$tmp/slash" https://github.com/acme/slash.git
printf '%s\n' "$section" > "$tmp/slash/CLAUDE.md"
git -C "$tmp/slash" add CLAUDE.md && git -C "$tmp/slash" commit -q -m kstack
printf '.scratch/\n' >> "$tmp/slash/.git/info/exclude"
(cd "$tmp/slash" && index) > /dev/null
[ -z "$(git -C "$tmp/slash" status --porcelain)" ] || fail "slash: git status isn't clean"

# A section heading with a trailing tab is still the section.
repo "$tmp/tab" https://github.com/acme/tab.git
printf '# Tab\n\n## kstack\t\n\n- **Testing doc**: `tab.md`. Read before you run a test.\n' > "$tmp/tab/CLAUDE.md"
out="$(cd "$tmp/tab" && index)"
printf '%s\n' "$out" | grep -qF '**Testing doc**: `tab.md`' || fail "tab: section not read"
[ -L "$tmp/tab/.scratch" ] || fail "tab: no .scratch link"

# A CLAUDE.md saved with CRLF line ends is read the same, and no carriage return reaches the index.
repo "$tmp/crlf" https://github.com/acme/crlf.git
printf '# Crlf\r\n\r\n## kstack\r\n\r\n- **Testing doc**: `crlf.md`. Read before you run a test.\r\n' > "$tmp/crlf/CLAUDE.md"
out="$(cd "$tmp/crlf" && index)"
printf '%s\n' "$out" | grep -qx -- '- \*\*Testing doc\*\*: `crlf.md`. Read before you run a test.' || fail "crlf: section not read: $out"

# Set up through the Local home only, in a repo with no origin; a child worktree finds the same home.
repo "$tmp/noorigin" ''
key="local/$(printf '%s' "${tmp#/}/noorigin" | tr / -)"
mkdir -p "$projects/$key"
printf '## kstack\n\n- **Testing doc**: `.scratch/testing.md`. Read before you write or run a test.\n' > "$projects/$key/index.md"
out="$(cd "$tmp/noorigin" && index)"
printf '%s\n' "$out" | grep -qF "Local home is \`$projects/$key/\`" || fail "no origin: wrong Local home: $out"
printf '%s\n' "$out" | grep -qF '**Testing doc**: `.scratch/testing.md`' || fail "no origin: index.md not read"
git -C "$tmp/noorigin" worktree add -q "$tmp/noorigin-child" -b child
[ "$(cd "$tmp/noorigin-child" && index)" = "$out" ] || fail "no origin, child worktree: output differs"
[ "$(readlink "$tmp/noorigin-child/.scratch")" = "$projects/$key" ] || fail "no origin, child worktree: no link"
[ "$(cd "$tmp/noorigin-child" && index --home)" = "$projects/$key" ] || fail "no origin, child worktree: --home differs"

# A .scratch that isn't the link is left alone, and the index says where the Local home is.
repo "$tmp/taken" https://github.com/acme/taken.git
printf '%s\n' "$section" > "$tmp/taken/CLAUDE.md"
mkdir "$tmp/taken/.scratch"
out="$(cd "$tmp/taken" && index)"
[ -d "$tmp/taken/.scratch" ] && [ ! -L "$tmp/taken/.scratch" ] || fail "taken: replaced .scratch"
printf '%s\n' "$out" | grep -q 'is not a link to it' || fail "taken: no note"

# Under 10,000 characters, in both forms, however long the index.
repo "$tmp/long" https://github.com/acme/long.git
{ echo '## kstack'; i=0; while [ $i -lt 200 ]; do echo "- **Doc $i**: \`docs/$i.md\`. Read before you \"quote\" a long line, a long line, a long line."; i=$((i + 1)); done; } > "$tmp/long/CLAUDE.md"
out="$(cd "$tmp/long" && index)"
[ "$(printf '%s\n' "$out" | wc -c)" -lt 10000 ] || fail "long: text over the cap"
[ "$(cd "$tmp/long" && index SubagentStart | wc -c)" -lt 10000 ] || fail "long: JSON over the cap"
printf '%s\n' "$out" | grep -q 'cut short' || fail "long: no note that the index was cut"
printf '%s\n' "$out" | grep -q 'Prefer `kstack:<skill>`' || fail "long: lost the stack lines"

# Quotes grow when the JSON escapes them, so the cut counts them twice.
repo "$tmp/quotes" https://github.com/acme/quotes.git
q='""""""""""'; { echo '## kstack'; i=0; while [ $i -lt 70 ]; do echo "- **Doc $i**: \`d.md\`. Read before $q$q$q$q$q$q."; i=$((i + 1)); done; } > "$tmp/quotes/CLAUDE.md"
[ "$(wc -c < "$tmp/quotes/CLAUDE.md")" -lt 9000 ] || fail "quotes: the case is too long to test the escaping"
json="$(cd "$tmp/quotes" && index SubagentStart)"
[ "$(printf '%s\n' "$json" | wc -c)" -lt 10000 ] || fail "quotes: JSON over the cap"
[ "$(printf '%s' "$json" | jq -r .hookSpecificOutput.additionalContext)" = "$(cd "$tmp/quotes" && index)" ] || fail "quotes: JSON text differs from the plain text"

echo "ok: index.sh"
