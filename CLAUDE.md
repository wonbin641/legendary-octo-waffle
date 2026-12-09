# 야르 07 (Yarr! 07) · Claude 작업 규칙

이 파일은 새 세션이 시작될 때 자동으로 읽힙니다. 긴 세션 하나에 쌓여 있던 규칙을 여기로 옮겼습니다.

## 프로젝트

- 지금 만드는 것은 `godot/`의 **Godot 4.7(GDScript) 판**입니다. 브라우저판(`src/`, three.js)을 옮긴 것이고, 스테이지 5·6 등은 Godot판에만 있습니다.
- 웹판(`godot-web/`), Windows 설치 파일(`download/Yarr07-Setup.exe`), Android 앱(`download/Yarr07.apk`)은 같은 코드에서 내보내기 설정(`godot/export_presets.cfg`)만 바꿔 만듭니다.
- 구조 안내는 `godot/REVIEW.md`(짧음)를 먼저 보세요. `godot/README.md`는 270 KB가 넘으니 **통째로 읽지 말고** `grep`이나 줄 범위로 필요한 부분만 읽습니다. 버그 목록은 `godot/BUGS.md`.
- 계정 서버는 `server/`(Cloudflare Workers + D1). 비밀값과 서명 키는 저장소에 없고 환경 변수로만 건넵니다.

## 용어 (이 판의 주인이 정함, 1.68.0)

- **이지 버전**(이지모드): 안드로이드 앱에 있던 **자동 사격**과 **좀비 시체 자동 사격**을 켠 판. 하드모드는 둘 다 끈 판입니다. 휴대폰·PC·웹 어디서든 고를 수 있습니다.
- **초기화면**: 게임을 켜면 처음 나오는 화면. 화면 가운데에 직사각형 상자 3개가 세로로 있습니다: 이지모드, 하드모드, 로그인. 로그인하면 바로 전에 하던 모드의 메인메뉴로 들어가고, 로그인하지 않고 이지모드·하드모드를 누르면 비로그인(게스트)으로 합니다.
- **메인메뉴**: 스테이지 지도(스테이지 판)가 있는 화면. 초기화면에서 모드를 고르면 들어옵니다.

## 건드리지 않는 것

- `src/`, 저장소 맨 위의 `index.html`·`game.js`(브라우저판과 그 결과물), `android/`는 고치지 않습니다.

## 브랜치와 내놓기

- 작업 브랜치는 `demon-maps`입니다.
- 내놓기는 `main`을 fast-forward 합니다: `git push origin demon-maps:main`.
- 끝난 작업은 묻지 말고 바로 내놓습니다:
  1. 버전 올리기(`godot/export_presets.cfg`의 `version/name`; 기능은 마이너, 고침은 패치)
  2. 웹판: `GODOT=... ./tools/build_godot.sh` → `godot-web/`(GitHub Pages)와 `build/godot-artifact/`, 마이작에 올리는 `download/Yarr07-myzak.zip`(시험: `node godot/tests/web_myzak.js`, 짝수 버전이거나 웹판·마이작 묶음을 바꿨을 때)
  3. Windows: `./tools/build_windows.sh` → `download/Yarr07-Setup.exe`
  4. Android: `VERSION=x.y.z ./tools/build_android.sh` → `download/Yarr07.apk`
  5. Linux 스모크 시험: `build/linux/Yarr07.x86_64 --headless -- --smoke`
  6. claude.ai 아티팩트 "Yarr 07 Godot"을 `build/godot-artifact/`로 새 버전 올리기
  7. 커밋은 지금까지처럼: 기능 커밋 하나("Stage 5: ... (1.48.0)", 영어, 본문에 무엇을 왜), 그다음 "Release x.y.z: web and Windows installer", "Release x.y.z: Android app"
- 기능을 바꾸면 `godot/README.md`의 해당 부분도 함께 고칩니다(버전 번호와 "이 판의 주인이 정함" 같은 출처를 적는 기존 방식 그대로).

