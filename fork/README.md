# fork/ — Spec's edits that must survive upstream swaps

The nightly watcher rsyncs a fresh GDRE recovery of the upstream Android
build over the whole tree. Everything in `fork/` is excluded from that
swap, and `fork/apply.py` runs right after it, so game-behavior tweaks
live as recipes here instead of hand-reinjection.

Rules:

- Each recipe is `(file, id, marker, transform)` in `apply.py`.
- Transforms are idempotent and anchor-based; a moved anchor makes the run
  FAIL LOUDLY (nonzero exit, red nightly) rather than skip silently.
- Prefer `block()`/`block_end()` extraction over transcribed literals —
  decompiler whitespace shifts between versions.
- Behavior changes need a matching recipe when an upstream test asserts
  the old behavior (see `suite-knows-no-start-confirm`).
- File-level prefs don't need recipes: `export_presets.cfg`, `watch/`,
  `.github/`, `scripts/` are rsync-excluded outright.

Current recipes: `dev-launch-args` (notch/notutorial in tower.gd),
`ios-file-dialog-tuning` (_ios_tune in save_transfer.gd),
`imperial-no-start-confirm` (crafting_view.gd — Spec 2026-12-19/20: imperial
levels start assembly immediately with no "Start Assembly?" popup, and a
taken order exits to the tower view the way ORDER does; Hurry/Sell confirms
untouched), `suite-reopens-after-assemble` + `suite-knows-no-start-confirm`
(layout_test.gd — teaches the suite the fork behavior).

Adding a preference: add the recipe, run `python3 fork/apply.py` from the
repo root, then verify with the engine (`--headless --import` exit 0 and
`layout_test.gd` unchanged-fail baseline).
