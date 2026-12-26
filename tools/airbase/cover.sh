#!/bin/bash
# 최종장1의 방수포를 다시 만들기 ((다음 버전), 40초쯤): PY=<파이썬> GODOT=<godot> tools/airbase/cover.sh  (발칸의 모양을 바꾸면 돌립니다)
set -e
cd "$(dirname "$0")/../.."; W=build/airbase; mkdir -p $W; G=${GODOT:-godot}; PY=${PY:-python3}
$G --headless --path godot -s ../tools/airbase/cover.gd -- dump "$PWD/$W/gun.bin"
$PY tools/airbase/cover.py $W/gun.bin $W/cover.bin "$@"
$G --headless --path godot -s ../tools/airbase/cover.gd -- pack "$PWD/$W/cover.bin"
GODOT=$G ./tools/pack_res.sh godot/art/airbase/cover.res   # (내용은 그대로 두고 더 작게)
