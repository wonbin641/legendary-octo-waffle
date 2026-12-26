#!/bin/bash
# 스테이지 4의 우주선을 숫자에서 게임 파일까지 한 번에: 재질 그림 -> 부품 짓고 빛 굽기(복도, 작은 방들, 운전실, 메인홀) -> 메시 69벌과 빛 그림 -> godot/art/ship
#   PY=<파이썬> GODOT=<고도> ./tools/ship/build.sh [어디부터: mats kit rooms bridge hall game]
#   FAST=1 이면 빛을 거칠게(1분쯤; 모양을 볼 때만). 중간 파일은 SHIP_WORK(기본 build/ship)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${SHIP_WORK:-$R/build/ship}")"; mkdir -p "$W" "$R/godot/art/ship"; from="${1:-mats}"; on=
export PYTHONDONTWRITEBYTECODE=1 NUMBA_CACHE_DIR="$W/numba" SHIP_WORK="$W" SHIP_BAKE="$W/bake"
# 잡티를 지우는 Open Image Denoise는 블렌더(bpy)에 든 것을 씀
OIDN_DIR="${OIDN_DIR:-$("$PY" -c 'import importlib.util as u, os; print(os.path.join(list(u.find_spec("bpy").submodule_search_locations)[0], "lib"))')}"; export OIDN_DIR LD_LIBRARY_PATH="$OIDN_DIR${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
[ "$SHIP_BAKE" -nt bake.cpp ] || g++ -O3 -march=native -fopenmp bake.cpp -o "$SHIP_BAKE" -lembree4
for t in mats kit rooms bridge hall game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		mats) "$PY" paint.py "$R/godot/art/ship/mats.webp";;
		game) "$GODOT" --headless --path "$R/godot" -s ../tools/ship/pack.gd -- "$W"; GODOT="$GODOT" "$R/tools/pack_res.sh" "$R"/godot/art/ship/*.res; "$GODOT" --headless --path "$R/godot" --import;;
		*) "$PY" build.py "$W" "$t" ${FAST:+fast};;
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from (mats kit rooms bridge hall game)"; exit 1; }
echo "== 끝 $(date +%T)"
