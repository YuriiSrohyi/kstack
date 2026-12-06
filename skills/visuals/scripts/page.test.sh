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

# Self-contained: no src or href holds a URL.
if grep -Eiq '(src|href)[[:space:]]*=[[:space:]]*["'"'"']?(https?:|//)' "$tmp/one.html"; then fail "self-contained: a src or href holds a URL"; fi

echo "ok: page.mjs writes a self-contained page"
