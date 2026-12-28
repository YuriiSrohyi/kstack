#!/bin/sh
# Proves doc-local.sh on throwaway repos, with HOME in a temp folder. Needs jq and git. Usage: sh doc-local.test.sh
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tmp="$(cd "$tmp" && pwd -P)"
export HOME="$tmp/home" GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
mkdir -p "$HOME"
calls="$HOME/.kstack/setup-calls"
fail() { echo "FAIL: $1" >&2; exit 1; }
# write <session> <args>: the script as that session's Bash tool runs it.
write() { s="$1"; shift; CLAUDE_CODE_SESSION_ID="$s" sh "$here/doc-local.sh" "$@"; }
# hook <session> <event JSON>: the hook, which must print nothing and exit 0. The session id is in its input. The
# env has another one, as in a session that another session started.
hook() {
  out="$(printf '%s' "$2" | sed "s#^{#{\"session_id\":\"$1\",#" | CLAUDE_CODE_SESSION_ID=outer sh "$here/doc-local.sh" --called 2>&1)" || fail "the hook failed on $2"
  [ -z "$out" ] || fail "the hook printed '$out'"
}
# call <session> <args>: a Skill tool call of kstack:setup. typed: the slash command, as the dev types it.
call() { hook "$1" "$(jq -nc --arg a "$2" '{hook_event_name: "PostToolUse", tool_name: "Skill", tool_input: {skill: "kstack:setup", args: $a}, tool_response: {success: true, commandName: "kstack:setup"}}')"; }
typed() { hook "$1" "$(jq -nc --arg a "$2" '{hook_event_name: "UserPromptSubmit", prompt: "/kstack:setup \($a)"}')"; }
repo() {
  git init -q "$1"
  git -C "$1" remote add origin "https://github.com/acme/$2.git"
  git -C "$1" commit -q --allow-empty -m base
}
snapshot() { find "$HOME" "$tmp/one" "$tmp/shared" -path '*/.git' -prune -o -type f -exec cksum {} + 2>/dev/null | sort; }
# refused <why> <exit> <text in the message> <session> <args>: it fails so, and writes nothing.
refused() {
  why="$1" code="$2" text="$3"; shift 3
  before="$(snapshot)" got=0
  msg="$(write "$@" 2>&1 < /dev/null)" || got=$?
  [ "$got" -eq "$code" ] || fail "$why: exit $got, not $code: $msg"
  case "$msg" in *"$text"*) ;; *) fail "$why: the message is '$msg'" ;; esac
  [ "$(snapshot)" = "$before" ] || fail "$why: it wrote"
}
repo "$tmp/one" one
repo "$tmp/shared" shared
cd "$tmp/one"
home="$HOME/.kstack/projects/acme/one"
draft="$tmp/draft.md"
printf '# Draft\n\n## Layers\n\nNone.' > "$draft"
: > "$tmp/empty"

# With no call recorded at all, the refusal names the call to make, and --hooks-off for a machine with no hooks.
refused 'no call' 1 'skill `kstack:setup` and args `testing`' s1 testing "$draft"
refused 'no call' 1 '--hooks-off' s1 testing "$draft"

# One call writes its one doc: the path, the index line, the opening of the index and the .scratch link.
call s1 tracker
out="$(write s1 tracker "$draft")" || fail 'a called doc was not written'
line='- **Tracker doc**: `.scratch/tracker.md`. Read before you create, read, edit, claim, comment on, label, link or close an issue or a ticket. Its Triage labels section is the triage-labels doc.'
[ "$out" = "$home/tracker.md
$line" ] || fail "the write printed '$out'"
{ cat "$draft"; echo; } | cmp -s - "$home/tracker.md" || fail 'the doc is not the draft with its last line ended'
[ "$(cat "$home/index.md")" = "## kstack

The Project docs. Each line gives the doc's name, its path, and when to read it.

$line" ] || fail "the index is '$(cat "$home/index.md")'"
[ .scratch -ef "$home" ] || fail 'no .scratch link to the Local home'

# The old failure: a second doc on the first doc's call. --hooks-off is no way round it, since hooks ran here.
refused "another doc's call" 1 'args `testing`' s1 testing "$draft"
case "$msg" in *--hooks-off*) fail 'it offered --hooks-off where hooks run' ;; *'a new session is needed'*) ;; *) fail 'no way out when hooks stop' ;; esac
refused '--hooks-off where hooks run' 1 'args `testing`' s1 --hooks-off testing "$draft"

