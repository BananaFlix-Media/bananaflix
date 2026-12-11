import { useEffect, useState } from "react";
import { getReleases, newest } from "../lib/releases";

/**
 * "v0.10.1 · free & open source".
 *
 * Starts from the version in the repository's changelog, then accepts a newer
 * GitHub release when the API answers. A blocked or lagging api.github.com can
 * leave the pill at that build-time version, but it can never make a fresh site
 * advertise an older release. Shares its fetch with the download grid.
 */
const versionParts = (tag: string): number[] =>
  tag.replace(/^v/, "").split(".").map((part) => Number.parseInt(part, 10) || 0);

/** Never let a lagging API response replace the version this site was built from. */
const atLeast = (candidate: string, floor: string): boolean => {
  const a = versionParts(candidate);
  const b = versionParts(floor);
  for (let i = 0; i < Math.max(a.length, b.length); i += 1) {
    if ((a[i] ?? 0) !== (b[i] ?? 0)) return (a[i] ?? 0) > (b[i] ?? 0);
  }
  return true;
};

export default function ReleaseBadge({ version }: { version: string }) {
  const fallback = `v${version}`;
  const [tag, setTag] = useState(fallback);

  useEffect(() => {
    let live = true;
    getReleases()
      .then((releases) => {
        const published = newest(releases)?.tag_name;
        if (live && published && atLeast(published, fallback)) setTag(published);
      })
      .catch(() => {});
    return () => {
      live = false;
    };
  }, [fallback]);

  return (
    <span className="pill">
      <b>{tag}</b> · free &amp; open source
    </span>
  );
}
