# TDS64-iOS

iOS build of **TDS64 – A Tiny Death Star x64 Remake** by
[ammoled](https://ammoled.itch.io/tds64) — a Godot rebuild of Disney's Tiny Death
Star, "like it's 2014". Free / pay-what-you-want on itch.io (please support the dev).

**This repo has no upstream source.** The game ships **Android-only** on itch. The
project here was **recovered from the Android APK** with
[Godot RE Tools](https://github.com/GDRETools/gdsdecomp) (GDRE): the `.pck` is
appended to the APK's tail; GDRE extracts it and decompiles the GDScript bytecode
back to source (117/117 scripts for 1.6.2, all resources converted). Built with
**Godot 4.7.1-stable**, GL Compatibility renderer, portrait. The game itself and all
art/audio are © ammoled; this repo exists to build and ship the iOS port.

## How the pipeline works

- `watch/` + **Upstream Watch** workflow (nightly, GitHub schedule): curls the itch
  page (the server-rendered file name carries the version,
  `TDS64 - Android (Latest - X.Y.Z)`), compares with `watch/UPSTREAM_VERSION`.
  When a new build appears: downloads the APK headlessly (Playwright/Chromium, via
  itch's free "just take me to the downloads" route), re-runs GDRE recovery, commits
  the refreshed project + version files.
- The watcher's commit triggers **iOS Build** (macOS runner): Godot headless import →
  iOS Xcode project export → `xcodebuild` Release for device (unsigned, per the
  hub-repo convention — installs via LiveContainer), zips `Payload/TDS64.app` into
  `TDS64-<gameversion>-<run>.ipa`, republishes the rolling `ios-latest` GitHub
  Release — LiveContainer pulls the build straight from GitHub; no iCloud mirror.
- IPA only, hosted `macos-26`. No desktop/web/Android targets.

## Fork tweaks
Spec's behavior edits live in `fork/apply.py` (recipes) so the nightly
upstream swap can't wipe them — see `fork/README.md`. `fork/` is excluded
from the swap and `apply.py` runs right after it; a moved anchor fails the
nightly loudly instead of skipping.

## Files

- `project.godot`, `*.gd`, `*.tscn`, `assets/` … — the recovered Godot project
  (root of the repo; open with Godot **4.7.1** exactly).
- `export_presets.cfg` — iOS preset we authored (not recoverable from the APK;
  survives watcher re-recovers).
- `watch/UPSTREAM_VERSION` — itch Android version last recovered.
- `watch/GODOT_VERSION` — engine version GDRE detected for the current build.
- `scripts/itch_download.mjs` — headless itch.io guest-download used by the watcher.

## Manual runs

- **Run workflow → Upstream Watch** (`force` = re-recover current version, rebuild).
- **Run workflow → iOS Build** (rebuild current project into a fresh release).
