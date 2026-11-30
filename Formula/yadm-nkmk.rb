class YadmNkmk < Formula
  desc "Dotfiles manager for one setup across all your machines"
  homepage "https://github.com/noahkiss/homebrew-tap"
  # The source repository is private, so every asset lives on this tap's own release,
  # yadm-nkmk-<version>. release-yadm.yml checks the tag out with a read-only deploy key,
  # builds, signs and notarizes the darwin archives, publishes them beside a `git archive`
  # source tarball, and rewrites every url and sha256 here. Do not bump by hand. Homebrew
  # loads every formula for every OS and arch, so the top-level url must hold everywhere:
  # it is the source tarball, which Linux builds from. macOS overrides it with the
  # Developer ID signed, notarized archive, whose code identity stays the same across
  # upgrades. Keep the version out of comments: the rewrite refuses a formula that still
  # names the old one. The version is stated outright: brew misreads it off the darwin
  # archive names.
  url "https://github.com/noahkiss/homebrew-tap/releases/download/yadm-nkmk-0.3.0/yadm-nkmk-0.3.0.tar.gz"
  version "0.3.0"
  sha256 "b482dde0f641b623924241e259c1f975bb8ec31b9049b8402a41b848b5cdf3df"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/noahkiss/homebrew-tap/releases/download/yadm-nkmk-0.3.0/yadm_0.3.0_darwin_arm64.tar.gz"
      sha256 "feabdb1b15e9a95294e39780bc8aade78d6861d9a4ac8ee852ed1748c39eba88"
    end
    on_intel do
      url "https://github.com/noahkiss/homebrew-tap/releases/download/yadm-nkmk-0.3.0/yadm_0.3.0_darwin_amd64.tar.gz"
      sha256 "2c5c8120bd96e41fa96e233bca39853b9cfac96be9ab36d88bf313a3c6d9afc5"
    end
  end

  on_linux do
    depends_on "go" => :build
  end

  # Both install bin/yadm. A formula named yadm here could not sit beside the core one at
  # all: Homebrew refuses two formulae of one name from different taps.
  conflicts_with "yadm", because: "both install a `yadm` binary"

  def install
    if OS.mac?
      # The release archive: the signed binary goes in as it is, so its signature survives.
      bin.install "yadm", "yadm-agents"
    else
      ENV["CGO_ENABLED"] = "0"
      # std_go_args adds -s -w.
      ldflags = "-X main.version=#{version}"
      system "go", "build", *std_go_args(ldflags:, output: bin/"yadm"), "./cmd/yadm"
      system "go", "build", *std_go_args(ldflags:, output: bin/"yadm-agents"), "./cmd/yadm-agents"
    end
  end

  def caveats
    <<~EOS
      This yadm is unrelated to the yadm in homebrew/core. Both install `yadm`, so only one
      can be linked at a time. Both kegs stay installed.

      Install this one while the core yadm is installed:
        brew unlink yadm && brew install noahkiss/tap/yadm-nkmk

      Switch back to the core yadm:
        brew unlink yadm-nkmk && brew link yadm

      Switch to this one again:
        brew unlink yadm && brew link yadm-nkmk
    EOS
  end

  test do
    assert_equal "yadm #{version}", shell_output("#{bin}/yadm version").strip
    assert_equal "yadm-agents #{version}", shell_output("#{bin}/yadm-agents version").strip
    if OS.mac?
      # A release binary carries the team's Developer ID and its fixed identifier.
      sig = shell_output("/usr/bin/codesign -dv --verbose=2 #{bin}/yadm 2>&1")
      assert_match(/^TeamIdentifier=2Z88BYP37C$/, sig)
      assert_match(/^Identifier=com\.nkmkdigital\.yadm$/, sig)
      sig = shell_output("/usr/bin/codesign -dv --verbose=2 #{bin}/yadm-agents 2>&1")
      assert_match(/^TeamIdentifier=2Z88BYP37C$/, sig)
      assert_match(/^Identifier=com\.nkmkdigital\.yadm\.agents$/, sig)
    end
  end
end
