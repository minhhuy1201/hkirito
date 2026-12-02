import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, realpathSync, rmSync, utimesSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { after, test } from "node:test";
import { fileURLToPath } from "node:url";

const SCRIPT = join(dirname(fileURLToPath(import.meta.url)), "..", "extract.mjs");
const root = realpathSync(mkdtempSync(join(tmpdir(), "extract-test-")));
after(() => rmSync(root, { recursive: true, force: true }));

// Timestamps without a zone parse as local time, so day tests hold in any TZ.
function user(ts, content, extra = {}) {
  return JSON.stringify({ type: "user", timestamp: ts, message: { role: "user", content }, ...extra });
}
function assistant(ts, text) {
  return JSON.stringify({ type: "assistant", timestamp: ts, message: { role: "assistant", content: [{ type: "text", text }] } });
}
function toolResult(ts, text, isError = false) {
  return JSON.stringify({
    type: "user",
    timestamp: ts,
    toolUseResult: text,
    message: { role: "user", content: [{ type: "tool_result", tool_use_id: "t1", content: text, is_error: isError }] },
  });
}

function write(path, lines) {
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, lines.join("\n") + "\n");
  return path;
}
function run(args, options = {}) {
  return spawnSync("node", [SCRIPT, ...args], { encoding: "utf8", ...options });
}
function ok(args, options) {
  const r = run(args, options);
  assert.equal(r.status, 0, r.stderr);
  return r.stdout;
}
function field(out, name) {
  return out.match(new RegExp(`^${name}: (.*)$`, "m"))?.[1];
}

const T = "2026-03-10T10:00:00";

test("plain session has no Signal and prints every field", () => {
  const f = write(join(root, "proj-a", "plain-1.jsonl"), [
    user(`${T}`, "please add a readme"),
    assistant("2026-03-10T10:00:05", "done"),
    user("2026-03-10T10:01:00", "thanks, looks good"),
  ]);
  const out = ok([f]);
  assert.equal(field(out, "project"), "proj-a");
  assert.equal(field(out, "session"), "plain-1");
  assert.equal(field(out, "user messages"), "2");
  assert.equal(field(out, "interrupts"), "0");
  assert.equal(field(out, "tool errors"), "0");
  assert.equal(field(out, "correction keywords"), "0");
  assert.equal(field(out, "signal"), "no");
  assert.match(out, /^L1 user: please add a readme$/m);
  assert.match(out, /^L2 agent: done$/m);
});

test("English and Vietnamese correction keywords give a Signal", () => {
  for (const [name, text] of [
    ["en", "that is wrong, redo it"],
    ["apos", "don’t touch that file"],
    ["vi", "Đừng sửa file đó"],
    ["vi2", "ý tôi không phải vậy"],
  ]) {
    const f = write(join(root, "kw", `${name}.jsonl`), [user(T, text)]);
    const out = ok([f]);
    assert.equal(field(out, "signal"), "yes", name);
    assert.equal(field(out, "correction keywords"), "1", name);
  }
});

test("a keyword inside another word does not count", () => {
  const f = write(join(root, "kw", "inword.jsonl"), [user(T, "this is a stopwatch and a wrongdoing")]);
  assert.equal(field(ok([f]), "signal"), "no");
});

test("an interrupt gives a Signal and is not a user message", () => {
  const f = write(join(root, "int", "i.jsonl"), [
    user(T, "run the build"),
    user("2026-03-10T10:00:30", [{ type: "text", text: "[Request interrupted by user]" }]),
  ]);
  const out = ok([f]);
  assert.equal(field(out, "interrupts"), "1");
  assert.equal(field(out, "user messages"), "1");
  assert.equal(field(out, "signal"), "yes");
});

test("tool errors at the threshold give a Signal, below it do not", () => {
  const errs = (n) => Array.from({ length: n }, (_, i) => toolResult(`2026-03-10T10:00:${10 + i}`, "boom", true));
  const low = write(join(root, "err", "low.jsonl"), [user(T, "go"), ...errs(2)]);
  const high = write(join(root, "err", "high.jsonl"), [user(T, "go"), ...errs(3)]);
  assert.equal(field(ok([low]), "tool errors"), "2");
  assert.equal(field(ok([low]), "signal"), "no");
  assert.equal(field(ok([high]), "tool errors"), "3");
  assert.equal(field(ok([high]), "signal"), "yes");
});