# Wrong calls.
call s1 verify
refused 'an unknown doc' 2 'not a shaped doc: glossary' s1 glossary "$draft"
refused 'two docs' 2 'usage:' s1 testing verify "$draft"
refused 'two docs in one argument' 2 'not a shaped doc' s1 'testing verify' "$draft"
refused 'an empty doc name' 2 'not a shaped doc' s1 '' "$draft"
refused 'no draft' 2 'no draft file' s1 verify "$tmp/none"
refused 'an empty draft' 2 'holds no text' s1 verify "$tmp/empty"
[ -f "$calls/s1.verify" ] || fail 'a wrong call used the setup call up'

# A doc that exists stays, in the Local home and at the path a Shared index gives. The setup call stays unused.
call s1 tracker
refused 'a doc that exists' 1 "already at $home/tracker.md" s1 tracker "$tmp/draft.md"
mkdir -p "$tmp/shared/docs/agents"
printf '# Shared\n\n## kstack\n\n- **Verify doc**: `docs/agents/verify.md`. Read it.\n- **Testing doc**: `docs/agents/testing.md`. Read it.\n' > "$tmp/shared/CLAUDE.md"
echo '# Verify' > "$tmp/shared/docs/agents/verify.md"
cd "$tmp/shared"
sh "$here/index.sh" > /dev/null
refused 'a Shared doc that exists' 1 'already at docs/agents/verify.md' s1 verify "$draft"
# A doc the dev marked "not used" stays so, from either home.
sed 's/`docs.agents.testing.md`/not used/' CLAUDE.md > "$tmp/c" && cp "$tmp/c" CLAUDE.md
call s1 testing
refused 'a Shared doc marked not used' 1 'only the dev changes that' s1 testing "$draft"
shome="$HOME/.kstack/projects/acme/shared"
printf '## kstack\n\n- **Dependencies doc**: not used. Read it.\n- **Tracker doc**: `.scratch/sub/tracker.md`. Read it.\n' > "$shome/index.md"
call s1 dependencies
refused 'a Local doc marked not used' 1 'only the dev changes that' s1 dependencies "$draft"
# A Local doc at another path is there too.
mkdir -p "$shome/sub"; echo '# Tracker' > "$shome/sub/tracker.md"
refused 'a Local doc at another path' 1 "already at $shome/sub/tracker.md" s1 tracker "$draft"
rm "$shome/index.md"
sed 's/doc\*\*: not used/doc**: `docs\/agents\/testing.md`/' CLAUDE.md > "$tmp/c" && cp "$tmp/c" CLAUDE.md
# So is a Shared doc that a Local line with no file hides.
mkdir -p "$shome"
printf '## kstack\n\n- **Verify doc**: `.scratch/verify.md`. Read it.\n' > "$shome/index.md"
refused 'a Shared doc behind a stale Local line' 1 'already at docs/agents/verify.md' s1 verify "$draft"
rm "$shome/index.md"
# A line outside the ## kstack section is no index line.
printf '\n## Other\n\n- **Dependencies doc**: not used. Read it.\n' >> CLAUDE.md
write s1 dependencies "$draft" > /dev/null || fail 'a line outside the section kept the doc from being written'
# AGENTS.md is no index where CLAUDE.md has the section, as in index.sh.
printf '## kstack\n\n- **Review-and-land doc**: not used. Read it.\n' > AGENTS.md
call s1 review-and-land
write s1 review-and-land "$draft" > /dev/null || fail 'an AGENTS.md section that index.sh skips kept the doc from being written'
# An index line whose file is gone is a missing doc, so the Local home gets it.
call s1 testing
write s1 testing "$draft" > /dev/null || fail 'a Shared line with no file kept the doc from being written'
cd "$tmp/one"

# A record the script can't rename is a write error, not a missing call.
call s1 review-and-land
chmod a-w "$calls"
[ -w "$calls" ] || refused 'a read-only record' 1 'not writable' s1 review-and-land "$draft"
chmod u+w "$calls"

