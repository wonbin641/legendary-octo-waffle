#!/bin/bash
# GitHub 릴리스: Windows 설치 파일(Yarr07-Setup.exe)은 저장소가 아니라 릴리스에 있습니다(이 판의 주인이 정함, 1.100.0 뒤(12월 24일),
# 주인의 말 "릴리스로 옮기기"와 "GitHub이 올리게 하기"). 클라우드 세션은 릴리스를 만들 수 없어서, 새 버전이 main에 올라오면 GitHub의
# 컴퓨터가 만들어 올립니다(.github/workflows/release.yml). 마이작 ZIP도 1.100.1~1.104.1에는 함께 올렸습니다(1.105.0부터 만들지 않음).
#
# GitHub의 컴퓨터가 차례로 부르는 것:
#   new       이 버전(godot/export_presets.cfg의 version/name)의 릴리스가 아직 없는지. 있으면 뒤의 단계를 건너뜀. 릴리스는 있는데 시험한 앱만
#             빠져 있으면 앱만 만들어 더함(add)
#   engine    Godot 4.7과 내보내기 템플릿(시험할 때 쓴 것과 같은 파일인지 해시로 봄), NSIS. 안드로이드 SDK와 Java가 어디 있는지 Godot에 알림
#   build     Windows판과 설치 파일
#   check     설치 파일이 시험한 것과 바이트까지 같은지(sha256.txt), 게임이 켜지는지(Linux 스모크 시험). 다르면 올리지 않음
#             (1.101.0에 처음 다르게 나옴: 글자를 더한 글꼴의 고유 번호가 새 폴더에서는 새로 매겨짐. 그래서 글꼴의 .import도
#             저장소에 넣고, 웹판을 만들 때 나머지 .import를 지우고 새로 만듦. 1.102.0에도 다르게 나옴: 묶음 안에서 파일이
#             놓이는 자리와 번호 목록이 디스크가 파일을 늘어놓는 차례를 따름. 그래서 pack.py가 이름 순으로 다시 놓음. 다를 때 찾는 법은 godot/README.md의 "릴리스")
#   app       안드로이드 앱(테스트용, 1.107.0; 주인의 말은 build_android.sh의 첫머리). 서명 키는 이곳에 없으니 적어 둔 서명을 붙임(apk.py). 시험한 것과
#             바이트까지 같지 않으면 앱만 빼고 크게 알림: 앱 때문에 설치 파일이 늦어지지 않게 함 (1.107.0에 처음 빠짐: 앱은 같았는데, GitHub의
#             새 build-tools 37이 서명을 다른 말로 알려서 마지막에 찍어 보는 줄이 build_android.sh를 멈춤. 고친 스크립트를 main에 올리니 add가 더함)
#   add       이미 나온 릴리스에 빠진 앱을 더함
#   publish   릴리스 v<버전>을 만들고 설치 파일(과 앱)을 올림 (DRY=1 이면 무엇을 할지만 적음)
#   tidy      새 설치 파일이 Windows에서 설치되고 켜지는 것까지 본 뒤: 앞 버전들의 설치 파일과 앱을 릴리스에서 뺌. 가장 새 버전의 것만 남김
#             (이 판의 주인이 정함, 1.118.0 뒤(12월 28일), C-40: "응 새 버전만 남기고"). 가장 새 릴리스에 같은 이름의 파일이 있을 때만 빼서,
#             받는 주소가 비는 때가 없음(앱 없이 나온 버전이면 앞 버전의 앱이 남음). 릴리스와 그 글과 태그는 그대로 (DRY=1 이면 무엇을 뺄지만 적음)
# 메인 세션이 부르는 것:
#   tested    빌드를 만들고 시험한 뒤: 설치 파일과 앱의 해시를 sha256.txt에 적음 (앱의 서명 apk.sig와 함께 내놓는 커밋에 넣음)
#   status    main에 올린 뒤: 릴리스가 나왔는지, 올라간 파일이 시험한 것과 같은지, 받는 주소가 열리는지, 앞 버전의 파일이 남아 있는지
#   windows   그 뒤: GitHub의 Windows 컴퓨터가 설치하고 켜 본 결과(windows.sh, 1.106.0). 기록과 작은 화면 그림은 build/windows-check 에
# 릴리스 글은 notes.md: 첫 줄이 "# 버전 (날짜)"이고, 그 날짜가 설치 파일 속의 날짜도 됩니다(그래야 어디서 만들어도 같은 파일).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd); HERE=$ROOT/tools/release; cd "$ROOT"
REPO=${GITHUB_REPOSITORY:-wonbin641/legendary-octo-waffle}
V=$(sed -n 's/^version\/name="\(.*\)"$/\1/p' godot/export_presets.cfg | head -1)
EXE=build/windows/Yarr07-Setup.exe; APK=build/android/Yarr07.apk
G=${GODOT:-godot}
same() { grep -F "  $1" "$HERE/sha256.txt" | sha256sum -c -; }   # (is it the file that was tested?)