test("tool results and injected text never reach the excerpt or counts", () => {
  const f = write(join(root, "inj", "inj.jsonl"), [
    user(T, "real prompt"),
    toolResult("2026-03-10T10:00:05", "SECRET-TOOL-OUTPUT wrong stop"),
    user("2026-03-10T10:00:06", [{ type: "text", text: "SECRET-SKILL-BODY wrong stop" }], { isMeta: true }),
    user("2026-03-10T10:00:07", "Base directory for this skill: /x\nSECRET-BASE wrong"),
    user("2026-03-10T10:00:08", "<command-name>/retro</command-name> SECRET-CMD wrong"),
    user("2026-03-10T10:00:09", "<local-command-stdout>SECRET-STDOUT wrong</local-command-stdout>"),
    user("2026-03-10T10:00:10", "<system-reminder>SECRET-REMINDER wrong</system-reminder>"),
    user("2026-03-10T10:00:11", "<bash-stdout>SECRET-BASH revert</bash-stdout>"),
    user("2026-03-10T10:00:12", "SECRET-SUMMARY don't stop", { isCompactSummary: true, isVisibleInTranscriptOnly: true }),
  ]);
  const out = ok([f]);
  assert.doesNotMatch(out, /SECRET/);
  assert.equal(field(out, "user messages"), "1");
  assert.equal(field(out, "correction keywords"), "0");
  assert.equal(field(out, "signal"), "no");
});

test("subagent transcript reports the real project", () => {
  const f = write(join(root, "proj-s", "sess-1", "subagents", "agent-1.jsonl"), [user(T, "hello")]);
  const out = ok([f]);
  assert.equal(field(out, "project"), "proj-s");
  assert.equal(field(out, "session"), "agent-1");
});

test("bad arguments exit non-zero with a message", () => {
  for (const args of [[], ["--date", "10-03-2026"], [join(root, "missing.jsonl")], ["--date", T.slice(0, 10), "--root", join(root, "nope")]]) {
    const r = run(args);
    assert.notEqual(r.status, 0, `args ${args.join(" ")}`);
    assert.ok(r.stderr.trim(), `args ${args.join(" ")}`);
  }
});

test("date mode skips a file whose mtime is in the day but whose messages are not", () => {
  const dir = join(root, "mtime-root");
  const f = write(join(dir, "p", "late.jsonl"), [user("2026-03-11T09:00:00", "next day only")]);
  utimesSync(f, new Date("2026-03-10T12:00:00"), new Date("2026-03-10T12:00:00"));
  const out = ok(["--date", "2026-03-10", "--root", dir]);
  assert.doesNotMatch(out, /late/);
});

test("date mode pre-filters by mtime before reading a file", () => {
  const dir = join(root, "old-mtime-root");
  const f = write(join(dir, "p", "stale.jsonl"), [user("2026-03-10T09:00:00", "in-day message")]);
  utimesSync(f, new Date("2026-03-01T12:00:00"), new Date("2026-03-01T12:00:00"));
  const out = ok(["--date", "2026-03-10", "--root", dir]);
  assert.doesNotMatch(out, /stale/);
});

test("excerpt tail of agent text is short and carries line numbers", () => {
  const f = write(join(root, "tail", "t.jsonl"), [
    user(T, "start"),
    assistant("2026-03-10T10:00:05", "x".repeat(5000)),
    user("2026-03-10T10:00:10", "stop that"),
  ]);
  const out = ok([f]);
  const line = out.split("\n").find((l) => l.startsWith("L2 agent: "));
  assert.ok(line && line.length < 600, "agent tail is capped");
  assert.match(out, /^L3 user: stop that$/m);
});

