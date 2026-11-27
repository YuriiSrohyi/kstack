# One TSV row per ticket of an Effort, from state.sh's GraphQL answer. Each comment the run posts opens
# with a fixed marker, and a ticket's state is its last marker's. state.sh adds what only git knows.
# Only the team's comments count: anyone else's is neither a marker nor an answer.
# Once a PR that closes the Effort has merged, the comments before it are history on a closed ticket and
# on one reopened since, which starts over. A ticket that was open all along, or parked, keeps them.
# Columns: number, state, title, branch, worktree, runner, session, sent-back count, detail.

def opening: sub("^\\s+"; "");
def marker:
  opening
  | if startswith("**Checkpoint started**") then "started"
    elif startswith("**Answered**") then "answered"
    elif startswith("**Sent back**") then "sent-back"
    elif startswith("**Parked:") then "parked"
    elif startswith("**Resumed**") then "resumed"
    elif startswith("**Gate:") then "gate"
    elif test("^## Checkpoint[ \\t\\r]*(\\n|$)") then "closing"
    elif startswith("**Supersedes:") or startswith("**Seam decided unattended**") then "note"
    else null end;
def field($name): (capture("(?m)^- " + $name + ": *(?<v>[^\\r\\n]*)") | .v) // "";
def dash: if . == null or . == "" then "-" else . end;

.data.viewer.login as $me
| .data.repository.issue as $effort
| ([$effort.closedByPullRequestsReferences.nodes[]? | select(.state == "MERGED") | .mergedAt] | max // "") as $landed
| ([$effort.subIssues.nodes[]?] | if length == 0 then [$effort] else . end) as $tickets
| ($tickets + (if any($tickets[]; .number == $effort.number) then [] else [$effort + {isEffort: true}] end))[]
| . as $t
| [.comments.nodes | to_entries[]
   | select(.value.viewerDidAuthor or (.value.authorAssociation | IN("OWNER", "MEMBER", "COLLABORATOR")))
   | {at: .key, url: .value.url, body: .value.body, kind: (.value.body | marker), new: (.value.createdAt > $landed
     or any($t.labels.nodes[]; .name == "parked")
     or ($t.state == "OPEN" and $t.stateReason != "REOPENED"))}] as $read
| [$read[] | select(.new)] as $all
| any($read[]; .new == false and .kind != null) as $history
| [$all[] | select(.kind != null and .kind != "note")] as $run
# An answer moves the state only when a child asked.
| ([range($run | length) | select($run[.].kind != "answered" or (. > 0 and ($run[. - 1].kind | IN("gate", "started", "answered")))) | $run[.]]) as $run
| ($run | last | .kind) as $last
| ([$run[] | select(.kind == "started")] | last) as $start
| ([$run[] | select(.kind == "closing")] | last) as $closing
| ([$run[] | select(.kind == "parked")] | last) as $park
# A park starts the ticket over: send backs before it no longer count.
| ([$run[] | select(.kind == "resumed" or .kind == "parked")] | last | .at // -1) as $over
| ([$run[] | select(.kind == "sent-back" and .at > $over)]) as $backed
| ($backed | last) as $back
| ($backed | length) as $backs
| ([$all[] | select($park != null and .kind == null and .at > $park.at) | .url] | join(" ")) as $answer
| (($start.body // "") | field("Runner")) as $runner
| (($start.body // "") | field("Worktree")) as $where
| ([.assignees.nodes[].login]) as $held
| (any(.labels.nodes[]; .name == "parked")) as $parked
| (if ($t.isEffort // false) then
     if $parked then (if $answer != "" then "effort-answered" else "effort-parked" end)
     elif .state == "CLOSED" and (.stateReason | IN("NOT_PLANNED", "DUPLICATE")) then "effort-dropped"
     else "effort" end
   # A single-issue Effort's Checkpoint closes its issue before the PR merges, so a later park sits on a
   # closed issue, and that park is the Effort's. A ticket of a spec parks only while open.
   elif $parked and .number == $effort.number then (if $answer != "" then "answered" else "parked" end)
   # Closed as not planned, or as a duplicate: dropped, not finished.
   elif .state == "CLOSED" and (.stateReason | IN("NOT_PLANNED", "DUPLICATE")) then "dropped"
   elif .state == "CLOSED" then (if .stateReason == "COMPLETED" and ($last | IN("closing", "started", "sent-back", "answered", "gate")) then "done" else "closed" end)
   elif $parked then (if $answer != "" then "answered" else "parked" end)
   elif ($held | length) > 0 and (any($held[]; . == $me) | not) then "theirs"
   elif $last == "closing" then "ready"
   elif $last == "sent-back" then "sent-back"
   elif $last == "gate" and ($runner | startswith("claude")) then "asking"
   elif $last == "started" or $last == "answered" or $last == "gate" then "started"
   elif ($held | length) > 0 and ($history | not) then "claimed"
   elif .issueDependenciesSummary.blockedBy > 0 then "blocked"
   else "frontier" end) as $state
| (if $state == "answered" or $state == "effort-answered" then "answer " + $answer
   elif $state == "parked" or $state == "effort-parked" then "park " + ($park.url // "with no park comment")
   elif $state == "theirs" then "held by " + ($held | join(", "))
   elif $state == "sent-back" or ($state == "started" and $back != null and ($closing == null or $closing.at < $back.at)) then "sent back " + $back.url
   elif $closing != null and ($state | IN("ready", "done")) then "closing comment " + $closing.url
   # A dropped ticket's work counts only from a closing comment after its last start.
   elif $closing != null and $state == "dropped" and ($start == null or $closing.at > $start.at) then "closing comment " + $closing.url
   elif .comments.totalCount > 100 then "over 100 comments: read the first ones yourself"
   else "" end) as $detail
| [ .number, $state, .title,
    (($where | (capture("on `(?<b>[^`]+)`") | .b) // "") | dash),
    (($where | sub(",? on `[^`]+`.*$"; "") | gsub("`"; "")) | dash),
    ($runner | dash), (($start.body // "") | field("Session") | gsub("`"; "") | dash),
    $backs, ($detail | dash) ]
| @tsv
