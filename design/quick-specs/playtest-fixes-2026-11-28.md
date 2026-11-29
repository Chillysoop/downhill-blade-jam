# Quick Design Spec: Playtest fixes (controls bar, crash names, carve meter, clean early restart)

**Type**: Bug fixes and polish (no new buttons, no physics change)
**System**: HUD (`hud.gd`, `carve_meter.gd`), run flow (`main.gd`), crash messages (`skater.gd`, `skate_math.gd`, `course_kit.gd`, `city_kit.gd`), dev tools (`tools/levels/`)
**GDD Reference**: `design/game-brief.md` (Controls; Player goal & fail state). Rigor is minimal, so the brief is the design record.
**Source**: `production/qa/playtests/playtest-2026-11-28-bot.md`, bugs B1-B4 and follow-up item 7. Conner, 2026-11-28: "Proceed with all".
**Date**: 2026-11-28

## Rules

- **B1 Controls bar.** The bottom controls line shows only while the skater waits at the start (or at a checkpoint after a crash), and hides as soon as you drop in. With a gamepad connected it names pad controls ("Left stick steer, RT push / tuck, LT brake, A jump, Y restart, Start pause"), otherwise keys.
- **B2 Clean early restart.** A crash before the first checkpoint respawns you at the top with a fresh clock, exactly like pressing restart. After a checkpoint, a crash still respawns at the last checkpoint with the clock running (brief: checkpoint mode).
- **B3 Crash names.** A wall/obstacle bail reads "Hit <what> at <N> mph", e.g. "Hit a tree at 31 mph", "Hit a parked car at 24 mph". Bodies carry a `crash_name` (trees, rocks, buildings, parked cars, street works, hedges, seawall, pier); bare terrain reads "a steep bank"; anything untagged reads "an obstacle". The speed is your speed just before the hit.
- **B4 Carve meter contrast.** The meter's numbers get a solid dark outline (7 px, 85% black), the dial ring is darker and the needle has a dark edge, so it reads over pale concrete.
- **Line-timing bot.** `tools/levels/line_timing_bot.gd` + `tools/levels/time_lines.sh` time a course's planned lines with a speed-planning driver and print time, average speed, braking and tuck share and air. Observations only. Every map change from now on is measured with it.

## Acceptance Criteria

- [ ] The controls line is visible at the start and hidden while riding (screenshot evidence).
- [ ] A crash before the first split restarts the clock at 0:00 (bot: hold-forward on Hillcrest shows run_time back under 2 s after the crash).
- [ ] A tree hit reads "Hit a tree at N mph" (unit test `test_crash_reason_names_what_you_hit`; bot on Copperline).
- [ ] Carve meter numbers readable on Copperline concrete (screenshot evidence).
- [ ] All existing test suites still pass.

## Tuning Knobs

None new.
