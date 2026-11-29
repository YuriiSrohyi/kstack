#!/bin/sh
# Proves state-local.sh: an Effort on the local tracker reads as the same states as on GitHub Issues.
# Each case writes one sample folder in a throwaway repo's .scratch/tracker/ and the GitHub input for the
# same items, then runs both through state.sh. Needs jq and git. Usage: sh state-local.test.sh
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
# Comment headers are in local time. A zone 9 hours east of UTC proves the merge time is read in it.
export TZ=JST-9
git init -q --bare "$tmp/origin"
git clone -q "$tmp/origin" "$tmp/repo" 2>/dev/null
cd "$tmp/repo"
git checkout -q -b 1-effort
git commit -q --allow-empty -m base && git push -q origin 1-effort
git checkout -q -b merged && git commit -q --allow-empty -m m && git push -q origin merged
git checkout -q 1-effort && git merge -q --no-ff merged -m m && git push -q origin 1-effort
git checkout -q -b waiting && git commit -q --allow-empty -m w && git push -q origin waiting
git checkout -q 1-effort
git worktree add -q "$tmp/child" waiting
git worktree add -q "$tmp/landed" merged
tmp="$(cd "$tmp" && pwd -P)"
top="$(git rev-parse --show-toplevel)"

# .scratch links to the Local home, as the index script makes it.
tracker="$tmp/home/tracker"
mkdir -p "$tracker/inbox" "$tracker/done" "$tracker/maps"
ln -s "$tmp/home" .scratch

# gh stands in for the Effort branch's merged PRs, and keeps its arguments.
mkdir "$tmp/bin"
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >> "%s/gh.args"\ncat "%s/merged"\n' "$tmp" "$tmp" > "$tmp/bin/gh"
chmod +x "$tmp/bin/gh"
PATH="$tmp/bin:$PATH"
merged=''
echo '[]' > "$tmp/merged"

start() { printf '**Checkpoint started** by `kstack:effort` for k1.\n\n- Runner: %s\n- Session: `s`\n- Worktree: `%s`, on `%s`\n- To step in: x' "$1" "$2" "$3"; }
closing='## Checkpoint

**Light Verify:** PASS'
child="$(start Orca "$tmp/child" waiting)"
plain="$(start 'claude -p' "$tmp/child" waiting)"
landed="$(start Orca "$tmp/landed" merged)"
same="$(start Orca "$top" 1-effort)"
back='**Sent back** by `kstack:effort`: conflict'
park='**Parked: irreversible** Which option?'

# Blockers: an open follow-up, a done one, a dropped one, a closed Effort in done/, and k8, which names no item.
item() { # <file> <id> <State:> <Parked:> <Claim:> <Blocked by:> <comment>…: one tracker file.
  f="$1" id="$2"
  printf '# %s: t\n\nState: %s\nLabel: ready-for-agent\nParked: %s\nClaim: %s\nBlocked by: %s\n\n## What to build\n\nState: dropped\n\n## Comments\n' \
    "$id" "$3" "$4" "$5" "$6" > "$f"
  shift 6
  c=0
  # A comment that opens with a marker is the run's, any other the dev's.
  for body; do
    c=$((c + 1))
    case "$body" in '**'* | '## Checkpoint'*) by=run ;; *) by=dev ;; esac
    printf '\n### c%s · %s · %s\n%s\n' "$c" "$at" "$by" "$body" >> "$f"
  done
}
at='2026-02-02 09:00' utc=2026-02-02T00:00:00Z
item "$tracker/inbox/k5-open.md" k5 open no none none
item "$tracker/inbox/k6-done.md" k6 done no none none
item "$tracker/inbox/k9-dropped.md" k9 dropped no none none
mkdir "$tracker/done/k7-old"
item "$tracker/done/k7-old/spec.md" k7 done no none none

