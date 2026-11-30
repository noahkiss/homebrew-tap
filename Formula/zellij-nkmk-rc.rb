class ZellijNkmkRc < Formula
  desc "Release candidate of the personal zellij fork (stable: zellij-nkmk)"
  homepage "https://github.com/noahkiss/zellij"
  url "https://github.com/noahkiss/zellij/archive/refs/tags/v0.46.1-nkmk.52-rc.1.tar.gz"
  version "0.46.1-nkmk.52-rc.1"
  sha256 "6f80f50f20000405569ac4ed6ca7f1ad6d26a52819755ad21dc297dcbdc9a892"
  license "MIT"

  # Points at whatever `-rc.` tag is currently being proved. It is bumped by
  # the same workflow as zellij-nkmk, from the same published `.sha256` assets,
  # and only ever by a tag carrying `-rc.`.
  #
  # A candidate is built once, as the release it may become: the binary reports
  # the final version, without `-rc.N`, and a proved candidate is promoted to
  # the release unchanged. The formula's own version keeps `-rc.N`, so rc.2
  # upgrades rc.1.
  #
  # Keg-only, so it never lands on PATH and never replaces zellij-nkmk. Prove
  # it by its keg path, under a scratch config and pin:
  #
  #   brew install noahkiss/tap/zellij-nkmk-rc
  #   "$(brew --prefix zellij-nkmk-rc)/bin/zellij" --version
  #   brew uninstall zellij-nkmk-rc
  #
  # Homebrew 7 loads every formula for every OS and arch when a tap is added,
  # so the formula needs a url that is valid everywhere. The source tarball is
  # that url. The prebuilt tarballs below override it on the platforms in
  # actual use — glibc linux x86_64 and mac arm64. Anything else (musl, arm64
  # Linux, intel macs) builds from zellij-nkmk-source.
  on_macos do
    on_arm do
      url "https://github.com/noahkiss/zellij/releases/download/v0.46.1-nkmk.52-rc.1/zellij-nkmk-0.46.1-nkmk.52-rc.1-aarch64-apple-darwin.tar.gz"
      sha256 "4a8c008ec58265e38cc9d0f49f06c85d6186efef2db2fd4cc7c0f2f9f06b7715"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/noahkiss/zellij/releases/download/v0.46.1-nkmk.52-rc.1/zellij-nkmk-0.46.1-nkmk.52-rc.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8770f242c9560c8b71d072330ff19cecdac2dd392e7d4db3426077448215ead9"
    end
  end

  keg_only "it is a release candidate, proved by its keg path beside zellij-nkmk"

  def install
    # The source tarball poured, which means no prebuilt override matched.
    unless File.exist?("zellij")
      odie "no prebuilt zellij for this platform; brew install noahkiss/tap/zellij-nkmk-source"
    end
    bin.install "zellij"
  end

  test do
    # The binary reports the release this candidate is for: the version without `-rc.N`.
    assert_match version.to_s.sub(/-rc\.\d+\z/, ""), shell_output("#{bin}/zellij --version")
    system bin/"zellij", "setup", "--check"
  end
end
