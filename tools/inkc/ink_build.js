#!/usr/bin/env node
// M1b: compile the event scripts, build the event index and lint them.
//   node tools/inkc/ink_build.js
// Reads project/ink/events/*.ink (main.ink first; the others are appended, so they must hold only knots),
// writes project/ink/events.ink.json (the story) and project/ink/events_index.json (one entry per event knot).
// An event knot starts with `# id: <knot name>`; its sub-knots are named <id>_<something>.
const fs = require("fs");
const path = require("path");
const ink = require("inkjs/full");

const ROOT = path.resolve(__dirname, "..", "..");
const DIR = process.env.INK_DIR || path.join(ROOT, "project", "ink", "events");
const OUT = process.env.INK_OUT || path.join(ROOT, "project", "ink");
const KEYS = new Set(["id", "title", "trigger", "region", "location", "weight", "cond", "once", "cooldown", "cg", "adult", "kind", "dark",
  "who", "scene", "visit", "gap", "layer", "like", "open"]);
const TRIGGERS = new Set(["travel", "enter", "rest", "tavern", "seclusion", "month", "service", "realm", "mission", "person", "story", "soul"]);
const COND_NAMES = new Set(["keepsakes", "realm_done", "saw", "month", "realm", "layer", "ladder", "start", "location", "region", "stones", "age", "injured", "tide", "tide_rumour",
  "spring", "flag", "male", "sect", "rank", "open_air", "and", "or", "not", "true", "false",
  "infamy", "karma", "impurity", "talent", "rare_talent", "attr", "raid", "raid_rumour", "raid_village", "root_tier", "shown_root", "opinion", "persona", "look"]);

const files = fs.readdirSync(DIR).filter((f) => f.endsWith(".ink")).sort((a, b) => (a === "main.ink" ? -1 : b === "main.ink" ? 1 : a.localeCompare(b)));
let src = "";
const sources = {};
for (const f of files) {
  const t = fs.readFileSync(path.join(DIR, f), "utf8");
  sources[f] = t;
  src += t.replace(/^INCLUDE .*$/gm, "") + "\n";
}

const errors = [];
const compiler = new ink.Compiler(src);
let story;
try {
  story = compiler.Compile();
} catch (e) {
  errors.push(String(e));
}
for (const e of compiler.errors || []) errors.push(e);
if (!story || errors.length) {
  console.error("INK COMPILE FAILED\n" + errors.join("\n"));
  process.exit(1);
}

// event knots and their tags
const index = {};
const nc = story.mainContentContainer.namedContent;
const knots = nc instanceof Map ? [...nc.keys()] : Object.keys(nc);
for (const k of knots) {
  const tags = story.TagsForContentAtPath(k) || [];
  const meta = {};
  for (const t of tags) {
    const m = /^\s*([a-z_]+)\s*(?::\s*(.*))?$/.exec(t);
    if (!m) continue;
    meta[m[1]] = m[2] === undefined ? true : m[2].trim();
  }
  if (!meta.id) continue;
  for (const key of Object.keys(meta)) if (!KEYS.has(key)) errors.push(`${k}: unknown tag '${key}'`);
  if (meta.id !== k) errors.push(`${k}: id '${meta.id}' must equal the knot name`);
  if (!TRIGGERS.has(meta.trigger)) errors.push(`${k}: trigger '${meta.trigger}' is not one of ${[...TRIGGERS].join(", ")}`);
  if (!meta.title) errors.push(`${k}: missing title`);
  if (!meta.cg) errors.push(`${k}: missing cg (every event has its own illustration)`);
  if (meta.cond) {
    const names = meta.cond.match(/[A-Za-z_][A-Za-z_0-9]*/g) || [];
    for (const n of names) {
      const quoted = new RegExp(`["']${n}["']|["'][^"']*\\b${n}\\b[^"']*["']`).test(meta.cond);
      if (!COND_NAMES.has(n) && !quoted) errors.push(`${k}: unknown name '${n}' in cond`);
    }
  }
  index[k] = {
    title: meta.title,
    trigger: meta.trigger,
    region: meta.region || "",
    location: meta.location || "",
    weight: Number(meta.weight || 10),
    cond: meta.cond || "",
    once: !!meta.once,
    cooldown: Number(meta.cooldown || 0),
    cg: meta.cg,
    adult: !!meta.adult,
    dark: !!meta.dark,
    kind: meta.kind || "place",
  };
  if (meta.trigger === "person") {   // M1b.3 E: a scene with one of the twelve people (DESIGN/20)
    if (k !== `${meta.who}_${meta.scene}`) errors.push(`${k}: a person's scene must be named <who>_<scene>`);
    Object.assign(index[k], { visit: !!meta.visit, open: !!meta.open, gap: Number(meta.gap || 30), layer: Number(meta.layer || 0), like: Number(meta.like || -100) });
  }
}

// adult events must call the age/consent guard (all their text, sub-knots included)
const all = Object.values(sources).join("\n");
for (const [id, e] of Object.entries(index)) {
  if (!e.adult) continue;
  const re = new RegExp(`===\\s*${id}(_\\w+)?\\s*===([\\s\\S]*?)(?====\\s*(?!${id}(_|\\s))\\w+\\s*===|$)`, "g");
  let body = "";
  let m;
  while ((m = re.exec(all))) body += m[2];
  if (!/adult_ok\s*\(/.test(body)) errors.push(`${id}: adult event never calls adult_ok()`);
}

// a `# fight:` tag alone on the first line of a knot becomes a knot tag: the fight never starts (M1b.2c 2.2)
for (const [f, t] of Object.entries(sources)) {
  const re = /^===\s*(\w+)\s*===\s*\n\s*#\s*fight:/gm;
  let m;
  while ((m = re.exec(t))) errors.push(`${f}: knot '${m[1]}' starts with a bare '# fight:' tag; put a line of text before it on the same line`);
}

// a line that starts with *stressed words* is read as a choice (M1b.3 E)
for (const [f, t] of Object.entries(sources)) {
  for (const m of t.matchAll(/^\s*\*[^\s*\[{][^*\n]*\*/gm)) errors.push(`${f}: "${m[0].trim()}" starts a line, so Ink reads it as a choice; put a word before it`);
}

if (errors.length) {
  console.error("INK LINT FAILED\n" + errors.join("\n"));
  process.exit(1);
}
fs.writeFileSync(path.join(OUT, "events.ink.json"), story.ToJson());
fs.writeFileSync(path.join(OUT, "events_index.json"), JSON.stringify({ events: index }, null, 1));
console.log(`compiled ${files.length} files, ${Object.keys(index).length} events -> project/ink/events.ink.json`);
