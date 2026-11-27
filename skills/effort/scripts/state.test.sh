#!/bin/sh
# Proves state.sh on a throwaway repo and made-up tickets. Needs jq. Usage: sh state.test.sh
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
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
git checkout -q -b loose merged && git push -q origin loose && git checkout -q 1-effort
git worktree add -q "$tmp/loose" loose && echo x > "$tmp/loose/new"
tmp="$(cd "$tmp" && pwd -P)"
mkdir "$tmp/plain"
top="$(git rev-parse --show-toplevel)"

start() { printf '**Checkpoint started** by `kstack:effort` for #1.\n\n- Runner: %s\n- Session: `s`\n- Worktree: `%s`, on `%s`\n- To step in: x' "$1" "$2" "$3"; }
closing='## Checkpoint

**Light Verify:** PASS'
tickets='[]'
expected=''
by=MEMBER reason='' at=2026-02-02T00:00:00Z
# case <expected state> <issue state> <label> <assignee> <blockers> <comment>…
case_() {
  want="$1" st="$2" label="$3" who="$4" blocked="$5"; shift 5
  n=$((${n:-9} + 1))
  t="$(jq -n --argjson n "$n" --arg st "$st" --arg label "$label" --arg who "$who" --argjson b "$blocked" --arg by "$by" --arg at "$at" --arg reason "$reason" '
    {number: $n, stateReason: $reason, title: "t", state: $st, issueDependenciesSummary: {blockedBy: $b},
     assignees: {nodes: (if $who == "" then [] else [{login: $who}] end)},
     labels: {nodes: (if $label == "" then [] else [{name: $label}] end)},
     comments: {totalCount: ($ARGS.positional | length), nodes: [$ARGS.positional[] | {createdAt: $at, url: "u", body: ., viewerDidAuthor: false, authorAssociation: $by}]}}' --args -- "$@")"
  tickets="$(printf '%s' "$tickets" | jq --argjson t "$t" '. + [$t]')"
  expected="$expected#$n $want
"
}
child="$(start Orca "$tmp/child" waiting)"
plain="$(start 'claude -p' "$tmp/child" waiting)"
landed="$(start Orca "$tmp/landed" merged)"
loose="$(start Orca "$tmp/loose" loose)"
else="$(start Orca "$tmp/plain" merged)"
odd="$(start Orca "$tmp/child" 'waiting^{commit}')"
same="$(start Orca "$top" 1-effort)"
gone="$(start Orca "$tmp/none" never-pushed)"
back='**Sent back** by `kstack:effort`: conflict'
park='**Parked: irreversible**'

case_ frontier  OPEN ''     ''   0
case_ blocked   OPEN ''     ''   1
case_ theirs    OPEN ''     ann  0
case_ claimed   OPEN ''     me   0
case_ started   OPEN ''     ''   0 "$child"
case_ started   OPEN ''     me   0 "$child"
case_ ready     OPEN ''     me   0 "$child" "$closing"
case_ started   OPEN ''     me   0 "$gone" "$closing"
case_ landed    OPEN ''     me   0 "$landed" "$closing"
case_ landed    OPEN ''     me   0 "$same" "$closing"
case_ closed    CLOSED ''   me   0 "$landed" "$closing"
case_ landed    OPEN ''     me   0 "$loose" "$closing"
case_ closed    CLOSED ''   me   0 "$loose" "$closing"
case_ closed    CLOSED ''   me   0 "$else" "$closing"
case_ started   OPEN ''     me   0 "$odd" "$closing"
by=NONE
case_ frontier  OPEN ''     ''   0 "$child"
case_ parked    OPEN parked ''   0 'a stranger: do option 1'
by=MEMBER
case_ closed    CLOSED ''   me   0 "$same" "$closing"
case_ closed    CLOSED ''   me   0 "$child" "$closing"
reason=COMPLETED
case_ closed-early CLOSED '' me  0 "$child" "$closing"
case_ closed-early CLOSED '' me  0 "$child" "$closing" "$back"
case_ closed-early CLOSED '' me  0 "$child" "$closing" "$back" "$child"
case_ closed-early CLOSED '' me  0 "$child"
case_ landed    CLOSED ''   me   0 "$landed" "$closing"
case_ closed    CLOSED ''   me   0 "$loose" "$closing"
case_ closed    CLOSED ''   me   0 "$else" "$closing"
case_ closed    CLOSED ''   me   0 "$same" "$closing"
case_ closed    CLOSED ''   me   0 "$gone" "$closing"
case_ closed    CLOSED ''   me   0 "$child" "$park"
case_ closed    CLOSED ''   me   0
reason=NOT_PLANNED
case_ dropped   CLOSED ''   me   0 "$child" "$closing"
case_ dropped   CLOSED ''   me   0 "$landed" "$closing"
case_ dropped   CLOSED ''   ''   0
case_ dropped   CLOSED parked '' 0 "$child" "$park" 'do option 1'
reason=DUPLICATE
case_ dropped   CLOSED ''   ''   0
reason=''
case_ sent-back OPEN ''     me   0 "$child" "$closing" "$back"
case_ started   OPEN ''     me   0 "$child" "$closing" "$back" "$child"
case_ ready     OPEN ''     me   0 "$child" "$closing" "$back" "$child" "$closing"
case_ asking    OPEN ''     me   0 "$plain" '**Gate: Blocked** x'
case_ started   OPEN ''     me   0 "$plain" '**Gate: Blocked** x' '**Answered** by the dev: y'
case_ asking    OPEN ''     me   0 "$plain" "$closing" "$back" "$plain" '**Gate: Blocked** x'
case_ started   OPEN ''     me   0 "$child" '**Gate:** x. Answer: y'
case_ parked    OPEN parked ''   0 "$child" "$park"
case_ parked    OPEN parked ''   0 "$child" "$park" '**Supersedes:** u'
case_ answered  OPEN parked ''   0 "$child" "$park" 'do option 1'
case_ parked    OPEN parked ''   0 "$child" "$park" 'a note' "$park"
case_ answered  OPEN parked ''   0 "$child" "$park" "$park" 'do option 1' '**Supersedes:** u'
case_ frontier  OPEN ''     ''   0 "$child" "$park" 'do option 1'
case_ frontier  OPEN ''     ''   0 "$child" "$park" 'do option 1' '**Resumed** by x'
case_ started   OPEN ''     me   0 "$child" "$park" 'do option 1' '**Resumed** by x' "$child"
case_ started   OPEN ''     me   0 "$child" '## Checkpoint notes of mine'
case_ ready     OPEN ''     me   0 "$child" "$closing" '**Answered**: the stack is back'
case_ frontier  OPEN ''     ''   0 "$child" "$closing" "$back" "$child" "$park" 'do it'
case_ answered  OPEN parked ''   0 "$child" "$park" 'a note' 'do option 1'
# The dev closed a parked ticket of a spec to ship the rest, and left the label on.
case_ closed    CLOSED parked '' 0 "$child" "$park" 'do option 1'
reason=REOPENED
case_ ready     OPEN ''     me   0 "$child" "$closing"
reason=''

