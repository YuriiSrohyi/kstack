#!/bin/sh
# Writes a PR's unresolved review threads to a JSON file, so their text never passes through a shell
# command. Usage: threads.sh <pr> <out-file>. Run it from inside the repo.
set -eu
pr="${1:?usage: threads.sh <pr> <out-file>}"
out="${2:?usage: threads.sh <pr> <out-file>}"
gh api graphql -F owner='{owner}' -F repo='{repo}' -F pr="$pr" -f query='
query($owner: String!, $repo: String!, $pr: Int!) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100) {
        nodes {
          id
          isResolved
          isOutdated
          path
          line
          comments(first: 50) {
            nodes { databaseId author { login } createdAt body }
          }
        }
      }
    }
  }
}' --jq '[.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved | not)]' > "$out"
echo "$(grep -o '"id":"PRRT_' "$out" | wc -l | tr -d ' ') unresolved threads in $out"
