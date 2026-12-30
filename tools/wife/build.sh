#!/bin/bash
# the giant's wife, step by step: ./build.sh see|fit|head|suit|flesh|films|pack|steps|ear|hands|grips|laugh|guide (README.md says what each needs; everything it makes lies outside the repository but the last two steps' files)
set -e; cd "$(dirname "$0")"; HERE=$PWD; ROOT=$(cd ../.. && pwd); export WIFE_WORK=${WIFE_WORK:-$ROOT/build/wife}; GODOT=${GODOT:-godot}; GAME=${WIFE_GAME:-$ROOT/godot}
PY=${PY:-$ROOT/build/wife/venv/bin/python}; FIND=${FIND:-$ROOT/build/wife/finders/bin/python}; W=$WIFE_WORK/w; mkdir -p "$W" "$WIFE_WORK/out"
case "$1" in
see)   $FIND mpstill.py; $FIND matte.py; $PY labels.py; $PY bigger.py abcdefg; $PY lean.py ;;
fit)   # rounds of these, looked at over the pictures in between (README.md, 맞추기); facefit.py's result goes on as head2_b.npz and head_pose_b.npz
       $PY fit.py 0 8; $PY skin.py; $PY faceview.py; $FIND facefind.py "$W/fv.npy" "$W/fv_marks.npy" "$WIFE_WORK/models/face_landmarker.task"; $PY facemarks.py; $PY face.py; $PY facefit.py
       cp "$W/head2.npz" "$W/head2_b.npz"; cp "$W/head_pose.npz" "$W/head_pose_b.npz"; $PY prep.py; $PY relief.py; $PY grown.py; $PY hands.py ;;
head)  $PY grown.py; $PY whole.py; $PY locks.py; $PY lidfit.py "$ROOT/godot/scripts/giant/wife_art.gd"; $PY colour.py; $PY blend.py; $PY crease.py; $PY paint.py new; $PY bodycol.py; $PY eye.py ;;
suit)  $PY hem.py; $PY suit.py; $PY seams.py; $PY sew.py; cp "$W/sewn.npz" "$W/sewn0.npz"; $PY drape.py; $PY shoe.py; $PY trim.py; $PY bodycol.py ;;   # (the last once more: the soft shade of her bangles on her wrist)
flesh) $PY flesh_in.py; (cd flesh && $PY flesh.py web && $PY flesh.py poses && $PY flesh.py fit && $PY flexed.py) ;;
films) $FIND mpvid.py v1; $FIND mpvid.py v3; $PY smiles.py; $PY calib.py; $PY headpose.py; $PY hems.py; $PY posejson.py; $PY feet.py; $PY posejson.py; $PY balance.py; $PY mocap.py; $PY takes.py v1 v3; $PY takes.py pack
       (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); $PY headturn.py v3 v1; $PY takes.py v1 v3; $PY takes.py pack   # (which way her head is turned where no face was found: the game's own head laid on the film)
       (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); $PY swing.py v1 v3; $PY takes.py pack   # (the game works her poses out, her tail of hair is fitted to the films over them, and goes into the takes)
       (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); [ "$GAME" -ef "$ROOT/godot" ] || cp "$GAME/art/wife/wife_takes.res" "$ROOT/godot/art/wife/"; GODOT=$GODOT "$ROOT/tools/pack_res.sh" "$ROOT/godot/art/wife/wife_takes.res" ;;
