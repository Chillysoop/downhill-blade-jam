# Playtest Report

> Living copy with screenshots: Claude Doc "Downhill Blade Jam playtest report"
> (https://claude.ai/artifact/JJBZ88mT3PTBKegmvHKYy9). Raw logs, screenshots and the
> line-timing bot: project files `playtest-2026-11-28/`.

## Session Info
- **Date**: 2026-11-28
- **Build**: 24c40db (branch claude/project-thread-tv2let, the shipped `latest-build`)
- **Duration**: 40+ scripted runs (about 2 hours of game time)
- **Tester**: automated line-timing bot (speed-planning route follower) + launch tests
- **Platform**: PC, Godot 4.7.2 headless / xvfb opengl3 in the cloud
- **Input Method**: scripted input override (steer / forward / brake / jump)
- **Session Type**: Targeted test: route choice, speed, air, readability against the
  Skate mega-park / Downhill Jam goal (Conner, 2026-11-28)

## Test Focus
Real route choices, whether drops and gaps are landable and rewarding, whether faster
lines exist to be found, whether a new player can read what is possible.

## First Impressions (First 5 minutes)
- **Understood the goal?** N/A (bot). Inferred: yes, timer and finish are clear.
- **Understood the controls?** Partially (inferred): the controls bar never hides, is
  keyboard-only, and the charged ollie the House Jump needs is never taught.
- **Emotional response**: inferred Frustrated: constant obstacle dodging, little air.

## Gameplay Flow
### What worked well
- Skating physics: no free speed, quick strides, nimble low-speed turns, fakie landings.
- Hold-forward fails on both maps within 12 s (Conner's rule met).
- Unmarked, fully open maps; speedrun loop (restart, splits, ghost, menus) in place.
- The House Jump with an ollie: 2.0-2.4 s over the house onto a 30% street.

### Pain points
- Maps play as slaloms, not a mega park -- Severity: High (Run). Best lines average
  26-33 mph, brake 5-17% of the time, tuck under 8%.
- No grinding -- Severity: High (Code). Skater states are GROUNDED / AIR / CRASHED only.
- Jumps small and rare -- Severity: High (Run). Longest air 2.4 s anywhere; zero airs
  over 0.3 s on any Copperline line; landings never cause bails.
- Hillcrest forced jogs every block plus crowds on those corners -- Severity: Medium (Run).
- Route choice shallow on Copperline (three lines, same character) -- Severity: Medium (Run).

### Confusion points
- House Jump driveway does not read as a launch; without an ollie every reachable speed
  lands on the flat roof (Run).
- Copperline's near-white concrete hides rollers and dips; carve meter text unreadable on it
  (Run, cloud renderer).

### Moments of delight
- Crown launches on Hillcrest; the ollie House Jump.

## Bugs Encountered
| # | Description | Severity | Reproducible |
|---|-------------|----------|-------------|
| B1 | Controls bar ("Press any control to drop in...") never hides; keyboard keys only | Low | Yes |
| B2 | Crash before split 1 respawns at the top with the clock still running | Low | Yes |
| B3 | Every wall/tree/car bail reads "Hit an obstacle", no speed | Low | Yes |
| B4 | Carve meter text unreadable over Copperline's white ground | Low | Yes (cloud renderer) |
| B5 | Design docs' times come from bots capped at ~15 mph; House Jump "too fast bails" not observed | Low (docs) | Yes |

## Quantitative Data
| Line | Time | Avg | Top | Braking | Tucked | Airs > 0.3 s | Longest air |
|---|---|---|---|---|---|---|---|
| Hillcrest House Jump line | 1:31 | 30 mph | 44 mph | 5% | 5% | 6 | 1.2 s |
| Hillcrest Juniper | 1:44 | 28 mph | 45 mph | 11% | 0% | 0 | -- |
| Hillcrest Ave | 2:02 | 27 mph | 40 mph | 10% | 0% | 3 | 1.0 s |
| Hillcrest Quarry | 2:21 | 26 mph | 42 mph | 6% | 0% | 0 | -- |
| Copperline east | 2:51 | 33 mph | 58 mph | 12% | 8% | 0 | -- |
| Copperline centre | 2:59 | 29 mph | 53 mph | 13% | 3% | 0 | -- |
| Copperline west | 3:12 | 29 mph | 50 mph | 16% | 5% | 0 | -- |

- People on (Hillcrest): bot hit the same pedestrian at Alta / Hillcrest 7 of 7 attempts.
- House Jump sweep, no ollie, 13-63 mph at the terrace: roof landing up to 50 mph (the most
  reachable); with a charged ollie at the driveway, 38-53 mph clears cleanly.
- Copperline table kickers: 0.4 s air at 56 mph. Dry Falls huck: about 1 s at 56 mph.

## Overall Assessment
- **Would play again?** Maybe (inferred)
- **Difficulty**: Hard for the wrong reason (clutter, not line choice)
- **Pacing**: Too stop-start
- **Session length preference**: Good (1:30-3:00 runs)

## Top 3 Priorities from this session
1. Rebuild both maps around 8-12 big, readable features with open tuck runouts; cut
   Copperline's scattered obstacles by about 75%.
2. Build grinding (story-002) and put rails, ledges and handrails on the lines.
3. Real gaps with speed windows; rebuild the House Jump so the driveway launches on its own.

## Action Routing
- **Design changes**: map rebuilds, feature kit, readable-without-markers rules ->
  `/quick-design`, `/team-level`.
- **Balance**: corner and landing speed windows -> `/balance-check` after the feature kit.
- **Bugs**: B1-B5 -> fixed in `design/quick-specs/playtest-fixes-2026-11-28.md`.
- **Polish**: finish-screen line trace -> `/ux-design`.

## Creative Director Assessment
CD-PLAYTEST skipped -- Solo mode (rigor: minimal).

Conner's decision (2026-11-28): "Proceed with all"; map rework direction "fast open runs +
big features".
