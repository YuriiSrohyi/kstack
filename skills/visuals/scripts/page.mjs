#!/usr/bin/env node
// Writes a self-contained HTML page from a Markdown file: each ```mermaid block becomes a diagram.
//   node page.mjs <in.md> [out.html]
// The page inlines the pinned Mermaid bundle in vendor/, so it makes no network request.
// Prints the page's path. Exit 0: written. Exit 2: bad input, and nothing is written.
// Plain node, no dependencies.
import { readFileSync, writeFileSync } from "node:fs";

const [input, output] = process.argv.slice(2);

const escape = (s) =>
  s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

const bundle = readFileSync(new URL("vendor/mermaid.min.js", import.meta.url), "utf8");
// Either sequence would let the HTML parser end or escape the script element before the bundle does.
if (/<\/?script/i.test(bundle)) {
  console.error("page.mjs: vendor/mermaid.min.js holds a <script or </script sequence, so it can't be inlined");
  process.exit(1);
}

const markdown = readFileSync(input, "utf8");
const blocks = [...markdown.matchAll(/^```mermaid[ \t]*\n([\s\S]*?)^```[ \t]*$/gm)].map((m) => m[1]);

const body = blocks.map((src) => `<pre class="mermaid">\n${escape(src)}</pre>`).join("\n");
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
mermaid.initialize({ startOnLoad: false, securityLevel: "strict" });
mermaid.run();
</script>
</body>
</html>
`;
writeFileSync(output, page);
console.log(output);
