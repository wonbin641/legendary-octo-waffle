#!/bin/bash
# 최종장의 비호 복합을 처음부터 게임 파일까지 한 번에 (5분쯤): 조각 -> 펼치기 -> 그늘 굽기 -> 지붕 그늘 -> 때 칠하기 -> 궤도 마디 -> 묶기 -> 그림 -> godot/art/biho -> 낮음의 가벼운 짝
#   PY=<파이썬> GODOT=<고도> ./tools/biho/build.sh [어디부터: mesh uv bake roof paint link pack pictures game light]
#   중간 결과는 BIHO_WORK(기본 build/biho)에. 위장 무늬는 camo.py에 손으로 그린 자리로 들어 있어 주인의 그림이 없어도 똑같이 만들어짐. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; export GODOT="${GODOT:-godot}"; W="$(realpath -m "${BIHO_WORK:-$R/build/biho}")"; A="$R/godot/art/biho"; mkdir -p "$W" "$A"; from="${1:-mesh}"; on=; steps=()
for t in mesh uv bake roof paint link pack; do [ "$t" = "$from" ] && on=1; [ -n "$on" ] && steps+=("$t"); done
[ ${#steps[@]} -gt 0 ] && "$PY" build.py "$W" "${steps[@]}"
if [ "$from" != game ] && [ "$from" != light ]; then for k in mask camo mark ground wear; do "$PY" pictures.py "$W" "$A" $k & p+=($!); done; for q in "${p[@]}"; do wait $q; done; fi
cd "$R"
[ "$from" != light ] && "$GODOT" --headless --path godot -s ../tools/biho/pack.gd -- "$W/biho.bin"
"$GODOT" --headless --path godot --import
"$GODOT" --headless --path godot -s ../tools/light_mesh.gd -- art/biho/biho=2 art/biho/biho_link=2
"$PY" tools/half_pictures.py godot/art/biho/biho_{mask,camo,mark,wear}.webp
./tools/pack_res.sh godot/art/biho/{biho,biho_low,biho_link,biho_link_low,biho_shade,biho_shade_low}.res
"$GODOT" --headless --path godot --import
