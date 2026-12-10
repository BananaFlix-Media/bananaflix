#!/bin/sh
# BananaFlix — official one-command installer / updater / version manager.
#
#   curl -fsSL https://raw.githubusercontent.com/BananaFlix-Media/bananaflix/main/scripts/install.sh | sh
#
# Commands (pass after the script, or via `sh -s -- <cmd>` when piping):
#   install        install the latest release (default)
#   update         alias for install — always converges on the requested version
#   uninstall      remove an installation made by this script
#   list-versions  show available release tags
#
# Options / env:
#   BANANAFLIX_VERSION=v0.1.0   pin any released version (default: latest)
#   BANANAFLIX_PREFIX=~/.local  Linux install prefix (default)
#   BANANAFLIX_SYSTEM=1        use the distro package manager instead (needs root/sudo)
#
# Per-platform behavior:
#   macOS (Apple silicon)  BananaFlix.app → /Applications  (Homebrew tap once live:
#                          brew install BananaFlix-Media/tap/bananaflix)
#   Debian/Ubuntu          verified .deb extracted under $BANANAFLIX_PREFIX
#   other Linux            AppImage → $BANANAFLIX_PREFIX/bin + desktop entry
#                          (both paths require no root)
#   Linux, BANANAFLIX_SYSTEM=1   native .deb/.rpm/Pacman package (root/sudo required)
#   Windows                not handled by this script (deliberately — a sh
#                          installer is the wrong tool there). Download the
#                          .msi installer or the portable .zip from
#                          https://github.com/BananaFlix-Media/bananaflix/releases
#
# Standard Linux artifacts require glibc 2.38+. Releases from v0.8.8 include
# a private-runtime .deb for Debian/Ubuntu hosts with glibc 2.31–2.37.
# The installer selects it automatically, including for user-local installs.
#
# Every download is verified against the release's SHA256SUMS.txt.
set -eu

REPO="BananaFlix-Media/bananaflix"
API="https://api.github.com/repos/$REPO"
DL="https://github.com/$REPO/releases/download"
STATE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/bananaflix"
RECEIPT="$STATE_DIR/.install-method"

say()  { printf '\033[35m◆ bananaflix\033[0m %s\n' "$*"; }
die()  { printf '\033[31m✗ bananaflix\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

need_curl() { have curl || die "curl is required"; }

resolve_version() {
    if [ -n "${BANANAFLIX_VERSION:-}" ]; then
        VERSION="$BANANAFLIX_VERSION"
    else
        need_curl
        # Capture first, parse second — `curl | grep -m1` makes curl die on
        # SIGPIPE and print a scary (harmless) error 56 when grep exits early.
        json=$(curl -fsL "$API/releases/latest") \
            || die "could not resolve the latest release (rate limit? private repo?)"
        VERSION=$(printf '%s' "$json" | grep -m1 '"tag_name"' | cut -d'"' -f4)
        [ -n "$VERSION" ] || die "could not parse the latest release tag"
    fi
    case "$VERSION" in v*) ;; *) VERSION="v$VERSION" ;; esac
    VER="${VERSION#v}"
    say "version: $VERSION"
}

sha_tool() {
    if have sha256sum; then echo "sha256sum"; elif have shasum; then echo "shasum -a 256"; else echo ""; fi
}

# fetch <asset-name> <dest-path> — download + verify against SHA256SUMS.txt
fetch() {
    asset="$1"; dest="$2"
    say "downloading $asset"
    curl -fL --progress-bar -o "$dest" "$DL/$VERSION/$asset" || die "download failed: $asset"
    tool=$(sha_tool)
    if [ -n "$tool" ] && curl -fsSL -o "$TMP/SHA256SUMS.txt" "$DL/$VERSION/SHA256SUMS.txt" 2>/dev/null; then
        want=$(grep " $asset\$" "$TMP/SHA256SUMS.txt" | cut -d' ' -f1)
        got=$($tool "$dest" | cut -d' ' -f1)
        [ -n "$want" ] || { say "warning: $asset not in SHA256SUMS.txt — skipping verification"; return; }
        [ "$want" = "$got" ] || die "checksum mismatch for $asset (expected $want, got $got)"
        say "sha256 verified"
    else
        say "warning: no checksum verification (SHA256SUMS.txt or sha tool missing)"
    fi
}

