#!/usr/bin/env node
// Print a digest of a Claude Code transcript: one line per dev message, assistant text, tool call,
// Skill call and tool error, each with the transcript line it came from. Text the harness wrote into the
// user turn (task notifications, compact summaries, local command output) is NOTE, and the parent
// agent's prompt in a subagent transcript is PROMPT, so neither passes for the dev.
//   node digest.mjs <transcript.jsonl>
// Open a full record with: sed -n '<line>p' <transcript.jsonl> | jq
import { readFileSync } from "node:fs";

const path = process.argv[2];
if (!path) {
  console.error("usage: node digest.mjs <transcript.jsonl>");
  process.exit(1);
}

const clip = (s, n) => {
  const flat = String(s ?? "").replace(/\s+/g, " ").trim();
  return flat.length > n ? `${flat.slice(0, n)} …[${flat.length - n} more]` : flat;
};
const textOf = (content) =>
  typeof content === "string"
    ? content
    : Array.isArray(content)
      ? content.map((c) => (typeof c === "string" ? c : (c.text ?? ""))).join(" ")
      : "";

const out = [];
const lines = readFileSync(path, "utf8").split("\n");
lines.forEach((raw, i) => {
  if (!raw.trim()) return;
  let r;
  try {
    r = JSON.parse(raw);
  } catch {
    return;
  }
  const n = i + 1;
  const at = (r.timestamp ?? "").slice(11, 19);
  const put = (tag, s) => out.push(`${n} ${at} ${tag} ${s}`);

  // A message from another agent, such as an Orca worker's escalation, can arrive only as a queued prompt.
  const q = r.type === "attachment" ? r.attachment : null;
  if (q?.type === "queued_command" && q.commandMode === "prompt" && q.origin?.kind !== "human") {
    put("NOTE", clip(textOf(q.prompt ?? q.content), 600));
    return;
  }
  if (r.type === "user" && r.message) {
    const c = r.message.content;
    const said = (text) => {
      if (r.isMeta) return;
      if (r.isSidechain) put("PROMPT", clip(text, 400));
      else if ((r.origin && r.origin.kind !== "human") || r.isCompactSummary || /^\s*<local-command-/.test(text)) put("NOTE", clip(text, 300));
      else put("DEV", clip(text, 2000));
    };
    if (typeof c === "string") {
      said(c);
      return;
    }
    for (const item of c ?? []) {
      if (item.type === "text") said(item.text);
      if (item.type === "tool_result") {
        const body = textOf(item.content);
        if (item.is_error || body.startsWith("<tool_use_error>")) put("ERROR", clip(body, 500));
      }
    }
    return;
  }
  if (r.type === "assistant" && r.message) {
    for (const item of r.message.content ?? []) {
      if (item.type === "text") put("AGENT", clip(item.text, 400));
      if (item.type === "tool_use") {
        const input = item.input ?? {};
        if (item.name === "Skill") put("SKILL", clip(`${input.skill ?? ""} ${input.args ?? ""}`, 200));
        else if (item.name === "Bash")
          put("Bash", clip(input.description ? `${input.description} | ${input.command}` : input.command, 240));
        else if (item.name === "Agent") put("Agent", clip(`${input.description ?? ""} | ${input.prompt ?? ""}`, 300));
        else put(item.name, clip(input.file_path ?? input.pattern ?? input.url ?? JSON.stringify(input), 200));
      }
    }
  }
});

console.log(`# Digest of ${path}: ${out.length} entries from ${lines.length} lines`);
console.log(out.join("\n"));
