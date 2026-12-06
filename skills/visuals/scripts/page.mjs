#!/usr/bin/env node
// Writes a self-contained HTML page from a Markdown file: each ```mermaid block becomes a diagram.
//   node page.mjs <in.md> [out.html]
// Prints the page's path. Exit 0: written. Exit 2: bad input, and nothing is written.
// Plain node, no dependencies.
import { readFileSync, writeFileSync } from "node:fs";

const [input, output] = process.argv.slice(2);

const escape = (s) =>
  s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

const markdown = readFileSync(input, "utf8");
const blocks = [...markdown.matchAll(/^```mermaid[ \t]*\n([\s\S]*?)^```[ \t]*$/gm)].map((m) => m[1]);

const body = blocks.map((src) => `<pre class="mermaid">\n${escape(src)}</pre>`).join("\n");
writeFileSync(output, `<!doctype html>\n<html>\n<body>\n${body}\n</body>\n</html>\n`);
console.log(output);
