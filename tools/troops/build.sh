#!/bin/bash
# 최종장의 병사 둘(우리 공군 병사, 북한 공수부대원)을 처음부터 게임 파일까지 한 번에: 자세 -> 재단 -> 주름 -> 사람 둘 -> 그림 -> godot/art/troops
#   PY=<파이썬> GODOT=<고도> ./tools/troops/build.sh [어디부터: pose cut wear people pictures game]
#   몸의 바탕 자료는 신궁 군인과 같은 SINGUNG_MH와 SINGUNG_CC0, 중간 결과는 TROOPS_WORK(기본 build/troops)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; from="${1:-pose}"; on=
export TROOPS_WORK="$(realpath -m "${TROOPS_WORK:-$R/build/troops}")" OPENBLAS_NUM_THREADS="${OPENBLAS_NUM_THREADS:-2}"; W="$TROOPS_WORK"; A="$R/godot/art/troops"; mkdir -p "$W" "$A"
# 두 사람은 서로 기다릴 것이 없으니 나란히(하나라도 잘못되면 멈춤)
pair() { "$PY" $1 airman $2 & local a=$!; "$PY" $1 para $2 & local b=$!; wait $a; wait $b; }
for s in pose cut wear people pictures game; do
	[ "$s" = "$from" ] && on=1; [ -n "$on" ] || continue; echo "== $s"
	case $s in
	pose) "$PY" look.py ;;
	cut) rm -f "$W"/*_flat.npz "$W"/*_torso.npz "$W"/*_boot.*.npz; pair "clothes.py cut" ;;      # (펼친 자리와 조끼의 바탕은 재단에서 나온 것이라 함께 버림)
	wear) pair "clothes.py wear" ;;
	people) pair troop.py; "$PY" camo.py "$W" ;;
	pictures) "$PY" pictures.py "$A" ;;
	game) "$GODOT" --headless --path "$R/godot" -s ../tools/troops/trooppack.gd -- "$W/airman/airman.bin" "$W/para/para.bin"
		GODOT="$GODOT" "$R/tools/pack_res.sh" "$A"/*.res; "$GODOT" --headless --path "$R/godot" --import ;;       # (pack_res: 메시 파일을 내용은 그대로 두고 더 작게)
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from"; exit 1; }
