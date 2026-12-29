#!/bin/bash
# Godot판(godot/)의 Windows 데스크톱판과 설치 파일을 만듭니다.
# 필요한 것: Godot 4.7(GODOT 환경 변수나 PATH의 godot)과 그 Windows 내보내기 템플릿, NSIS(makensis), zip
#   build/windows/Yarr07.exe          게임 하나(데이터를 안에 담은 실행 파일)
#   build/windows/Yarr07-Setup.exe    설치 파일(사용자 폴더에 설치, 시작 메뉴·바탕 화면 바로 가기, 제거 프로그램)
#   build/windows/Yarr07-windows.zip  설치 없이 풀어서 바로 실행하는 판
# 설치 파일은 저장소에 넣지 않습니다. 새 버전이 main에 올라오면 GitHub의 컴퓨터가 이 스크립트로 같은 파일을 만들어 릴리스에
# 올립니다(1.100.1, tools/release/release.sh). 그래서 같은 게임이면 언제 어디서 만들어도 바이트까지 같은 설치 파일이 나와야 합니다.
# 시험: godot/의 내보내기 설정 "Linux"로 같은 데이터를 내보내 '-- --smoke'로 돌려 보면 모든 스테이지를 시작해 보고 끝납니다.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); G=${GODOT:-godot}; OUT=$ROOT/build/windows
# 버전: VERSION이 없으면 내놓는 버전(godot/export_presets.cfg의 version/name, 내놓기 1단계에서 올린 것). 설치 파일(제목 줄,
# 제거 프로그램 목록)과 게임 파일(Yarr07.exe의 속성)에 들어갑니다(1.70.0: 그전에는 둘 다 늘 1.0.0이었음)
VERSION=${VERSION:-$(grep -m1 '^version/name=' "$ROOT/godot/export_presets.cfg" | cut -d'"' -f2)}; VERSION=${VERSION:-1.0.0}; VERSION=${VERSION%%[-+]*}   # (numbers alone: Windows takes no 1.6.2-rc1)
sed -i -e "s|^application/file_version=.*|application/file_version=\"$VERSION.0\"|" -e "s|^application/product_version=.*|application/product_version=\"$VERSION.0\"|" "$ROOT/godot/export_presets.cfg"
rm -rf "$OUT"; mkdir -p "$OUT"
"$ROOT/tools/anew.sh"   # (every file taken in anew, as in a fresh clone: the web version's build did it until 1.119.0)
"$G" --headless --path "$ROOT/godot" --import > /dev/null 2>&1 || true
"$G" --headless --path "$ROOT/godot" --export-release "Windows Desktop" "$OUT/Yarr07.exe" > "$ROOT/build/godot-windows-export.log" 2>&1
[ -s "$OUT/Yarr07.exe" ] || { echo "export failed, see build/godot-windows-export.log"; exit 1; }
python3 -I "$ROOT/tools/release/pack.py" sort "$OUT/Yarr07.exe"   # (the same pack on every machine: 1.102.0, see there)
# the game's own icon (the app's, godot/icon.png) at the sizes Windows asks for. A file of its own since 1.100.1, as another
# Pillow would pack the same picture into other bytes. When godot/icon.png changes, make it again and put its hash here:
#   python3 -c "from PIL import Image; Image.open('godot/icon.png').convert('RGBA').save('tools/windows_icon.ico', sizes=[(n,n) for n in (16,24,32,48,64,128,192)])"
[ "$(sha256sum < "$ROOT/godot/icon.png" | cut -c1-64)" = dfb6e5e1dc1ea3072876567b357bf8963b8b7d4c3e8091cf2611672abc240a48 ] || { echo "godot/icon.png has changed: make tools/windows_icon.ico again (see tools/build_windows.sh)"; exit 1; }
cp "$ROOT/tools/windows_icon.ico" "$OUT/icon.ico"
# the dates inside the installer (and of the game it puts down): the day in the first line of the release's words, "# 1.100.1 (2026-12-24)"
DAY=$(sed -n "1s/^# ${VERSION//./\\.} (\([0-9-]*\)).*/\1/p" "$ROOT/tools/release/notes.md")
[ -n "$DAY" ] || echo "note: tools/release/notes.md is not of $VERSION, so today's date goes in, and another machine would make another file"
SOURCE_DATE_EPOCH=$(date -d "${DAY:-$(date +%F)} 00:00 +0900" +%s); export SOURCE_DATE_EPOCH
touch -d "@$SOURCE_DATE_EPOCH" "$OUT/Yarr07.exe" "$OUT/icon.ico"
SIZE_KB=$(( $(wc -c < "$OUT/Yarr07.exe") / 1024 ))   # (wc -c works the same everywhere; GNU stat -c does not)
makensis -V2 -DOUTDIR="$OUT" -DVERSION="$VERSION" -DSIZE_KB="$SIZE_KB" "$ROOT/tools/windows_installer.nsi"
(cd "$OUT" && rm -f Yarr07-windows.zip && zip -q -9 Yarr07-windows.zip Yarr07.exe)
ls -la "$OUT" | awk 'NR > 1 {print $5, $9}'
