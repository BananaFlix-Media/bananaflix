import { readFileSync, writeFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const dist = fileURLToPath(new URL("../dist/", import.meta.url));
const prefix = "/bananaflix";
function walk(dir) {
  for (const name of readdirSync(dir)) {
    const path = join(dir, name);
    const st = statSync(path);
    if (st.isDirectory()) walk(path);
    else if (path.endsWith(".html")) {
      let html = readFileSync(path, "utf8");
      html = html.replace(/(href|src)="\/(?!\/|bananaflix\/)/g, `$1="${prefix}/`);
      html = html.replace(/srcset="([^"]*)"/g, (_match, value) =>
        `srcset="${value.replace(/(^|,\s*)\/(?!\/|bananaflix\/)/g, `$1${prefix}/`)}"`
      );
      html = html.replace(/url\(\s*["']?\/assets\/([^"')]+)["']?\s*\)/g, `url(${prefix}/assets/$1)`);
      writeFileSync(path, html);
    }
  }
}
walk(dist);
console.log("Prefixed root-relative URLs with /bananaflix for GitHub Pages.");
