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
  url "https://github.com/noahkiss/homebrew-tap/releases/download/yadm-nkmk-0.2.1/yadm-nkmk-0.2.1.tar.gz"
  version "0.2.1"
  sha256 "e842f7d8999d38893761ed50c5d5f5eef2f28c96ab985b7ddeef3003143138ab"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/noahkiss/homebrew-tap/releases/download/yadm-nkmk-0.2.1/yadm_0.2.1_darwin_arm64.tar.gz"
      sha256 "d12150a476a91f117353c1e57599167073482c2f6ae9a52c2d7b538d94c32c84"
    end
    on_intel do
      url "https://github.com/noahkiss/homebrew-tap/releases/download/yadm-nkmk-0.2.1/yadm_0.2.1_darwin_amd64.tar.gz"
      sha256 "f912e4f41db76575635723e02e24ae161bb3bced6257b6f3935ac5df7f3f2832"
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
