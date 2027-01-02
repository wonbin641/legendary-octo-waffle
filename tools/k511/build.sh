#!/bin/bash
# 최종장3의 두돈반(K511)을 처음부터 게임 파일까지 한 번에: 조각 -> 펼치기 -> 그늘 굽기 -> 땅의 그늘 -> 때 -> 묶기 -> 그림 -> godot/art/k511 -> 낮음의 가벼운 짝
#   PY=<파이썬> GODOT=<고도> ./tools/k511/build.sh [어디부터: mesh uv bake ground paint pack pictures game light]
#   중간 결과는 K511_WORK(기본 build/k511)에. 위장 무늬는 camo.png에 들어 있어 주인의 그림이 없어도 똑같이 만들어짐. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; export GODOT="${GODOT:-godot}"; W="$(realpath -m "${K511_WORK:-$R/build/k511}")"; A="$R/godot/art/k511"; mkdir -p "$W" "$A"; from="${1:-mesh}"; on=; steps=()
for t in mesh uv bake ground paint pack; do [ "$t" = "$from" ] && on=1; [ -n "$on" ] && steps+=("$t"); done
[ ${#steps[@]} -gt 0 ] && "$PY" build.py "$W" "${steps[@]}"
if [ "$from" != game ] && [ "$from" != light ]; then for k in mask camo mark ground; do "$PY" pictures.py "$W" "$A" $k & p+=($!); done; for q in "${p[@]}"; do wait $q; done; fi
cd "$R"
[ "$from" != light ] && "$GODOT" --headless --path godot -s ../tools/car/pack.gd -- "$W/car.bin" k511
"$GODOT" --headless --path godot --import
"$GODOT" --headless --path godot -s ../tools/light_mesh.gd -- art/k511/k511=2
"$PY" tools/half_pictures.py godot/art/k511/k511_{mask,camo,mark}.webp
./tools/pack_res.sh godot/art/k511/{k511,k511_low,k511_shade,k511_shade_low}.res
"$GODOT" --headless --path godot --import
