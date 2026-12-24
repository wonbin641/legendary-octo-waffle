#!/bin/bash
# 최종장의 AN-2를 처음부터 게임 파일까지 한 번에 (5분쯤): 조각 -> 펼치기 -> 그늘 굽기 -> 때 칠하기 -> 묶기 -> 그림 -> godot/art/an2
#   PY=<파이썬> GODOT=<고도> ./tools/an2/build.sh [어디부터: mesh uv bake paint pack pictures game]
#   중간 결과는 AN2_WORK(기본 build/an2)에. 위장 무늬(camo.png)는 주인의 그림에서 뽑아 둔 것을 그대로 씀. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${AN2_WORK:-$R/build/an2}")"; A="$R/godot/art/an2"; mkdir -p "$W" "$A"; from="${1:-mesh}"; on=; steps=()
for t in mesh uv bake paint pack; do [ "$t" = "$from" ] && on=1; [ -n "$on" ] && steps+=("$t"); done
[ ${#steps[@]} -gt 0 ] && "$PY" build.py "$W" "${steps[@]}"
if [ "$from" != game ]; then for k in mask camo lines index mark; do "$PY" pictures.py "$W" "$A" $k & p+=($!); done; for q in "${p[@]}"; do wait $q; done; fi
"$GODOT" --headless --path "$R/godot" -s ../tools/an2/pack.gd -- "$W/an2.bin"
"$GODOT" --headless --path "$R/godot" --import
