#!/bin/bash
# 1인칭의 두 팔을 처음부터 게임 파일까지 (10분쯤, 거의 모두 grip: 총마다 손가락을 대 봄)
#   PY=<파이썬> GODOT=<고도> ./tools/arms/build.sh [어디부터: hand grip cloth paint game]
#   MakeHuman의 CC0 자료는 ARMS_MH(기본 build/arms/mh)에. 중간 결과는 ARMS_WORK(기본 build/arms)의 w/ 에. 자세한 것은 README.md
set -e; H="$(cd "$(dirname "$0")" && pwd)"; R="$(cd "$H/../.." && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${ARMS_WORK:-$R/build/arms}")"; export ARMS_MH="${ARMS_MH:-$W/mh}" PYTHONPATH="$H" PYTHONDONTWRITEBYTECODE=1
mkdir -p "$W/w"; cd "$W"; from="${1:-hand}"
for t in hand grip cloth paint game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		hand) "$PY" "$H/base.py"; "$GODOT" --headless --path "$R/godot" "$H/guns.tscn" -- "$W/w";;   # (한 손과 아래팔을 떼어 내고, 쥘 총 여덟의 면을 적음)
		grip) for g in pistol shotgun rifle smg sniper gl lmg rocket; do "$PY" "$H/poses.py" $g RL; done;;
		cloth) "$PY" "$H/sleeve.py" short=.10;;
		paint) "$PY" "$H/paint.py" --uv;;
		game) "$PY" "$H/game.py"; mkdir -p "$R/godot/art/arms"; cp "$W"/w/out/*.webp "$R/godot/art/arms/"
			"$GODOT" --headless --path "$R/godot" -s "$H/pack.gd" -- "$W/w/out" res://art/arms; "$GODOT" --headless --path "$R/godot" --import;;
	esac
done
echo "== 끝 $(date +%T)"
