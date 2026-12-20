import { PROGRAMS } from "../src/content.js";
import { mkdir, writeFile } from "node:fs/promises";
import { dirname } from "node:path";
const dest = process.argv[2] || "ios/Resources/catalog.json";
export const catalog = (programs) => ({schemaVersion: 1, programs: programs.map(({id, company, title, years, yearLabel, fields, pay, location, mode, summary, eligibility, timing, status, url, verified}) =>
  ({id, company, title, years, yearLabel, fields, pay, location, mode, summary, eligibility, timing, status, url, verified}))});
await mkdir(dirname(dest), { recursive: true });
await writeFile(dest, JSON.stringify(catalog(PROGRAMS)));
console.log(`Exported ${PROGRAMS.length} public program guides to ${dest}`);
