#!/bin/bash
# 촬영소의 명령. 저장소의 맨 위에서 부릅니다:  bash godot/tests/studio/studio.sh <할 일> ...
#   import                   가져오기 (새 파일을 더한 뒤마다)
#   errors                   스크립트 오류가 있는지
#   test <묶음>              게임의 시험 묶음 (tests/run.tscn)
#   dry <선택지>             창 없이 돌려 보기: 싸움과 카메라의 숫자만
#   film <이름> <선택지>     1920 x 1080, 초당 60장으로 찍기 -> ../film/<이름>.mp4
#   sheet <이름>             아홉 장을 모은 작은 그림 -> ../film/<이름>.jpg
#   bench <스테이지> <화질>  이 컴퓨터에서 재기 -> ../film/bench.txt에 한 줄
# 늘 게임과 다른 설정 폴더를 쓰고(플레이어의 저장을 건드리지 않음), 시간이 지나면 멈춥니다(LIMIT=초).
# SCENE=find처럼 주면 tests/studio/의 다른 장면을 켭니다. Godot은 저장소 옆의 engine 폴더에 있습니다.
S="$(cd "$(dirname "$0")/../../.." && pwd)"; P="$(cd "$S/.." && pwd)"; D="$P/engine"; mkdir -p "$P/film"
EXE="$D/Godot_v4.7-stable_win64_console.exe"; G="$(cygpath -m "$S/godot")"; FILM="$(cygpath -m "$P/film")"
export MSYS_NO_PATHCONV=1; SCENE="res://tests/studio/${SCENE:-studio}.tscn"; LOG="$(mktemp)"; trap 'rm -f "$LOG"' EXIT; DO="$1"; shift

godot() {   # <설정 폴더> <초> <엔진에 줄 것>
  local home="$1" limit="${LIMIT:-$2}" r; shift 2; mkdir -p "$D/$home"
  APPDATA="$(cygpath -w "$D/$home")" timeout "$limit" "$EXE" --path "$G" "$@" > "$LOG" 2>&1; r=$?
  [ $r = 0 ] || { echo "엔진이 $r(으)로 끝났습니다(124는 ${limit}초가 지난 것). 마지막 줄들:"; tail -8 "$LOG" | cut -c1-300; }
  return $r
}
wrong() { grep --no-group-separator -A1 -E "SCRIPT ERROR|Parse Error" "$LOG" | head -40 | cut -c1-300; ! [ "${PIPESTATUS[0]}" = 0 ]; }   # (참: 틀린 것이 없음)
told() { wrong; grep -E "Using Device|^(SHOT|DO|DONE|OVER|TRACE|FIND|CHECK|BENCH|AWAY) " "$LOG"; }
size() {   # 창의 크기: 엔진은 영상의 크기를 설정에서만 읽습니다(--resolution은 듣지 않음)
  local u="$D/userdata-film/Godot/app_userdata/Yarr! 07"; mkdir -p "$u"
  printf '%s\n' '[display]' '' 'window/size/viewport_width=1920' 'window/size/viewport_height=1080' 'window/size/mode=0' 'window/size/mode.pc=0' \
    'window/size/borderless=true' '' '[editor]' '' 'movie_writer/video_quality=0.95' > "$u/renderer.cfg"
}

case "$DO" in
import) godot userdata-studio 600 --headless --import && echo "가져오기 끝"; told ;;
errors) ok=1   # 게임을 한 번, 그리고 tests/studio/의 장면마다 한 번 켜 봅니다
  for s in "" $(cd "$S/godot/tests/studio" && ls *.tscn); do godot userdata-studio 120 --headless --quit-after 2 ${s:+"res://tests/studio/$s"} || ok=0; wrong || ok=0; done
  [ $ok = 1 ] && echo "스크립트 오류 없음" ;;
test) godot userdata-studio 300 --headless res://tests/run.tscn -- --only="$1"; grep -E "ALL OK|FAIL|SCRIPT ERROR" "$LOG" ;;
dry) godot userdata-studio 120 --headless --fixed-fps 60 "$SCENE" -- "$@"; told ;;
film) N="$1"; shift; size; rm -f "$P/film/$N.avi"
  godot userdata-film 540 --write-movie "$FILM/$N.avi" --fixed-fps 60 "$SCENE" -- "$@"; r=$?; told; [ $r = 0 ] || exit $r
  # 앞의 1초(브리핑이 사라지는 동안)를 자르고, 게임의 색 그대로 MP4로
  ffmpeg -v error -y -ss 1 -i "$FILM/$N.avi" -vf "scale=in_color_matrix=bt601:in_range=full:out_color_matrix=bt709:out_range=limited:flags=accurate_rnd+full_chroma_int,format=yuv420p" \
    -c:v libx264 -crf 14 -preset slow -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv \
    -c:a aac -b:a 320k -ar 48000 -movflags +faststart "$FILM/$N.mp4" && rm "$P/film/$N.avi"
  ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,nb_frames,bit_rate -of compact "$FILM/$N.mp4" ;;
sheet) s="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$FILM/$1.mp4" | tr -dc '0-9.')"
  ffmpeg -v error -y -i "$FILM/$1.mp4" -vf "fps=9/$s,scale=320:-2,tile=3x3" -frames:v 1 "$FILM/$1.jpg" && echo "../film/$1.jpg" ;;
bench) size; R=(); [ "$2" = low ] && R=(--rendering-method gl_compatibility)   # (낮음은 게임도 가벼운 렌더러로 그림)
  godot userdata-film 300 "${R[@]}" res://tests/studio/pcbench.tscn -- --stage="$1" --draw --level="$2" --secs="${SECS:-20}"; told | tee -a "$P/film/bench.txt" ;;
*) sed -n '2,11p' "$0" ;;
esac
