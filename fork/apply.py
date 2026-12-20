#!/usr/bin/env python3
"""Spec's fork preferences for TDS64 — reapply after every upstream swap.

The nightly watcher rsyncs GDRE-recovered upstream over the tree, which
would otherwise wipe these edits. Run after the swap (watch.yml does), and
run before pushing a manual update; exit 1 lists anchors upstream moved so
the recipes get fixed, never silently skipped.

Idempotent: an already-applied recipe is a pass, not an error.
"""
import sys

def block(text: str, start: str, end: str) -> str:
    i = text.index(start)
    j = text.index(end, i)
    return text[i:j]


def block_end(text: str, start: str, end: str) -> str:
    """Same as block() but INCLUDES the end marker (whole statement)."""
    i = text.index(start)
    j = text.index(end, i) + len(end)
    return text[i:j]

RECIPES = [
    # (file, id, verify-substring-or-None, transform)
    (
        "tower.gd", "dev-launch-args",
        'uargs.has("notutorial")',
        lambda t: t
        if 'uargs.has("notutorial")' in t
        else t.replace(
            "\tSafeArea.set_system_bars(notch_on())\n\ttips_off = Settings.off(Settings.TIPS)",
            "\tvar uargs: = OS.get_cmdline_user_args()\n"
            "\tif uargs.has(\"notch\"):\n"
            "\t\tSettings.set_value(Settings.EXP_CAMERA_NOTCH, 1.0)\n"
            "\tvar skip_tut: = uargs.has(\"notutorial\")\n"
            "\tSafeArea.set_system_bars(notch_on())\n"
            "\ttips_off = Settings.off(Settings.TIPS)",
            1,
        ).replace(
            "\t_save = SaveGame.load_or_new()",
            "\t_save = SaveGame.load_or_new()\n"
            "\tif skip_tut:\n"
            "\t\t_save.tutorial_step = Tutorial.DONE",
            1,
        ),
    ),
    (
        "save_transfer.gd", "ios-file-dialog-tuning",
        "static func _ios_tune",
        lambda t: t
        if "static func _ios_tune" in t
        else t
        .replace(
            "static func offer_bytes(",
            "static func _ios_tune(dlg: FileDialog, title: String) -> void :\n"
            "\t# Godot 4.7 has no native iOS file panel — use its own dialog, parked\n"
            "\t# in the app's Documents folder (= Files > On My iPhone > TDS64), big.\n"
            "\tif OS.get_name() != \"iOS\":\n"
            "\t\tdlg.popup_centered_ratio(0.8)\n"
            "\t\treturn\n"
            "\tdlg.use_native_dialog = false\n"
            "\tdlg.title = title\n"
            "\tdlg.current_dir = ProjectSettings.globalize_path(\"user://\")\n"
            "\tdlg.show_recent_files = false\n"
            "\tdlg.popup_centered_ratio(0.92)\n"
            "\n"
            "\n"
            "static func offer_bytes(",
            1,
        )
        .replace(
            "\tdlg.canceled.connect( func() -> void : dlg.queue_free())\n"
            "\tdlg.popup_centered_ratio(0.8)\n\treturn \"\"",
            "\tdlg.canceled.connect( func() -> void : dlg.queue_free())\n"
            "\t_ios_tune(dlg, \"Save to the TDS64 folder (Files app)\")\n\treturn \"\"",
            1,
        )
        .replace(
            "\tdlg.canceled.connect( func() -> void :\n"
            "\t\tdlg.queue_free()\n\t\tthen.call(\"\"))\n"
            "\tdlg.popup_centered_ratio(0.8)",
            "\tdlg.canceled.connect( func() -> void :\n"
            "\t\tdlg.queue_free()\n\t\tthen.call(\"\"))\n"
            "\t_ios_tune(dlg, \"Pick a save — this folder is 'On My iPhone > TDS64' in Files\")",
            1,
        ),
    ),
    (
        # Spec (2026-12-19): imperial levels start assembling immediately —
        # no "Start Assembly?" confirm. The Hurry/Sell confirms are other
        # flows and stay; block-scoped, so sibling dialogs can't be touched.
        "crafting_view.gd", "imperial-no-start-confirm",
        "FORK (Spec)",
        lambda t: t
        if "FORK (Spec)" in t
        else t.replace(
            block(t, 'var cost: int = _logic.craft_cost(i)', '\t\t"delivering":'),
            # cost/afford checks kept (afford popup is the no-coins UX);
            # only the ask() wrapper drops out.
            'var cost: int = _logic.craft_cost(i)\n'
            '\t\t\t# FORK (Spec): no "Start Assembly?" confirm on imperial levels.\n'
            '\t\t\t_tower.afford_coins(cost, func() -> void :\n'
            '\t\t\t\tif _tower.coins >= cost and _logic.place_order(i):\n'
            '\t\t\t\t\t_tower.coins -= cost\n'
            '\t\t\t\t\t_tower._dirty = true\n'
            '\t\t\t\trefresh())\n',
            1,
        ),
    ),
    (
        # The upstream suite asserts the confirm we removed; teach it the
        # fork behavior (bench must take the order with no dialog standing).
        "layout_test.gd", "suite-knows-no-start-confirm",
        "FORK (Spec): imperial CRAFT",
        lambda t: t
        if "FORK (Spec): imperial CRAFT" in t
        else t.replace(
            block_end(t, "var craft_ask", "craft_ask._dismiss(true)\n"),
            "# FORK (Spec): imperial CRAFT starts without a confirm; wait for\n"
            "\t# the bench to take the order directly.\n",
            1,
        ),
    ),
]

def main() -> int:
    failures, applied = [], []
    for path, rid, marker, fn in RECIPES:
        try:
            src = open(path, encoding="utf-8").read()
            out = fn(src)
            if out != src:
                open(path, "w", encoding="utf-8").write(out)
                applied.append(f"{path}:{rid}")
            else:
                applied.append(f"{path}:{rid} (already)")
            if marker and marker not in open(path, encoding="utf-8").read():
                failures.append(f"{path}:{rid} — marker '{marker}' absent after transform")
        except (ValueError, OSError) as e:
            failures.append(f"{path}:{rid} — {e}")
    for a in applied:
        print("ok:", a)
    for f in failures:
        print("FAIL:", f, file=sys.stderr)
    return 1 if failures else 0

if __name__ == "__main__":
    sys.exit(main())
