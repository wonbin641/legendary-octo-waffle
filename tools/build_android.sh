#!/bin/bash
# 안드로이드 앱(APK)을 만듭니다: Godot판(godot/)을 Godot의 안드로이드 내보내기로(GLES3, arm64-v8a와 armeabi-v7a).
# 1.107.0부터 다시 만듭니다. 상업용이 아니라 테스트용입니다(이 판의 주인이 정함, C-26: "안드로이드 앱은 상업용이 아니로 테스트용으로라도 있어야겠어").
# 1.81.0 뒤로 1.106.0까지는 만들지 않았습니다. 예전 앱(app.yard07.game)과 같은 패키지 이름과 같은 서명 키라서 그 위에 업데이트로 깔립니다.
#   GODOT=/path/to/godot ./tools/build_android.sh     build/android/Yarr07.apk (버전은 godot/export_presets.cfg의 version/name; VERSION=x.y.z로 바꿀 수도 있음)
# 필요한 것: Godot 4.7과 그 안드로이드 내보내기 템플릿, Android SDK(build-tools의 apksigner·aapt2)와 JDK 17 이상(Godot 편집기 설정의
# export/android/android_sdk_path와 java_sdk_path; 없으면 release.sh의 engine이 적음).
# 서명 키(android/app/yard07-release.jks와 keystore.properties, 저장소에 없음)가 있으면 서명하고 그 서명을 tools/release/apk.sig에 적습니다.
# 키가 없으면(GitHub의 컴퓨터) 적어 둔 서명을 붙입니다: 바이트까지 같은 앱일 때만 맞습니다(tools/release/apk.py). 비밀번호는 환경 변수로만 건네고 어디에도 찍지 않습니다.
# 내놓을 때는 설치 파일처럼 GitHub의 컴퓨터가 만들어 릴리스에 올립니다(tools/release/release.sh). 저장소의 download/에 있던 1.81.0의 앱은 1.109.0 뒤(12월 26일)에 지웠습니다(C-31).
# 버전 코드는 버전에서 셉니다(1.107.0 → 1107000, 늘 커짐). 1.81.0까지는 두 자리씩이라(18100) 부 번호가 100을 넘은 지금 그대로 세면
# 1.107.0(20700)이 2.0.0(20000)보다 커집니다. 그래서 1.107.0부터 세 자리씩 셉니다.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); G=${GODOT:-godot}; P=$ROOT/godot/export_presets.cfg; OUT=$ROOT/build/android; HERE=$ROOT/tools/release
VERSION=${VERSION:-$(grep -m1 '^version/name=' "$P" | cut -d'"' -f2)}
SDK=${ANDROID_HOME:-$(grep -o 'android_sdk_path = "[^"]*"' "$HOME/.config/godot/editor_settings-4.7.tres" 2>/dev/null | cut -d'"' -f2)}
IFS=. read -r MA MI PA <<< "$VERSION"; PA=${PA%%-*}; PA=${PA%%+*}   # (a pre-release or build tag, 1.6.2-rc1 or 1.6.2+7, counts as 1.6.2)
[[ "$MA" =~ ^[0-9]+$ && "$MI" =~ ^[0-9]+$ && "${PA:-0}" =~ ^[0-9]+$ ]] || { echo "VERSION must be major.minor[.patch], not $VERSION"; exit 1; }
CODE=$((10#$MA * 1000000 + 10#$MI * 1000 + 10#${PA:-0}))
sed -i -e "s|^version/code=.*|version/code=$CODE|" -e "s|^version/name=.*|version/name=\"$VERSION\"|" "$P"
mkdir -p "$OUT"; rm -f "$OUT"/*.apk
"$G" --headless --path "$ROOT/godot" --import > /dev/null 2>&1 || true
# exported without Godot's own signing (it would sign before the files inside are put in order): the switch is turned for this alone
trap 'sed -i "s|^package/signed=false|package/signed=true|" "$P"' EXIT; sed -i 's|^package/signed=true|package/signed=false|' "$P"
"$G" --headless --path "$ROOT/godot" --export-release "Android" "$OUT/bare.apk" > "$ROOT/build/android-export.log" 2>&1 || true
[ -s "$OUT/bare.apk" ] || { echo "export failed, see build/android-export.log"; grep -iE "error|fail" "$ROOT/build/android-export.log" | grep -vi password | head -20; exit 1; }
# the dates inside: the day in the first line of the release's words, as the installer's (tools/build_windows.sh)
DAY=$(sed -n "1s/^# ${VERSION//./\\.} (\([0-9-]*\)).*/\1/p" "$HERE/notes.md")
[ -n "$DAY" ] || echo "note: tools/release/notes.md is not of $VERSION, so today's date goes in, and another machine would make another file"
python3 -I "$HERE/apk.py" sort "$OUT/bare.apk" "${DAY:-$(date +%F)}"
BT=$(ls -d "$SDK"/build-tools/* | sort -V | tail -1); KP=$ROOT/android/app/keystore.properties
if [ -f "$KP" ]; then
	prop() { grep "^$1=" "$KP" | head -1 | cut -d= -f2-; }
	YARR_STORE="$(prop storePassword)" YARR_KEY="$(prop keyPassword)" "$BT/apksigner" sign --ks "$ROOT/android/app/$(prop storeFile)" --ks-key-alias "$(prop keyAlias)" --ks-pass env:YARR_STORE --key-pass env:YARR_KEY \
		--alignment-preserved true --v1-signing-enabled false --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false --out "$OUT/Yarr07.apk" "$OUT/bare.apk"
	python3 -I "$HERE/apk.py" take "$OUT/bare.apk" "$OUT/Yarr07.apk" "$HERE/apk.sig"
else python3 -I "$HERE/apk.py" put "$OUT/bare.apk" "$HERE/apk.sig" "$OUT/Yarr07.apk"; echo "no signing key here: the signature made with the tested one (tools/release/apk.sig)"; fi
rm "$OUT/bare.apk"
"$BT/apksigner" verify --print-certs "$OUT/Yarr07.apk" > "$ROOT/build/android-signature.log" 2>&1 || { echo "the signature does not hold:"; head -5 "$ROOT/build/android-signature.log"; exit 1; }
grep -E "certificate (DN|SHA-256)" "$ROOT/build/android-signature.log" || true   # (only told: build-tools 37 says "V3.0 Signer: certificate DN" where 36 said "Signer #1 certificate DN", and the first 1.107.0 went out without its app for that)
"$BT/aapt2" dump badging "$OUT/Yarr07.apk" | grep -E "^package:|^sdkVersion|^targetSdkVersion|^uses-permission|^application-label:|^native-code" || true
echo "apk: $(du -h "$OUT/Yarr07.apk" | cut -f1)  version $VERSION (code $CODE)"
