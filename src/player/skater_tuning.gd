class_name SkaterTuning
extends Resource
## Every number that shapes how the skater feels. Edited as data in
## assets/data/skater_tuning.tres, never hardcoded in the controller.
##
## Defaults are grounded in real inline skating (design/game-brief.md,
## "Core Mechanics"): real gravity, an 80 kg skater's air drag, urethane wheel
## grip, real stride, brake and landing behaviour. Where a value is a game
## choice rather than a measurement, its comment says so.

@export_group("World")
## Gravity in m/s². Real Earth gravity.
@export var gravity: float = 9.81
## A floor normal that jumps more than this (degrees) from the ground the
## skater was just rolling on, within one physics step, is a collision seam
## or box corner and is ignored. Real slope breaks on the courses are smaller.
@export var max_normal_jump_deg: float = 30.0
## How far (m) the legs and wheels can reach down to stay on the ground in one
## physics step, on top of what gravity pulls you down in that step. Ground
## that drops away faster (a stair edge, a curb, a sharp crest at speed)
## launches you instead of gluing you to it.
@export var snap_absorb: float = 0.04

@export_group("Rolling")
## Rolling resistance as a fraction of gravity. Urethane wheels on smooth
## asphalt are about 0.006-0.01.
@export var rolling_resistance: float = 0.008
## Air drag standing up, as 0.5 * air density * CdA / mass, per metre.
## 0.5 * 1.2 * 0.55 m² / 80 kg. Sets top speed on a slope.
@export var drag: float = 0.0041
## Air drag in a tuck (CdA about 0.3 m²). Lower drag means a higher top speed.
@export var drag_tuck: float = 0.00225
## Air drag while airborne (body extended, same as standing).
@export var air_drag: float = 0.0041
## Holding forward strides while a push adds more speed than tucking would
## save, and tucks once it doesn't. This margin (share) stops it flickering
## between the two near the switch, which is about 60 km/h on any slope.
@export var stride_tuck_hysteresis: float = 0.15
## Seconds to fold all the way down into a tuck.
@export var tuck_in_time: float = 0.3
## Seconds to stand back up out of a full tuck. Until you are up you have
## less lean available, so tucking into a hard turn costs you.
@export var tuck_out_time: float = 0.5

@export_group("Striding")
## Seconds per push stroke (one leg). Elite skaters stroke ~1.3 times a
## second (Houdijk et al. 2000); 0.65 s is a strong, quick cadence.
@export var stride_period: float = 0.65
## Share of each stroke spent pushing; the rest is the glide and recovery.
## A sprinting skater barely glides.
@export var stride_push_share: float = 0.7
## Peak push acceleration (m/s²) at the middle of a push, when slow: the legs'
## strength limit. 7.4 averages ~3.3 m/s² over a stroke, a sprint start
## (15 km/h in ~1.3 s, 20 km/h in ~2 s).
@export var stride_peak_accel: float = 7.4
## When you first press forward the stroke starts this share of the way into
## its push, so the first push bites at once (a sprint start).
@export var stride_start_share: float = 0.25
## Leg power per kg of skater (W/kg), averaged over strokes. Above walking
## pace the push is power-limited (a = P / v). Sprinters make 14-15 W/kg for
## 30 s and 10-11 W/kg over a minute (Stangier et al. 2016); 10 W/kg holds
## about 45 km/h on the flat, where elite inline skaters cruise at 40-50.
@export var stride_power: float = 10.0

@export_group("Carving")
## Steepest lean onto the edges (degrees) at full steer. A balanced carve
## turns with lateral g = tan(lean), so 50° is a 1.2 g carve (a 6 m circle
## at 30 km/h): inside the wheels' grip when slow, past it at high speed.
@export var lean_max_deg: float = 50.0
## Steepest lean while tucked. Downhill skaters still carve from a tuck,
## about 0.7 g (a 27 m arc at 50 km/h).
@export var lean_max_tuck_deg: float = 36.0
## How fast the body rolls onto its edges, degrees per second (full lean in
## about 0.1 s; edge to edge in about 0.2 s).
@export var lean_rate_deg: float = 480.0
## Sideways grip of the wheels as a friction coefficient. Soft (82-85A)
## outdoor urethane on smooth concrete grips about 1.2-1.3.
## Asking for more turn than this makes the skates slide.
@export var side_grip: float = 1.25
## Above this speed (m/s) the wheels start to lose grip (chatter and
## vibration), so a full-lock carve at speed washes wide. About 43 km/h.
@export var grip_fade_start: float = 12.0
## Share of grip lost by grip_fade_end.
@export var grip_fade: float = 0.15
## Speed (m/s) at which grip_fade is fully applied. About 108 km/h.
@export var grip_fade_end: float = 30.0
## Sideways slide (m/s) above which the skates count as sliding, not rolling.
@export var slip_threshold: float = 0.3
## Speed lost to wheel scrub while carving, as a share of the lateral g.
## Sharper turns cost more speed.
@export var carve_scrub: float = 0.04
## Tightest turning circle radius (m) at low speed, with a scissored stance.
@export var min_turn_radius: float = 0.8
## Turn rate (rad/s) when nearly stopped, by stepping the skates around:
## a 180 on the spot in about half a second.
@export var pivot_turn_rate: float = 6.0

@export_group("Braking")
## T-stop deceleration (m/s²): the trailing skate dragged sideways behind the
## front one. Real T-stops manage about 0.3-0.4 g.
@export var t_stop_decel: float = 3.4
## Above this speed (m/s) braking switches to the hard brake: the crosswise
## skate goes in front, the weight sits back and its wheels slide.
@export var hard_brake_speed: float = 6.0
## Hard brake deceleration (m/s²) above hard_brake_speed, wheels sliding.
## About 0.6 g.
@export var hard_brake_decel: float = 6.0
## Share of steering available while hard braking.
@export var hard_brake_steer_mult: float = 0.3
## Braking after crossing the finish (not player braking), m/s². A game value
## so runs stop before the end wall.
@export var auto_brake_decel: float = 12.0

