#!/bin/bash
# 1-2의 광선검 조직원을 그림에서 게임 파일까지 한 번에: 옷 입히기(천 시뮬레이션) -> 소매가 팔을 따라 접히는 법 배우기 -> 몸·옷 조립 -> 칠하기와 가벼운 모델 넷 -> 몸짓 -> godot/art/saber, scripts/saberbones.gd
#   PY=<파이썬> GODOT=<고도> ./tools/saber/build.sh [어디부터: drape learn build paint moves game]
#   주인의 그림 세 장은 SABER_PHOTOS(기본 build/saber/photos)에, 나머지 자료의 자리는 SABER_MH, SABER_MHX, SABER_MOCAP. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="${SABER_WORK:-$R/build/saber}"; W="$(realpath -m "$W")"; export SABER_WORK="$W"; from="${1:-drape}"; on=
for t in drape learn build paint moves game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		drape) "$PY" drape.py 3; rm -f "$W/w/coat_weights.npy" "$W"/w/fall_*;;
		learn) for m in saber saber2; do [ -f "$W/w/pose_$m.json" ] || "$GODOT" --headless --path "$R/godot" ../tools/saber/poses.tscn -- "$W/w" $m; done   # (게임에서 뽑은 그의 자세들. 몸짓을 크게 고쳤으면 이 두 파일을 지우고 다시)
			"$PY" learn.py rest; a=($("$PY" learn.py list)); p=()   # (자세마다 옷을 떨어뜨려 봄: 셋씩 나란히)
			for i in 0 1 2; do l=(); for ((j = i; j < ${#a[@]}; j += 3)); do l+=("${a[j]}"); done; "$PY" learn.py fall "${l[@]}" & p+=($!); done
			for q in "${p[@]}"; do wait "$q"; done; "$PY" learn.py solve;;
		paint) "$PY" bake.py & b=$!; "$PY" lods.py; wait $b;;
		game) mkdir -p "$R/godot/art/saber"; "$PY" pictures.py "$R/godot/art/saber"; cp "$W/w/saberbones.gd" "$R/godot/scripts/saberbones.gd"
			"$GODOT" --headless --path "$R/godot" -s ../tools/saber/pack.gd -- "$W/w"; "$GODOT" --headless --path "$R/godot" --import;;
		*) "$PY" "$t.py";;
	esac
done
echo "== 끝 $(date +%T)"
