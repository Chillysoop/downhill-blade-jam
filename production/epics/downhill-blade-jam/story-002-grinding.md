# Story 002: Grinding on rails and ledges

> **Epic**: Downhill Blade Jam MVP
> **Status**: In Review
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-29

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 2`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From the brief (MVP feature 2, Controls: Grind), scoped to this story:*

- [ ] Jumping onto a rail or ledge locks the skater on automatically (snap-on)
- [ ] The skater balances along the rail and carries speed through it
- [ ] Jumping again leaves the rail
- [ ] Rails and ledges can be placed on courses from course data

---

## Implementation Notes

Built 2026-11-29 (playtest 2026-11-28 follow-up 1, Conner: "Proceed with all").

- New skater state `GRIND`. `GrindRail` nodes (group `grind_rail`, `src/levels/course/grind_rail.gd`) hold a rail's top line; course `rail` features make one. Ledges reuse it (feature kit).
- Lock-on (`SkateMath.grind_catch`): coming down onto the rail within 0.75 m sideways, 0.5 m above to 0.3 m below its top, travelling within 55 degrees of its line. Only the along-rail speed is kept.
- On the rail: gravity along a sloped rail, rail friction 0.6 m/s^2 (about 0.06 g), air drag. Off the end you fly on with the rail's speed.
- Balance: starts slightly off (more if you caught it off-centre), grows on its own (1.4/s), steer pushes it back (2.6/s at full steer). At +/-1 you bail ("Lost balance on the rail"). The carve meter turns into a balance meter while grinding.
- Jump pops off straight up; steering as you release hops you off to that side (2.5 m/s). 0.3 s before you can lock on again.
- Look: soul-grind stance (side-on, crouched, leaning with the balance), scrape audio. Rails are now dark steel so they read against pale concrete.
- All values in `SkaterTuning` (group Grinding).

---

## Out of Scope

- Story 003: crashing off a rail
- Story 004: where rails sit on the course

---

## Files

- `src/player/skater.gd`
- `tests/unit/skater/`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*At `qa.level: minimal` tests are waived (advisory).*

**Story Type**: Logic
**Required evidence**:
- Logic + integration: `tests/integration/skater/test_skater_grind.gd` (repo naming; lock-on, speed carry, jump-off side, balance loss, no lock across a rail, grind math)
- Visual: `production/qa/evidence/story-002-grinding/` (lock-on and balance meter on Copperline's A spine rail)

**Status**: [x] Created, passing. Awaiting Conner's playtest sign-off before /story-done.

---

## Dependencies

- Depends on: `production/epics/downhill-blade-jam/story-001-skater-controller.md`
- Unlocks: None