receipt() { mkdir -p "$STATE_DIR"; printf '%s %s\n' "$1" "$VERSION" > "$RECEIPT"; }

install_macos() {
    [ "$(uname -m)" = "arm64" ] || die \
        "no prebuilt Intel-mac binaries (GitHub retired Intel runners) — build from source:
  https://github.com/$REPO#get-it  (build.zig honors HOMEBREW_PREFIX=/usr/local)"
    # The prebuilt .app is the default, NOT Homebrew.
    #
    # This used to prefer the tap whenever brew was present. That was the worst of
    # the three paths: the formula built from source, so it demanded a full Xcode
    # install ("Installing just the Command Line Tools is not sufficient") and died
    # on most machines — while the self-contained .app sat one line below, unused.
    #
    # The .app vendors its own mpv/SDL/etc, so it needs no Homebrew, no toolchain
    # and no compile. Homebrew is now opt-in for people who want the `bananaflix` CLI on
    # PATH: BANANAFLIX_USE_BREW=1.
    if [ "${BANANAFLIX_USE_BREW:-0}" = "1" ]; then
        have brew || die "BANANAFLIX_USE_BREW=1 but brew is not installed"
        say "installing the CLI via Homebrew tap (BANANAFLIX_USE_BREW=1)"
        brew install BananaFlix-Media/tap/bananaflix
        receipt brew
        say "done — run: bananaflix"
        return
    fi

    fetch "BananaFlix-$VER-macos-arm64.app.zip" "$TMP/bananaflix.app.zip"
    target="/Applications"
    [ -w "$target" ] || target="$HOME/Applications"
    mkdir -p "$target"
    rm -rf "$target/BananaFlix.app"
    ditto -xk "$TMP/bananaflix.app.zip" "$target/"
    # Belt & suspenders: strip any quarantine flag so Gatekeeper never shows
    # the "damaged" dialog (we're ad-hoc signed, not notarized). curl doesn't
    # set the flag, but a re-downloaded zip that passed through a browser or
    # shared folder might carry it. chmod first: bundles built before the
    # 444-dylib fix shipped read-only files that make xattr fail without it.
    chmod -R u+w "$target/BananaFlix.app" 2>/dev/null || true
    xattr -cr "$target/BananaFlix.app" 2>/dev/null || true
    receipt "app:$target"
    say "installed → $target/BananaFlix.app"
}

as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif have sudo; then
        sudo "$@"
    else
        die "BANANAFLIX_SYSTEM=1 needs root or sudo; omit BANANAFLIX_SYSTEM for a user-local install"
    fi
}

