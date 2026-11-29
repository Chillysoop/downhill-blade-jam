# Quick Design Spec: Feature kit (gaps, hips, ledges, grindable rails) and Copperline v3

**Type**: Level content + course kit additions (no new controls)
**System**: Course kit (`course_kit.gd`, `grind_rail.gd`), Copperline generator (`tools/levels/gen_copperline.py`), course data
**GDD Reference**: `design/game-brief.md` (levels: open, unmarked, many lines); `design/levels/copperline-mountain.md`
**Source**: `production/qa/playtests/playtest-2026-11-28-bot.md`, Top priorities 1 and 3. Conner, 2026-11-28: "Proceed with all", map direction "fast open runs + big features".
**Date**: 2026-11-29

## Rules

- **Gap** (`type: gap`): wood kicker, a flat tabletop deck by default (coming up short lands on the table, it does not slam a wall), then a landing ramp falling back to the ground. A different landing heading makes it a **hip**. Too fast over-shoots the landing and can bail ("Landed too hard"): each gap has a speed window.
- **Ledge** (`type: ledge`): a concrete block; its top edges are grindable.
- **Rails and deck rails** are grindable (story-002).
- No feature is marked or signposted. Features sit beside the obvious fall line, so taking one is a choice.
- **Copperline v3**: scatter spacing 50 m with trees and boulders grouped into islands (about 75% fewer obstacles), open tuck runs between them, 13 signature features (Crown gap, West gully ledge, Crown hip, Bend ledges east/west, Copper gap, Mesa hip, Hip ridge rail, Snake ledge, Meadow table, Meadow hip, Finish gap), Bend step-ups onto a railed bridge deck, Dry Falls lip as a wood kicker. Course id bumped to `copperline_mountain_v3` (old bests do not carry over).

## Measured (line-timing bot, 2026-11-29)

| Line | v2 (24c40db) | v3 | Avg | Braking | Tucked |
|---|---|---|---|---|---|
| east | 2:51 | 2:28.4 | 36 mph | 6% | 27% |
| centre | 2:59 | 2:31.7 | 37 mph | 5% | 38% |
| west | 3:12 | 2:48.7 | 33 mph | 8% | 15% |

Hold-forward still bails at about 18 s ("Hit a tree at 46 mph"). Gap sweep 17-53 mph: every gap clears from 17 mph; Crown gap, Mesa hip and Meadow hip bail "Landed too hard" at 44+ mph (the speed window). The planned bot lines route around features, so their air time is zero; features are optional time saves for players to find.

## Acceptance Criteria

- [x] Best planned line under 2:35 (2:28.4).
- [x] Hold-forward fails.
- [x] Every gap clears at some speed from 17 mph; no kicker-side or landing-face hits in the sweep.
- [x] All test suites pass.
- [x] Screenshots of a hip and a gap in flight: `production/qa/evidence/feature-kit-copperline-v3-2026-11-29/`.

## Tuning Knobs

Per-feature in the generator `SIGNATURE` list: kicker height `kh`, `gap_m`, `land_len`, `drop`, `turn` (hip angle), `width`, `table`. Scatter: `SPACING`, island counts and radii.
