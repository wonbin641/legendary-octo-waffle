#!/bin/bash
# 드론 A를 잰 치수에서 게임 파일까지 한 번에: 부품 짓고 펼치기 -> 그림 -> 메시 네 벌 -> godot/art/drone
#   PY=<파이썬> GODOT=<고도> ./tools/drone/build.sh [어디부터: unwrap paint pack game]
#   중간 파일은 DRONE_WORK(기본 build/drone)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${DRONE_WORK:-$R/build/drone}")"; mkdir -p "$W"; from="${1:-unwrap}"; on=
export PYTHONDONTWRITEBYTECODE=1 NUMBA_CACHE_DIR="$W/numba"
for t in unwrap paint pack game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		game) "$GODOT" --headless --path "$R/godot" -s ../tools/drone/pack.gd -- "$W/drone.bin"; "$PY" pictures.py "$W" "$R/godot/art/drone"; "$GODOT" --headless --path "$R/godot" --import;;
		*) "$PY" "$t.py" "$W";;
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from (unwrap paint pack game)"; exit 1; }
echo "== 끝 $(date +%T)"
