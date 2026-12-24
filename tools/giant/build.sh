#!/bin/bash
# 전격의 거인을 그림 네 장에서 게임 파일까지 한 번에 -> godot/art/giant, scripts/giant/giant_bones.gd
#   PY=<파이썬> GODOT=<고도> ./tools/giant/build.sh [어디부터: fit read carve paint head flex game]
#   주인의 그림은 GIANT_REF(기본 build/giant/ref)에, MakeHuman의 CC0 자료는 GIANT_MH(기본 build/giant/mh)에, 결을 읽는 신경망은 GIANT_E2E에. 자세한 것은 README.md
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="${GIANT_WORK:-$R/build/giant}"; W="$(realpath -m "$W")"; export GIANT_WORK="$W" GIANT_E2E="${GIANT_E2E:-$W/e2e}"; from="${1:-fit}"; on=
for t in fit read carve paint head flex game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		fit) "$PY" mask.py; "$PY" pick0.py; "$PY" fit.py; "$PY" skin.py; "$PY" align.py;;
		read) "$PY" nrm.py;;
		carve) "$PY" uvs.py; "$PY" comp.py; "$PY" tidy.py; OMP_NUM_THREADS=1 "$PY" carve.py 2; "$PY" cloth.py;;
		paint) "$PY" bake.py; "$PY" tex.py;;
		head) "$PY" head.py;;
		flex) "$PY" flex.py web; OMP_NUM_THREADS=1 "$PY" flex.py poses; "$PY" flex.py fit;;
		game) "$PY" pore.py; "$PY" puff.py; "$PY" sky.py; "$PY" game.py; mkdir -p "$R/godot/art/giant"; cp "$W"/w/giant_*.webp "$R/godot/art/giant/"; cp "$W/w/giantbones.gd" "$R/godot/scripts/giant/giant_bones.gd"
			"$GODOT" --headless --path "$R/godot" -s ../tools/giant/pack.gd -- "$W/w/giant.bin" < /dev/null
			"$GODOT" --headless --path "$R/godot" -s ../tools/giant/round.gd < /dev/null; GODOT="$GODOT" "$R/tools/pack_res.sh" "$R"/godot/art/giant/*.res; "$GODOT" --headless --path "$R/godot" --import < /dev/null;;
	esac
done
echo "== 끝 $(date +%T)"
