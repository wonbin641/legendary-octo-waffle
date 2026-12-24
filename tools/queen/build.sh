#!/bin/bash
# 여왕벌을 잰 치수에서 게임 파일까지 한 번에: 털 그림 -> 몸과 날개 짓고 그늘 굽기 -> 메시 열네 벌 -> godot/art/queen
#   PY=<파이썬> GODOT=<고도> ./tools/queen/build.sh [어디부터: fur pack game]
#   중간 파일은 QUEEN_WORK(기본 build/queen)에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${QUEEN_WORK:-$R/build/queen}")"; mkdir -p "$W" "$R/godot/art/queen"; from="${1:-fur}"; on=
export PYTHONDONTWRITEBYTECODE=1
for t in fur pack game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		fur) "$PY" fur.py "$R/godot/art/queen/fur.webp";;
		pack) "$PY" pack.py "$W";;
		game) "$GODOT" --headless --path "$R/godot" -s ../tools/queen/pack.gd -- "$W/queen.bin"; "$GODOT" --headless --path "$R/godot" --import;;
	esac
done
[ -n "$on" ] || { echo "모르는 단계: $from (fur pack game)"; exit 1; }
echo "== 끝 $(date +%T)"
