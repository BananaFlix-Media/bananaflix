import { useState } from "react";

type Way = {
  id: string;
  label: string;
  note: string;
  lines: string[];
};

/** Verified Arch install path: download the release package, then pacman. */
const WAYS: Way[] = [
  {
    id: "pacman",
    label: "pacman",
    note: "BananaFlix is not in the official repositories. Download the .pkg.tar.zst from the latest release, then install it with pacman.",
    lines: [
      "curl -s https://api.github.com/repos/BananaFlix-Media/bananaflix/releases/latest | grep -o 'https://[^\"]*x86_64\\.pkg\\.tar\\.zst' | xargs curl -LO",
      "sudo pacman -U ./bananaflix-*-x86_64.pkg.tar.zst",
    ],
  },
];

/**
 * Arch Linux install commands, one tab per way in.
 *
 * Like InstallCommand this is an island only for the tabs and copy buttons — the
 * default tab's command is in the server-rendered HTML, so it reads and selects
 * without JavaScript.
 */
export default function ArchInstall() {
  const [id, setId] = useState(WAYS[0].id);
  const [copied, setCopied] = useState(false);
  const way = WAYS.find((w) => w.id === id) ?? WAYS[0];

  async function copy() {
    try {
      await navigator.clipboard.writeText(way.lines.join("\n"));
      setCopied(true);
      setTimeout(() => setCopied(false), 1600);
    } catch {
      // Clipboard is permission-gated; the command is still selectable on screen.
    }
  }

  return (
    <div className="archbox">
      <div className="head">
        <span className="os">🏹</span>
        <span className="grow">
          Arch Linux · Omarchy · Manjaro · EndeavourOS <span className="meta">pacman · release package</span>
        </span>
      </div>
      <div className="tabs" role="tablist" aria-label="Arch install method">
        {WAYS.map((w) => (
          <button
            key={w.id}
            type="button"
            role="tab"
            aria-selected={w.id === id}
            className={w.id === id ? "on" : ""}
            onClick={() => setId(w.id)}
          >
            {w.label}
          </button>
        ))}
      </div>
      <div className="oneliner stack">
        <div className="lines">
          {way.lines.map((l) => (
            <code key={l}>
              <span className="prompt">$</span> {l}
            </code>
          ))}
        </div>
        <button className="copy" type="button" onClick={copy}>
          {copied ? "Copied" : "Copy"}
        </button>
      </div>
      <p className="hint">{way.note}</p>
      <p className="links">
        <a href="https://github.com/BananaFlix-Media/bananaflix/releases/latest">Download the release .pkg.tar.zst</a>
        <span>Update later with <code>sudo pacman -Syu</code>.</span>
      </p>
    </div>
  );
}