install_linux_system() {
    if have apt-get; then
        fetch "$DEB_ASSET" "$TMP/bananaflix.deb"
        say "installing system .deb"
        as_root apt-get install -y "$TMP/bananaflix.deb"
        receipt deb; say "done — run: bananaflix"; return
    fi
    if have dnf; then
        fetch "bananaflix-$VER-1.x86_64.rpm" "$TMP/bananaflix.rpm"
        say "installing system .rpm"
        as_root dnf install -y "$TMP/bananaflix.rpm"
        receipt rpm; say "done — run: bananaflix"; return
    fi
    if have zypper; then
        fetch "bananaflix-$VER-1.x86_64.rpm" "$TMP/bananaflix.rpm"
        say "installing system .rpm"
        as_root zypper --non-interactive install --allow-unsigned-rpm "$TMP/bananaflix.rpm"
        receipt rpm; say "done — run: bananaflix"; return
    fi
    if have pacman; then
        fetch "bananaflix-$VER-1-x86_64.pkg.tar.zst" "$TMP/bananaflix.pkg.tar.zst"
        say "installing system Pacman package"
        as_root pacman -U --noconfirm "$TMP/bananaflix.pkg.tar.zst"
        receipt pacman; say "done — run: bananaflix"; return
    fi
    if have yay || have paru; then
        for helper in yay paru; do
            if have "$helper" && "$helper" -Si bananaflix-bin >/dev/null 2>&1; then
                say "installing from the AUR via $helper"
                "$helper" -S --noconfirm bananaflix-bin
                receipt aur; say "done — run: bananaflix"; return
            fi
        done
        die "bananaflix-bin is not reachable through yay or paru; omit BANANAFLIX_SYSTEM for a user-local install"
    fi

    die "no supported system package manager found; omit BANANAFLIX_SYSTEM for a user-local install"
}

write_linux_desktop() {
    prefix="$1"
    bindir="$prefix/bin"
    appdir="$prefix/share/applications"
    mkdir -p "$appdir"
    cat > "$appdir/bananaflix.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=BananaFlix
GenericName=Media Suite
Comment=Play everything — media player, universal search, torrent streaming, local AI
TryExec=$bindir/bananaflix
Exec=$bindir/bananaflix %U
Icon=bananaflix
Terminal=false
Categories=AudioVideo;Video;Player;
MimeType=video/x-matroska;video/mp4;video/webm;video/quicktime;video/x-msvideo;video/mpeg;video/mp2t;video/ogg;video/x-flv;video/x-ms-wmv;video/x-ms-asf;video/3gpp;video/3gpp2;audio/mpeg;audio/flac;audio/mp4;audio/aac;audio/ogg;audio/opus;audio/x-wav;audio/x-matroska;audio/x-mpegurl;audio/x-ms-wma;audio/x-aiff;application/x-mpegURL;application/vnd.apple.mpegurl;application/x-bittorrent;audio/x-scpls;x-scheme-handler/magnet;
StartupNotify=true
StartupWMClass=bananaflix
EOF
    have update-desktop-database && update-desktop-database "$appdir" >/dev/null 2>&1 || true
}

install_linux_local_deb() {
    prefix="$1"
    root="$TMP/deb-root"
    bindir="$prefix/bin"
    libdir="$prefix/lib/bananaflix"
    icondir="$prefix/share/icons/hicolor/scalable/apps"

    fetch "$DEB_ASSET" "$TMP/bananaflix.deb"
    mkdir -p "$root"
    dpkg-deb -x "$TMP/bananaflix.deb" "$root" || die "could not unpack the .deb for a user-local install"
    [ -x "$root/usr/bin/bananaflix" ] || die "the .deb does not contain usr/bin/bananaflix"
    [ -f "$root/usr/lib/bananaflix/engines/nova2.py" ] || die "the .deb is missing BananaFlix's runtime resources"

    mkdir -p "$bindir" "$icondir"
    rm -rf "$libdir"
    mkdir -p "$libdir"
    cp "$root/usr/bin/bananaflix" "$libdir/bananaflix"
    cp -R "$root/usr/lib/bananaflix/." "$libdir/"
    chmod +x "$libdir/bananaflix"
    if [ -f "$root/usr/share/icons/hicolor/scalable/apps/bananaflix.svg" ]; then
        cp "$root/usr/share/icons/hicolor/scalable/apps/bananaflix.svg" "$icondir/bananaflix.svg"
    fi

    # Keep the command on PATH while the actual executable sits beside its
    # private library and resource tree. That layout lets BananaFlix find nova2 and
    # the plugin manifests without relying on /usr/lib/bananaflix or the caller's CWD.
    cat > "$bindir/bananaflix" <<'EOF'
#!/bin/sh
bindir=$(CDPATH= cd "$(dirname "$0")" && pwd)
exec "$bindir/../lib/bananaflix/bananaflix" "$@"
EOF
    chmod +x "$bindir/bananaflix"
    write_linux_desktop "$prefix"
}