## 시험

- **돌린 시험은 모두 통과해야 합니다.** 시험을 지우거나 느슨하게 만들지 않습니다.
- 사용자가 요청한 동작으로 바뀐 경우에만 기대값을 고칠 수 있습니다. 그때는 보고서에 적습니다.
- 새 기능에는 시험을 더합니다(보통 `godot/tests/run.gd`).
- **어떤 시험을 돌릴지 (이 판의 주인이 정함, 1.69.0)**: 시험이 많아져서, 모든 시험은 짝수 버전에서만 돌립니다.
  - 짝수·홀수는 버전의 가운데 숫자로 봅니다. 1.70.0과 1.70.1은 짝수, 1.69.0과 1.69.1은 홀수입니다.
  - 짝수 버전: 아래 주요 명령의 시험을 모두 돌립니다(웹·계정 시험까지).
  - 홀수 버전: 그 버전에서 고치거나 만든 것에 관련된 시험만 돌립니다.
    - 묶음만 돌리는 선택지: `run.tscn -- --only=accounts`(계정·초기화면), `touch.tscn -- --only=title`과 `aim.tscn -- --only=title`(초기화면), `fight.tscn -- --one="fight 5"`(한 판).
    - 관련된 묶음에 선택지가 없으면 그 시험을 통째로 돌리거나 선택지를 더합니다.
  - 내놓기 5단계의 Linux 스모크 시험(몇 초)은 내놓는 판이 켜지는지 보는 것이라 홀수 버전에서도 돌립니다.
  - 돌린 시험과 건너뛴 시험을 보고서의 "확인한 것"에 적습니다.
- 주요 명령(자세한 목록은 `godot/README.md`의 "만들기와 시험"):
  - `godot --headless --path godot res://tests/run.tscn` (기준 자료 비교, 1,100개 넘음)
  - `godot --headless --path godot res://tests/fight.tscn` (자동 플레이; 한 판만은 `-- --one="fight 5"`)
  - `xvfb-run ... res://tests/touch.tscn`, `res://tests/aim.tscn` (진짜 창 필요)
  - `node godot/tests/web_sound.js`, `(cd server && npm test)`

## 말투와 진행 방식

- 답과 상태 줄 모두 **한국어 해요체**로 씁니다.
- 대화가 압축(compaction)된 뒤에도 묻지 말고 이어서 합니다. 애매한 것은 스스로 정해서 진행하고, 다른 방법은 보고서에서 제안합니다.

## 보고서 형식

내놓은 뒤 한국어 보고서를 그림과 함께 남깁니다.

1. 첫머리: 무엇을 했는지 두세 문장
2. 링크: 웹판, Windows 설치 파일, Android APK, 아티팩트(버전 번호 포함)
3. 내용에 맞는 절. 예:
   - **모양** / **쏠 때** / **재장전** / **진열대 그림** (총·장난감 작업일 때)
   - **그대로 둔 것** (일부러 안 바꾼 것과 이유)
   - **하다가 고친 것** (작업 중 찾아서 고친 버그)
   - **확인한 것** (돌린 시험과 결과, 시험 수)
   - **성능** (프레임 시간, 그리기 호출 등 잰 값)

## 세션을 가볍게 쓰는 법

- **작업 하나에 세션 하나.** 기능 하나를 끝내고 내놓으면 새 세션을 엽니다. 규칙은 이 파일이 이어 줍니다.
- **그림은 꼭 필요한 것만** 보냅니다. 참고 사진·영상은 핵심 몇 장만, 보고서 그림도 절마다 한두 장이면 충분합니다. 그림이 쌓이면 세션이 느려집니다.
- 지난 작업이 궁금하면 대화를 길게 끌지 말고 `git log`, `godot/README.md`(grep), `godot/BUGS.md`를 봅니다.
