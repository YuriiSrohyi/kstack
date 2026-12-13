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

# The vendored bundle is the pinned Mermaid 12.4.1 build, byte for byte.
sum="$(node -e 'process.stdout.write(require("crypto").createHash("sha256").update(require("fs").readFileSync(process.argv[1])).digest("hex"))' "$here/vendor/mermaid.min.js")"
[ "$sum" = "9b5293fd4b93ee841010d1089147c585d2a29a7f9605070d2a0d8d3c32f90820" ] || fail "pin: vendor/mermaid.min.js has sha256 $sum"

# The page inlines that bundle, start to end, in a script element with no src.
grep -qF '"use strict";var __esbuild_esm_mermaid_nm;' "$tmp/one.html" || fail "bundle: its start is missing from the page"
grep -qF 'globalThis["mermaid"] = globalThis.__esbuild_esm_mermaid_nm["mermaid"].default;' "$tmp/one.html" || fail "bundle: its end is missing from the page"

# A build-up series: paragraphs and diagrams keep their order, and every byte of text is escaped.
cat > "$tmp/series.md" <<'EOF'
First the user saves.

```mermaid
flowchart LR
  A[Save] --> B[Store]
```

Then the <b>server</b> tells
the other tabs.

```mermaid
flowchart LR
  B[Store] --> C["</pre><script>alert(1)</script>"]
```
EOF
node "$here/page.mjs" "$tmp/series.md" "$tmp/series.html" > /dev/null || fail "series: exit $?"
line() { grep -nF "$1" "$tmp/series.html" | head -n 1 | cut -d: -f1; }
p1="$(line '<p>First the user saves.</p>')"
d1="$(line 'A[Save] --&gt; B[Store]')"
p2="$(line '<p>Then the &lt;b&gt;server&lt;/b&gt; tells')"
d2="$(line 'B[Store] --&gt; C[&quot;&lt;/pre&gt;&lt;script&gt;alert(1)&lt;/script&gt;&quot;]')"
for v in p1 d1 p2 d2; do eval "[ -n \"\$$v\" ]" || fail "series: $v missing or unescaped"; done
[ "$p1" -lt "$d1" ] && [ "$d1" -lt "$p2" ] && [ "$p2" -lt "$d2" ] || fail "series: out of order ($p1 $d1 $p2 $d2)"
if grep -qF '<script>alert(1)' "$tmp/series.html"; then fail "series: a raw script tag from the input reached the page"; fi
if grep -qF '<b>server' "$tmp/series.html"; then fail "series: raw HTML from a paragraph reached the page"; fi

# Windows line endings and a byte-order mark still find the block.
printf '\357\273\277Intro.\r\n\r\n```mermaid\r\nflowchart LR\r\n  A --> B\r\n```\r\n' > "$tmp/crlf.md"
node "$here/page.mjs" "$tmp/crlf.md" "$tmp/crlf.html" > /dev/null || fail "crlf: exit $?"
grep -qF 'A --&gt; B' "$tmp/crlf.html" || fail "crlf: diagram source missing"
grep -qF '<p>Intro.</p>' "$tmp/crlf.html" || fail "crlf: paragraph missing or holds the BOM"

# With no out.html, the page goes to a new file in a fresh temp folder, outside the repo.
out="$(cd "$tmp" && TMPDIR="$tmp" node "$here/page.mjs" one.md)" || fail "default out: exit $?"
case "$out" in "$tmp"/*/*.html) ;; *) fail "default out: '$out' is not a file in a fresh folder under TMPDIR" ;; esac
[ -s "$out" ] || fail "default out: no page at '$out'"
out2="$(TMPDIR="$tmp" node "$here/page.mjs" "$tmp/one.md")"
[ "$(dirname "$out2")" != "$(dirname "$out")" ] || fail "default out: two runs shared a folder"

# Bad input exits 2 with a usage line on stderr, and writes nothing.
bad() { # <case> <args...>
  name="$1"; shift
  code=0; node "$here/page.mjs" "$@" > "$tmp/bad.out" 2> "$tmp/bad.err" || code=$?
  [ "$code" = 2 ] || fail "$name: exit $code, not 2"
  [ ! -s "$tmp/bad.out" ] || fail "$name: printed a path"
  grep -q 'usage: page.mjs' "$tmp/bad.err" || fail "$name: no usage line on stderr"
  [ ! -e "$tmp/bad.html" ] || fail "$name: wrote a page"
}
printf 'Just prose.\n\n```sh\necho hi\n```\n' > "$tmp/prose.md"
bad "no arguments"
bad "missing input" "$tmp/nope.md" "$tmp/bad.html"
bad "unreadable input" "$tmp" "$tmp/bad.html"
bad "no Mermaid block" "$tmp/prose.md" "$tmp/bad.html"
bad "out.html in a missing folder" "$tmp/one.md" "$tmp/nodir/bad.html"
[ ! -e "$tmp/nodir" ] || fail "out.html in a missing folder: created the folder"

# Self-contained: on every page written above, no src or href holds a URL.
pages="$(find "$tmp" -name '*.html' | wc -l)"
[ "$pages" -ge 5 ] || fail "self-contained: found only $pages pages to check"
find "$tmp" -name '*.html' | while read -r page; do
  if grep -Eiq '(src|href)[[:space:]]*=[[:space:]]*["'"'"']?(https?:|//)' "$page"; then fail "self-contained: a src or href holds a URL in $page"; fi
done

echo "ok: page.mjs writes a self-contained page"
