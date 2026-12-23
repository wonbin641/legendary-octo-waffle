#!/bin/bash
# 할아버지를 그림에서 게임 파일까지 한 번에 (2분쯤): 옷 입히기(천 시뮬레이션) -> 몸·옷·소품 조립 -> 칠하기와 가벼운 모델 셋 -> godot/art/elder, scripts/elderbones.gd
#   PY=<파이썬> GODOT=<고도> ./tools/elder/build.sh [어디부터: drape build paint game]
#   주인의 그림 세 장은 ELDER_PHOTOS(기본 build/elder/photos)에, MakeHuman의 CC0 자료는 ELDER_MH(기본 build/elder/mh)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="${ELDER_WORK:-$R/build/elder}"; W="$(realpath -m "$W")"; export ELDER_WORK="$W"; from="${1:-drape}"; on=
for t in drape build paint game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		drape) "$PY" drape.py 3 26;;   # (천의 칸을 셋으로 나눠 26칸 동안)
		paint) "$PY" bake.py & b=$!; "$PY" lods.py; wait $b;;
		game) mkdir -p "$R/godot/art/elder"; "$PY" pictures.py "$R/godot/art/elder"; cp "$W/w/elderbones.gd" "$R/godot/scripts/elderbones.gd"
			"$GODOT" --headless --path "$R/godot" -s ../tools/elder/pack.gd -- "$W/w/elder.bin"; "$GODOT" --headless --path "$R/godot" --import;;
		*) "$PY" "$t.py";;
	esac
done
echo "== 끝 $(date +%T)"
