# 국방온라인: 야르07

1인칭(3인칭으로도 바꿀 수 있는) 슈팅 게임입니다. 완전몰입형 가상현실이 나온 2028년의 다음 해, 국군 장병들이 매달 새 게임으로 훈련하는 때의 이야기입니다([이야기와 협동의 법칙](godot/STORY.md)). 제목은 1.108.0(2026년 12월)부터 "국방온라인: 야르07"이고, 영어 이름은 Military Service Online: Yarr07입니다. 그전에는 야르 07(영어로 Yarr! 07)이었습니다. 같은 게임이 여러 곳에서 돌아갑니다.

- 웹: 이 저장소의 GitHub Pages (`index.html`, `game.js`)
- claude.ai 아티팩트: 한 파일짜리 페이지 (`tools/build.sh`가 만드는 `build/yard07.html`)
- 안드로이드 앱: `android/` (인터넷 없이 돌아가는 가로 전용 앱, 설명은 [android/README.md](android/README.md))
- Windows 데스크톱판(Godot판, 완성판): [설치 파일 내려받기](https://github.com/wonbin641/legendary-octo-waffle/releases/latest/download/Yarr07-Setup.exe) ([GitHub 릴리스](https://github.com/wonbin641/legendary-octo-waffle/releases)의 `Yarr07-Setup.exe`, Windows 10/11 64비트, Forward+ 렌더러: Vulkan 또는 Direct3D 12). Godot 웹판은 가볍게 맛보는 판입니다
- 안드로이드 앱(Godot판, **테스트용**): [APK 내려받기](https://github.com/wonbin641/legendary-octo-waffle/releases/latest/download/Yarr07.apk) ([GitHub 릴리스](https://github.com/wonbin641/legendary-octo-waffle/releases)의 `Yarr07.apk`, 안드로이드 7.0 이상, 가로 전용, 약 150 MB). 휴대폰에서 이 링크를 눌러 받은 뒤 파일을 열어 설치합니다(처음에는 브라우저나 파일 앱에 "출처를 알 수 없는 앱 설치"를 허용해야 합니다). 예전 앱(`app.yard07.game`)이 깔려 있으면 그 위에 업데이트로 깔립니다. 이 게임은 PC에서 서비스하고(2026년 12월 17일), 앱은 상업용이 아니라 테스트용으로만 1.107.0부터 다시 만듭니다
- Godot판 코드 리뷰 묶음: [ZIP 내려받기](https://wonbin641.github.io/legendary-octo-waffle/download/yarr07-code-review.zip) (`download/yarr07-code-review.zip`, `tools/make_review_bundle.py`가 만듦). 다른 AI에게 코드 리뷰를 맡길 때 통째로 올립니다. 안에 안내(`00_REVIEW.md`), 분야별 코드 묶음, 소스 트리가 있습니다([godot/REVIEW.md](godot/REVIEW.md))

Godot 4로 옮긴 판이 따로 있습니다: [godot/](godot/README.md) (소스), `godot-web/` (웹 내보내기, GitHub Pages의 `/godot-web/`). 브라우저판과 같은 스테이지 8개, 같은 수치, 같은 저장 코드를 쓰고, Godot판에만 있는 스테이지 5(장난감 방)가 더 있습니다.

## 폴더

| 폴더 | 내용 |
|---|---|
| `download/` | 코드 리뷰 묶음(`tools/make_review_bundle.py`가 만드는 `yarr07-code-review.zip`)을 옮겨 둔 것. GitHub Pages에서 바로 내려받습니다. Windows 설치 파일(`Yarr07-Setup.exe`)과 안드로이드 앱(`Yarr07.apk`, 테스트용)은 여기가 아니라 [GitHub 릴리스](https://github.com/wonbin641/legendary-octo-waffle/releases)에 있고, `Yarr07-Setup.exe`라는 폴더는 옛 주소로 온 사람을 릴리스로 보내는 쪽입니다. 여기 있던 옛 앱(1.81.0)과 마이작의 것은 2026년 12월 26일에 지웠습니다 |
| `.github/workflows/release.yml`, `tools/release/` | 새 버전이 `main`에 올라오면 GitHub의 컴퓨터가 설치 파일과 안드로이드 앱(1.107.0부터)을 만들어 릴리스에 올리는 자동 작업(1.100.1). 시험한 파일과 바이트까지 같을 때만 올립니다 |
| `src/` | 게임 원본. `01_head.html`(CSS), `02_body.html`(화면 HTML), 그리고 기능별 자바스크립트 조각 31개. `three.min.js`는 앱에 넣는 three.js r128 |
| `tools/` | `build.sh`(조각을 하나로), `build_site.sh`(이 저장소 맨 위의 사이트 파일), `build_app.sh`(앱 파일), `subset_fonts.py` |
| `tests/` | Playwright로 돌리는 시험. `tests/run_all.sh`가 전부 만들고 모두 돌립니다 |
| `android/` | 안드로이드 앱 프로젝트와 글꼴 원본. 서명 키는 저장소에 없습니다 |
| `server/` | Godot판의 계정 서버(아이디 로그인, 진행 상황 저장): Cloudflare Workers + D1. 그리고 협동의 중계 서버(`server/coop/`, 1.112.0: 다른 집에 있는 친구를 방 번호로 이어 줌): Durable Object. 설명은 [server/README.md](server/README.md). 비밀값은 저장소에 없습니다 |

맨 위의 `index.html`, `game.js`, `minigame-claim.txt`는 `tools/build_site.sh`가 만든 결과물이고, GitHub Pages가 이 파일들을 보여 줍니다. 직접 고치지 말고 `src/`를 고친 뒤 다시 만드세요.

## 만들기와 시험

```bash
./tools/build.sh
```

```bash
./tools/build_site.sh
```

```bash
./tests/run_all.sh
```

시험에는 node와 playwright(크로미움 포함), 앱 파일을 만들 때는 python3과 `fonttools`, `brotli`가 필요합니다. 조각 파일은 `tools/build.sh`에 적힌 순서대로 이어 붙습니다.