node() { # <number> <State:> <Parked:> <Claim:> <open blockers> <comment>…: the item as GitHub gives it.
  a="$1" b="$2" c="$3" d="$4" e="$5"
  shift 5
  jq -n --argjson n "$a" --arg st "$b" --arg parked "$c" --arg claim "$d" --argjson blocked "$e" --arg at "$utc" --arg merged "$merged" '
    {number: $n, title: "t", state: (if $st == "open" then "OPEN" else "CLOSED" end),
     # An item that is open after its Effort PR merged was reopened.
     stateReason: (if $st == "done" then "COMPLETED" elif $st == "dropped" then "NOT_PLANNED"
       elif $merged != "" then "REOPENED" else null end),
     issueDependenciesSummary: {blockedBy: $blocked},
     assignees: {nodes: (if $claim == "none" then [] else [{login: "me"}] end)},
     labels: {nodes: ([{name: "ready-for-agent"}] + (if $parked == "yes" then [{name: "parked"}] else [] end))},
     comments: {totalCount: ($ARGS.positional | length), nodes: [$ARGS.positional[] | {createdAt: $at, url: "u", body: .,
       viewerDidAuthor: false, authorAssociation: "MEMBER"}]}}' --args -- "$@"
}
n=0
effort() { # <State:> <Parked:> <comment>…: a new Effort, k<n>, with no tickets yet.
  n=$((n + 10))
  t=$((n + 10))
  dir="$tracker/k$n-sample"
  mkdir "$dir"
  st="$1" pk="$2"
  shift 2
  item "$dir/spec.md" "k$n" "$st" "$pk" none none "$@"
  node "$n" "$st" "$pk" none 0 "$@" > "$tmp/effort.json"
  : > "$tmp/tickets.json"
}
ticket() { # <State:> <Parked:> <Claim:> <Blocked by:> <open blockers> <comment>…: a ticket of the Effort.
  t=$((t - 1))
  st="$1" pk="$2" cl="$3" bl="$4" ob="$5"
  shift 5
  item "$dir/k$t-ticket.md" "k$t" "$st" "$pk" "$cl" "$bl" "$@"
  node "$t" "$st" "$pk" "$cl" "$ob" "$@" >> "$tmp/tickets.json"
}
states() { # <effort id> <json>: the state on each row state.sh prints.
  KSTACK_STATE_JSON="$2" sh "$here/state.sh" "$1" 1-effort > "$tmp/out"
  awk '/^#/ { printf "%s%s", s, $2; s = " " }' "$tmp/out"
}
cases=0
check() { # <state>…: the rows state.sh prints, the tickets then the Effort's, the same from both trackers.
  sh "$here/state-local.sh" "k$n" > "$tmp/local.json"
  jq -s --slurpfile e "$tmp/effort.json" --arg merged "$merged" '{data: {viewer: {login: "me"}, repository: {issue: ($e[0] + {
    closedByPullRequestsReferences: {nodes: (if $merged == "" then [] else [{state: "MERGED", mergedAt: $merged}] end)},
    subIssues: {totalCount: length, nodes: sort_by(.number)}})}}}' "$tmp/tickets.json" > "$tmp/github.json"
  there="$(states "$n" "$tmp/github.json")"
  here_="$(states "k$n" "$tmp/local.json")"
  [ "$here_" = "$*" ] && [ "$there" = "$*" ] || { echo "k$n: want $*, local files $here_, GitHub $there" >&2; exit 1; }
  cases=$((cases + 1))
}

# One sample folder for each state that state.test.sh covers.
effort open no; ticket open no none none 0;                                       check frontier effort
effort open no; ticket open no none k5 1;                                         check blocked effort
effort open no; ticket open no none 'k6, k7, k9' 0;                               check frontier effort
effort open no; ticket open no none 'k6, k8' 1;                                   check blocked effort
# Every claim is this dev's, as the one login is on GitHub: theirs can't happen on local files.
effort open no; ticket open no wt-a none 0;                                       check claimed effort
effort open no; ticket open no wt-a none 0 "$child";                              check started effort
effort open no; ticket open no wt-a none 0 "$child" "$closing";                   check ready effort
effort open no; ticket open no wt-a none 0 "$landed" "$closing";                  check landed effort
effort open no; ticket done no none none 0 "$landed" "$closing";                  check landed effort
effort open no; ticket done no none none 0 "$same" "$closing";                    check closed effort
effort open no; ticket done no none none 0 "$child" "$closing";                   check closed-early effort
effort open no; ticket dropped no none none 0 "$child" "$closing";                check dropped effort
effort open no; ticket open no wt-a none 0 "$child" "$closing" "$back";           check sent-back effort
effort open no; ticket open no wt-a none 0 "$child" "$closing" "$back" "$child";  check started effort
effort open no; ticket open no wt-a none 0 "$plain" '**Gate: Blocked** x';        check asking effort
effort open no; ticket open no wt-a none 0 "$plain" '**Gate: Blocked** x' '**Answered** by the dev: y'; check started effort
effort open no; ticket open yes none none 0 "$child" "$park";                     check parked effort
effort open no; ticket open yes none none 0 "$child" "$park" '**Supersedes:** u'; check parked effort
effort open no; ticket open yes none none 0 "$child" "$park" 'do option 1';       check answered effort
effort dropped no; ticket dropped no none none 0 "$landed" "$closing";            check dropped effort-dropped
effort open yes "$park"; ticket open no none none 0;                              check frontier effort-parked
effort open yes "$park" 'do option 1'; ticket open no none none 0;                check frontier effort-answered
# Two tickets, in the order of their ids' numbers, which isn't the order of their file names.
effort open no; ticket open no none none 0; t=1001; ticket open no wt-a none 0 "$child"; check frontier started effort
# An Effort with no tickets, a folder with only spec.md, is its own only ticket.
effort done no "$same" "$closing";                                                check closed
effort done yes "$same" "$closing" "$park";                                       check parked
effort done yes "$same" "$closing" "$park" 'do option 1';                         check answered
effort dropped no "$same" "$closing";                                             check dropped
# A closed Effort sits in done/.
effort done no; ticket done no none none 0 "$same" "$closing"; mv "$dir" "$tracker/done/"; check closed effort

