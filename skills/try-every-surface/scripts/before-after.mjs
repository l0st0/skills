#!/usr/bin/env node
// Usage: node before-after.mjs <scratchpad> <out.html>
// Collects each walker's <scratchpad>/<walker>/screens/: <case>-before.png or
// <case>-before.txt marks a screen; <case>-after.png, <case>-diff.png and
// <case>.diff show beside it where they exist.
import { existsSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, relative, sep } from "node:path";

const [root, out] = process.argv.slice(2);
if (!root || !out) {
  console.error("usage: before-after.mjs <scratchpad> <out.html>");
  process.exit(2);
}

// Only one level down: a baseline worktree or anything else in the scratchpad
// may hold screens/ folders of its own.
const screens = [];
for (const walker of readdirSync(root, { withFileTypes: true })) {
  if (!walker.isDirectory()) continue;
  const dir = join(root, walker.name, "screens");
  if (!existsSync(dir)) continue;
  const ids = new Set();
  for (const f of readdirSync(dir)) {
    const m = f.match(/^(.+)-before\.(png|txt)$/);
    if (m) ids.add(m[1]);
  }
  for (const id of ids) screens.push({ id, dir, walker: walker.name });
}
screens.sort((a, b) => a.id.localeCompare(b.id, undefined, { numeric: true }) || a.walker.localeCompare(b.walker));

const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
const href = (path) => relative(dirname(out), path).split(sep).map(encodeURIComponent).join("/");
const img = (dir, file, label) => {
  const path = join(dir, file);
  const body = existsSync(path)
    ? `<a href="${href(path)}"><img src="${href(path)}" alt="${label}"></a>`
    : "<p class=none>none</p>";
  return `<figure><figcaption>${label}</figcaption>${body}</figure>`;
};
const images = (dir, id) =>
  ["before", "after", "diff"].some((k) => existsSync(join(dir, `${id}-${k}.png`)))
    ? `<div class=row>${img(dir, `${id}-before.png`, "Before")}${img(dir, `${id}-after.png`, "After")}${img(dir, `${id}-diff.png`, "Diff")}</div>`
    : "";
const diffText = (dir, id) => {
  const path = join(dir, `${id}.diff`);
  if (!existsSync(path)) return "<p class=none>No text diff.</p>";
  const lines = readFileSync(path, "utf8").split("\n").map((l) => {
    const cls = l.startsWith("+") && !l.startsWith("+++") ? "add" : l.startsWith("-") && !l.startsWith("---") ? "del" : "";
    return `<span class="${cls}">${esc(l)}</span>`;
  });
  return `<pre>${lines.join("\n")}</pre>`;
};

const sections = screens.map(({ id, dir, walker }) => `<section>
<h2>${esc(id)} <small>${esc(walker)}</small></h2>
${images(dir, id)}
${diffText(dir, id)}
</section>`);

writeFileSync(out, `<!doctype html><meta charset=utf-8><title>Before and after</title>
<style>
body{font:14px system-ui,sans-serif;margin:24px;color:#222}
section{margin-bottom:40px}h2 small{font-weight:normal;color:#888}
.row{display:grid;grid-template-columns:repeat(3,1fr);gap:12px}
figure{margin:0}figcaption{font-weight:600;margin-bottom:4px}
img{width:100%;border:1px solid #ddd}
pre{background:#f6f6f6;padding:12px;overflow:auto;font-size:12px}
.add{background:#dfd}.del{background:#fdd}.none{color:#888}
</style>
<h1>Before and after</h1>
${sections.join("\n") || "<p>No screens captured.</p>"}
`);
console.log(`${screens.length} screens → ${out}`);
