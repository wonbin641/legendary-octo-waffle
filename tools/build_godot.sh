#!/bin/bash
# Godot판(godot/)을 웹용으로 내보냅니다. 필요한 것: Godot 4.7 (GODOT 환경 변수나 PATH의 godot)과 그 웹 내보내기 템플릿.
#   build/godot-web/       내보낸 그대로 (GitHub Pages의 godot-web/ 폴더로 복사됩니다)
#   build/godot-artifact/  claude.ai 아티팩트용: 엔진은 gzip으로 눌러 engine.wasm, 게임 데이터도 gzip으로 눌러
#                          12 MB씩 나눠 g1_103_0-1.wasm, g1_103_0-2.wasm … 처럼 버전을 단 이름으로 (아티팩트는 파일 하나에 15 MB까지,
#                          .pck 형식은 받지 않습니다). 페이지가 받으면서 이어 붙이고 풀어 Godot에 넘깁니다.
#                          페이지의 claude:search 줄은 아티팩트 서버가 바라는 짧은 설명입니다(1.100.0; 게임이 달라지면 고침)
#                          최종장의 묶음(final.pck, (다음 버전))도 같은 방법으로 나눠 f1a2b3c4d-1.wasm …으로 둡니다. 이름의 여덟 글자는
#                          그 묶음의 해시라, 최종장의 모델이나 소리가 바뀌지 않은 버전에서는 이름도 내용도 그대로입니다(다시 올리지 않아도 됨)
#   build/myzak/           마이작(Myzak)에 올리는 판: 아티팩트와 같은 파일에 마이작용 페이지(tools/myzak.html을 틀로)
#   build/Yarr07-myzak.zip  그 폴더를 묶은 것(index.html이 맨 위; 1.100.0까지는 download/에). 마이작의 한도(ZIP 100 MB, 풀어서 300 MB, 파일
#                          2,000개, 설치 파일 안 됨)를 넘으면 멈춥니다. 같은 게임이면 바이트까지 같은 ZIP이 나옵니다. 최종장의 묶음은
#                          들어갈 자리가 없어 빠지고, 게임이 GitHub Pages의 것을 받습니다(scripts/final/finalpack.gd의 HOME, (다음 버전))
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); G=${GODOT:-godot}
OUT=$ROOT/build/godot-web; ART=$ROOT/build/godot-artifact; SITE=$ROOT/godot-web
rm -rf "$OUT" "$ART"; mkdir -p "$OUT" "$ART" "$SITE"
# the game's own version (the error card's details, 1.74.0) kept as the export's: export_presets.cfg's version/name
V=$(sed -n 's/^version\/name="\(.*\)"$/\1/p' "$ROOT/godot/export_presets.cfg" | head -1)
[ -n "$V" ] && sed -i "s/^config\/version=.*/config\/version=\"$V\"/" "$ROOT/godot/project.godot"
# every file taken in anew, as in a fresh clone (1.101.0): Godot makes a file's number (uid) from what is in it the first time and keeps
# it when the file changes, but GitHub's machine sees the changed one for the first time and would make another pack, so no release
# (tools/release/release.sh). Only the .import files git leaves out: those in the repository say their own numbers. Godot's own store
# (godot/.godot, which it makes again) goes with them: it remembers the numbers, and a file taken in anew would get yet another one
(cd "$ROOT" && git ls-files -z -o -i --exclude-standard -- 'godot/*.import' 2> /dev/null | xargs -0 -r rm -f) || true
rm -rf "$ROOT/godot/.godot"
"$G" --headless --path "$ROOT/godot" --import > /dev/null 2>&1 || true
"$G" --headless --path "$ROOT/godot" --export-release Web "$OUT/index.html" > "$ROOT/build/godot-export.log" 2>&1
[ -s "$OUT/index.pck" ] && [ -s "$OUT/index.wasm" ] || { echo "export failed, see build/godot-export.log"; exit 1; }
python3 -I "$ROOT/tools/release/pack.py" sort "$OUT/index.pck"   # (the same pack on every machine: 1.102.0, see there)
# the final chapter's own files, a pack of their own that the game fetches when it is wanted: with them in it index.pck would be over
# the 100 MiB GitHub takes in one file ((다음 버전), scripts/final/finalpack.gd)
GODOT="$G" "$ROOT/tools/final_pack.sh" "$OUT/final.pck"
# GitHub Pages: the engine file only changes with the Godot version, so it is copied only when it differs
# (index.png is the page's icon: the page asks for it, and without it every visit logged a 404)
for f in index.html index.js index.pck final.pck index.png index.audio.worklet.js index.audio.position.worklet.js index.wasm; do cmp -s "$OUT/$f" "$SITE/$f" || cp "$OUT/$f" "$SITE/$f"; done
# the artifact
cp "$OUT/index.js" "$OUT/index.audio.worklet.js" "$OUT/index.audio.position.worklet.js" "$ART/"
gzip -9 -n -c "$OUT/index.wasm" > "$ART/engine.wasm"
# the game data outgrew one artifact file at 1.9.0: gzipped too, and cut in parts (game.wasm, game2.wasm, ...)
gzip -9 -n -c "$OUT/index.pck" > "$ART/game.gz"; split -b 12000000 -d -a 2 "$ART/game.gz" "$ART/part"; rm "$ART/game.gz"
PARTS=""; n=0
for p in "$ART"/part*; do n=$((n+1)); name=game.wasm; [ $n -gt 1 ] && name=game$n.wasm; mv "$p" "$ART/$name"; PARTS="$PARTS${PARTS:+, }'$name'"; done
gzip -9 -n -c "$OUT/final.pck" > "$ART/final.gz"; H=f$(sha256sum < "$OUT/final.pck" | cut -c1-8); split -b 12000000 -d -a 2 "$ART/final.gz" "$ART/fpart"; rm "$ART/final.gz"
FINAL=""; n=0; FSIZE=$(wc -c < "$OUT/final.pck")
for p in "$ART"/fpart*; do n=$((n+1)); mv "$p" "$ART/$H-$n.wasm"; FINAL="$FINAL${FINAL:+, }'$H-$n.wasm'"; done
CFG=$(grep -o 'const GODOT_CONFIG = {.*};' "$OUT/index.html" || true)
[ -n "$CFG" ] || { echo "no GODOT_CONFIG in $OUT/index.html (has Godot's web page changed?): the artifact cannot be made"; exit 1; }
cat > "$ART/index.html" <<HTML
<title>Yarr 07 Godot</title>
<meta name="claude:search" content="야르 07 (Yarr 07): a shooting game played in the browser, in Korean, seen from the first or the third person. You choose easy or hard mode and a stage on a map, then fight through a snowy container yard at night, a village of zombies, a savanna, a spaceship of drones and robots, a house where the toys are the enemies, and a world of elves, dwarves, orcs and demons. Guns to buy and fit out, bosses, records, music and sound. Other names: FPS, 3D shooter, action game, 총게임, 슈팅 게임, 1인칭 슈팅, Godot web game.">
<style>
:root { --night: #0d1220; --ink: #ece6d8; --sodium: #f2a33a; color-scheme: dark; }
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) { --night: #0d1220; --ink: #ece6d8; --sodium: #f2a33a; } }
:root[data-theme="dark"] { --night: #0d1220; --ink: #ece6d8; --sodium: #f2a33a; }
html, body { margin: 0; height: 100%; background: var(--night); color: var(--ink); font: 14px system-ui, sans-serif; overflow: hidden; }
canvas { display: block; width: 100vw; height: 100vh; outline: none; }
#st { position: fixed; left: 16px; right: 16px; bottom: 16px; color: var(--sodium); }
</style>
<canvas id="canvas" tabindex="0"></canvas><div id="st">불러오는 중</div>
<script>
// the engine and the game data are stored gzipped under other names, the game data cut in parts (an artifact's file
// holds at most 15 MB): hand Godot the files it asks for, joined and unpacked as they arrive
const realFetch = window.fetch.bind(window);
const PARTS = [$PARTS], FINAL = [$FINAL], FINAL_SIZE = $FSIZE;
const unzip = (body) => body.pipeThrough(new DecompressionStream('gzip'));
// the parts one after another, as one stream; all asked for at once, or (the final chapter's, fetched in the middle of the game) one by one
const join = (names, ask, all) => {
  const got = all ? names.map((n) => ask(n)) : null; let i = 0, rd = null;
  return new ReadableStream({ async pull(c) {
    for (;;) {
      if (rd === null) {
        if (i === names.length) { c.close(); return; }
        const r = await (got ? got[i] : ask(names[i])); i++; if (!r.ok) throw new Error('game ' + r.status);
        rd = r.body.getReader();
      }
      const { done, value } = await rd.read();
      if (!done) { c.enqueue(value); return; }
      rd = null;
    }
  }, cancel() { if (rd) rd.cancel().catch(() => {}); } });
};
window.fetch = async (u, o) => {
  const url = typeof u === 'string' ? u : u.url;
  if (/index\\.wasm(\\?|\$)/.test(url)) {
    const r = await realFetch('engine.wasm'); if (!r.ok) throw new Error('engine ' + r.status);
    return new Response(unzip(r.body), { headers: { 'Content-Type': 'application/wasm' } });
  }
  if (/index\\.pck(\\?|\$)/.test(url)) return new Response(unzip(join(PARTS, realFetch, true)));
  if (/^final\\.pck\$/.test(url)) return new Response(unzip(join(FINAL, (n) => realFetch(n, o), false)), { headers: { 'Content-Length': FINAL_SIZE } });
  return realFetch(u, o);
};
</script>
<script src="index.js"></script>
<script>
$CFG
const st = document.getElementById('st');
let started = false;
new Engine(GODOT_CONFIG).startGame({ onProgress: (c, t) => { if (!started) st.textContent = '불러오는 중 ' + (t ? Math.round(c / t * 100) + '%' : ''); } })
  .then(() => { started = true; st.remove(); }, (e) => { st.textContent = '시작하지 못했습니다: ' + e; });
</script>
HTML
ls -la "$ART" | awk '{print $5, $9}'
# Myzak: the artifact's files under a page of its own, zipped with fixed dates (the same game gives the same bytes)
MZ=$ROOT/build/myzak; rm -rf "$MZ"; mkdir -p "$MZ"
cp "$ART"/engine.wasm "$ART"/game*.wasm "$ART/index.js" "$ART/index.audio.worklet.js" "$ART/index.audio.position.worklet.js" "$MZ/"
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
# the artifact takes 64 MiB in one go, so a version goes up in two: its parts carry the version in their names, and the page that is live
# keeps its own till the new page comes with the second go and the old parts are taken away (1.103.0; Myzak's copy above keeps the plain names)
n=0
for p in $(printf '%s' "$PARTS" | tr -d "',"); do n=$((n+1)); q=g${V//./_}-$n.wasm; mv "$ART/$p" "$ART/$q"; sed -i "s/'$p'/'$q'/" "$ART/index.html"; done
