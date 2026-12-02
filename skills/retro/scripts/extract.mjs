#!/usr/bin/env node
// Signal extractor for Claude Code transcripts. Zero dependencies, no model call.
// Usage: node extract.mjs [--since <line>] <transcript.jsonl>   (--since: read only lines after <line>)
//        node extract.mjs --date YYYY-MM-DD [--root <projects dir>]   (root default: ~/.claude/projects)
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { homedir } from "node:os";
import { basename, dirname, join, resolve } from "node:path";

const CORRECTION_KEYWORDS = [
  "wrong",
  "don't",
  "do not",
  "stop",
  "incorrect",
  "not what i",
  "undo",
  "revert",
  "sai",
  "không phải",
  "đừng",
  "sửa lại",
  "làm lại",
  "dừng",
];
const TOOL_ERROR_THRESHOLD = 3;
const INTERRUPT_MARKER = "[request interrupted by user";
const INJECTED_PREFIXES = ["<command-", "<local-command-", "<system-reminder>", "<task-notification>", "<bash-stdout>", "<bash-stderr>", "base directory for this skill", "stop hook feedback"];
const AGENT_TAIL_CHARS = 300;
const USER_MESSAGE_CHARS = 1500;

function normalise(text) {
  return text.normalize("NFC").toLowerCase().replace(/[‘’]/g, "'");
}

const KEYWORD_PATTERN = new RegExp(
  `(?<![\\p{L}\\p{N}])(${CORRECTION_KEYWORDS.map((k) => normalise(k).replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).join("|")})(?![\\p{L}\\p{N}])`,
  "u",
);

function textOf(content) {
  if (typeof content === "string") return content;
  if (!Array.isArray(content)) return "";
  return content
    .filter((part) => part?.type === "text" && typeof part.text === "string")
    .map((part) => part.text)
    .join("\n");
}

function clip(text, max) {
  const flat = text.replace(/\s+/g, " ").trim();
  return flat.length > max ? `${flat.slice(0, max)}...` : flat;
}

