// Writes docs/curseforge/description.md: README.md made ready to paste into CurseForge's Markdown description
// editor. The repo is private, so its own images and docs links would break there: the logo line goes (the project
// logo shows anyway) and links to repo files become plain text. Run it after any README change:
//   node tools/curseforge-text.js
// --check (CI): fail when description.md isn't what the README makes, instead of writing it.
// For the live page between releases, the README of the released tag with the differences section that's true of
// that release (docs/curseforge/different-<tag>.md), written to docs/curseforge/description-live.md:
//   node tools/curseforge-text.js --release v1.1.0
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");
const root = path.join(__dirname, "..");
const i = process.argv.indexOf("--release");
const tag = i > 0 ? process.argv[i + 1] : null;
let text;
if (tag) {
  text = execFileSync("git", ["show", tag + ":README.md"], { cwd: root, encoding: "utf8" });
  const diff = fs.readFileSync(path.join(root, "docs", "curseforge", "different-" + tag + ".md"), "utf8").replace(/\r\n/g, "\n");
  const at = text.indexOf("Other addons use its API through the");
  if (at < 0 || text.includes("## What makes")) throw new Error("can't place the differences section in " + tag + "'s README");
  text = text.slice(0, at) + diff.trimEnd() + "\n\n" + text.slice(at);
} else {
  text = fs.readFileSync(path.join(root, "README.md"), "utf8");
}
text = text.replace(/^<img [^>]*>\r?\n\r?\n/m, "");
// Screenshots: CurseForge can't see the repo, so images load from GitHub (the repo is public; they show once on main).
text = text.replace(/\]\(docs\/screenshots\//g, "](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/");
text = text.replace(/ \[docs\/bag-addons\.md\]\(docs\/bag-addons\.md\) has the details and the plan\./, "");
text = text.replace(/ See \[docs\/specific-item-instances\.md\]\(docs\/specific-item-instances\.md\) for what it would take\./,
  " It's planned for a later version.");
text = text.replace(/ \[docs\/specific-item-instances\.md\]\(docs\/specific-item-instances\.md\) has how it works\./, "");
const left = text.match(/\]\((?!https?:)[^)]+\)|<img /g);
if (left) { console.error("Repo-relative links left: " + left.join(", ")); process.exit(1); }
const out = path.join(root, "docs", "curseforge", tag ? "description-live.md" : "description.md");
// Line endings don't count.
if (process.argv.includes("--check")) {
  const norm = (s) => s.replace(/\r\n/g, "\n");
  const have = fs.existsSync(out) ? norm(fs.readFileSync(out, "utf8")) : "";
  if (have !== norm(text)) { console.error(path.relative(root, out) + " is out of date: run node tools/curseforge-text.js"); process.exit(1); }
  console.log(path.relative(root, out) + " is up to date");
  process.exit(0);
}
fs.writeFileSync(out, text);
console.log("Wrote " + path.relative(root, out) + " (" + text.length + " characters)");
