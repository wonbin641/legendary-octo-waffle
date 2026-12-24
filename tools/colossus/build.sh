#!/bin/bash
# 시체 거인을 뼈대에서 게임 파일까지 한 번에 (6분쯤): 몸 -> 붙은 좀비 심기 -> 힘줄 -> 조각 -> 게임용 피부 -> 펼치기 -> 굽기 -> 칠 -> 머리와 팔 -> 꾸리기
#   PY=<파이썬> GODOT=<고도> ./tools/colossus/build.sh [어디부터: form grow sinew sculpt low unfold fine texels paint pieces pack game] [어디까지]
#   MakeHuman의 CC0 자료는 COLOSSUS_MH(기본 build/colossus/mh)에. 주인의 그림은 보고 재기만 했고 만드는 데는 쓰지 않아요. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-$R/build/colossus/venv311/bin/python}"; GODOT="${GODOT:-godot}"; W="$(realpath -m "${COLOSSUS_WORK:-$R/build/colossus}")"; export COLOSSUS_WORK="$W"; from="${1:-form}"; to="${2:-game}"; on=
for t in form grow sinew sculpt low unfold fine texels paint pieces pack game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		sculpt) "$PY" sculpt.py .012 -;;
		low) "$PY" low.py -;;
		fine) "$PY" bake.py fine;;
		texels) "$PY" bake.py texels 4096;;
		pack) "$PY" -W ignore pack.py;;
		game) "$PY" pictures.py; cp "$W/w/colossusbones.gd" "$R/godot/scripts/colossusbones.gd"; mkdir -p "$R/godot/art/colossus"
			"$GODOT" --headless --path "$R/godot" -s ../tools/colossus/pack.gd -- "$W/w";;
		*) "$PY" "$t.py";;
	esac
	[ "$t" = "$to" ] && break
done
echo "== 끝 $(date +%T)"
