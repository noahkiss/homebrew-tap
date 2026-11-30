# Homebrew Tap

Custom Homebrew formulas and casks.

## Installation

```bash
brew tap noahkiss/tap
```

Newer Homebrew refuses a third-party tap until it is trusted:

```bash
brew trust noahkiss/tap
```

## Available Formulas

### artcraft-launcher (cask)

The upstream ArtCraft Launcher (`storytold/craft-launcher`). It installs, updates and opens the
Craft apps. The app is notarized and updates itself.

```bash
brew install --cask noahkiss/tap/artcraft-launcher
```

### basic-memory

Local-first work-tracking and knowledge CLI (`bm`), a hard fork of basic-memory.

```bash
brew install noahkiss/tap/basic-memory
```

`--with-embeddings` adds local semantic search for a machine that runs `bm` without a server.
It builds from source instead of pouring the bottle.

### markshift

Convert between HTML, Markdown, and rich text formats.

```bash
brew install noahkiss/tap/markshift
```

### quadcam (cask)

macOS app that imports analog FPV DVR clips: dates, names, converts and verifies them, then
formats the card. Apple Silicon only. It also links the `quadcam-cli` command-line tool and
installs ffmpeg.

```bash
brew install --cask noahkiss/tap/quadcam
```

The app has an ad-hoc signature only and is not notarized. The cask removes the quarantine
attribute after it installs the app, so Gatekeeper does not block it.

### zellij-nkmk

Personal zellij fork, poured as a prebuilt binary (macOS arm64, Linux x86_64).
`zellij-nkmk-source` builds the same release from source for any other platform;
`zellij-nkmk-rc` tracks the release candidate currently being proved. It is
keg-only: it installs beside the others and never lands on PATH. `zellij-nkmk`
and `zellij-nkmk-source` conflict with each other and with `zellij`.

```bash
brew install noahkiss/tap/zellij-nkmk
```

## How a formula gets bumped

Formulae are bumped by workflows in this repo, never by hand. Each one rewrites
the formula from the producer's release, proves it with a real `brew install`
on macOS and Linux, and only then commits.

| Formula | Workflow | Fired by |
|---|---|---|
| `markshift` | `bump.yml` | `noahkiss/markshift` release workflow, on a `v*` tag |
| `quadcam` (cask) | `bump.yml` | `noahkiss/quadcam` release workflow, on a `v*` tag |
| `zellij-nkmk`, `zellij-nkmk-rc`, `zellij-nkmk-source` | `bump-zellij.yml` | `noahkiss/zellij` release workflow, on a `v*` tag or a candidate's promotion |
| `basic-memory` | none yet | hand edit |
| `artcraft-launcher` (cask) | `bump.yml` | nothing (third-party); the app updates itself, so bump by hand only when needed |

To bump by hand, when the producer did not fire it:

```bash
gh workflow run bump.yml -R noahkiss/homebrew-tap -f formula=markshift -f tag=v1.3.0
gh workflow run bump-zellij.yml -R noahkiss/homebrew-tap -f tag=v0.45.0-nkmk.19
```

`bump.yml` handles any formula with one `url` and one `sha256`, and any cask
with one `version`, one `url` and one `sha256`. It derives the
new url from the old one, downloads and hashes the asset itself, and runs the
formula's `test do` block after installing. It also handles a formula with a
top-level source url plus prebuilt urls per platform (shas from the published
`.sha256` assets), and strips a tag prefix other than `v` with `tag_prefix`.
The zellij formulae keep their own workflow: they pair a stable and an rc
formula and keep a from-source twin.
