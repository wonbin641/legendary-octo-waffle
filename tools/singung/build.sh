#!/bin/bash
# 최종장의 신궁과 두 군인을 처음부터 게임 파일까지 한 번에: 자세 -> 재단 -> 주름 -> 움직임 -> 사람 둘 -> 신궁 -> 그림 -> godot/art/singung
#   PY=<파이썬> GODOT=<고도> ./tools/singung/build.sh [어디부터: pose cut wear moves people gun pictures game]
#   몸의 바탕 자료는 SINGUNG_MH와 SINGUNG_CC0, 중간 결과는 SINGUNG_WORK(기본 build/singung)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; from="${1:-pose}"; on=
export SINGUNG_WORK="$(realpath -m "${SINGUNG_WORK:-$R/build/singung}")" OPENBLAS_NUM_THREADS="${OPENBLAS_NUM_THREADS:-2}"; W="$SINGUNG_WORK"; A="$R/godot/art/singung"; mkdir -p "$W" "$A"
# 서로 기다릴 것이 없는 둘을 나란히(하나라도 잘못되면 멈춤)
pair() { "$PY" $1 & local a=$!; "$PY" $2 & local b=$!; wait $a; wait $b; }
for s in pose cut wear moves people gun pictures game; do
	[ "$s" = "$from" ] && on=1; [ -n "$on" ] || continue; echo "== $s"
	case $s in
	pose) "$PY" poses.py; "$PY" hands.py ;;
	cut) rm -f "$W"/*_flat.npz "$W"/*_torso.npz; pair "uniform.py cut gunner" "uniform.py cut helper" ;;      # (펼친 자리와 조끼의 바탕은 재단에서 나온 것이라 함께 버림)
	wear) "$PY" uniform.py wear aim; pair "uniform.py wear radio" "uniform.py wear look" ;;
	moves) rm -f "$W/helper_frames.npz"; "$PY" moves.py gunner; "$PY" moves.py helper ;;                      # (관측병의 손은 사수의 어깨를 따르므로 사수가 먼저)
	people) pair "people.py gunner" "people.py helper"; "$PY" camo.py "$W" ;;
	gun) "$PY" build.py "$W/gun" ;;
	pictures) "$PY" pictures.py "$A" ;;
	game) "$GODOT" --headless --path "$R/godot" -s ../tools/singung/pack.gd -- "$W/gun/singung.bin"; "$GODOT" --headless --path "$R/godot" -s ../tools/singung/crewpack.gd -- "$W/gunner/gunner.bin" "$W/helper/helper.bin"
		GODOT="$GODOT" "$R/tools/pack_res.sh" "$A"/*.res; "$GODOT" --headless --path "$R/godot" --import ;;       # (pack_res: 메시 파일을 내용은 그대로 두고 더 작게)
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from"; exit 1; }
