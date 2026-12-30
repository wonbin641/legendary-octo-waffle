#!/bin/bash
# the gorilla of stage 3, 3-1 and 3-2 made anew: tools/gorilla/build.sh [from which step] (README.md; the owner's five photos in build/gorilla/photos)
set -e; cd "$(dirname "$0")"; ROOT=$(cd ../..; pwd); export GORILLA_WORK=${GORILLA_WORK:-$ROOT/build/gorilla}; P=${PYTHON:-$GORILLA_WORK/venv/bin/python}
STEPS="cut body half weights low unfold texel bake final hair game"; FROM=${1:-cut}; on=0
for s in $STEPS; do
  [ "$s" = "$FROM" ] && on=1; [ $on = 1 ] || continue; echo "== $s"; t=$(date +%s)
  case $s in
    body) $P body.py .0026 hi;;
    game) $P game.py; (cd "$ROOT"; $P tools/half_pictures.py godot/art/gorilla/gorilla_{coat,bump}.webp);;   # (and the half-size pair for the lowest quality and the phone)
    *) $P $s.py;;
  esac
  echo "   $(( $(date +%s) - t )) s"
done
[ $on = 1 ] || { echo "no such step: $FROM ($STEPS)"; exit 1; }
