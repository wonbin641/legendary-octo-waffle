#!/bin/bash
# 웹판이 따로 받는 묶음들을 만듭니다: 최종장의 final.pck(1.110.0), 스테이지 8과 8-1의 korea.pck, 2-2의 거인 giant.pck(1.117.0).
# build_godot.sh가 부릅니다(웹판은 1.119.0이 마지막이라 이제 쓰지 않습니다, C-41).
#   GODOT=godot ./tools/stage_packs.sh build/godot-web
# 무엇이 어느 묶음에 들어가는지는 godot/scripts/packlist.gd의 표가 정합니다(godot/export_presets.cfg의 "Web" 설정에서 빼는 줄과 같아야
# 함). 게임은 그 스테이지를 처음 시작할 때 받습니다(godot/scripts/stagepack.gd). Windows판과 앱에는 게임 안에 들어 있어 필요 없습니다.
set -e; R="$(cd "$(dirname "$0")/.." && pwd)"; G="${GODOT:-godot}"; mkdir -p "$1"; O="$(realpath -m "$1")"
K="$(sed -n 's/^\t"\([a-z]*\)": {"st".*/\1/p' "$R/godot/scripts/packlist.gd")"; [ -n "$K" ] || { echo "no packs in packlist.gd"; exit 1; }
for k in $K; do rm -f "$O/$k.pck"; done
"$G" --headless --path "$R/godot" -s "$R/tools/stage_packs.gd" -- "$O" | grep -v "^Godot Engine\|^$" || true
for k in $K; do
  [ -s "$O/$k.pck" ] || { echo "no $k.pck made"; exit 1; }
  [ "$(wc -c < "$O/$k.pck")" -lt 104857600 ] || { echo "$k.pck is over the 100 MiB GitHub takes in one file"; exit 1; }
done
