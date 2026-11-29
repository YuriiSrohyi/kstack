#!/bin/sh
# Prints the JSON that state.jq reads, in the shape of state.sh's GraphQL answer, for an Effort on the local
# tracker. Usage: state-local.sh <effort> [<effort branch>], such as k12. The branch defaults to the folder's
# name, the default Branch name pattern; pass it when the review-and-land doc names another pattern. Run it in a worktree whose .scratch links to the
# Local home. To print the states, hand the JSON to state.sh:
#   f="$(mktemp)" && sh state-local.sh k12 <effort branch> > "$f" && KSTACK_STATE_JSON="$f" sh state.sh k12 <effort branch>
# The Effort is its folder in .scratch/tracker/ or in done/, and its tickets are the k*.md files beside
# spec.md. Where the files and GitHub differ:
# - Every claim is this dev's, as on GitHub, where the run and the dev share one login. No ticket reads theirs.
# - Comment times are local, and so is the Effort PR's merge time here, so the two compare.
# - The files keep no reopen. Every ticket is closed before its Effort's PR merges, so an item that is open
#   after that merge reads as reopened: its comments from before it are history, unless it's parked.
# - The merged PRs are the Effort branch's, since no PR closes a file.
# - Each item gives its last 100 comments, as the GraphQL query does.
set -eu
effort="${1:?usage: state-local.sh <effort, such as k12> [<effort branch>]}"
branch="${2:-}"
case "$effort" in k | k*[!0-9]* | [!k]*) echo "not an id such as k12: $effort" >&2; exit 2 ;; esac
tracker="$(git rev-parse --show-toplevel)/.scratch/tracker"

folder=''
for d in "$tracker/$effort"-* "$tracker/done/$effort"-*; do
  [ -f "$d/spec.md" ] || continue
  [ -z "$folder" ] || { echo "two folders for $effort: $folder and $d" >&2; exit 1; }
  folder="$d"
done
[ -n "$folder" ] || { echo "no folder for $effort in $tracker or its done/" >&2; exit 1; }

branch="${branch:-${folder##*/}}"
prs="$(gh pr list --head "$branch" --state merged --json mergedAt --limit 100)" ||
  { echo "gh pr list failed for the branch $branch" >&2; exit 1; }
merged="$(printf '%s' "$prs" | jq -c '[.[] | {state: "MERGED", mergedAt: (.mergedAt | fromdateiso8601 | strflocaltime("%Y-%m-%dT%H:%M:%S"))}]')"
landed="$(printf '%s' "$merged" | jq -r '[.[].mergedAt] | max // ""')"
# Each item's State: line, by id, for the Blocked by: lines. An Effort's is its spec.md's.
states="$(find -H "$tracker" \( -name 'k*.md' -o -name spec.md \) -exec grep -H -m 1 '^State:' {} + | jq -Rn '[inputs
  | capture("^(?<p>.*):State: *(?<s>[a-z]+)") | (.p | sub("/spec\\.md$"; "") | sub(".*/"; "")) as $f
  | ($f | capture("^(?<id>k[0-9]+)-") | .id) as $id | {key: $id, value: .s}] | from_entries')"

# One file as GraphQL gives an issue. Its top lines are the ones above the first ## heading.
item='split("\n") | map(sub("\r$"; "")) as $l
| (first(range($l | length) | select($l[.] | startswith("## "))) // ($l | length)) as $b
| (first(range($l | length) | select($l[.] == "## Comments")) // ($l | length)) as $c
| def top($k): first($l[:$b][] | capture("^" + $k + ": *(?<v>.*?)\\s*$") | .v) // "";
  top("State") as $st
| (if $st == "open" then "OPEN" elif $st == "done" or $st == "dropped" then "CLOSED"
   else error("\($id): State: is \($st), not open, done or dropped") end) as $state
| (reduce $l[$c + 1:][] as $x ([];
    (($x | capture("^### (?<n>c[0-9]+) *· *(?<d>[0-9]{4}-[0-9]{2}-[0-9]{2}) (?<t>[0-9]{2}:[0-9]{2}) *· *(run|dev)\\s*$")) // null) as $h
    | if $h != null then . + [$h + {lines: []}]
      elif $x | test("^### c[0-9]") then error("\($id): \($x) is not a header such as ### c1 · 2026-11-26 11:15 · run")
      elif length > 0 then .[length - 1].lines += [$x] else . end)) as $comments
| {number: $id, title: ($l[0] | sub("^#\\s*"; "") | sub("^k[0-9]+:\\s*"; "")), state: $state,
   stateReason: (if $st == "done" then "COMPLETED" elif $st == "dropped" then "NOT_PLANNED"
     elif $landed != "" then "REOPENED" else null end),
   assignees: {nodes: (top("Claim") | if . == "" or . == "none" then [] else [{login: "dev"}] end)},
   labels: {nodes: ([top("Label") | select(. != "" and . != "none") | {name: .}]
     + (if top("Parked") == "yes" then [{name: "parked"}] else [] end))},
   # An id that names no item still blocks.
   issueDependenciesSummary: {blockedBy: ([top("Blocked by") | scan("k[0-9]+")
     | select($states[.] // "open" | IN("done", "dropped") | not)] | length)},
   comments: {totalCount: ($comments | length), nodes: [$comments[-100:][] | {createdAt: "\(.d)T\(.t):00",
     url: "\($id) \(.n)", body: (.lines | join("\n") | sub("^\\s+"; "") | sub("\\s+$"; "")),
     viewerDidAuthor: true, authorAssociation: "OWNER"}]}}'
parse() { jq -Rs --arg id "$1" --arg landed "$landed" --argjson states "$states" "$item" "$2"; }

spec="$(parse "$effort" "$folder/spec.md")"
tickets='[]'
for f in "$folder"/k*.md; do
  [ -f "$f" ] || continue
  id="${f##*/}" && id="${id%%-*}"
  case "$id" in k | k*[!0-9]*) echo "$f isn't named k<n>-<name>.md" >&2; exit 1 ;; esac
  ticket="$(parse "$id" "$f")"
  tickets="$(jq -n --argjson t "$tickets" --argjson x "$ticket" '$t + [$x]')"
done
jq -n --argjson e "$spec" --argjson t "$tickets" --argjson m "$merged" '($t | sort_by(.number[1:] | tonumber)) as $t
  | {data: {viewer: {login: "dev"}, repository: {issue: ($e + {closedByPullRequestsReferences: {nodes: $m},
    subIssues: {totalCount: ($t | length), nodes: $t}})}}}'
