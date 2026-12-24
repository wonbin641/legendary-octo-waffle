#!/bin/bash
# 최종장의 모델·그림·소리·음악을 웹판이 따로 받는 묶음(final.pck)으로 만듭니다((다음 버전)). build_godot.sh가 부릅니다.
#   GODOT=godot ./tools/final_pack.sh build/godot-web/final.pck
# 무엇이 들어가는지는 godot/export_presets.cfg의 "Web" 설정에서 빼는 것(exclude_filter)이 정합니다. 게임은 이 파일을 최종장을
# 처음 시작할 때 받습니다(godot/scripts/final/finalpack.gd). Windows판에는 게임 안에 들어 있어 필요 없습니다.
set -e; R="$(cd "$(dirname "$0")/.." && pwd)"; G="${GODOT:-godot}"; O="$(realpath -m "$1")"; mkdir -p "$(dirname "$O")"; rm -f "$O"
"$G" --headless --path "$R/godot" -s "$R/tools/final_pack.gd" -- "$O" | grep -v "^Godot Engine\|^$" || true
[ -s "$O" ] || { echo "no final pack made"; exit 1; }
[ "$(wc -c < "$O")" -lt 104857600 ] || { echo "the final pack is over the 100 MiB GitHub takes in one file"; exit 1; }
