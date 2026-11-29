#!/usr/bin/env bash
# Times a course's planned lines with the line-timing bot (tools/levels/line_timing_bot.gd).
# Observations only: one RESULT line per route (time, crashes, top speed) plus a
# summary of average speed, braking share, tuck share and air from the telemetry.
#
#   bash tools/levels/time_lines.sh <course_json_res_path> <route> [route...]
#   e.g. bash tools/levels/time_lines.sh res://assets/data/course_hillcrest_drop.json house juniper
#
# Env: PT_LAT_G (cornering budget, default 1.05), PT_BRAKE (default 6), PEOPLE=1 keeps crowds/traffic.
# Needs: godot on PATH or at ~/godot/godot, python3.
set -u
COURSE="${1:?course res path}"; shift
GODOT="$(command -v godot || echo "$HOME/godot/godot")"
cd "$(dirname "$0")/../.."
OUT="$(mktemp -d)"
for r in "$@"; do
  extra="--no-people"; [ "${PEOPLE:-0}" = "1" ] && extra=""
  PT_MODE=expert PT_ROUTE="$r" PT_NAME="$r" PT_LAT_G="${PT_LAT_G:-1.05}" PT_BRAKE="${PT_BRAKE:-6}" \
    timeout 1500 "$GODOT" --headless --fixed-fps 120 --script res://tools/levels/line_timing_bot.gd -- --course="$COURSE" $extra > "$OUT/$r.log" 2>&1 &
done
wait
for r in "$@"; do
  python3 - "$OUT/$r.log" <<'PY'
import re, sys
L = open(sys.argv[1]).read().splitlines()
T = [l for l in L if l.startswith("T t=")]
res = [l for l in L if l.startswith("RESULT")]
if not res or not T:
    print("NO RESULT", sys.argv[1]); sys.exit()
sp = [float(re.search(r"\) (\d+) km/h", l).group(1)) for l in T]
air = [float(re.search(r"air=([\d.]+)", l).group(1)) for l in L if l.startswith("LAND")]
print(res[0])
print("   avg %.0f mph, braking %d%%, tucked %d%%, airs>0.3s %d, longest air %.2fs" % (
    sum(sp) / len(sp) / 1.609, 100 * sum(" brake" in l for l in T) / len(T),
    100 * sum(" tuck" in l for l in T) / len(T), len(air), max(air or [0])))
PY
done