function localDay(ts) {
  const d = new Date(ts);
  if (Number.isNaN(d.getTime())) return null;
  const pad = (n) => String(n).padStart(2, "0");
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

function parseLines(file) {
  const entries = [];
  let nonEmpty = false;
  const lines = readFileSync(file, "utf8").split("\n");
  for (let i = 0; i < lines.length; i += 1) {
    if (!lines[i].trim()) continue;
    nonEmpty = true;
    try {
      entries.push({ line: i + 1, entry: JSON.parse(lines[i]) });
    } catch {}
  }
  return { entries, nonEmpty };
}

function isRecognised(entry) {
  return (entry?.type === "user" || entry?.type === "assistant") && typeof entry.message === "object" && entry.message !== null;
}

// A subagent transcript lives in <project>/<session>/subagents/, so the project sits three levels up.
function projectOf(file) {
  const dir = dirname(resolve(file));
  return basename(dir) === "subagents" ? basename(dirname(dirname(dir))) : basename(dir);
}

function analyse(file, day, since = 0) {
  const { entries, nonEmpty } = parseLines(file);
  if (nonEmpty && !entries.some((e) => isRecognised(e.entry))) {
    throw new Error(`transcript format changed: no recognised entries in ${file}`);
  }
  const stats = { userMessages: 0, interrupts: 0, toolErrors: 0, keywords: 0, inDay: 0 };
  const excerpt = [];
  let agentTail = null;
  const lastLine = entries.length ? entries[entries.length - 1].line : 0;
  for (const { line, entry } of entries) {
    if (line <= since) continue;
    if (!isRecognised(entry)) continue;
    if (day && localDay(entry.timestamp) !== day) continue;
    stats.inDay += 1;
    const content = entry.message.content;
    if (entry.type === "assistant") {
      const text = textOf(content);
      if (text.trim()) agentTail = { line, text: clip(text.slice(-AGENT_TAIL_CHARS * 4), AGENT_TAIL_CHARS) };
      continue;
    }
    if (Array.isArray(content)) {
      stats.toolErrors += content.filter((p) => p?.type === "tool_result" && p.is_error === true).length;
    }
    if (entry.isMeta || entry.isCompactSummary || entry.isVisibleInTranscriptOnly || entry.toolUseResult !== undefined) continue;
    const text = textOf(content);
    const lower = normalise(text.trim());
    if (!lower) continue;
    if (lower.startsWith(INTERRUPT_MARKER)) {
      stats.interrupts += 1;
      excerpt.push(`L${line} [interrupt]`);
      continue;
    }
    if (INJECTED_PREFIXES.some((p) => lower.startsWith(p))) continue;
    stats.userMessages += 1;
    if (KEYWORD_PATTERN.test(lower)) stats.keywords += 1;
    if (agentTail) excerpt.push(`L${agentTail.line} agent: ${agentTail.text}`);
    agentTail = null;
    excerpt.push(`L${line} user: ${clip(text, USER_MESSAGE_CHARS)}`);
  }
  const signal = stats.interrupts > 0 || stats.keywords > 0 || stats.toolErrors >= TOOL_ERROR_THRESHOLD;
  return { project: projectOf(file), session: basename(file, ".jsonl"), ...stats, signal, lastLine, excerpt };
}

function render(r) {
  return [
    `### session ${r.session}`,
    `project: ${r.project}`,
    `session: ${r.session}`,
    `user messages: ${r.userMessages}`,
    `interrupts: ${r.interrupts}`,
    `tool errors: ${r.toolErrors}`,
    `correction keywords: ${r.keywords}`,
    `signal: ${r.signal ? "yes" : "no"}`,
    `last line: ${r.lastLine}`,
    "excerpt:",
    ...r.excerpt,
  ].join("\n");
}

function dayFiles(rootDir, day) {
  const [y, m, d] = day.split("-").map(Number);
  const dayStart = new Date(y, m - 1, d).getTime();
  const files = [];
  for (const project of readdirSync(rootDir, { withFileTypes: true })) {
    if (!project.isDirectory()) continue;
    const dir = join(rootDir, project.name);
    for (const f of readdirSync(dir).filter((n) => n.endsWith(".jsonl"))) {
      const path = join(dir, f);
      // mtime is only a pre-filter: a file last written before the day holds no message from it.
      if (statSync(path).mtimeMs >= dayStart) files.push(path);
    }
  }
  return files.sort();
}

function parseArgs(args) {
  const opts = { path: null, date: null, since: 0, root: join(homedir(), ".claude", "projects") };
  for (let i = 0; i < args.length; i += 1) {
    if (args[i] === "--date") opts.date = args[(i += 1)];
    else if (args[i] === "--root") opts.root = args[(i += 1)];
    else if (args[i] === "--since") opts.since = args[(i += 1)];
    else opts.path = args[i];
  }
  return opts;
}

function main(args) {
  const opts = parseArgs(args);
  if (opts.date && !/^\d{4}-\d{2}-\d{2}$/.test(opts.date)) fail("--date needs YYYY-MM-DD");
  if (!/^\d+$/.test(String(opts.since))) fail("--since needs a non-negative integer line number");
  if (opts.date && !opts.path && String(opts.since) !== "0") fail("--since works only with a transcript path");
  opts.since = Number(opts.since);
  if (!opts.date && !opts.path) fail("usage: extract.mjs <transcript.jsonl> | --date YYYY-MM-DD [--root <projects dir>]");
  if (opts.path && !existsSync(opts.path)) fail(`transcript not found: ${opts.path}`);
  if (opts.date && !existsSync(opts.root)) fail(`projects root not found: ${opts.root}`);
  const files = opts.path ? [opts.path] : dayFiles(opts.root, opts.date);
  const reports = [];
  for (const file of files) {
    const r = analyse(file, opts.path ? null : opts.date, opts.path ? opts.since : 0);
    if (opts.date && !opts.path && r.inDay === 0) continue;
    reports.push(render(r));
  }
  console.log(reports.join("\n\n"));
}

function fail(message) {
  console.error(message);
  process.exit(1);
}

try {
  main(process.argv.slice(2));
} catch (error) {
  fail(error.message);
}
