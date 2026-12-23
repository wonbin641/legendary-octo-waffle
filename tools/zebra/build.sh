#!/bin/bash
# 얼룩말의 메시와 그림을 영상에서부터 다시 만든다(1.99.0). 영상 둘은 이 판의 주인의 것이라 저장소에 없다: ZEBRA_FILMS(기본 build/zebra/films)에
# walk.mp4(타고 걷는 것), graze.mp4(풀 뜯는 것). 쓰는 법과 필요한 꾸러미는 README.md.
#   PY=파이썬 GODOT=godot ./tools/zebra/build.sh [어디부터: still body half coat2d coat3d weights low unfold paint final tack game]
set -e; cd "$(dirname "$0")"; R="$(cd ../.. && pwd)"; PY="${PY:-python3}"; GODOT="${GODOT:-godot}"; W="${ZEBRA_WORK:-$R/build/zebra}"; W="$(realpath -m "$W")"; export ZEBRA_WORK="$W"; from="${1:-still}"; on=
for t in still body half coat2d coat3d weights low unfold paint final tack game; do
	[ "$t" = "$from" ] && on=1; [ -n "$on" ] || continue
	echo "== $t $(date +%T)"
	case $t in
		still) "$PY" still.py walk 0; "$PY" still.py graze 100;;   # (줄무늬를 읽을 두 장면)
		body) "$PY" body.py .0032 hi;;   # (3.2 mm 격자)
		game) A="${ZEBRA_ART:-$R/godot/art/zebra}"; "$PY" paint.py "$A"; [ -n "$ZEBRA_ART" ] && continue
			for n in zebra tack; do "$GODOT" --headless --path "$R/godot" -s ../tools/rhino/pack.gd -- "$W/w/$n.bin" "res://art/zebra/$n"; done; "$GODOT" --headless --path "$R/godot" --import;;
		*) "$PY" "$t.py";;
	esac
done
[ -n "$on" ] || { echo "그런 단계는 없습니다: $from"; exit 1; }
echo "== 끝 $(date +%T)"