install_linux_local_appimage() {
    prefix="$1"
    bindir="$prefix/bin"
    icondir="$prefix/share/icons/hicolor/scalable/apps"
    mkdir -p "$bindir" "$icondir"
    fetch "BananaFlix-$VER-x86_64.AppImage" "$bindir/bananaflix"
    chmod +x "$bindir/bananaflix"

    # The release AppImage carries the same icon as the native packages.
    # Extraction does not require FUSE; failure is harmless and leaves the
    # desktop environment's generic application icon as a fallback.
    if (cd "$TMP" && "$bindir/bananaflix" --appimage-extract bananaflix.svg >/dev/null 2>&1); then
        cp "$TMP/squashfs-root/bananaflix.svg" "$icondir/bananaflix.svg"
    fi
    write_linux_desktop "$prefix"
}

install_linux_local() {
    # Default on every distribution: install only below the user prefix.
    prefix="${BANANAFLIX_PREFIX:-$HOME/.local}"
    if have dpkg-deb; then
        # Prefer extraction over the AppImage on Debian-family systems. The
        # native package includes the complete engines/scripts/web resource
        # tree and dpkg-deb only unpacks files; it never needs root.
        install_linux_local_deb "$prefix"
    else
        install_linux_local_appimage "$prefix"
    fi

    receipt "local-prefix:$prefix"
    bindir="$prefix/bin"
    case ":$PATH:" in *":$bindir:"*) ;; *) say "note: add $bindir to your PATH" ;; esac
    say "installed without sudo → $bindir/bananaflix"
    say "run now: $bindir/bananaflix"
}

require_linux_glibc() {
    # Select by the actual host ABI and the release checksum manifest. Older
    # tags remain installable only on their supported runtime; never fall back
    # to the modern executable on an old host or change an existing install.
    DEB_ASSET="bananaflix_${VER}_amd64.deb"
    have getconf || die "cannot check the Linux runtime: getconf is required (glibc 2.38 or newer)"
    libc_info=$(getconf GNU_LIBC_VERSION 2>/dev/null) \
        || die "prebuilt Linux releases require glibc 2.38 or newer; could not detect glibc. See https://github.com/$REPO#building-from-source"
    case "$libc_info" in
        'glibc '*) libc_version=${libc_info#glibc } ;;
        *) die "prebuilt Linux releases require glibc 2.38 or newer; detected: $libc_info" ;;
    esac
    case "$libc_version" in
        *.*) ;;
        *) die "could not parse glibc version: $libc_version" ;;
    esac
    libc_major=${libc_version%%.*}
    libc_minor=${libc_version#*.}
    libc_minor=${libc_minor%%.*}
    case "$libc_major" in
        ''|*[!0-9]*) die "could not parse glibc version: $libc_version" ;;
    esac
    case "$libc_minor" in
        ''|*[!0-9]*) die "could not parse glibc version: $libc_version" ;;
    esac
    if [ "$libc_major" -lt 2 ] || { [ "$libc_major" -eq 2 ] && [ "$libc_minor" -lt 31 ]; }; then
        die "prebuilt Linux releases require glibc 2.31 or newer; detected glibc $libc_version"
    fi
    if [ "$libc_major" -eq 2 ] && [ "$libc_minor" -lt 38 ]; then
        have dpkg-deb || die "the compatibility package requires dpkg-deb (Debian/Ubuntu); detected glibc $libc_version"
        DEB_ASSET="bananaflix_${VER}_compat_amd64.deb"
        need_curl
        if ! curl -fsSL -o "$TMP/compat-checksums" "$DL/$VERSION/SHA256SUMS.txt" \
            || ! awk -v asset="$DEB_ASSET" '$2 == asset { found=1 } END { exit !found }' "$TMP/compat-checksums"; then
            die "this release requires glibc 2.38 or newer; detected glibc $libc_version.
  $VERSION has no verified compatibility package. Select v0.8.8 or newer,
  upgrade your OS, or build from source: https://github.com/$REPO#building-from-source"
        fi
        say "using the private-runtime compatibility package (glibc $libc_version)"
    fi
}