test("date mode keeps only messages on that local day, including across midnight", () => {
  const projects = join(root, "projects");
  write(join(projects, "proj-x", "span.jsonl"), [
    user("2026-03-09T23:50:00", "OLDDAY wrong answer"),
    assistant("2026-03-09T23:55:00", "reply"),
    user("2026-03-10T00:10:00", "NEWDAY fine"),
    user("2026-03-11T00:00:01", "NEXTDAY wrong"),
  ]);
  write(join(projects, "proj-y", "other.jsonl"), [user("2026-03-08T09:00:00", "ancient wrong")]);
  write(join(projects, "proj-x", "span", "subagents", "agent-1.jsonl"), [user("2026-03-10T01:00:00", "SUBAGENT wrong")]);
  const day = new Date(2026, 2, 10, 12);
  utimesSync(join(projects, "proj-x", "span.jsonl"), day, day);
  utimesSync(join(projects, "proj-y", "other.jsonl"), new Date(2026, 2, 8), new Date(2026, 2, 8));

  const out = ok(["--date", "2026-03-10", "--root", projects]);
  assert.match(out, /NEWDAY fine/);
  assert.doesNotMatch(out, /OLDDAY|NEXTDAY|SUBAGENT|ancient/);
  assert.doesNotMatch(out, /session: agent-1/);
  assert.doesNotMatch(out, /session: other/);
  assert.equal(field(out, "user messages"), "1");
  assert.equal(field(out, "signal"), "no");
  assert.equal(field(out, "project"), "proj-x");
});

test("a non-empty file with no recognised entries fails loud", () => {
  const f = write(join(root, "bad", "bad.jsonl"), [JSON.stringify({ kind: "msg", who: "human", body: "hi" })]);
  const r = run([f]);
  assert.notEqual(r.status, 0);
  assert.match(r.stderr, /transcript format changed/);
});

test("date mode also fails loud on an unrecognised file", () => {
  const projects = join(root, "projects-bad");
  const f = write(join(projects, "p", "bad.jsonl"), [JSON.stringify({ kind: "msg" })]);
  utimesSync(f, new Date(2026, 2, 10, 12), new Date(2026, 2, 10, 12));
  const r = run(["--date", "2026-03-10", "--root", projects]);
  assert.notEqual(r.status, 0);
  assert.match(r.stderr, /transcript format changed/);
});

test("an empty file is not a format change", () => {
  const f = join(root, "empty", "e.jsonl");
  mkdirSync(dirname(f), { recursive: true });
  writeFileSync(f, "");
  assert.equal(field(ok([f]), "signal"), "no");
});

test("--since ignores Signals at or before the given line", () => {
  const f = write(join(root, "since", "s1.jsonl"), [
    user(T, "that is wrong"),
    assistant("2026-03-10T10:00:05", "fixed"),
    user("2026-03-10T10:01:00", "thanks"),
  ]);
  const out = ok(["--since", "2", f]);
  assert.equal(field(out, "signal"), "no");
  assert.equal(field(out, "correction keywords"), "0");
  assert.doesNotMatch(out, /that is wrong/);
});

test("--since keeps Signals after the given line", () => {
  const f = write(join(root, "since", "s2.jsonl"), [
    user(T, "add a readme"),
    assistant("2026-03-10T10:00:05", "done"),
    user("2026-03-10T10:01:00", "sai rồi, sửa lại"),
  ]);
  const out = ok(["--since", "2", f]);
  assert.equal(field(out, "signal"), "yes");
  assert.match(out, /^L3 user: /m);
});

test("last line reports the last transcript line read", () => {
  const f = write(join(root, "since", "s3.jsonl"), [user(T, "a"), assistant("2026-03-10T10:00:05", "b"), user("2026-03-10T10:01:00", "c")]);
  assert.equal(field(ok([f]), "last line"), "3");
  assert.equal(field(ok(["--since", "3", f]), "last line"), "3");
});

test("--since needs a non-negative integer", () => {
  const f = write(join(root, "since", "s4.jsonl"), [user(T, "a")]);
  const r = run(["--since", "x", f]);
  assert.notEqual(r.status, 0);
  assert.match(r.stderr, /--since/);
});

test("--since is refused in --date mode", () => {
  const r = run(["--date", "2026-03-10", "--since", "2", "--root", root]);
  assert.notEqual(r.status, 0);
  assert.match(r.stderr, /--since works only with a transcript path/);
});

test("a Stop hook feedback line never counts as a correction", () => {
  const f = write(join(root, "since", "s5.jsonl"), [user(T, "add a readme"), user("2026-03-10T10:01:00", "Stop hook feedback: that was wrong")]);
  const out = ok(["--since", "1", f]);
  assert.equal(field(out, "signal"), "no");
});
