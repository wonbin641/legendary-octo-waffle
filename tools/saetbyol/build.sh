#!/bin/bash
# 최종장의 드론 둘(샛별-4, 샛별-9)을 처음부터 게임 파일까지 한 번에: 조각 -> 펼치기 -> 그늘 굽기 -> 때 칠하기 -> 묶기 -> 그림 -> godot/art/saetbyol
#   PY=<파이썬> GODOT=<고도> ./tools/saetbyol/build.sh [어디부터: mesh uv bake paint pack pictures game] [s4 또는 s9: 안 적으면 둘 다]
#   중간 결과는 SAETBYOL_WORK(기본 build/saetbyol)/s4, s9에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${SAETBYOL_WORK:-$R/build/saetbyol}")"; A="$R/godot/art/saetbyol"; from="${1:-mesh}"; kinds="${2:-s4 s9}"; on=; steps=(); bins=()
for t in mesh uv bake paint pack; do [ "$t" = "$from" ] && on=1; [ -n "$on" ] && steps+=("$t"); done
for k in $kinds; do
	export SAETBYOL=$k; mkdir -p "$W/$k" "$A"; bins+=("$W/$k/$k.bin")
	[ ${#steps[@]} -gt 0 ] && "$PY" build.py "$W/$k" "${steps[@]}"
	if [ "$from" != game ]; then "$PY" pictures.py "$W/$k" "$A"; fi
done
"$GODOT" --headless --path "$R/godot" -s ../tools/saetbyol/pack.gd -- "${bins[@]}"
GODOT="$GODOT" "$R/tools/pack_res.sh" "$A"/*.res          # (메시 파일을 내용은 그대로 두고 더 작게)
"$GODOT" --headless --path "$R/godot" --import
