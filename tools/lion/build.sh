#!/bin/bash
# the lion of stage 3, 3-1 and 3-2 made anew: tools/lion/build.sh [from which step] (README.md; the owner's five photos in build/lion/photos)
set -e; cd "$(dirname "$0")"; ROOT=$(cd ../..; pwd); export LION_WORK=${LION_WORK:-$ROOT/build/lion}; P=${PYTHON:-$LION_WORK/venv/bin/python}
STEPS="body half weights low unfold texel bake mane final game"; FROM=${1:-body}; on=0
for s in $STEPS; do
  [ "$s" = "$FROM" ] && on=1; [ $on = 1 ] || continue; echo "== $s"; t=$(date +%s)
  case $s in
    body) $P body.py .0024 hi;;
    texel) $P texel.py 2048;;
    mane) $P manehull.py; $P mane.py pics;;
    game) [ -f game.py ] && $P game.py;;
    *) [ -f $s.py ] && $P $s.py;;
  esac
  echo "   $(( $(date +%s) - t )) s"
done
