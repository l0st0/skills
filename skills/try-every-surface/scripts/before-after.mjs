#!/usr/bin/env node
// Usage: node before-after.mjs <scratchpad> <out.html>
// Collects every walker's screens/<case>-before.png, <case>-after.png (optional),
// <case>-diff.png and <case>.diff under <scratchpad> into one page.
import { existsSync, readdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { dirname, join, relative } from "node:path";

const [root, out] = process.argv.slice(2);
if (!root || !out) {
  console.error("usage: before-after.mjs <scratchpad> <out.html>");
  process.exit(2);
}

const screens = [];
const walk = (dir) => {
  for (const name of readdirSync(dir)) {
    const path = join(dir, name);
    if (!statSync(path).isDirectory()) continue;
    if (name === "screens") {
      for (const f of readdirSync(path)) {
        const m = f.match(/^(.+)-before\.png$/);
        if (m) screens.push({ id: m[1], dir: path, walker: relative(root, dir) });
      }
    } else walk(path);
  }
};
walk(root);
screens.sort((a, b) => a.id.localeCompare(b.id, undefined, { numeric: true }));

const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
const img = (dir, file, label) => {
  const path = join(dir, file);
  const body = existsSync(path)
    ? `<a href="${esc(relative(dirname(out), path))}"><img src="${esc(relative(dirname(out), path))}" alt="${label}"></a>`
    : "<p class=none>none</p>";
  return `<figure><figcaption>${label}</figcaption>${body}</figure>`;
};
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
<div class=row>${img(dir, `${id}-before.png`, "Before")}${img(dir, `${id}-after.png`, "After")}${img(dir, `${id}-diff.png`, "Diff")}</div>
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