# A doc that can't be written leaves the call unused.
call s1 dependencies
chmod a-w "$home"
if [ ! -w "$home" ]; then
  refused 'a read-only Local home' 1 'could not write in' s1 dependencies "$draft"
  [ -f "$calls/s1.dependencies" ] || fail 'a failed write used the setup call up'
fi
chmod u+w "$home"
# So does a disk that fills up midway, for which a file-size limit stands in: no half doc, and no draft left behind.
yes 'A long line of the draft.' | head -n 40000 > "$tmp/long"
if (ulimit -f 100; trap '' XFSZ; write s1 dependencies "$tmp/long") > /dev/null 2>&1; then fail 'a full disk went unseen'; fi
[ ! -e "$home/dependencies.md" ] && [ -f "$calls/s1.dependencies" ] || fail 'a full disk left a half doc or used the call up'
[ -z "$(find "$home" -name '.*.*' ! -name .)" ] || fail "it left $(find "$home" -name '.*.*')"
rm "$calls/s1.dependencies"

# A used call writes nothing more, also once its doc is gone. A new call does, and the index gets no second line.
rm "$home/tracker.md" "$calls/s1.tracker"
refused 'a used call' 1 'args `tracker`' s1 tracker "$draft"
call s1 tracker
write s1 tracker "$draft" > /dev/null || fail 'a new call after a used one was refused'
[ "$(grep -c 'Tracker doc' "$home/index.md")" -eq 1 ] || fail 'the index has two tracker lines'

# The hook records a doc only for a call that names one doc: from the Skill tool or typed, by the full or the bare name.
n="$(ls "$calls" | wc -l)"
for a in '' 'tracker testing' 'testing, verify' glossary 'check the docs' '"args":"testing"'; do call s9 "$a"; typed s9 "$a"; done
[ -z "$(find "$calls" -name 's9.*' ! -name s9.other)" ] || fail "the hook recorded a doc for a call that names no one doc: $(ls "$calls")"
# Such a call still shows that hooks run, so --hooks-off is refused after it.
refused '--hooks-off after a call for two docs' 1 'args `testing`' s9 --hooks-off testing "$draft"
rm "$calls/s9.other"
# Anything else records nothing.
hook s9 '{"tool_name":"Skill","tool_input":{"skill":"kstack:to-spec","args":"testing"}}'
for p in '/kstack:scope testing' 'run /kstack:setup testing' '/kstack:scope "skill":"kstack:setup","args":"testing"' '/kstack:scope "prompt":"/kstack:setup testing"'; do
  hook s9 "$(jq -nc --arg p "$p" '{hook_event_name: "UserPromptSubmit", prompt: $p}')"
done
hook ../s9 '{"tool_input":{"skill":"kstack:setup","args":"testing"}}'
hook '' '{"tool_input":{"skill":"kstack:setup","args":"testing"}}'
[ "$(ls "$calls" | wc -l)" -eq "$n" ] || fail "the hook recorded something else than a setup call: $(ls "$calls")"
for d in tracker testing verify review-and-land dependencies; do typed s8 "$d"; [ -f "$calls/s8.$d" ] || fail "/kstack:setup $d was not recorded"; done
hook s7 '{ "tool_input": { "args": " testing ", "skill": "setup" } }'
[ -f "$calls/s7.testing" ] || fail 'the bare name was not recorded'
hook s6 '{"prompt":"/setup verify \n"}'
[ -f "$calls/s6.verify" ] || fail 'the typed bare name was not recorded'

# An old record goes at the next call, and a new one stays.
touch -t 202001010000 "$calls/s7.testing"
call s7 dependencies
[ ! -e "$calls/s7.testing" ] && [ -f "$calls/s7.dependencies" ] && [ -f "$calls/s8.verify" ] || fail 'the clean-up is wrong'

# Two worktrees of one repo, a session in each: neither writes on the other's call.
git worktree add -q "$tmp/two" 2>/dev/null
call a testing
refused "another session's call" 1 'args `testing`' b testing "$draft"
[ -f "$calls/a.testing" ] || fail "session b used session a's call up"
call b dependencies
write a testing "$draft" > /dev/null & one=$!
(cd "$tmp/two" && write b dependencies "$draft" > /dev/null) & two=$!
wait $one || fail 'session a was refused'
wait $two || fail 'session b was refused'
for d in Testing Dependencies; do [ "$(grep -c "$d doc" "$home/index.md")" -eq 1 ] || fail "two sessions at once: the $d line is not there once"; done
[ "$tmp/two/.scratch" -ef "$home" ] || fail 'the second worktree has no .scratch link'

