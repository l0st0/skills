#!/usr/bin/env node
// Copies package.json's version into .claude-plugin/plugin.json and dev-setup's baseline/VERSION, which each project's copy records.
// Runs as part of `pnpm run version`, right after `changeset version`.
// With --check it changes nothing and exits 1 if they differ.

import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..");
const pluginPath = join(repo, ".claude-plugin", "plugin.json");
const baselinePath = join(repo, "skills", "dev-setup", "baseline", "VERSION");

const { version } = JSON.parse(readFileSync(join(repo, "package.json"), "utf8"));
const source = readFileSync(pluginPath, "utf8");
const plugin = JSON.parse(source);
const baseline = readFileSync(baselinePath, "utf8").trim();

if (plugin.version === version && baseline === version) {
  console.log(`plugin.json and baseline/VERSION are at ${version}`);
  process.exit(0);
}

if (process.argv.includes("--check")) {
  console.error(
    `plugin.json is at ${plugin.version}, baseline/VERSION at ${baseline}, package.json at ${version}. Run \`node scripts/sync-plugin-version.mjs\`.`,
  );
  process.exit(1);
}

// Rewrite only the version line, to keep the key order and the formatting.
const updated = source.replace(/("version"\s*:\s*")[^"]*(")/, `$1${version}$2`);

if (JSON.parse(updated).version !== version) {
  console.error(`Could not find a version field to replace in ${pluginPath}.`);
  process.exit(1);
}

writeFileSync(pluginPath, updated);
writeFileSync(baselinePath, `${version}\n`);
console.log(`plugin.json ${plugin.version} and baseline/VERSION ${baseline} -> ${version}`);
