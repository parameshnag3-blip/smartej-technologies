#!/usr/bin/env node
/**
 * Static completeness guard for the eight public homepage locale routes.
 * Run from repository root: node scripts/check-homepage-locales.mjs
 * Source checks do not prove translation quality or rendered browser behavior.
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const base = "https://parameshnag3-blip.github.io/smartej-technologies";
const locales = [
  { path: "index.html", code: "en", route: "/" },
  { path: "hi/index.html", code: "hi", route: "/hi/" },
  { path: "or/index.html", code: "or", route: "/or/" },
  { path: "bn/index.html", code: "bn", route: "/bn/" },
  { path: "ta/index.html", code: "ta", route: "/ta/" },
  { path: "te/index.html", code: "te", route: "/te/" },
  { path: "mr/index.html", code: "mr", route: "/mr/" },
  { path: "gu/index.html", code: "gu", route: "/gu/" },
];

const pages = locales.map((locale) => ({
  ...locale,
  html: readFileSync(locale.path, "utf8"),
}));

for (const page of pages) {
  assert.match(page.html, new RegExp("<html\\b[^>]*\\blang=[\\"']" + page.code + "[\\"']", "i"),
    page.path + ": expected html lang=" + page.code);
  assert.match(page.html, /<title(?:\s[^>]*)?>\s*[^<]+\s*<\/title>/i,
    page.path + ": page title must not be empty");
  const canonical = page.html.match(/<link\b(?=[^>]*\brel=[\"']canonical[\"'])(?=[^>]*\bhref=[\"']([^\"']+)[\"'])[^>]*>/i);
  assert.ok(canonical, page.path + ": canonical link is required");
  assert.equal(canonical[1], base + page.route, page.path + ": canonical URL must match its locale route");
  assert.match(page.html, /name=[\"']viewport[\"']/i, page.path + ": viewport metadata is required");
}

const selectorTargets = new Set();
for (const page of pages) {
  for (const match of page.html.matchAll(/href=[\"']([^\"']+)[\"']/gi)) {
    const href = match[1];
    const normalized = href.startsWith("./") ? "/" + href.slice(2) : href;
    for (const locale of locales) {
      if (normalized === locale.route || href === base + locale.route || href === locale.path) {
        selectorTargets.add(locale.code);
      }
    }
  }
}
assert.deepEqual([...selectorTargets].sort(), locales.map((x) => x.code).sort(),
  "Across homepage locale pages, links must expose all eight locale routes");

console.log("Homepage locale source checks passed: " + pages.length + " routes.");
console.log("Verified: html lang, non-empty title, canonical URL, viewport metadata, and eight locale destinations.");
console.log("Reminder: translation quality, selector usability, and rendered browser behavior require manual QA.");