install_linux() {
    arch=$(uname -m)
    [ "$arch" = "x86_64" ] || die "no prebuilt $arch Linux binaries yet — build from source: https://github.com/$REPO#get-it"
    require_linux_glibc

    case "${BANANAFLIX_SYSTEM:-0}" in
        0) install_linux_local ;;
        1) install_linux_system ;;
        *) die "BANANAFLIX_SYSTEM must be 0 or 1" ;;
    esac
}

do_install() {
    resolve_version
    TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
    case "$(uname -s)" in
        Darwin) install_macos ;;
        Linux)  install_linux ;;
        MINGW*|MSYS*|CYGWIN*)
            # A POSIX sh script is the wrong tool on Windows, but "go download it
            # by hand" is not an install story. install.ps1 is the same installer
            # in the shell Windows actually has.
            die "run the PowerShell installer instead:
  irm https://raw.githubusercontent.com/$REPO/main/scripts/install.ps1 | iex

  (add -Portable for a no-admin install; both verify SHA256SUMS)" ;;
        *) die "unsupported OS: $(uname -s) — see https://github.com/$REPO#get-it" ;;
    esac
}

do_uninstall() {
    [ -f "$RECEIPT" ] || die "no install receipt at $RECEIPT — was BananaFlix installed by this script?"
    method=$(cut -d' ' -f1 "$RECEIPT")
    case "$method" in
        brew)        brew uninstall bananaflix ;;
        deb)         sudo apt-get remove -y bananaflix ;;
        rpm)         { have dnf && sudo dnf remove -y bananaflix; } || sudo zypper --non-interactive remove bananaflix ;;
        pacman)      as_root pacman -R --noconfirm bananaflix ;;
        aur)         sudo pacman -R --noconfirm bananaflix-bin ;;
        app:*)       rm -rf "${method#app:}/BananaFlix.app" ;;
        local-prefix:*)
            prefix="${method#local-prefix:}"
            rm -f "$prefix/bin/bananaflix" \
                  "$prefix/share/applications/bananaflix.desktop" \
                  "$prefix/share/icons/hicolor/scalable/apps/bananaflix.svg"
            rm -rf "$prefix/lib/bananaflix"
            ;;
        # Backward compatibility with receipts written by v0.6.5 and older.
        appimage-prefix:*)
            prefix="${method#appimage-prefix:}"
            rm -f "$prefix/bin/bananaflix" \
                  "$prefix/share/applications/bananaflix.desktop" \
                  "$prefix/share/icons/hicolor/scalable/apps/bananaflix.svg"
            ;;
        appimage:*)  rm -f "${method#appimage:}/bananaflix" \
                           "${XDG_DATA_HOME:-$HOME/.local/share}/applications/bananaflix.desktop" ;;
        *) die "unknown install method: $method" ;;
    esac
    rm -f "$RECEIPT"
    say "uninstalled. Config/history in ~/.config/bananaflix is preserved — delete it yourself if you want a clean slate."
}

do_list() {
    need_curl
    say "released versions:"
    curl -fsSL "$API/releases?per_page=20" | grep '"tag_name"' | cut -d'"' -f4 | sed 's/^/  /'
}

case "${1:-install}" in
    install|update) do_install ;;
    uninstall)      do_uninstall ;;
    list-versions)  do_list ;;
    -h|--help|help) sed -n '2,29p' "$0" | sed 's/^# \{0,1\}//' ;;
    *) die "unknown command: $1 (install | update | uninstall | list-versions)" ;;
esac
