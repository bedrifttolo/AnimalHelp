// All flags in one picture, with names in both languages. Source: flag-icons (MIT), unpacked in a folder of its own.
// node tools/flags.mjs <folder with country.json and flags/4x3>
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { tmpdir } from "node:os";
import { resolve } from "node:path";
const from = resolve(process.argv[2]);
// The same flag as another country, or places without people of their own.
const skip = "bv sj hm um mf aq tf io gs cp dg".split(" ");
const extra = {
  "gb-eng": ["England", "England"],
  "gb-sct": ["Skottland", "Scotland"],
  "gb-wls": ["Wales", "Wales"],
  "gb-nir": ["Nord-Irland", "Northern Ireland"],
  xk: ["Kosovo", "Kosovo"],
};
const own = {
  im: ["Isle of Man", "Isle of Man"],
  ps: ["Palestina", "Palestine"],
  hk: ["Hongkong", "Hong Kong"],
  mo: ["Macao", "Macao"],
  us: ["USA", "USA"],
  cd: ["DR Kongo", "DR Congo"],
  cg: ["Kongo", "Congo"],
  mm: ["Myanmar", "Myanmar"],
  gb: ["Storbritannia", "United Kingdom"],
};
const name = (lang, code) =>
  new Intl.DisplayNames([lang], { type: "region" }).of(code.toUpperCase());
const all = JSON.parse(readFileSync(from + "/country.json", "utf8"))
  .filter((c) => (c.iso || extra[c.code]) && !skip.includes(c.code))
  .map((c) => {
    const [nb, en] = extra[c.code] ||
      own[c.code] || [name("nb", c.code), name("en", c.code)];
    return { code: c.code, key: "f_" + c.code.replace("-", ""), nb, en };
  })
  .sort((a, b) => (a.key < b.key ? -1 : 1));
writeFileSync(
  "content/flags.json",
  "[\n" +
    all
      .map((f) => JSON.stringify({ key: f.key, nb: f.nb, en: f.en }))
      .join(",\n") +
    "\n]\n",
);
// A browser draws them: the game engine leaves out the stars of one flag.
const work = mkdtempSync(tmpdir() + "/flags-");
writeFileSync(
  work + "/all.html",
  '<body style="margin:0;background:#fff;width:2048px;line-height:0">' +
    all
      .map(
        (f) =>
          `<img src="file://${from}/flags/4x3/${f.code}.svg" style="width:128px;height:96px;object-fit:fill">`,
      )
      .join(""),
);
execFileSync(
  process.env.CHROME ||
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
  [
    "--headless=new",
    "--disable-gpu",
    "--no-first-run",
    "--hide-scrollbars",
    "--allow-file-access-from-files",
    "--force-device-scale-factor=2",
    `--user-data-dir=${work}/user`,
    `--window-size=2048,${96 * Math.ceil(all.length / 16)}`,
    `--screenshot=${work}/all.png`,
    `file://${work}/all.html`,
  ],
  { stdio: "ignore" },
);
execFileSync("/opt/homebrew/bin/python3.13", [
  "-I",
  "-c",
  `from PIL import Image
a = Image.open(${JSON.stringify(work + "/all.png")}).convert("RGB")
a.resize((a.width // 2, a.height // 2), Image.LANCZOS).save("client/art/flags.webp", quality=95)`,
]);
rmSync(work, { recursive: true, force: true });
console.log("PASS flags •", all.length);
