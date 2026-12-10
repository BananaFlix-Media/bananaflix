class BananaFlix < Formula
  # The release app bundles its media and torrent dylibs; the bare CLI tarball
  # needs a matching Homebrew mpv/FFmpeg and cannot be installed independently.
  desc "Pure-Zig desktop media browser and AI copilot"
  homepage "https://github.com/BananaFlix-Media/bananaflix"
  url "https://github.com/BananaFlix-Media/bananaflix/releases/download/v0.9.10/BananaFlix-0.9.10-macos-arm64.app.zip"
  sha256 "e69f71e5882c40a02f9cdacccc3dbcde75a13a782d7d96c880b3641b8ad62cce"
  license "GPL-3.0-only"

  # The published binary is Apple-silicon only (GitHub retired the Intel runners).
  # Say so up front instead of installing something that cannot run.
  depends_on arch: :arm64
  depends_on :macos

  def install
    if (buildpath/"BananaFlix.app").directory?
      prefix.install "BananaFlix.app"
    else
      # Homebrew strips an archive's sole top-level directory. The release ZIP
      # contains only BananaFlix.app, so its Contents directory can become buildpath.
      (prefix/"BananaFlix.app").install buildpath.children
    end
    bin.write_exec_script prefix/"BananaFlix.app/Contents/MacOS/BananaFlix"
  end

  def caveats
    <<~EOS
      Launch BananaFlix with `bananaflix` or `open "#{prefix}/BananaFlix.app"`.
      Config and models live in ~/.config/bananaflix/.
      Voice capture and transcription need ffmpeg and whisper-cpp separately.
    EOS
  end

  test do
    assert_predicate prefix/"BananaFlix.app/Contents/MacOS/BananaFlix", :executable?
    assert_predicate bin/"bananaflix", :executable?
  end
end
