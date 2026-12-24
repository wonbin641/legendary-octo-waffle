#!/bin/bash
# 최종장의 모형 발칸을 처음부터 게임 파일까지 한 번에 (4분쯤): 조각 -> 펼치기 -> 그늘 굽기 -> 때 칠하기 -> 묶기 -> 그림 -> godot/art/vulcan
#   PY=<파이썬> GODOT=<고도> ./tools/vulcan/build.sh [어디부터: mesh uv bake paint pack pictures game]
#   중간 결과는 VULCAN_WORK(기본 build/vulcan)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${VULCAN_WORK:-$R/build/vulcan}")"; A="$R/godot/art/vulcan"; mkdir -p "$W" "$A"; from="${1:-mesh}"; on=; steps=()
for t in mesh uv bake paint pack; do [ "$t" = "$from" ] && on=1; [ -n "$on" ] && steps+=("$t"); done
[ ${#steps[@]} -gt 0 ] && "$PY" build.py "$W" "${steps[@]}"
if [ "$from" != game ]; then for k in mask grain label ground; do "$PY" pictures.py "$W" "$A" $k & p+=($!); done; for q in "${p[@]}"; do wait $q; done; fi
"$GODOT" --headless --path "$R/godot" -s ../tools/vulcan/pack.gd -- "$W/vulcan.bin"
"$GODOT" --headless --path "$R/godot" --import
