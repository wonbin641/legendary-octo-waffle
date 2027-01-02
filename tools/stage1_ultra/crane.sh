#!/bin/bash
# 스테이지 1의 무너져 가는 크레인 네 대를 다시 만든다(1.121.0, C-ㅁ-15): 모양은 crane_wreck.py, Godot의 메시로는 crane_pack.gd, 마지막에 더 작게 묶는다.
#   PY=<numpy, scipy, embreex, meshoptimizer가 있는 python> GODOT=godot ./tools/stage1_ultra/crane.sh [a b c d 가운데 만들 것]
# 그림도 자료도 필요 없고, 1분이 안 걸린다. 다시 만들어도 늘 같은 모양이 나온다(저마다의 씨앗).
set -e; R="$(cd "$(dirname "$0")/../.." && pwd)"; GODOT="${GODOT:-godot}"; PY="${PY:-python3}"; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT; W="${*:-a b c d}"; W="${W// /}"
"$PY" "$R/tools/stage1_ultra/crane_wreck.py" "$T" "$W"
"$GODOT" --headless --path "$R/godot" -s "$R/tools/stage1_ultra/crane_pack.gd" -- "$T" "$W" | grep -v "^Godot Engine\|^$"
F=(); for ((i = 0; i < ${#W}; i++)); do F+=("$R/godot/art/stage1/crane_${W:i:1}.res"); done; GODOT="$GODOT" "$R/tools/pack_res.sh" "${F[@]}"
