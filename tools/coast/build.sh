#!/bin/bash
# 밤의 해안 진지(최종장2)를 처음부터 게임 파일까지 한 번에: 자료 받기 -> 그림 -> 짓고 빛 굽기 -> godot/art/coast -> 소리와 음악
#   PY=<파이썬> GODOT=<고도> ./tools/coast/build.sh [어디부터: get pictures coast game sound]
#   ROUGH=1 은 빛을 거칠게 굽습니다(모양을 볼 때; 내놓을 것은 이것 없이). 받은 자료와 중간 결과는 COAST_WORK(기본 build/coast)에
#   목소리는 여기서 만들지 않습니다: voice.py의 첫머리(말하기 모델이 따로 있어야 함)
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; from="${1:-get}"; on=
W="$(realpath -m "${COAST_WORK:-$R/build/coast}")"; F="$(realpath -m "${FIELD_WORK:-$R/build/field}")"; A="$R/godot/art/coast"; D="$W/dl"; O="$W/out"; mkdir -p "$D" "$W/work" "$O" "$A" "$F/dl" "$F/work" "$F/out"
for s in get pictures coast game sound; do
	[ "$s" = "$from" ] && on=1; [ -n "$on" ] || continue; echo "== $s"
	case $s in
	get) "$PY" get.py "$D"; "$PY" ../field/get.py "$F/dl" ;;      # (소나무는 걸어 다니는 기지의 것을 씀)
	pictures) "$PY" surfaces.py "$D" "$O"; "$PY" signs.py "$O"; "$PY" props.py "$D" "$W/work" "$O"
		"$PY" ../field/plants.py "$F/dl" "$F/work" "$F/out"; cp "$F/work/plants.npz" "$W/work/"; cp "$F/out/plants.webp" "$O/" ;;
	coast) "$PY" build.py "$W/work" "$O" ${ROUGH:+--rough} ;;
	game) cp "$O"/*.webp "$A"/; "$GODOT" --headless --path "$R/godot" -s ../tools/coast/pack.gd -- "$O/"
		GODOT="$GODOT" "$R/tools/pack_res.sh" "$A"/*.res; "$GODOT" --headless --path "$R/godot" --import ;;       # (pack_res: 메시 파일을 내용은 그대로 두고 더 작게)
	sound) "$PY" sound.py; "$PY" music.py; "$GODOT" --headless --path "$R/godot" --import ;;
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from"; exit 1; }
