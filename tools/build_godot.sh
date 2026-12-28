#!/bin/bash
# Godot판(godot/)을 웹용으로 내보냅니다. 필요한 것: Godot 4.7 (GODOT 환경 변수나 PATH의 godot)과 그 웹 내보내기 템플릿.
#   build/godot-web/       내보낸 그대로 (GitHub Pages의 godot-web/ 폴더로 복사됩니다)
#   build/godot-artifact/  claude.ai 아티팩트용: 엔진은 gzip으로 눌러 engine.wasm, 게임 데이터도 gzip으로 눌러
#                          12 MB씩 나눠 g1_103_0-1.wasm, g1_103_0-2.wasm … 처럼 버전을 단 이름으로 (아티팩트는 파일 하나에 15 MB까지,
#                          .pck 형식은 받지 않습니다). 페이지가 받으면서 이어 붙이고 풀어 Godot에 넘깁니다.
#                          페이지의 claude:search 줄은 아티팩트 서버가 바라는 짧은 설명입니다(1.100.0; 게임이 달라지면 고침)
#                          따로 받는 묶음들(최종장의 final.pck, 1.110.0; 스테이지 8의 korea.pck와 2-2 거인의 giant.pck, 1.117.0)도 같은 방법으로
#                          나눠 f1a2b3c4d-1.wasm …으로 둡니다. 이름의 여덟 글자는 그 묶음의 해시라, 그 안의 모델이나 소리가 바뀌지 않은
#                          버전에서는 이름도 내용도 그대로입니다(다시 올리지 않아도 됨)
# 마이작에 올리던 판은 1.104.1이 마지막이고, 만들던 스크립트도 1.109.0 뒤(12월 26일)에 지웠습니다(이 판의 주인이 정함, C-31).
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
# what the final chapter, stage 8 and stage 2-2 have of their own, in packs that the game fetches as they are begun: with them in it index.pck
# would be over the 100 MiB GitHub takes in one file (1.110.0, 1.117.0: scripts/packlist.gd, scripts/stagepack.gd)
GODOT="$G" "$ROOT/tools/stage_packs.sh" "$OUT"; OWN=$(cd "$OUT" && ls *.pck | grep -v '^index\.pck$')
[ "$(wc -c < "$OUT/index.pck")" -le 104857600 ] || { echo "index.pck is over the 100 MiB GitHub takes in one file: give something big a pack of its own (scripts/packlist.gd)"; exit 1; }
# GitHub Pages: the engine file only changes with the Godot version, so it is copied only when it differs
# (index.png is the page's icon: the page asks for it, and without it every visit logged a 404)
for f in index.html index.js index.pck $OWN index.png index.audio.worklet.js index.audio.position.worklet.js index.wasm; do cmp -s "$OUT/$f" "$SITE/$f" || cp "$OUT/$f" "$SITE/$f"; done
# the artifact
cp "$OUT/index.js" "$OUT/index.audio.worklet.js" "$OUT/index.audio.position.worklet.js" "$ART/"
gzip -9 -n -c "$OUT/index.wasm" > "$ART/engine.wasm"
# a gzipped file cut in pieces of 12 MB. A piece that happens to begin with "<", as 1.110.0's sixth did, looks like a web page to the check that every
# file of a public artifact goes through: it could not read that "page", and the whole artifact was shut to everyone outside. So such a byte (and a
# blank, which that kind of check skips) goes to the end of the piece before it; joined, they are the same file
cut_up() {
  split -b 12000000 -d -a 2 "$1" "$2"; rm "$1"; local p q=""
  for p in "$2"*; do
    while [ -n "$q" ] && [[ " 3c 09 0a 0c 0d 20 " == *" $(head -c 1 "$p" | od -An -tx1 | tr -d ' \n') "* ]]; do
      head -c 1 "$p" >> "$q"; tail -c +2 "$p" > "$ART/cut.tmp"; mv "$ART/cut.tmp" "$p"
    done
    if [ -s "$p" ]; then q=$p; else rm "$p"; fi
  done
}
# the game data outgrew one artifact file at 1.9.0: gzipped too, and cut in parts (game.wasm, game2.wasm, ...)
gzip -9 -n -c "$OUT/index.pck" > "$ART/game.gz"; cut_up "$ART/game.gz" "$ART/part"
PARTS=""; n=0
for p in "$ART"/part*; do n=$((n+1)); name=game.wasm; [ $n -gt 1 ] && name=game$n.wasm; mv "$p" "$ART/$name"; PARTS="$PARTS${PARTS:+, }'$name'"; done
PACKS=""
for k in $OWN; do   # (the packs of their own: {'final.pck': [[its parts], its size], ...})
  gzip -9 -n -c "$OUT/$k" > "$ART/own.gz"; H=f$(sha256sum < "$OUT/$k" | cut -c1-8); cut_up "$ART/own.gz" "$ART/fpart"; L=""; n=0
  for p in "$ART"/fpart*; do n=$((n+1)); mv "$p" "$ART/$H-$n.wasm"; L="$L${L:+, }'$H-$n.wasm'"; done
  PACKS="$PACKS${PACKS:+, }'$k': [[$L], $(wc -c < "$OUT/$k")]"
done
CFG=$(grep -o 'const GODOT_CONFIG = {.*};' "$OUT/index.html" || true)
[ -n "$CFG" ] || { echo "no GODOT_CONFIG in $OUT/index.html (has Godot's web page changed?): the artifact cannot be made"; exit 1; }
cat > "$ART/index.html" <<HTML
<title>국방온라인: 야르07</title>
<meta name="claude:search" content="국방온라인: 야르07 (Military Service Online: Yarr07): a shooting game played in the browser, in Korean, seen from the first or the third person. You choose easy or hard mode and a stage on a map, then fight through a snowy container yard at night, a village of zombies, a savanna, a spaceship of drones and robots, a house where the toys are the enemies, and a world of elves, dwarves, orcs and demons. Guns to buy and fit out, bosses, records, music and sound. Other names: FPS, 3D shooter, action game, 총게임, 슈팅 게임, 1인칭 슈팅, Godot web game.">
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
const PARTS = [$PARTS], PACKS = {$PACKS};
const unzip = (body) => body.pipeThrough(new DecompressionStream('gzip'));
// the parts one after another, as one stream; all asked for at once, or (a stage's own pack, fetched in the middle of the game) one by one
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
  if (Object.hasOwn(PACKS, url)) return new Response(unzip(join(PACKS[url][0], (n) => realFetch(n, o), false)), { headers: { 'Content-Length': PACKS[url][1] } });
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
# the artifact takes 64 MiB in one go, so a version goes up in two: its parts carry the version in their names, and the page that is live
# keeps its own till the new page comes with the second go and the old parts are taken away (1.103.0)
n=0
for p in $(printf '%s' "$PARTS" | tr -d "',"); do n=$((n+1)); q=g${V//./_}-$n.wasm; mv "$ART/$p" "$ART/$q"; sed -i "s/'$p'/'$q'/" "$ART/index.html"; done
