#!/bin/bash
# 격투 순찰 로봇을 잰 치수에서 게임 파일까지 한 번에: 부품 짓기 -> 줄이고 펼치기 -> 그림 -> 메시 다섯 벌 -> godot/art/patrol
#   PY=<파이썬> GODOT=<고도> ./tools/patrol/build.sh [어디부터: model unwrap paint pack game]
#   중간 파일은 PATROL_WORK(기본 build/patrol)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${PATROL_WORK:-$R/build/patrol}")"; mkdir -p "$W/raw"; from="${1:-model}"; on=
export PYTHONDONTWRITEBYTECODE=1 NUMBA_CACHE_DIR="$W/numba"
for t in model unwrap paint pack game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		game) "$GODOT" --headless --path "$R/godot" -s ../tools/patrol/pack.gd -- "$W/patrol.bin"; "$PY" pictures.py "$W" "$R/godot/art/patrol"; "$GODOT" --headless --path "$R/godot" --import;;
		*) "$PY" "$t.py" "$W";;
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from (model unwrap paint pack game)"; exit 1; }
echo "== 끝 $(date +%T)"