new() {
	local had
	if ! had=$(gh api "repos/$REPO/releases/tags/v$V" --jq '.assets[].name' 2> /dev/null); then echo "v$V is not out yet"; echo "yes=1" >> "${GITHUB_OUTPUT:-/dev/null}"
	elif [ "$(head -1 "$HERE/sha256.txt")" = "# $V" ] && grep -qF "  $APK" "$HERE/sha256.txt" && ! grep -qx "$(basename "$APK")" <<< "$had"; then echo "v$V is out without its app: the app alone"; echo "app=1" >> "${GITHUB_OUTPUT:-/dev/null}"
	else echo "v$V is out already: nothing to do"; fi
}

engine() {
	local w=${RUNNER_TEMP:-/tmp}/engine t=$HOME/.local/share/godot/export_templates/4.7.stable u=https://github.com/godotengine/godot/releases/download/4.7-stable a b
	mkdir -p "$w" "$t"
	curl -fsSL --retry 5 -o "$w/godot.zip" "$u/Godot_v4.7-stable_linux.x86_64.zip" & a=$!
	curl -fsSL --retry 5 -o "$w/templates.tpz" "$u/Godot_v4.7-stable_export_templates.tpz" & b=$!
	sudo apt-get update -qq; sudo apt-get install -y -qq nsis > /dev/null
	wait $a; wait $b
	unzip -q -o "$w/godot.zip" -d "$w"
	unzip -q -o -j "$w/templates.tpz" templates/version.txt templates/windows_release_x86_64.exe templates/linux_release.x86_64 templates/android_release.apk -d "$t"
	rm "$w/godot.zip" "$w/templates.tpz"
	sha256sum -c - <<-S
		f85bbc6b15e22416c7d797cd60b63286dd67b9cb13498847056c18520ae55a75  $w/Godot_v4.7-stable_linux.x86_64
		c42eb5d17f683eb8bcd52c19a9f36ebf811b1788623878d5276a7d9ffc09f95c  $t/windows_release_x86_64.exe
		3154bb4465f616e24b811dd576e9230022872cd80f8d5ab854efed2716b926d4  $t/linux_release.x86_64
		6d0bcb4a3db01763756533d30451a748a69b880234b595fbbbc17a3eb454e0d2  $t/android_release.apk
	S
	sudo install -m 755 "$w/Godot_v4.7-stable_linux.x86_64" /usr/local/bin/godot
	w=$HOME/.config/godot/editor_settings-4.7.tres; [ -f "$w" ] || { mkdir -p "${w%/*}"
		printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' "${JAVA_HOME_17_X64:-${JAVA_HOME:-}}" "${ANDROID_HOME:-}" > "$w"; }
	godot --version; echo "NSIS $(makensis -VERSION)"
}

build() { GODOT=$G ./tools/build_windows.sh; }

tested() {
	grep -q "^# ${V//./\\.} ([0-9]\{4\}-[0-9][0-9]-[0-9][0-9])$" "$HERE/notes.md" || { echo "notes.md is not of $V: write its first line \"# $V (the day in Korea)\" and what is new, then make the installer again"; exit 1; }
	{ echo "# $V"; sha256sum "$EXE" "$APK"; } > "$HERE/sha256.txt"; cat "$HERE/sha256.txt"
}

check() {
	[ "$(head -1 "$HERE/sha256.txt" 2> /dev/null)" = "# $V" ] || { echo "sha256.txt is not of $V: run tools/release/release.sh tested after the builds"; exit 1; }
	same "$EXE" || {   # (what the pack holds here and on what machine: to be held against the same list of the tested one's)
		echo "not the file that was tested: no release"; grep -m1 "model name" /proc/cpuinfo || true; python3 -I "$HERE/pack.py" list build/windows/Yarr07.exe || true; exit 1; }
	mkdir -p build/linux
	"$G" --headless --path godot --export-release Linux "$ROOT/build/linux/Yarr07.x86_64" > build/godot-linux-export.log 2>&1
	python3 -I "$HERE/pack.py" sort build/linux/Yarr07.x86_64   # (as the other two)
	build/linux/Yarr07.x86_64 --headless -- --smoke > build/smoke.log 2>&1 || true
	tail -3 build/smoke.log; grep -q "^smoke: ok" build/smoke.log && ! grep "SCRIPT ERROR" build/smoke.log || { echo "the game did not start as it should: no release"; exit 1; }
}

app() {
	local r=0; GODOT=$G ./tools/build_android.sh || r=$?
	if [ $r = 0 ] && same "$APK"; then echo "the same app as the tested one"; return; fi
	[ $r = 0 ] || echo "build_android.sh stopped before its end ($r): the app itself may be the tested one all the same (the list below)"
	python3 -I "$HERE/apk.py" list "$(ls build/android/bare.apk "$APK" 2> /dev/null | head -1)" || true   # (what it holds here, to be held against the tested one's)
	rm -f "$APK"; echo "::warning title=No Android app in this release::not the file that was tested, so it is left out; the installer goes out without it"
}

notes() {
	tail -n +2 "$HERE/notes.md" | sed '/./,$!d'; echo
	cat <<-T
		**Windows** (10·11, 64비트): 아래에서 \`Yarr07-Setup.exe\`를 받아 실행하세요. 서명하지 않은 프로그램이라 처음에 Windows가 막으면 "추가 정보 → 실행"을 누르세요.

		**웹**: 받지 않고 [바로 하기](https://wonbin641.github.io/legendary-octo-waffle/godot-web/)
	T
	[ ! -f "$APK" ] || printf '\n**안드로이드** (테스트용, 7.0 이상): 아래에서 `Yarr07.apk`를 받아 설치하세요. 예전 앱 위에 업데이트로 깔립니다.\n'
}

publish() {
	local f=("$EXE"); [ ! -f "$APK" ] || f+=("$APK")
	if [ -n "${DRY:-}" ]; then echo "would make v$V of $(git rev-parse --short HEAD) with ${f[*]}:"; echo; notes; return; fi
	notes | gh release create "v$V" "${f[@]}" --repo "$REPO" --target "${GITHUB_SHA:-$(git rev-parse HEAD)}" --title "국방온라인: 야르07 $V" --notes-file - --latest
}

add() {   # (the release is out, its installer in it: the app put beside it, and the line that tells of it)
	[ -f "$APK" ] || { echo "no app that is the tested one: v$V stays as it is"; return; }
	if [ -n "${DRY:-}" ]; then echo "would add $APK to v$V, its words then:"; echo; notes; return; fi
	gh release upload "v$V" "$APK" --repo "$REPO"
	notes | gh release edit "v$V" --repo "$REPO" --notes-file -
}

older() {   # (tag, the file's number, its name: what the releases before the newest still hold of what the newest holds too)
	local new; new=$(gh api "repos/$REPO/releases/latest")
	gh api "repos/$REPO/releases?per_page=100" | jq -r --argjson new "$new" --arg names "$(basename "$EXE") $(basename "$APK")" '
		[$new.assets[] | select(.state == "uploaded" and .size > 0) | .name] as $here | ($names / " ") as $ours |
		.[] | select(.tag_name != $new.tag_name and .published_at != null and .published_at < $new.published_at) | .tag_name as $t |
		.assets[] | select(.name as $n | ($here | index($n)) != null and ($ours | index($n)) != null) | [$t, .id, .name] | @tsv'
}

tidy() {   # (the newest release's files alone stay)
	local t id n old; old=$(older)
	[ -n "$old" ] || { echo "only the newest release holds files: nothing to take away"; return; }
	while IFS=$'\t' read -r t id n; do
		if [ -n "${DRY:-}" ]; then echo "would take away: $t $n ($id)"
		else gh api -X DELETE "repos/$REPO/releases/assets/$id" < /dev/null; echo "taken away: $t $n ($id)"; fi
	done <<< "$old"
}

status() {
	local r n h ok=0
	r=$(gh api "repos/$REPO/releases/tags/v$V" 2> /dev/null) || {
		echo "v$V is not out yet; the newest run on GitHub's machine:"
		gh api "repos/$REPO/actions/workflows/release.yml/runs?per_page=1" --jq '.workflow_runs[] | [.status, .conclusion, .head_sha[0:7], .created_at, .html_url] | @tsv'; return 2; }
	echo "$r" | jq -r '"\(.tag_name) of \(.target_commitish[0:7]), out since \(.published_at)"'
	while read -r h n; do
		n=$(basename "$n")
		if [ "$(echo "$r" | jq -r --arg n "$n" '.assets[] | select(.name == $n) | .digest')" = "sha256:$h" ]; then echo "same as tested: $n"; else echo "NOT the tested file: $n"; ok=1; fi
		echo "  $(curl -sSL -r 0-99 -o /dev/null -w '%{http_code}' --max-time 20 "https://github.com/$REPO/releases/latest/download/$n") https://github.com/$REPO/releases/latest/download/$n"
	done < <(tail -n +2 "$HERE/sha256.txt")
	n=$(older | wc -l); if [ "$n" = 0 ]; then echo "no older release holds a file"; else echo "files the older releases still hold: $n (GitHub's machine takes them away once Windows has tried the new installer: tidy)"; fi
	return $ok
}

windows() {   # (the pictures are in the job's log, as letters: the page's own file lies on a host our sessions cannot open)
	local run job d=build/windows-check
	run=$(gh api "repos/$REPO/actions/workflows/release.yml/runs?per_page=1" --jq '.workflow_runs[0].id')
	gh api "repos/$REPO/actions/runs/$run/jobs" --jq '.jobs[] | select(.name == "windows") | "\(.status) \(.conclusion // "") since \(.started_at): \(.html_url)"'
	job=$(gh api "repos/$REPO/actions/runs/$run/jobs" --jq '.jobs[] | select(.name == "windows" and .status == "completed") | .id')
	[ -n "$job" ] || { echo "nothing to look at yet"; return 2; }
	rm -rf $d; mkdir -p $d; gh api "repos/$REPO/actions/jobs/$job/logs" | sed 's/^\xEF\xBB\xBF//; s/^[0-9-]*T[0-9:.]*Z //; s/\r$//' > $d/log.txt
	python3 -I - $d <<'P'
import base64, re, sys
d = sys.argv[1]; s = open(d + '/log.txt', encoding='utf-8', errors='replace').read()
for n, b in re.findall(r'^PICTURE ([a-z]+-[a-z]+\.jpg)\n([A-Za-z0-9+/=\n]+?)\nPICTURE END$', s, re.M): open(d + '/' + n, 'wb').write(base64.b64decode(b))
P
	ls $d; grep -E "^(Yarr07 |ok: |NOT OK: |  screen: |(fine|low|again): |  (fine|low|again): )" $d/log.txt
	! grep -q "^NOT OK" $d/log.txt
}

case "${1:-}" in new|engine|build|check|app|publish|add|tidy|tested|status|windows) "$1" ;; *) sed -n '2,27p' "$0"; exit 1 ;; esac
