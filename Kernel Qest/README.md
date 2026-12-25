# KERNEL QUEST: The Last System

A story-driven terminal survival game that teaches OS algorithms.
Pure Bash 3.2+ (tested on Bash 4.0+). No Python/C/ncurses. No internet.

## Run

    bash main.sh

Self-tests:

    bash main.sh --selftest

## Layout

    KERNEL-QUEST/
    ├── main.sh         entry point, router, selftests, shared gantt
    ├── config.sh       constants, theme, paths
    ├── utils.sh        validation, safe math, string helpers
    ├── ui.sh           chrome, boxes, menus, typewriter
    ├── player.sh       HP/energy/score, achievements, decisions
    ├── save.sh         atomic, validated save/load
    ├── story.sh        prologue, chapter intros/outros, endings
    ├── algorithms/     fcfs, sjf, priority, round_robin,
    │                   first_fit, best_fit, worst_fit,
    │                   mft, mvt, fifo, lru, lfu
    ├── chapters/       chapter1..chapter6
    └── data/           auto-created: savegame, decisions, achievements, fragments

## Modes

- **Story** — six chapters, all 12 algorithms.
- **Practice** — any algorithm, no HP loss.
- **Challenge** — random scenario with multiplier.

## Test report

`bash main.sh --selftest` verifies:
- integer/positive validation
- numeric-safe comparisons (`9.00 < 10.00` must be true)
- `safe_avg` / `safe_ratio` incl. div-by-zero
- `clamp_str`, `strip_ansi`
- save round-trip with decisions
- FCFS simultaneous arrival + idle
- SJF, Priority, RR (q=2, q>max, q=0 reject)
- First/Best/Worst Fit exact, oversize, compete
- MFT oversize, exact
- **MVT double-merge regression** (release both neighbours)
- FIFO, LRU, LFU, OPT hand-verified counts

Expected: `ALL TESTS PASS`.

## Fixes vs. the single-file LYNAX build

- Modular tree per spec; chapters dispatched by router (no deep recursion).
- `awk` numeric comparisons coerce with `+0` (fixes `"9.00"` vs `"10.00"`).
- `mvt_release` rewritten with a single splice — correct double-merge.
- `ch5_best_combo` saves/restores `QUANTUM` and `PROC_SIZE` properly.
- `strip_ansi` portable (no GNU `sed \x1b`).
- `read_safe`/`read_int_safe` prompts to stderr.
- `typewriter` skipped in script mode / non-tty.
- `dialog`/`wait_enter` honor `KQ_SCRIPT` mode.
- `rr_run` validates quantum; caller handles failure.
- Chapter 3 MVT check derives from allocated total, not magic constant.

## Game layer

`visual.sh` adds pictures, hints, stars, consequences and `report.html`. Use `FAST=1 bash main.sh` to skip animation.

## Browser version

`bash web.sh` opens `web.html`.