@export_group("Fakie")
## Rolling toward your heels faster than this (m/s) is riding fakie.
@export var fakie_min_speed: float = 0.5
## Seconds to turn round from fakie to forwards (a mohawk step) when you press
## forward while rolling backwards. The speed carries on; only the feet turn.
@export var turnaround_time: float = 0.35

@export_group("Jumping")
## Pop speed (m/s) for a tap of jump. 3.4 m/s is a ~0.6 m hop, enough to
## clear a curb or one stair of a step-up.
@export var pop_min: float = 3.4
## Pop speed (m/s) for a fully charged jump. 4.8 m/s is a ~1.2 m jump.
@export var pop_max: float = 4.8
## Seconds to fully charge a jump.
@export var charge_time: float = 0.45
## Seconds after leaving the ground in which a jump still pops (lip ollies).
@export var coyote_time: float = 0.12
## Releasing jump this many seconds before touching down pops again on landing,
## so hops chain into combos.
@export var hop_buffer_time: float = 0.15

@export_group("Air")
## Yaw spin (rad/s) you can wind up by steering as you pop a fully charged
## jump. Nothing in the air makes spin: you take it with you from the ground.
## 6 rad/s is a 360 in about one second of air.
@export var air_windup_max: float = 6.0
## Share of air_windup_max a quick tap can wind up. 0: spinning is a
## deliberate charged pop, so steering through a hop line doesn't spin you.
@export var air_windup_tap_share: float = 0.0
## Extra spin (rad/s) steering in the air can add or take off, by moving the
## arms and body. Small, as for a real skater.
@export var air_correction_rate: float = 1.2
## How fast (rad/s²) that in-air correction builds.
@export var air_correction_accel: float = 4.0

@export_group("Pumping")
## How far (m) the hips move between a full tuck and standing tall. Standing
## up while the ground pushes hard on you (in a dip, through a bank) adds
## speed; crouching while it pushes lightly (over a crest) costs little.
@export var pump_leg_travel: float = 0.35
## Share of the leg work that turns into speed.
@export var pump_efficiency: float = 1.0
## Smoothing (s) of the felt ground load, so collision noise doesn't pump.
@export var pump_load_smoothing: float = 0.08

@export_group("Landing")
## Share of the into-ground impact speed that is also lost from rolling speed
## as the wheels bite on touchdown. Landing on a downslope keeps speed;
## landing flat from high up bleeds it.
@export var landing_friction: float = 0.12
## Landing with the skates within this many degrees of the travel direction
## straightens them out onto it, as feet do on touchdown. Further off, the
## sideways part of the speed is scrubbed away by wheel grip.
@export var landing_align_deg: float = 20.0
## Impact speeds (m/s into the ground) the knees soak up without a visible
## stomp. About a 0.8 m drop to flat.
@export var landing_soft_impact: float = 4.0

@export_group("Grinding")
## How far (m) sideways from a rail your skates can be and still lock on as
## you come down onto it. Generous, as auto lock-on should feel (brief: "jump
## onto a rail and you lock on automatically").
@export var grind_catch_radius: float = 0.75
## Lock-on window above the rail top (m): feet this far above it this physics
## step and at or below it next step catch.
@export var grind_catch_above: float = 0.5
## Lock-on window below the rail top (m), for a skater already dropping past it.
@export var grind_catch_below: float = 0.3
## Most a skater's travel (degrees, seen from above) can be off the rail's line
## and still lock on. Further across, you just fly over or hit it.
@export var grind_max_angle_deg: float = 55.0
## Rail friction (m/s²) slowing a grind: a waxed soul plate sliding on steel,
## about 0.06 g (a flat 30 m rail at 27 mph keeps about 22 mph). Gravity along
## a sloped rail still speeds you up.
@export var grind_friction: float = 0.6
## How fast an off-centre balance grows (1/s): balancing on a rail is unstable,
## so a small lean grows unless you steer against it.
@export var grind_balance_instability: float = 1.4
## How fast full steer moves the balance back (balance units per second).
@export var grind_balance_control: float = 2.6
## Balance (0 = centred, 1 = falling off) you start with, before the lock-on
## offset adds to it. A game choice so every grind needs a little attention.
@export var grind_balance_start: float = 0.08
## Sideways speed (m/s) added when you jump off a rail while steering, so a
## pop plus steer hops you off to that side.
@export var grind_exit_side_speed: float = 2.5
## Seconds after leaving a rail before you can lock onto one again.
@export var grind_recatch_delay: float = 0.3

@export_group("Crashing")
## Landing with the skates this far (degrees) off the travel direction is a bail.
@export var crash_land_angle_deg: float = 60.0
## Below this rolling speed (m/s) a landing that far off line is not a bail:
## you just step the skates around. About 14 km/h, a fast jog.
@export var crash_land_angle_min_speed: float = 4.0
## Hitting the ground faster than this (m/s, into the surface) is a bail.
## 12.5 m/s is a ~8 m drop to flat, about the most legs and pads can take
## when rolling out of it.
@export var crash_land_impact: float = 12.5
## Hitting a wall or obstacle faster than this (m/s, head-on part) is a bail.
@export var crash_wall_speed: float = 9.0
## Seconds spent tumbling before respawning.
@export var respawn_delay: float = 1.4
## Slide friction while tumbling, m/s².
@export var crash_friction: float = 9.0
