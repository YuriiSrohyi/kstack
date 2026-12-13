#!/usr/bin/env node
// Writes a self-contained HTML page from a Markdown file: each ```mermaid block becomes a diagram.
//   node page.mjs <in.md> [out.html]    (no out.html: page.html in a fresh folder under the temp dir)
// The page inlines the pinned Mermaid bundle in vendor/, so it makes no network request.
// Prints the page's path. Exit 0: written. Exit 2: bad input or an out.html it can't write, and nothing
// is written. Exit 1: the vendored bundle holds <script or </script, so it can't be inlined.
// Plain node, no dependencies.
import { mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const [input, output] = process.argv.slice(2);

const escape = (s) =>
  s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

const bundle = readFileSync(new URL("vendor/mermaid.min.js", import.meta.url), "utf8");
// Either sequence would let the HTML parser end or escape the script element before the bundle does.
if (/<\/?script/i.test(bundle)) {
  console.error("page.mjs: vendor/mermaid.min.js holds a <script or </script sequence, so it can't be inlined");
  process.exit(1);
}

const usage = (why) => {
  console.error(`page.mjs: ${why}\nusage: page.mjs <in.md> [out.html]`);
  process.exit(2);
};
if (!input) usage("no input file");
let markdown;
try {
  markdown = readFileSync(input, "utf8");
} catch (e) {
  usage(`can't read ${input}: ${e.code ?? e.message}`);
}
markdown = markdown.replace(/^\uFEFF/, "").replace(/\r\n?/g, "\n");
const blocks = [...markdown.matchAll(/^```mermaid[ \t]*\n([\s\S]*?)^```[ \t]*$/gm)];
if (blocks.length === 0) usage(`${input} has no \`\`\`mermaid block`);

// Text outside the Mermaid blocks becomes plain paragraphs, split on blank lines; no other Markdown is rendered.
const paragraphs = (text) =>
  text
    .split(/\n[ \t]*\n/)
    .map((p) => p.trim())
    .filter(Boolean)
    .map((p) => `<p>${escape(p)}</p>`);

const parts = [];
let rest = 0;
for (const m of blocks) {
  parts.push(...paragraphs(markdown.slice(rest, m.index)));
  parts.push(`<pre class="mermaid">\n${escape(m[1])}</pre>`);
  rest = m.index + m[0].length;
}
parts.push(...paragraphs(markdown.slice(rest)));

const body = parts.join("\n");
const page = `<!doctype html>
<html>
<head>
<meta charset="utf-8">
<script>
${bundle}
</script>
</head>
<body>
${body}
<script>
mermaid.initialize({ startOnLoad: false, securityLevel: "strict", deterministicIds: true });
mermaid.run();
</script>
</body>
</html>
`;
const path = output ?? join(mkdtempSync(join(tmpdir(), "visuals-")), "page.html");
try {
  writeFileSync(path, page);
} catch (e) {
  usage(`can't write ${path}: ${e.code ?? e.message}`);
}
console.log(path);