pack)  $PY pack.py; $PY pics.py "$W/pics"; cp "$W"/pics/*.webp "$ROOT/godot/art/wife/"; for p in "$W"/pics/*.webp; do $PY "$ROOT/tools/half_pictures.py" "$ROOT/godot/art/wife/$(basename "$p")"; done; cp "$W/wifebones.gd" "$ROOT/godot/scripts/giant/wife_bones.gd"; (cd "$GAME" && $GODOT --headless --path . -s "$HERE/pack.gd" -- "$W" < /dev/null)
       for n in 0 1 2 s shifts shifts_s locks locks_s; do [ "$GAME" -ef "$ROOT/godot" ] || cp "$GAME/art/wife/wife_$n.res" "$ROOT/godot/art/wife/"; GODOT=$GODOT "$ROOT/tools/pack_res.sh" "$ROOT/godot/art/wife/wife_$n.res"; done ;;
steps) # (after films and pack: her feet by the table read off the films. The takes drawn through the films' lens, read with the same eyes, then both legs laid anew and her hair swung over them)
       $PY steps.py drawn v3 v1
       for v in v3 v1; do xvfb-run -a -s "-screen 0 720x1280x24" $GODOT --rendering-driver vulkan --resolution 720x1280 --path "$GAME" res://tests/wife_show.tscn -- "--out=$WIFE_WORK/out/f_B$v" --take=$v "--cams=$W/cams.json" --quick --lod=1 < /dev/null; done
       $FIND still.py v3 v1; $FIND still.py game v3 v1; $PY soles.py v3 v1; $PY steps.py habit v3 v1; $PY takes.py v1 v3; $PY takes.py pack
       (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); $PY swing.py v1 v3; $PY takes.py pack
       (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); [ "$GAME" -ef "$ROOT/godot" ] || cp "$GAME/art/wife/wife_takes.res" "$ROOT/godot/art/wife/"; GODOT=$GODOT "$ROOT/tools/pack_res.sh" "$ROOT/godot/art/wife/wife_takes.res" ;;
ear)   # (after pack: her head drawn from the side, what the hollows of her ears lack put into her face's picture, and once more for a part of it; the same for her lips, drawn from the front; then pack again)
       $PY posejson.py; for t in ear lip; do mv -f "$W/${t}_tone.npz" "$W/${t}_tone_old.npz" 2>/dev/null || true; done; face() { $PY paint.py; $PY pics.py "$W/pics"; cp "$W/pics/wife_face.webp" "$W/pics/wife_face_aux.webp" "$GAME/art/wife/"; (cd "$GAME" && $GODOT --headless --path . --import < /dev/null); }; side() { xvfb-run -a -s "-screen 0 1200x1240x24" $GODOT --rendering-driver vulkan --resolution 1200x1240 --path "$GAME" res://tests/wife_show.tscn -- "--out=$WIFE_WORK/out/s_ear" "--poses=$W/poses.json" --shots=f --head=1 --box=610,120,910,430 < /dev/null; }
       face; side; $PY earpaint.py "$WIFE_WORK/out/s_ear_00.png" 610,120,4; face; side; $PY earpaint.py "$WIFE_WORK/out/s_ear_00.png" 610,120,4 --on=.45
       face; xvfb-run -a -s "-screen 0 1500x2000x24" $GODOT --rendering-driver vulkan --resolution 1500x2000 --path "$GAME" res://tests/wife_show.tscn -- "--out=$WIFE_WORK/out/s_lip" "--poses=$W/poses.json" --shots=g --soft=3 < /dev/null; $PY lipshade.py "$WIFE_WORK/out/s_lip_00.png"; $PY paint.py ;;
hands) $PY posejson.py --bare; $FIND mphands.py; $PY handfit.py   # (after pack: her hands as the pictures have them, drawn, read with the same eyes beside theirs, and once more; films again after it if hands.py was changed)
       for r in 1 2 3; do xvfb-run -a -s "-screen 0 1500x2000x24" $GODOT --rendering-driver vulkan --resolution 1500x2000 --path "$GAME" res://tests/wife_show.tscn -- "--out=$WIFE_WORK/out/s_hp" "--poses=$W/poses.json" --shots=g,a,h,f,d,e,b,c --quick < /dev/null; $FIND mphands.py game; $PY handfit.py --again; done
       $PY -c "import pack; pack.bones()"; cp "$W/wifebones.gd" "$ROOT/godot/scripts/giant/wife_bones.gd" ;;
grips) (cd "$GAME" && $GODOT --headless --path . res://tests/wife_show.tscn -- --held=couple:0.4,sip:1.2,locked:3.6,ear:3.6 "--out=$W/grips.json" < /dev/null); $PY grips.py ;;   # (it prints the lines for giant_tale.gd: put them in by hand)
laugh) for r in 1 2 3 4; do   # (after pack: her face drawn through the films' lens and read with the same eyes, what it lacks put into the takes, and once more)
         for v in v1 v3; do xvfb-run -a -s "-screen 0 640x640x24" $GODOT --rendering-driver vulkan --resolution 640x640 --path "$GAME" res://tests/wife_show.tscn -- "--out=$WIFE_WORK/out/f_H$v" --take=$v "--cams=$W/cams.json" --box=face --quick --lod=1 < /dev/null; $FIND mpgame.py $v "out/f_H${v}_%04d.jpg"; done
         $PY smiled.py v1 v3; $PY takes.py v1 v3; $PY takes.py pack; (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null); done
       # her brows last: every sixth frame drawn once more, and measured in the picture itself
       for v in v1 v3; do xvfb-run -a -s "-screen 0 640x640x24" $GODOT --rendering-driver vulkan --resolution 640x640 --path "$GAME" res://tests/wife_show.tscn -- "--out=$WIFE_WORK/out/f_B$v" --take=$v "--cams=$W/cams.json" --box=face --quick --step=6 < /dev/null; $FIND mpgame.py $v "out/f_B${v}_%04d.jpg"; done
       HEADS="$WIFE_WORK/out/f_B%s_%04d.jpg" $PY brows.py v1 v3; $PY takes.py v1 v3; $PY takes.py pack; (cd "$GAME" && $GODOT --headless --path . -s "$HERE/takes.gd" -- "$W" < /dev/null)
       [ "$GAME" -ef "$ROOT/godot" ] || cp "$GAME/art/wife/wife_takes.res" "$ROOT/godot/art/wife/"; GODOT=$GODOT "$ROOT/tools/pack_res.sh" "$ROOT/godot/art/wife/wife_takes.res" ;;
guide) xvfb-run -a -s "-screen 0 1024x1024x24" $GODOT --rendering-driver vulkan --resolution 1024x1024 --path "$GAME" res://tests/wife_face.tscn -- "out=$WIFE_WORK/out/face" < /dev/null; $PY guideface.py "$WIFE_WORK/out/face" ;;
*)     echo "see|fit|head|suit|flesh|films|pack|steps|ear|hands|grips|laugh|guide (README.md)"; exit 1 ;;
esac
