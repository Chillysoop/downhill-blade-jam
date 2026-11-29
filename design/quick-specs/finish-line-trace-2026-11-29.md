# Quick Design Spec: Finish screen line trace

**Type**: UI addition (finish screen only; no new controls)
**System**: Run menus (`run_menu.gd`, new `run_trace.gd`), ghost recording (`ghost_track.gd`: `path_2d`), run flow (`main.gd`)
**GDD Reference**: `design/game-brief.md` (speedrun loop); `design/quick-specs/run-menus-2026-11-04.md`; `design/quick-specs/best-run-ghost-2026-11-04.md`
**Source**: `production/qa/playtests/playtest-2026-11-28-bot.md`, Action Routing: Polish ("finish-screen line trace"). Conner, 2026-11-28: "Proceed with all".
**Date**: 2026-11-29

## Rules

- The finish screen shows a top-down trace of the line you just rode (orange) over the best run's line before this one (blue), under the splits. Downhill runs left to right; a white dot marks the start.
- Both traces share one scale, so a wider or shorter line reads as wider or shorter.
- Only the rider's paths are drawn. No streets, features or "best line" from the course are ever drawn: the trace shows where *you* went, so lines stay player-found (Conner, 2026-11-04: lines must not be marked).
- The best line is the saved best-run ghost. No ghost yet (first finish, or ghosts turned off in `assets/data/ghost.json`) means only your line is drawn.
- The trace comes from the ghost recording (30 samples a second), every 3rd sample.

## Acceptance Criteria

- [x] Finish screen shows both lines at 1280x720 with all three buttons on screen (screenshot `production/qa/evidence/finish-line-trace-2026-11-29/01-finish-trace.png`, built from two of Hillcrest's bot lines, House and Juniper).
- [x] Unit tests `tests/unit/ui/test_run_trace.gd`: downhill left to right, shared scale, inside the box, empty in = empty out, `path_2d` keeps the first and last samples.
- [x] All test suites pass.

## Tuning Knobs

`RunTrace.RUN_COLOR`, `BEST_COLOR`, `MARGIN`; trace size in `run_menu.gd` (540 x 120).
