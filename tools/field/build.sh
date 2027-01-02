#!/bin/bash
# 걸어 다니는 강릉 공군 기지(보관한 맵)를 처음부터 게임 파일까지 한 번에: 자료 받기 -> 그림 -> 짓고 빛 굽기 -> godot/art/field
#   PY=<파이썬> GODOT=<고도> ./tools/field/build.sh [어디부터: get pictures base game]
#   ROUGH=1 은 빛을 거칠게 굽습니다(모양을 볼 때; 내놓을 것은 이것 없이). 받은 자료와 중간 결과는 FIELD_WORK(기본 build/field)에
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; from="${1:-get}"; on=
W="$(realpath -m "${FIELD_WORK:-$R/build/field}")"; A="$R/godot/art/field"; D="$W/dl"; O="$W/out"; mkdir -p "$D" "$W/work" "$O" "$A"
for s in get pictures base game; do
	[ "$s" = "$from" ] && on=1; [ -n "$on" ] || continue; echo "== $s"
	case $s in
	get) "$PY" get.py "$D" ;;
	pictures) "$PY" surfaces.py "$D" "$O"; "$PY" signs.py "$O"; "$PY" props.py "$D" "$W/work" "$O"; "$PY" plants.py "$D" "$W/work" "$O" ;;
	base) "$PY" build.py "$W/work" "$O" ${ROUGH:+--rough} ;;
	game) cp "$O"/*.webp "$A"/; "$GODOT" --headless --path "$R/godot" -s ../tools/field/pack.gd -- "$O/field.bin"
		GODOT="$GODOT" "$R/tools/pack_res.sh" "$A"/*.res; "$GODOT" --headless --path "$R/godot" --import ;;       # (pack_res: 메시 파일을 내용은 그대로 두고 더 작게)
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from"; exit 1; }
