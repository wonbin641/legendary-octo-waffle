#!/bin/bash
# 코뿔소를 사진에서 게임 파일까지 한 번에 (3분 반쯤): 가림판 -> 덩어리 -> 반쪽 -> 뼈의 몫 -> 가벼운 모델 -> 펼치기 -> 칸 -> 사진 -> 섞기 -> 결 -> 세 메시 -> godot/art/rhino
#   PY=<파이썬> GODOT=<고도> ./tools/rhino/build.sh [어디부터: masks body half weights low uv texel bake blend maps final game]
#   사진 다섯 장은 RHINO_PHOTOS(기본 build/rhino/photos)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="${RHINO_WORK:-$R/build/rhino}"; W="$(realpath -m "$W")"; export RHINO_WORK="$W"; from="${1:-masks}"; on=
for t in masks body half weights low uv texel bake blend maps final game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		body) "$PY" body.py .004; cp "$W/w/draft.npz" "$W/w/hi.npz";;   # (4 mm 격자)
		game) "$PY" pictures.py "$R/godot/art/rhino"; "$GODOT" --headless --path "$R/godot" -s ../tools/rhino/pack.gd -- "$W/w/rhino.bin"; "$GODOT" --headless --path "$R/godot" --import;;
		*) "$PY" "$t.py";;
	esac
done
echo "== 끝 $(date +%T)"
