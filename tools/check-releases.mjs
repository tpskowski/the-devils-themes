import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { appendFileSync, lstatSync, readFileSync, readdirSync } from "node:fs";
import { digest, readThemeBundle } from "../../the-devils-toys/server/src/theme-bundle.ts";
import { listingSchema } from "../../the-devils-toys/server/src/theme-manifest.ts";
import { unzipBounded } from "../../the-devils-toys/server/src/zip-memory.ts";
import { compareSystemVersions } from "../../the-devils-toys/shared/src/system-versions.ts";

process.chdir(import.meta.dirname + "/..");
const raw = "https://raw.githubusercontent.com/tpskowski/the-devils-themes/main/";
const git = (...args) => execFileSync("git", args, { encoding: "utf8" }).trim();
const base = process.argv[2] || "origin/main";
// Only the initial release has no catalogue. A missing base commit must fail.
const previous = git("ls-tree", base, "--", "index.json")
  ? JSON.parse(git("show", base + ":index.json"))
  : [];
const remaining = new Map(previous.map(entry => [entry.id, entry]));
const bytes = readFileSync("index.json");
assert(bytes.length <= 512 * 1024, "Catalogue exceeds 512 KiB");
const catalogue = JSON.parse(bytes);
assert(Array.isArray(catalogue) && catalogue.length > 0 && catalogue.length <= 200);
const slugs = new Set();
const releases = [];

for (const item of catalogue) {
  const entry = listingSchema.parse(item);
  const slug = entry.id.slice("installed-".length);
  const root = `themes/${slug}`;
  const zip = `dist/${slug}.devilstheme.zip`;
  assert(!slugs.has(slug), `Duplicate theme: ${slug}`);
  slugs.add(slug);
  assert.match(entry.version, /^(0|[1-9]\d{0,5})(\.(0|[1-9]\d{0,5})){2}$/, "Use major.minor.patch");
  assert.equal(entry.url, raw + zip);
  assert(lstatSync(zip).isFile() && lstatSync(root).isDirectory());
  const archive = readFileSync(zip);
  assert.equal(entry.sha256, digest(archive), `Wrong SHA-256 for ${zip}`);
  const { source: { manifest } } = await readThemeBundle(archive);
  for (const key of ["id", "name", "version", "minApi", "author", "description", "license"]) {
    assert.equal(entry[key], manifest[key], `${slug}: catalogue and manifest disagree on ${key}`);
  }
  // Compare file contents, since ZIP directory ordering varies by platform.
  const files = unzipBounded(archive, 20 * 1024 * 1024, 128);
  for (const path of readdirSync(root, { recursive: true })) {
    const key = path.replaceAll("\\", "/");
    const file = root + "/" + key;
    const stat = lstatSync(file);
    if (stat.isDirectory()) continue;
    assert(stat.isFile() && files[key] && readFileSync(file).equals(files[key]), `Rebuild ${zip} for ${file}`);
    delete files[key];
  }
  assert.deepEqual(Object.keys(files), [], `Extra files in ${zip}`);
  if (manifest.preview) {
    assert.equal(entry.preview, raw + root + "/" + manifest.preview);
    assert(lstatSync(root + "/" + manifest.preview).size <= 1024 * 1024, "Preview exceeds 1 MiB");
  } else {
    assert.equal(entry.preview, undefined);
  }

  const old = remaining.get(entry.id);
  remaining.delete(entry.id);
  if (old?.sha256 === entry.sha256) continue;
  if (old) {
    assert.equal(compareSystemVersions(old.version, entry.version), "newer",
      `${slug}: changed bundle requires a version higher than ${old.version}`);
  }
  assert(entry.releaseNotes?.trim(), `Add release notes for ${slug}`);
  const tag = `${slug}-v${entry.version}`;
  if (process.env.GITHUB_EVENT_NAME === "pull_request") {
    assert(!git("tag", "--list", tag), `Release tag already exists: ${tag}`);
  }
  console.log(`Release ${tag} from ${zip}`);
  releases.push({ slug, tag });
}

assert.equal(remaining.size, 0, `Missing published themes: ${[...remaining.keys()]}`);
const directories = readdirSync("themes", { withFileTypes: true }).filter(d => d.isDirectory());
assert.deepEqual(new Set(directories.map(d => d.name)), slugs, "Unlisted theme source");
assert.deepEqual(new Set(readdirSync("dist")), new Set([...slugs].map(s => s + ".devilstheme.zip")));
console.log(`Verified ${slugs.size} themes, ${releases.length} releases`);
if (process.env.GITHUB_OUTPUT) {
  appendFileSync(process.env.GITHUB_OUTPUT, `releases=${JSON.stringify(releases)}\n`);
}
