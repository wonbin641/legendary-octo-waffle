#!/bin/bash
# 나온 설치 파일을 진짜 Windows에서 설치하고 켜 봅니다(1.106.0). 클라우드 세션은 Linux라서 Windows판을 켜 볼 수 없습니다.
# release.yml의 두 번째 일이 GitHub의 Windows 컴퓨터에서 부릅니다(Git Bash). 릴리스가 나온 뒤라 막지는 않습니다: 고칠 것을 알려 줍니다.
#
#   1. 릴리스의 설치 파일을 받아 시험한 것과 같은지 보고, 묻지 않고 설치 (/S). 1.107.0까지의 이름("야르 07")으로 된 바로 가기를 먼저 놓아두고,
#      설치한 뒤 새 이름의 것만 하나씩 있는지 봄(1.108.0)
#   2. 화면 없이 모든 스테이지를 2초씩 (--headless -- --smoke)
#   3. 처음 켜는 사람처럼(탐색기에서 골라 Enter로 켬): 게임이 다른 창들 앞에 뜨는지 보고, Enter로 초기화면, 메인메뉴, 작전 판을 지나 스테이지 1까지 들어가고, 단계마다 화면을 찍음
#      (고화질 렌더러 Forward+). 이 컴퓨터에는 그래픽 카드가 없어서 Direct3D의 소프트웨어 렌더러(WARP)로 그림
#   4. 그래픽 설정을 낮음으로 두고 다시: 게임이 스스로 다시 켜져 가벼운 렌더러(OpenGL)로 그리는지, 다음부터 그렇게 켜지게 적어 두는지
#   5. 낮음으로 한 번 더: 두 번째부터는 멈칫하지 않는지 (셰이더를 저장해 두었는지)
#   6. 제거 프로그램이 지우는지
# 단계마다 화면이 움직이는지, 멈춰 있는지를 초로 적습니다(처음 들어갈 때 얼마나 기다리는지).
# 기록과 그림은 $OUT 에 남고, 일의 결과 화면에서 받을 수 있습니다(windows-check). 작은 그림은 기록의 맨 끝에도 글자로 실어서
# release.sh windows 가 꺼냅니다(클라우드 세션의 네트워크는 그 파일이 있는 주소를 열지 못함).
set -uo pipefail
cd "$(dirname "$0")/../.."; REPO=${GITHUB_REPOSITORY:-wonbin641/legendary-octo-waffle}
V=$(sed -n 's/^version\/name="\(.*\)"$/\1/p' godot/export_presets.cfg | tr -d '\r' | head -1)
OUT=${OUT:-windows-check}; mkdir -p "$OUT"; O=$(cygpath -w "$(realpath "$OUT")"); bad=0
U=$(cygpath -u "$APPDATA")/Godot/app_userdata/"Yarr! 07"   # (the game's save, settings and logs)
say() { echo "$*" | tr -d '\r' | tee -a "$OUT/result.txt"; }
no() { say "NOT OK: $*"; bad=1; }
running() { tasklist //FI "IMAGENAME eq Yarr07.exe" 2> /dev/null | grep -q Yarr07; }

say "Yarr07 $V on $(powershell -NoProfile -Command '(Get-CimInstance Win32_OperatingSystem).Caption')"
powershell -NoProfile -Command 'Get-CimInstance Win32_VideoController | ForEach-Object { "  screen: " + $_.Name + " " + $_.DriverVersion }' | tr -d '\r' | tee -a "$OUT/result.txt"

curl -fsSL --retry 5 -o Setup.exe "https://github.com/$REPO/releases/download/v$V/Yarr07-Setup.exe" || { no "v$V is not there to be fetched"; exit 1; }
want=$(awk '/Yarr07-Setup.exe/ { print $1 }' tools/release/sha256.txt)
if [ "$(sha256sum Setup.exe | cut -c1-64)" = "$want" ]; then say "ok: the tested installer"; else no "not the tested installer"; fi
# where an older version left its shortcuts: put there as it did, gone when the new one has come (1.108.0: the game's name changed)
MENU=$(powershell -NoProfile -Command '[Console]::OutputEncoding=[Text.Encoding]::UTF8; [Environment]::GetFolderPath("Programs")' | tr -d '\r'); DESK=$(powershell -NoProfile -Command '[Console]::OutputEncoding=[Text.Encoding]::UTF8; [Environment]::GetFolderPath("Desktop")' | tr -d '\r')
MENU=$(cygpath -u "$MENU"); DESK=$(cygpath -u "$DESK"); mkdir -p "$MENU" "$DESK"; for d in "$MENU" "$DESK"; do echo old > "$d/야르 07.lnk"; done
timeout 300 ./Setup.exe //S; HOME_DIR=$(cygpath -u "$LOCALAPPDATA")/Programs/Yarr07; EXE=$HOME_DIR/Yarr07.exe
if [ -f "$EXE" ]; then say "ok: installed, $(stat -c %s "$EXE") bytes"; else no "nothing was installed in $HOME_DIR"; exit 1; fi
for d in "$MENU" "$DESK"; do
	if [ -f "$d/국방온라인 야르07.lnk" ] && [ ! -e "$d/야르 07.lnk" ]; then say "ok: one shortcut, of the new name: $(basename "$d")"; else no "the shortcuts in $d: $(ls "$d" | tr '\n' ' ')"; fi
done

t=$SECONDS; timeout 600 "$EXE" --headless --log-file "$O\\smoke.log" -- --smoke; r=$?
if grep -q "^smoke: ok" "$OUT/smoke.log" && ! grep -q "SCRIPT ERROR" "$OUT/smoke.log"; then say "ok: every stage played two seconds without a screen ($((SECONDS - t)) s, left with $r)"
else no "the smoke test (left with $r)"; tail -20 "$OUT/smoke.log"; fi
rm -f "$U"/logs/*.log

window() {   # $1 what it is called, $2 what the log of the game that was seen says of its renderer, $3 the seconds at each step
	local n=$1 want=$2 t=$SECONDS i
	N=$n O=$O T=$3 E=$(cygpath -w "$EXE") powershell -NoProfile -ExecutionPolicy Bypass -File tools/release/windows_look.ps1 | tr -d '\r' | tee -a "$OUT/result.txt"
	grep -q "^NOT OK: $n" "$OUT/result.txt" && bad=1
	for i in $(seq 1 120); do running || break; sleep 1; done
	if running; then no "$n: still in the computer two minutes after its window was closed"; taskkill //F //IM Yarr07.exe; else say "ok: $n: closed, $((SECONDS - t)) s after it was started"; fi
	for i in "$U"/logs/*.log; do cp "$i" "$OUT/$n-$(basename "$i")"; done; rm -f "$U"/logs/*.log
	grep -ahE "^(Vulkan|D3D12|OpenGL) " "$OUT/$n"-*.log | sed "s/^/  $n: /" | tee -a "$OUT/result.txt"
	if grep -aqE "$want" "$OUT/$n-godot.log"; then say "ok: $n: drawn by the renderer it should be"; else no "$n: not drawn by $want"; fi
	if grep -aqiE "SCRIPT ERROR|shader compilation failed|crash" "$OUT/$n"-*.log; then no "$n: errors in its log"; grep -ahiE -A3 "SCRIPT ERROR|shader compilation failed|crash" "$OUT/$n"-*.log | head -30; fi
}
window fine "Forward\+" "40 40 60 90"
mkdir -p "$U"; echo '{"gfx":"low"}' > "$U/settings.json"
window low "^OpenGL .*Compatibility" "40 40 60 90"
if grep -q gl_compatibility "$U/renderer.cfg" 2> /dev/null; then say "ok: low: the light renderer from the next start on"; else no "low: renderer.cfg was not kept"; ls -la "$U"; cat "$U/renderer.json" 2> /dev/null; fi
if [ "$(ls "$(dirname "$U")")" = "$(basename "$U")" ]; then say "ok: its save's folder is the one it has always had, and it made no other"; else no "the folders of saves: $(ls "$(dirname "$U")" | tr '\n' ' ')"; fi
window again "^OpenGL .*Compatibility" "20 20 40 60"

"$HOME_DIR/Uninstall.exe" //S; for i in $(seq 1 30); do [ -f "$EXE" ] || break; sleep 1; done
if [ -f "$EXE" ] || [ -e "$MENU/국방온라인 야르07.lnk" ] || [ -e "$DESK/국방온라인 야르07.lnk" ]; then no "the uninstaller left something"; elif [ -f "$U/settings.json" ]; then say "ok: uninstalled, its shortcuts too; the save stays"; else no "the uninstaller took the save"; fi
echo "::group::The pictures, small, for release.sh windows"
for i in "$OUT"/*.jpg; do echo "PICTURE $(basename "$i")"; base64 -w 3000 "$i"; echo "PICTURE END"; done
echo "::endgroup::"
exit $bad
