#!/bin/sh
# Proves page.mjs: a Markdown file in, a self-contained HTML page out.
# Needs node. Usage: sh skills/visuals/scripts/page.test.sh
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $1" >&2; exit 1; }

# One Mermaid block: the page is written where asked, and its path is printed.
cat > "$tmp/one.md" <<'EOF'
```mermaid
flowchart LR
  A[User clicks Save] --> B[Server stores it]
```
EOF
out="$(node "$here/page.mjs" "$tmp/one.md" "$tmp/one.html")" || fail "one block: exit $?"
[ "$out" = "$tmp/one.html" ] || fail "one block: stdout was '$out'"
[ -s "$tmp/one.html" ] || fail "one block: no page written"
grep -qF 'A[User clicks Save] --&gt; B[Server stores it]' "$tmp/one.html" || fail "one block: diagram source missing"

echo "ok: page.mjs writes a self-contained page"
