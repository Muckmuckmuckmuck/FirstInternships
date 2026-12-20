import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { PROGRAMS, TOPICS } from "../src/content.js";
import { DECEMBER_2026_PROGRAMS } from "../src/employers-december-2026-expansion.js";
test("mobile catalog contains only public program fields with stable IDs", async () => {
 const catalog = JSON.parse(await readFile("dist/mobile-catalog.json", "utf8"));
 assert.equal(catalog.schemaVersion, 1);
 assert.equal(catalog.programs.length, PROGRAMS.length);
 assert.deepEqual(catalog.programs.map(p => p.id), PROGRAMS.map(p => p.id));
 for (const program of catalog.programs) {
   assert.ok(Object.keys(program).every(k => ["id","company","title","years","yearLabel","fields","pay","location","mode","summary","eligibility","timing","status","url","verified"].includes(k)));
   assert.equal(new URL(program.url).protocol, "https:");
 }
});
test("December programs preserve the explicit year set and official sources", () => {
 assert.equal(DECEMBER_2026_PROGRAMS.length, 5);
 const topic = TOPICS.find(t => t.slug === "summer-2027-college-internships");
 for (const p of DECEMBER_2026_PROGRAMS) {
   assert.equal(p.verified, "2026-12-20");
   assert.ok(topic.programIds.includes(p.id));
   assert.ok(p.sources.some(s => s.url === p.url));
   assert.deepEqual(p.years, p.id.startsWith("attain-partners") ? [4] : []);
 }
});
