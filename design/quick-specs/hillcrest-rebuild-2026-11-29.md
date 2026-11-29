# Quick Design Spec: Hillcrest Drop rebuild (House Jump, fewer jogs, gap, rails and ledges)

**Type**: Level content (no new controls, no physics change)
**System**: Hillcrest generator (`tools/levels/gen_hillcrest.py`), course kit (`course_kit.gd`: absolute-height rails)
**GDD Reference**: `design/game-brief.md`; `design/levels/hillcrest-drop.md` §3.1, §4.1, §5, §10c
**Source**: `production/qa/playtests/playtest-2026-11-28-bot.md` (priorities 1-3, findings on jogs, House Jump, crowds). Conner, 2026-11-28: "Proceed with all"; 2026-11-29: "Proceed".
**Date**: 2026-11-29

## Rules

- **Jogs on about half the cross streets.** Each downhill block's sideways offset comes from `JOG_TABLE` (units of 16 m) instead of alternating every block. Two-block straight runs exist to tuck; no street runs straight for long; the drop-in still T-junctions at Crest Way. Hillcrest Ave jogs at Crest Way (the T), Sacra and the Steps and runs straight Sacra → Larch for the House Jump.
- **Street works only where the next cross street runs straight** (the jog already makes you steer) and never on the last block above the Bayfront.
- **House Jump rebuilt.** Driveway kicker 1.3 m over 4 m (was 0.8 m). The house sits lower (walls to y -54.5, pitched roof ridge -53) and 14 m deep; lower Hillcrest starts at z -397. No ollie needed: launching from the terrace at 38-49 mph clears the roof onto the 30% street; slower lands on the roof's back slope and rolls off onto lower Hillcrest (no bail); 54 mph and up over-shoots the steep part and bails ("Landed too hard"). A charged ollie still adds height.
- **Alta gap** (new, small, earlier on Hillcrest Ave's Alta block, left half of the road): a 1.1 m plank kicker, a 7 m tabletop and a landing. 27-40 mph clears with 1.4-1.8 s of air; slower lands on the table. The right half of the road rides past it. Unmarked.
- **Grindable rails and ledges.** Two handrails down the Hillcrest Steps (between the stairs and the runway, and along the far edge), 0.95 m above the stair line. Six sidewalk planter ledges (0.55 m, just inside the curb) on straight blocks. Strollers stay off the ledge sides.
- **Crowds off the apexes.** Corner groups wait 6 m back along the downhill street's sidewalk on the building side (were on the corner). Crosswalk walkers on 25% of downhill-street mouths (were 45%).
- **Not done:** the pier rail stays a plain rail. A grind along it ends outside the 12 m finish line, so it would hand out a run that never crosses the line. Walkers "stepping back" from a fast skater needs crowd AI and is left for a later story.

## Measured (line-timing bot, crowds and traffic off, 2026-11-29)

| Line | Before (24c40db) | After |
|---|---|---|
| House Jump line | 1:31 | 1:17.0 |
| Juniper | 1:44 | 1:32.6 |
| Hillcrest (round the house) | 2:02 | 1:41.0 |
| Quarry | 2:21 | 1:56.4 |

The bot brakes to 15 mph for every jog and cannot carve, so a good player should be well under these. The House Jump line is now 16 s faster than any other street.

Hold-forward (`tools/levels/hold_forward_sweep.sh`, 44 starts): from the summit it hits the building across Crest Way at 7.3 s. 43 of 44 block starts crash within 22 s. The one that finishes starts on the last block above the Bayfront (16.6 s to the line). Log: `production/qa/evidence/hillcrest-rebuild-2026-11-29/hold-forward-sweep.txt`.

## Acceptance Criteria

- [x] The driveway alone clears the house at 38-49 mph (launch sweep, no ollie).
- [x] Coming up short on the House Jump does not bail.
- [x] Best bot line under 1:20 (1:17.0). The 60-75 s target is for a real player.
- [x] Hold-forward from the summit fails.
- [x] All test suites pass.
- [x] Screenshots of the House Jump and the Alta gap in flight: `production/qa/evidence/hillcrest-rebuild-2026-11-29/`.

## Tuning Knobs

`JOG_TABLE`, `DRIVEWAY`, `HOUSE`, `HOUSE_RIDGE`, `LOWER_TOP_Z`, `ALTA_GAP`, `SIDEWALK_LEDGES`, `STEP_HANDRAIL_H`, `CORNER_SETBACK`, `CROSSING_SHARE` in `tools/levels/gen_hillcrest.py`.
