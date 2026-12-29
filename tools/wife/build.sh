#!/bin/bash
# the giant's wife, step by step: ./build.sh see|fit|head|suit|flesh|films|pack|guide (README.md says what each needs; everything it makes lies outside the repository but the last two steps' files)
set -e; cd "$(dirname "$0")"; HERE=$PWD; ROOT=$(cd ../.. && pwd); export WIFE_WORK=${WIFE_WORK:-$ROOT/build/wife}; GODOT=${GODOT:-godot}; GAME=${WIFE_GAME:-$ROOT/godot}
PY=${PY:-$ROOT/build/wife/venv/bin/python}; FIND=${FIND:-$ROOT/build/wife/finders/bin/python}; W=$WIFE_WORK/w; mkdir -p "$W" "$WIFE_WORK/out"
case "$1" in
see)   $FIND mpstill.py; $FIND matte.py; $PY labels.py; $PY bigger.py abcdefg; $PY lean.py ;;
fit)   # rounds of these, looked at over the pictures in between (README.md, 맞추기); facefit.py's result goes on as head2_b.npz and head_pose_b.npz
       $PY fit.py 0 8; $PY skin.py; $PY faceview.py; $FIND facefind.py "$W/fv.npy" "$W/fv_marks.npy" "$WIFE_WORK/models/face_landmarker.task"; $PY facemarks.py; $PY face.py; $PY facefit.py
       cp "$W/head2.npz" "$W/head2_b.npz"; cp "$W/head_pose.npz" "$W/head_pose_b.npz"; $PY prep.py; $PY relief.py; $PY grown.py; $PY hands.py ;;
head)  $PY grown.py; $PY whole.py; $PY locks.py; $PY lidfit.py "$ROOT/godot/scripts/giant/wife_art.gd"; $PY colour.py; $PY blend.py; $PY crease.py; $PY paint.py new; $PY bodycol.py; $PY eye.py ;;
suit)  $PY hem.py; $PY suit.py; $PY seams.py; $PY sew.py; cp "$W/sewn.npz" "$W/sewn0.npz"; $PY drape.py; $PY shoe.py; $PY trim.py ;;
flesh) $PY flesh_in.py; (cd flesh && $PY flesh.py web && $PY flesh.py poses && $PY flesh.py fit && $PY flexed.py) ;;
films) $FIND mpvid.py v1; $FIND mpvid.py v3; $PY smiles.py; $PY calib.py; $PY headpose.py; $PY hems.py; $PY mocap.py; $PY takes.py v1 v3; $PY takes.py pack
       (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); $PY swing.py v1 v3; $PY takes.py pack   # (the game works her poses out, her tail of hair is fitted to the films over them, and goes into the takes)
       (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); [ "$GAME" -ef "$ROOT/godot" ] || cp "$GAME/art/wife/wife_takes.res" "$ROOT/godot/art/wife/"; GODOT=$GODOT "$ROOT/tools/pack_res.sh" "$ROOT/godot/art/wife/wife_takes.res" ;;
pack)  $PY pack.py; $PY pics.py "$W/pics"; cp "$W"/pics/*.webp "$ROOT/godot/art/wife/"; cp "$W/wifebones.gd" "$ROOT/godot/scripts/giant/wife_bones.gd"; (cd "$GAME" && $GODOT --headless --path . -s "$HERE/pack.gd" -- "$W" < /dev/null)
       for n in 0 1 2 s shifts shifts_s locks locks_s; do [ "$GAME" -ef "$ROOT/godot" ] || cp "$GAME/art/wife/wife_$n.res" "$ROOT/godot/art/wife/"; GODOT=$GODOT "$ROOT/tools/pack_res.sh" "$ROOT/godot/art/wife/wife_$n.res"; done ;;
guide) xvfb-run -a -s "-screen 0 1024x1024x24" $GODOT --rendering-driver vulkan --resolution 1024x1024 --path "$GAME" res://tests/wife_face.tscn -- "out=$WIFE_WORK/out/face" < /dev/null; $PY guideface.py "$WIFE_WORK/out/face" ;;
*)     echo "see|fit|head|suit|flesh|films|pack|guide (README.md)"; exit 1 ;;
esac
