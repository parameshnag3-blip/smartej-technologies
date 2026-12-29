#!/usr/bin/env node
"use strict";

// Dependency-free static smoke tests. Run from the repository root:
// node products/smartej-ai/prototype/test-prototype.cjs
const fs = require("node:fs");
const path = require("node:path");
const assert = require("node:assert/strict");
const vm = require("node:vm");

const html = fs.readFileSync(path.join(__dirname, "index.html"), "utf8");
const start = html.indexOf("<script>");
const end = html.indexOf("</script>", start);
assert.ok(start >= 0 && end > start, "Inline application script exists");
const script = html.slice(start + 8, end);
new vm.Script(script, { filename: "prototype-inline-script.js" });
console.log("PASS: inline JavaScript parses");
const labelsDefinition = script.slice(script.indexOf("const labels="), script.indexOf("const pages="));
assert.ok(labelsDefinition.length > 0, "Locale dictionary exists");
assert.ok(!/:\s*\(?labels\[language\.value\]/.test(labelsDefinition), "Locale labels must not reference labels during their own initialization");
console.log("PASS: locale labels initialize without self-references");

const ids = ["sideNav","bottomNav","language","demoNotice","home","chats","writing","translation","documents","prompts","workspace","chatbox","chatForm","chatInput","clearChat","writingInput","writingRun","writingCount","writingClear","writingCopy","translationInput","translateRun","translationCount","translationClear","translationCopy","promptList","promptSearch","promptCategory","promptCount","noteTitle","noteBody","noteCount","saveNote","workspaceStatus","noteTotal","savedNotes","clearAll"];
for (const id of ids) assert.ok(html.includes('id="' + id + '"'), "Missing element #" + id);
console.log("PASS: required sections and controls exist");

for (const rule of [":focus-visible", "prefers-reduced-motion", "env(safe-area-inset-bottom)", "min-height:44px", "@media(max-width:700px)", "overflow-y:auto"]) {
  assert.ok(html.includes(rule), "Missing responsive/accessibility rule: " + rule);
}
console.log("PASS: mobile touch targets, safe-area spacing, focus and reduced-motion styles exist");
for (const feature of ["Conversation history", 'id="chatHistory"', 'id="newChat"', "loadConversations", "saveCurrentConversation", "openConversation", "data-rename-chat", "data-delete-chat", "localStorage.setItem", "localStorage.removeItem"]) assert.ok(html.includes(feature), "Missing chat history feature: " + feature);
assert.equal((html.match(/id="newChat"/g)||[]).length,1,"New chat control ID must be unique");
console.log("PASS: local conversation history, new chat, rename and delete controls exist");
for (const safeguard of ['id="historyStatus"', 'role="status"', 'maxlength="4000"', 'Could not save: browser storage may be full or unavailable']) assert.ok(html.includes(safeguard), "Missing chat history safeguard: " + safeguard);
console.log("PASS: local storage status and message length safeguards exist");
for (const feature of ['maxlength="8000"','maxlength="2000"','id="writingCount"','id="translationCount"','id="writingClear"','id="translationClear"','id="writingCopy"','id="translationCopy"',"updateCounter","copyTextFrom"]) assert.ok(html.includes(feature), "Missing writing/translation usability feature: " + feature);
console.log("PASS: writing and translation character counters, clear and copy controls exist");
for (const feature of ['id="promptSearch"','id="promptCategory"','id="promptCount"',"function renderPrompts()","addEventListener(\"input\",renderPrompts)","addEventListener(\"change\",renderPrompts)","category:\"learning\"","category:\"business\"","category:\"writing\"","category:\"planning\""]) assert.ok(html.includes(feature), "Missing prompt library search/filter feature: " + feature);
console.log("PASS: prompt library search, category filters and result status exist");
for (const feature of ["id=\"noteTitle\"","id=\"noteBody\"","id=\"saveNote\"","id=\"savedNotes\"","id=\"workspaceStatus\"","id=\"noteTotal\"","NOTES_KEY","loadWorkspaceNotes","saveWorkspaceNotes","renderWorkspaceNotes","data-edit-note","data-delete-note"]) assert.ok(html.includes(feature), "Missing local workspace feature: " + feature);
console.log("PASS: local workspace notes support save, edit, delete and status");
for (const feature of ["editingNoteId","workspaceNotes.length>=100","workspaceNotes=previous","n.title.length<=80","n.body.length<=3000","Saved notes could not be read"]) assert.ok(html.includes(feature), "Missing workspace safety guard: " + feature);
console.log("PASS: workspace edit-state, note limits and storage-failure safeguards exist");






function localeBlock(locale) {
  const startAt = script.indexOf(locale + ":{");
  assert.ok(startAt >= 0, "Missing locale " + locale);
  let endAt = script.length;
  for (const other of ["en","hi","or"]) {
    if (other === locale) continue;
    const candidate = script.indexOf("," + other + ":{", startAt);
    if (candidate >= 0 && candidate < endAt) endAt = candidate;
  }
  const objectEnd = script.indexOf("};", startAt);
  if (objectEnd >= 0 && objectEnd < endAt) endAt = objectEnd;
  return script.slice(startAt, endAt);
}
const requiredLabels = ["chatStart","recentEmpty","recentDemo","temporary","noSavedTemp","thanks","emptyText","samplePreview","samplePhrase","notConnected"];
for (const locale of ["en","hi","or"]) {
  const block = localeBlock(locale);
  for (const key of requiredLabels) assert.ok(block.includes(key + ":"), locale + " missing label " + key);
}
console.log("PASS: chat and demo-state labels exist in English, Hindi and Odia");

assert.ok(html.toLowerCase().includes("not connected to a live ai service"), "Live AI limitation is disclosed");
assert.ok(html.toLowerCase().includes("not generated by a live ai model"), "Sample response limitation is disclosed");
assert.ok(!html.includes("\'+(labels[language.value]"), "Recent chats placeholder must not expose JavaScript template text");
assert.ok(html.toLowerCase().includes("does not upload, read or send files"), "File limitation is disclosed");
console.log("PASS: demo limitations are disclosed");

for (const api of ["fetch(","XMLHttpRequest","WebSocket"]) assert.ok(!script.includes(api), "Unexpected network API: " + api);
console.log("PASS: no direct network API calls in inline prototype script");
console.log("\\nAll static smoke tests passed. Browser rendering, Android layout, accessibility, clipboard permissions and real interaction testing are NOT covered.");