# The Effort's PR merged at 09:00 local time. Comments before it are history on a closed item and on one
# open since, unless it's parked. 08:30 is before it here, but after it read as UTC.
merged=2026-01-01T00:00:00Z
echo '[{"mergedAt": "2026-01-01T00:00:00Z"}]' > "$tmp/merged"
at='2026-01-01 08:30' utc=2025-12-31T23:30:00Z
effort open no; ticket done no none none 0 "$child" "$closing";                   check closed effort
effort open no; ticket open no wt-a none 0 "$same" "$closing";                    check frontier effort
effort open no; ticket open yes none none 0 "$child" "$park" 'do option 1';       check answered effort
effort done yes "$same" "$closing" "$park";                                       check parked
at='2026-01-01 09:30' utc=2026-01-01T00:30:00Z
effort open no; ticket open no wt-a none 0 "$child";                              check started effort
grep -q -- "--head k$n-sample " "$tmp/gh.args"
# With the Effort branch given, such as one named by a prefixed pattern, its PRs are the ones read.
sh "$here/state-local.sh" "k$n" "feature/PROJ-1-k$n-sample" > /dev/null
grep -q -- "--head feature/PROJ-1-k$n-sample " "$tmp/gh.args"
merged=''
echo '[]' > "$tmp/merged"
at='2026-02-02 09:00' utc=2026-02-02T00:00:00Z

# A park and its answer: the run's park reads parked, and the same ticket reads answered after a later dev comment.
effort open no; ticket open yes none none 0 "$child" "$park"; check parked effort
grep -q "^    park k$t c2\$" "$tmp/out"
printf '\n### c3 · 2026-02-02 10:00 · dev\ndo option 1\n' >> "$dir/k$t-ticket.md"
sh "$here/state-local.sh" "k$n" > "$tmp/local.json"
[ "$(states "k$n" "$tmp/local.json")" = 'answered effort' ]
grep -q "^    answer k$t c3\$" "$tmp/out"
cases=$((cases + 1))

# A comment header that isn't one fails, rather than joining the comment above it.
printf '\n### c4 · 2026-02-02 10:00:00 · dev\ndo option 2\n' >> "$dir/k$t-ticket.md"
if sh "$here/state-local.sh" "k$n" > /dev/null 2>&1; then echo 'a bad header passed' >&2; exit 1; fi

# A ticket file that isn't named k<n>-<name>.md fails, and so does gh.
rm "$dir/k$t-ticket.md"
sh "$here/state-local.sh" "k$n" > /dev/null
printf '# k1: t\n\nState: open\n\n## Comments\n' > "$dir/k1.md"
if sh "$here/state-local.sh" "k$n" > /dev/null 2>&1; then echo 'a misnamed ticket passed' >&2; exit 1; fi
rm "$dir/k1.md" "$tmp/merged"
if sh "$here/state-local.sh" "k$n" 2>&1 > /dev/null | grep -q 'gh pr list failed'; then :; else echo 'a failing gh passed' >&2; exit 1; fi

# An id with no folder fails.
if sh "$here/state-local.sh" k999 > /dev/null 2>&1; then echo 'k999 has no folder, but state-local.sh passed' >&2; exit 1; fi
echo "ok: $cases sample folders"