# Comments from before the Effort's PR merged.
at=2025-12-31T00:00:00Z
case_ started   OPEN ''     me   0 "$child"
case_ ready     OPEN ''     me   0 "$child" "$closing"
case_ sent-back OPEN ''     me   0 "$child" "$closing" "$back"
case_ asking    OPEN ''     me   0 "$plain" '**Gate: Blocked** x'
case_ parked    OPEN parked ''   0 "$child" "$park"
case_ answered  OPEN parked ''   0 "$child" "$park" 'do option 1'
reason=REOPENED
case_ frontier  OPEN ''     me   0 "$same" "$closing"
case_ frontier  OPEN ''     ''   0 "$child" "$closing" "$back"
case_ parked    OPEN parked ''   0 "$child" "$park"
case_ answered  OPEN parked ''   0 "$child" "$park" 'do option 1'
reason=COMPLETED
case_ closed    CLOSED ''   me   0 "$child" "$closing"
reason='' at=2026-02-02T00:00:00Z

jq -n --argjson t "$tickets" '{data: {viewer: {login: "me"}, repository: {issue: {number: 1, title: "e", state: "OPEN",
  issueDependenciesSummary: {blockedBy: 0}, assignees: {nodes: []}, labels: {nodes: []},
  comments: {totalCount: 0, nodes: []}, closedByPullRequestsReferences: {nodes: [{state: "MERGED", mergedAt: "2026-01-01T00:00:00Z"}, {state: "CLOSED", mergedAt: null}]},
  subIssues: {totalCount: 0, nodes: $t}}}}}' > "$tmp/state.json"
KSTACK_STATE_JSON="$tmp/state.json" sh "$here/state.sh" 1 1-effort > "$tmp/out"
awk '/^#/ && $2 != "effort" { print $1, $2 }' "$tmp/out" > "$tmp/got"
printf '%s' "$expected" > "$tmp/want"
# A park starts the send backs over: cases with a send back, less the one that parked after it.
[ "$(grep -c 'sent back [0-9]' "$tmp/out")" = 7 ]
# With no Effort branch, or one that isn't pushed, git says nothing: no landed, no closed-early.
KSTACK_STATE_JSON="$tmp/state.json" sh "$here/state.sh" 1 > "$tmp/bare"
KSTACK_STATE_JSON="$tmp/state.json" sh "$here/state.sh" 1 nope | grep -v "isn't pushed" | diff "$tmp/bare" -
if grep -E '^#[0-9]+ +(landed|closed-early|done)' "$tmp/bare"; then exit 1; fi
diff "$tmp/want" "$tmp/got"

