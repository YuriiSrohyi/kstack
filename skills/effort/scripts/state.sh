#!/bin/sh
# Prints the state of each ticket of an Effort, from the tracker and git.
# Usage: state.sh <effort> [<effort branch>]. Run it in the Effort worktree. With no branch, or one
# that isn't pushed, it reads the tracker alone: a ticket that would be landed prints ready.
# A state here never says whether a session is alive: the Runner does (runners.md).
set -eu
effort="${1:?usage: state.sh <effort> [<effort branch>]}"
branch="${2:-}"
here="$(cd "$(dirname "$0")" && pwd)"
top="$(git rev-parse --show-toplevel)"
tab="$(printf '\t')"

git fetch -q origin
# Branch and path come from a comment, so each is checked against git before anything uses it.
pushed() {
  case "$1" in '' | -* | *[!A-Za-z0-9._/-]* | *..*) return 1 ;; esac
  git show-ref --verify --quiet "refs/remotes/origin/$1"
}
# A worktree of this repo, with that branch checked out.
on_branch() { git worktree list --porcelain | awk -v t="$1" -v b="refs/heads/$2" '
  /^worktree /{ w = substr($0, 10) } /^branch /{ if (w == t && substr($0, 8) == b) f = 1 } END { exit !f }'; }
# Work in it that isn't in the pushed Effort branch.
loose() { [ -n "$(git -C "$1" status --porcelain)" ] || ! git merge-base --is-ancestor "$(git -C "$1" rev-parse HEAD)" "origin/$branch"; }
if [ -n "$branch" ] && ! pushed "$branch"; then
  echo "origin/$branch isn't pushed"
  branch=''
fi
merged() { [ -n "$branch" ] && git merge-base --is-ancestor "origin/$1" "origin/$branch"; }

fields='number title state stateReason
  assignees(first: 10) { nodes { login } }
  labels(first: 50) { nodes { name } }
  issueDependenciesSummary { blockedBy }
  comments(last: 100) { totalCount nodes { createdAt url body viewerDidAuthor authorAssociation } }'
query="query(\$owner: String!, \$repo: String!, \$n: Int!) { viewer { login } repository(owner: \$owner, name: \$repo) {
  issue(number: \$n) { $fields closedByPullRequestsReferences(first: 50, includeClosedPrs: true) { nodes { state mergedAt } } subIssues(first: 100) { totalCount nodes { $fields } } } } }"

rows="$(if [ -n "${KSTACK_STATE_JSON:-}" ]; then jq -r -f "$here/state.jq" "$KSTACK_STATE_JSON"
  else gh api graphql -F owner='{owner}' -F repo='{repo}' -F n="$effort" -f query="$query" --jq "$(cat "$here/state.jq")"; fi)"

printf '%s\n' "$rows" | while IFS="$tab" read -r n state title sub tree runner session backs detail; do
  place=''
  if [ "$tree" = '-' ]; then :
  elif [ "$tree" = "$top" ]; then place='the Effort worktree'
  elif [ ! -d "$tree" ]; then place='worktree gone'
  elif on_branch "$tree" "$sub"; then place='child worktree'
  else place="not a worktree on $sub"; fi

  # ready: its sub-branch is pushed and not in the pushed Effort branch. landed: it is, so only finishing is left.
  if [ "$state" = ready ]; then
    if ! pushed "$sub"; then
      state=started; detail='closing comment with no pushed sub-branch'
    elif [ "$sub" = "$branch" ] || merged "$sub"; then
      state=landed
      case "$place" in
        'child worktree') if loose "$tree"; then detail="its worktree holds work that isn't in origin/$branch: keep it"; fi ;;
        'not a worktree on '*) detail="the path isn't this ticket's worktree: keep it" ;;
      esac
    fi
  elif [ "$state" = done ]; then
    # Closed as completed by a session of the run. closed-early: its sub-branch isn't in the Effort branch.
    state=closed
    if [ -n "$branch" ] && [ "$sub" != "$branch" ]; then
      if pushed "$sub" && merged "$sub"; then
        if [ "$place" = 'child worktree' ]; then
          if loose "$tree"; then detail="its worktree holds work that isn't in origin/$branch: keep it"; else state=landed; fi
        fi
      elif pushed "$sub" || [ "$place" = 'child worktree' ]; then
        state=closed-early detail="its work isn't in origin/$branch"
      fi
    fi
  elif [ "$state" = dropped ] && [ -n "$branch" ]; then
    # Dropped after its work reached the Effort branch: a Checkpoint there that closed it, or a merged sub-branch.
    # Only after a closing comment: a child that parked before its first commit pushes a sub-branch too.
    case "$detail" in 'closing comment '*)
      if [ "$sub" = "$branch" ] || { pushed "$sub" && merged "$sub"; }; then detail="its work is in origin/$branch"; fi ;;
    esac
  fi

  printf '#%s  %s  %s\n' "$n" "$state" "$title"
  [ "$tree" = '-' ] || printf '    %s: %s on %s\n    %s, session: %s\n' "$place" "$tree" "$sub" "$runner" "$session"
  [ "$backs" = 0 ] || printf '    sent back %s time(s)\n' "$backs"
  [ "$detail" = '-' ] || printf '    %s\n' "$detail"
done

if [ -n "$branch" ] && [ "$(git rev-parse HEAD)" != "$(git rev-parse "origin/$branch")" ]; then
  echo "HEAD ($(git rev-parse --short HEAD)) is not origin/$branch ($(git rev-parse --short "origin/$branch"))"
fi
