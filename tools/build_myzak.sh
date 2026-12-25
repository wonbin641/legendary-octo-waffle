#!/bin/bash
# 1.104.1 뒤로는 쓰지 않습니다(이 판의 주인이 정함, 12월 25일: "이제 마이작판은 아에 만들지도 말고"). 아무것도 이 스크립트를 부르지 않습니다.
# 마이작(Myzak)에 올리던 판: 아티팩트와 같은 파일에 마이작용 페이지(tools/myzak.html을 틀로)를 붙여 묶습니다. 1.104.1까지는 tools/build_godot.sh
# 안에 있었습니다. 다시 만들 때는 tools/build_godot.sh를 먼저 돌리고 이것을 돌립니다(시험: node godot/tests/web_myzak.js).
#   build/myzak/            그 폴더
#   build/Yarr07-myzak.zip  묶은 것(index.html이 맨 위). 마이작의 한도(ZIP 100 MB, 풀어서 300 MB, 파일 2,000개, 설치 파일 안 됨)를 넘으면 멈춥니다.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); ART=$ROOT/build/godot-artifact; MZ=$ROOT/build/myzak
[ -s "$ART/index.html" ] && [ -s "$ART/engine.wasm" ] || { echo "no build/godot-artifact: run tools/build_godot.sh first"; exit 1; }
PARTS=$(sed -n 's/^const PARTS = \[\(.*\)\];$/\1/p' "$ART/index.html"); CFG=$(grep -o 'const GODOT_CONFIG = {.*};' "$ART/index.html")
rm -rf "$MZ"; mkdir -p "$MZ"
cp "$ART"/*.wasm "$ART/index.js" "$ART/index.audio.worklet.js" "$ART/index.audio.position.worklet.js" "$MZ/"
# (zipped with fixed dates: the same game gives the same bytes)
python3 - "$ROOT/tools/myzak.html" "$MZ" "$ROOT/build/Yarr07-myzak.zip" "[$PARTS]" "$CFG" <<'PY'
import os, sys, zipfile
tpl, out, zp, parts, cfg = sys.argv[1:6]
page = open(tpl, encoding="utf-8").read()
assert page.count("/*PARTS*/") == 1 and page.count("/*GODOT_CONFIG*/") == 1, "tools/myzak.html has lost its marks"
open(os.path.join(out, "index.html"), "w", encoding="utf-8").write(page.replace("/*PARTS*/", parts).replace("/*GODOT_CONFIG*/", cfg))
names = sorted(os.listdir(out)); total = sum(os.path.getsize(os.path.join(out, n)) for n in names)
bad = [n for n in names if n.lower().endswith((".exe", ".apk", ".msi", ".dmg", ".ipa", ".aab", ".deb"))]
assert not bad and len(names) <= 2000 and total < 300e6, ("over Myzak's limits", bad, len(names), total)
tmp = zp + ".part"
with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for n in names:
        i = zipfile.ZipInfo(n, (2020, 1, 1, 0, 0, 0)); i.external_attr = 0o644 << 16; i.compress_type = zipfile.ZIP_DEFLATED
        with open(os.path.join(out, n), "rb") as f: z.writestr(i, f.read(), compresslevel=9)
assert os.path.getsize(tmp) < 100e6, ("the ZIP is over Myzak's 100 MB", os.path.getsize(tmp))
os.replace(tmp, zp)
print("myzak: %d files, %.1f MB unpacked, ZIP %.1f MB" % (len(names), total / 1e6, os.path.getsize(zp) / 1e6))
PY
