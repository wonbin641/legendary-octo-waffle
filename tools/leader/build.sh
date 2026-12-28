#!/bin/bash
# 김정은과 두 동상을 사진에서 게임 파일까지 한 번에: 깎고 칠하기 -> 메시 다섯과 그림 둘 -> godot/art/leader
#   PY=<파이썬> GODOT=<고도> ./tools/leader/build.sh <사진 폴더>
#   사진 폴더에는 back.png front.png side.png hback.png hside.png hfront.png. 중간 파일은 LEADER_WORK(기본 build/leader)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${LEADER_WORK:-$R/build/leader}")"; mkdir -p "$W" "$R/godot/art/leader"
[ -f "${1:?사진 폴더를 적어 주세요}/front.png" ] || { echo "사진이 없습니다: $1/front.png"; exit 1; }
"$PY" -I sculpt.py "$1" "$W"
"$GODOT" --headless --path "$R/godot" -s ../tools/leader/pack.gd -- "$W" "$R/godot/art/leader"
"$GODOT" --headless --path "$R/godot" --import
GODOT="$GODOT" "$R/tools/pack_res.sh" "$R"/godot/art/leader/*.res