# Two sessions write a doc each at once, many times, and both docs and both index lines stay: with no index yet, and
# with a line for one of the docs whose file is gone, at its own path or at another. Each case has its own repo and
# HOME, so the three run at the same time.
race() {
  name="$1" gone="$2" rounds="$3" i=0
  export HOME="$tmp/home-$name"
  calls="$HOME/.kstack/setup-calls" home="$HOME/.kstack/projects/acme/$name"
  mkdir -p "$HOME"
  repo "$tmp/$name" "$name"
  cd "$tmp/$name"
  git worktree add -q "$tmp/$name-two" 2>/dev/null
  while [ $i -lt "$rounds" ]; do
    i=$((i + 1))
    rm -rf "$home"
    if [ -n "$gone" ]; then
      mkdir -p "$home"
      printf '## kstack\n\n- **Testing doc**: `%s`. Read it.\n' "$gone" > "$home/index.md"
    fi
    call a testing; call b verify
    write a testing "$draft" > /dev/null & one=$!
    (cd "$tmp/$name-two" && write b verify "$draft" > /dev/null) & two=$!
    wait $one && wait $two || fail "race $name, round $i: a session was refused"
    [ "$(grep -c '^## kstack$' "$home/index.md")" -eq 1 ] || fail "race $name, round $i: the index is '$(cat "$home/index.md")'"
    out="$(sh "$here/index.sh")"
    for d in testing verify; do
      [ "$(printf '%s\n' "$out" | grep -cF "doc**: \`.scratch/$d.md\`")" -eq 1 ] && [ -s "$home/$d.md" ] || fail "race $name, round $i: no $d doc or line in: $out"
    done
  done
}
(race new '' 15) & r1=$!
(race same .scratch/testing.md 8) & r2=$!
(race moved docs/gone.md 8) & r3=$!
wait $r1 && wait $r2 && wait $r3 || exit 1

# Two sessions, one doc: one writes it, the other is told that it is there. Also on a disk with no hard links, for which
# an ln that makes only symbolic links stands in.
mkdir "$tmp/nolinks"
printf '#!/bin/sh\ncase "$1" in -s*) exec /bin/ln "$@" ;; esac\nexit 1\n' > "$tmp/nolinks/ln"
chmod +x "$tmp/nolinks/ln"
printf 'from a\n' > "$tmp/a"; printf 'from b\n' > "$tmp/b"
i=0
while [ $i -lt 10 ]; do
  i=$((i + 1))
  path="$PATH"; [ $i -le 3 ] || path="$tmp/nolinks:$PATH"
  rm -rf "$home"
  call a testing; call b testing
  (PATH="$path"; write a testing "$tmp/a" > /dev/null 2>&1) & one=$!
  (cd "$tmp/two" && PATH="$path" && write b testing "$tmp/b" > /dev/null 2>&1) & two=$!
  won=""
  wait $one && won="$won a"
  wait $two && won="$won b"
  case "$won" in ' a' | ' b') ;; *) fail "round $i: of two sessions, '$won' wrote the one doc" ;; esac
  [ "$(cat "$home/testing.md")" = "from$won" ] || fail "round $i:$won wrote the doc, which says '$(cat "$home/testing.md")'"
  [ "$(grep -c 'Testing doc' "$home/index.md")" -eq 1 ] || fail "round $i: the doc has more than one index line"
done

# With hooks blocked nothing is ever recorded, and --hooks-off writes. So does a Claude Code with no session id.
write c --hooks-off verify "$draft" > /dev/null || fail '--hooks-off was refused with no call recorded'
[ -f "$home/verify.md" ] || fail '--hooks-off wrote no doc'
write '' --hooks-off dependencies "$draft" > /dev/null || fail '--hooks-off was refused with no session id'

# Every hook that records a call is in hooks.json.
for e in PostToolUse UserPromptSubmit; do
  jq -e --arg e "$e" '.hooks[$e][].hooks[].command | endswith("/scripts/doc-local.sh\" --called || true")' "$here/../hooks/hooks.json" > /dev/null || fail "hooks.json has no $e hook"
done

echo 'ok: doc-local.sh'