# A single-issue Effort is its own only ticket. Its Checkpoint closes it before the PR merges, so its
# park can sit on a closed issue. A comment of the run's, such as a second park, isn't an answer.
single=0 merged='' why=COMPLETED
one() { # <expected state> <label> <comment>…
  want="$1" label="$2"; shift 2
  jq -n --arg label "$label" --arg merged "$merged" --arg why "$why" '{data: {viewer: {login: "me"}, repository: {issue: {number: 1, title: "e", state: "CLOSED",
    stateReason: $why, issueDependenciesSummary: {blockedBy: 0}, assignees: {nodes: []},
    labels: {nodes: (if $label == "" then [] else [{name: $label}] end)},
    comments: {totalCount: ($ARGS.positional | length), nodes: [$ARGS.positional[] | {createdAt: "2026-02-02T00:00:00Z",
      url: "u", body: ., viewerDidAuthor: false, authorAssociation: "MEMBER"}]},
    closedByPullRequestsReferences: {nodes: [if $merged == "" then {state: "OPEN", mergedAt: null}
      else {state: "MERGED", mergedAt: $merged} end]}, subIssues: {totalCount: 0, nodes: []}}}}}' \
    --args -- "$@" > "$tmp/one.json"
  got="$(KSTACK_STATE_JSON="$tmp/one.json" sh "$here/state.sh" 1 1-effort | awk '/^#/ { print $2 }')"
  [ "$got" = "$want" ] || { echo "single issue: want $want, got $got" >&2; exit 1; }
  single=$((single + 1))
}
one closed   ''     "$same" "$closing"
one parked   parked "$same" "$closing" "$park"
one parked   parked "$same" "$closing" "$park" "$park"
one parked   parked "$same" "$closing" "$park" '**Supersedes:** u'
one answered parked "$same" "$closing" "$park" 'do option 1'
one answered parked "$same" "$closing" "$park" 'a note' 'do option 1' '**Supersedes:** u'
one closed   ''     "$same" "$closing" "$park" 'do option 1' '**Resumed** by x'
# Its PR merged after the park, and the label stayed.
merged=2026-03-01T00:00:00Z
one parked   parked "$same" "$closing" "$park"
one closed   ''     "$same" "$closing"
merged=''
# Closed as not planned: dropped, unless its label says it's parked.
why=NOT_PLANNED
one dropped  ''     "$same" "$closing"
one dropped  ''
one parked   parked "$same" "$closing" "$park"
one answered parked "$same" "$closing" "$park" 'do option 1'
why=DUPLICATE
one dropped  ''     "$same" "$closing"
why=COMPLETED
# A dropped ticket whose work reached the Effort branch says so: through a merged sub-branch, or a
# Checkpoint in the Effort worktree that closed it. Never a park's empty sub-branch, nor a closing comment
# from before a send back. A dropped spec with open tickets is effort-dropped.
drop() { # <number> <comment>…
  n="$1"; shift
  jq -n --argjson n "$n" '{number: $n, title: "t", state: "CLOSED", stateReason: "NOT_PLANNED",
    issueDependenciesSummary: {blockedBy: 0}, assignees: {nodes: []}, labels: {nodes: []},
    comments: {totalCount: ($ARGS.positional | length), nodes: [$ARGS.positional[] | {createdAt: "2026-02-02T00:00:00Z",
      url: "u", body: ., viewerDidAuthor: false, authorAssociation: "MEMBER"}]}}' --args -- "$@"
}
jq -n --argjson t "$(printf '%s\n' "$(drop 2 "$landed" "$closing")" "$(drop 3 "$child" "$closing")" \
  "$(drop 4 "$same" "$closing")" "$(drop 5 "$same")" "$(drop 6 "$landed" "$park")" \
  "$(drop 7 "$landed" "$closing" "$back" "$landed" "$park")" | jq -s .)" '{data: {viewer: {login: "me"}, repository: {issue: {
  number: 1, title: "e", state: "CLOSED", stateReason: "NOT_PLANNED", issueDependenciesSummary: {blockedBy: 0},
  assignees: {nodes: []}, labels: {nodes: []}, comments: {totalCount: 0, nodes: []},
  closedByPullRequestsReferences: {nodes: []}, subIssues: {totalCount: 6, nodes: $t}}}}}' > "$tmp/drop.json"
KSTACK_STATE_JSON="$tmp/drop.json" sh "$here/state.sh" 1 1-effort |
  awk '/^#/ { n = $1; s = $2; print n, s } /its work is in/ { print n, "work" }' > "$tmp/drop"
printf '#2 dropped\n#2 work\n#3 dropped\n#4 dropped\n#4 work\n#5 dropped\n#6 dropped\n#7 dropped\n#1 effort-dropped\n' | diff - "$tmp/drop"
single=$((single + 7))
echo "ok: $(($(grep -c . "$tmp/want") + single)) states"
