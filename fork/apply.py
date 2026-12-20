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

def craft_no_start_confirm(t: str) -> str:
    """No start confirm + exit-to-tower on success (Spec 2026-12-19/20)."""
    if "not _tower.tutorial.active():" in t:
        return t
    old_tail = ("\t\t\t_tower.afford_coins(cost, func() -> void :\n"
                "\t\t\t\tif _tower.coins >= cost and _logic.place_order(i):\n"
                "\t\t\t\t\t_tower.coins -= cost\n"
                "\t\t\t\t\t_tower._dirty = true\n"
                "\t\t\t\trefresh())")
    new_tail = ("\t\t\t_tower.afford_coins(cost, func() -> void :\n"
                "\t\t\t\tif _tower.coins >= cost and _logic.place_order(i):\n"
                "\t\t\t\t\t_tower.coins -= cost\n"
                "\t\t\t\t\t_tower._dirty = true\n"
                "\t\t\t\t\tif _tower.tutorial == null or not _tower.tutorial.active():\n"
                "\t\t\t\t\t\tclose()\n"
                "\t\t\t\t\t\treturn\n"
                "\t\t\t\trefresh())")
    if "FORK (Spec)" in t:  # previous fork shape -> upgrade in place
        t = t.replace(
            "\t\t\t# FORK (Spec): no \"Start Assembly?\" confirm on imperial levels.\n",
            "\t\t\t# FORK (Spec): no \"Start Assembly?\" confirm; a taken order exits\n"
            "\t\t\t# to the tower view like ORDER (stocking_view._place_order).\n",
            1)
        return t.replace(old_tail, new_tail, 1)
    head = "\t\t\tvar cost: int = _logic.craft_cost(i)\n"
    i = t.index(head)
    j = t.index('\t\t"delivering":', i)
    # the removed span was the kStartCraftConfirmTitle/kStartCraftConfirm ask()
    # wrapper; the no-coins afford popup and the order itself stay
    return t[:i] + head + (
        "\t\t\t# FORK (Spec): no \"Start Assembly?\" confirm; a taken order exits\n"
        "\t\t\t# to the tower view like ORDER (stocking_view._place_order).\n"
        + new_tail + "\n") + t[j:]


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
        # Spec (2026-12-19/20): imperial levels start assembling immediately —
        # no "Start Assembly?" confirm — and a taken order exits the screen
        # the way ORDER does. Hurry/Sell confirms are other flows and stay.
        "crafting_view.gd", "imperial-no-start-confirm",
        "not _tower.tutorial.active():",
        craft_no_start_confirm,
    ),
    (
        # The assemble button now closes the crafting screen (like ORDER), so
        # the bench assertions that follow must reopen it first.
        "layout_test.gd", "suite-reopens-after-assemble",
        "did not reopen after assembling",
        lambda t: t
        if "did not reopen after assembling" in t
        else t.replace(
            block_end(t, 'if not ck(lg.is_crafting(),', ': return false\n'),
            block_end(t, 'if not ck(lg.is_crafting(),', ': return false\n')
            + "\t# FORK (Spec): assemble exits the screen now (like ORDER) — reopen.\n"
            "\ttower._open_stocking(lg, imp_row)\n"
            "\tawait process_frame\n"
            "\tsv = tower._stock\n"
            "\tif not ck(sv != null, \"the crafting screen did not reopen after assembling\"): return false\n",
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
