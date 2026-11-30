class ZellijNkmk < Formula
  desc "Personal zellij fork: plugin hot-reload, permission pre-grants, session fixes"
  homepage "https://github.com/noahkiss/zellij"
  url "https://github.com/noahkiss/zellij/archive/refs/tags/v0.46.1-nkmk.52.tar.gz"
  version "0.46.1-nkmk.52"
  sha256 "2330bd3a957ab18bb0c334d5da3c739df40d727c7b9edd6bfbd05a52b9859cf8"
  license "MIT"

  # Homebrew 7 loads every formula for every OS and arch when a tap is added,
  # so the formula needs a url that is valid everywhere. The source tarball is
  # that url. The prebuilt tarballs below override it on the platforms in
  # actual use — glibc linux x86_64 and mac arm64. Anything else (musl, arm64
  # Linux, intel macs) builds from zellij-nkmk-source.
  on_macos do
    on_arm do
      url "https://github.com/noahkiss/zellij/releases/download/v0.46.1-nkmk.52/zellij-nkmk-0.46.1-nkmk.52-aarch64-apple-darwin.tar.gz"
      sha256 "4a8c008ec58265e38cc9d0f49f06c85d6186efef2db2fd4cc7c0f2f9f06b7715"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/noahkiss/zellij/releases/download/v0.46.1-nkmk.52/zellij-nkmk-0.46.1-nkmk.52-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8770f242c9560c8b71d072330ff19cecdac2dd392e7d4db3426077448215ead9"
    end
  end

  conflicts_with "zellij", because: "both install a zellij binary"
  conflicts_with "zellij-nkmk-source", because: "both install a zellij binary"
  conflicts_with "zellij-nkmk-rc", because: "both install a zellij binary"

  def install
    # The source tarball poured, which means no prebuilt override matched.
    unless File.exist?("zellij")
      odie "no prebuilt zellij for this platform; brew install noahkiss/tap/zellij-nkmk-source"
    end
    bin.install "zellij"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zellij --version")
    system bin/"zellij", "setup", "--check"
  end
end
