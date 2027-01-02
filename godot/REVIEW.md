# 국방온라인: 야르07 · Godot판 코드 리뷰 안내

다른 AI(또는 사람)에게 코드 리뷰를 맡길 때 함께 주는 안내입니다. 코드는 GitHub에 공개되어 있고
(<https://github.com/wonbin641/legendary-octo-waffle/tree/main/godot>), `python3 tools/make_review_bundle.py`로
올리기 좋은 묶음(이 안내, 분야별 코드 묶음 28개, 압축 파일 하나)을 `build/review/`에 만듭니다. 압축 파일은 `download/yarr07-code-review.zip`에도 써서
<https://wonbin641.github.io/legendary-octo-waffle/download/yarr07-code-review.zip>에서 바로 내려받을 수 있습니다(만든 때의 코드).
스테이지 1(부두)의 맵만 떼어 다른 AI가 다시 만들어 보게 한 묶음은 `download/stage1-map.md`입니다
(<https://wonbin641.github.io/legendary-octo-waffle/download/stage1-map.md>). three.js r128 HTML 보기 프로그램과 Godot 독립 프로젝트의
코드, 위에서 본 지도, 그림이 들어 있습니다(1.81.0 때의 코드). 이 판의 주인이 그 묶음으로 만든 "울트라" 판(`Stage1_Map_Ultra.md`,
원본 그대로 `tools/stage1_ultra/stage1-map-ultra.html`)을 받아 1.82.0부터 스테이지 1은 그 모습(눈 오는 밤)으로, 1.83.0부터 1-1과 1-2는 그 파일의 다른 분위기(1.85.0부터 둘 다 원본 밤)로
그립니다: `yard_ultra.gd`. 1.85.0부터 스테이지 1의 눈 위에 발자국이 남습니다: `bootprints.gd`.

## 한눈에

- 브라우저 1인칭 슈팅 게임 「야르 07」(three.js, 저장소의 `src/`)을 Godot 4.7(GDScript)로 옮긴 판입니다(1.108.0부터 제목은 「국방온라인: 야르07」). 브라우저판의
  스테이지 8개(1, 1-1, 1-2, 2, 3, 3-1, 3-2, 4)는 브라우저판과 같게 맞췄고(시험이 브라우저판에서 뽑은 기준 자료와 비교합니다),
  4는 이 판에서 4-1·4-2·4-3으로 나뉩니다(4-2의 벌과 4-3의 응애는 Godot판에서 더한 것). 스테이지 1-3(광선검 결투, 1.107.0), 스테이지 5(장난감 방과 팀 모드
  세 가지), 스테이지 6(네 종족의 세계: 6-1, 6-2, 6-A, 6-B)과 그 배경 음악은 Godot판에만 있습니다.
- **웹판은 1.119.0이 마지막입니다**(이 판의 주인이 정함, C-41). 아래의 웹판 이야기는 그때까지의 것이고, 코드와 도구는 남겨 두었습니다.
- **웹판, 다운로드판(Windows), 앱판(Android)은 코드가 하나입니다.** 셋 다 `godot/`의 같은 GDScript를 Godot의 내보내기
  설정(`godot/export_presets.cfg`)만 바꿔 만듭니다. 버전마다 다른 것은 렌더러, 빌드 스크립트, 그리고
  `OS.has_feature(...)`와 `Gfx.fplus`로 갈리는 몇 군데뿐입니다(아래 표).
- 크기(1.102.0): GDScript 226개 파일 약 114,900줄(8.8 MB), 시험 약 29,600줄(그중 `tests/run.gd`가 21,900줄, 최종 시험 `tests/final/final.gd`가 3,000줄). 한 번에 다 넣기
  어려우면 아래 묶음 0~27을 차례로 봅니다.

## 세 버전

| | 웹판 | 다운로드판 (Windows) | 앱판 (Android, 테스트용; 1.107.0부터 다시) |
|---|---|---|---|
| 받는 곳 | GitHub Pages `/godot-web/` | GitHub 릴리스의 `Yarr07-Setup.exe` (1.100.0까지 Pages `download/`) | GitHub 릴리스의 `Yarr07.apk` (예전 앱 `app.yard07.game` 위에 업데이트; 1.81.0까지 Pages `download/`) |
| 내보내기 설정 | "Web" (스레드 없음, 소리는 브라우저 샘플) | "Windows Desktop" | "Android" (Gradle 없이 템플릿 APK, arm64·armv7) |
| 렌더러 | Compatibility (WebGL2) | Forward+ (D3D12/Vulkan) | Compatibility (GLES3) |
| 만드는 법 | `tools/build_godot.sh` | `tools/build_windows.sh`, `tools/windows_installer.nsi` (NSIS) | `tools/build_android.sh`, `tools/release/apk.py` (서명 키는 저장소 밖, 환경 변수로만 건넴; 서명만 `tools/release/apk.sig`) |
| 이 버전에서만 도는 코드 | `OS.has_feature("web")`: `main.gd`(화면 배율·터치 감지(`Store.web_touch`: 주로 쓰는 포인터가 손가락일 때만, 1.71.0), 시험용 `window.__yarr` 다리), `store.gd`(localStorage), `snd.gd`의 `WEB_MIX`(브라우저 Web Audio 노드를 Godot 웹 런타임의 버스에 끼움: 패너, 압축기, 음악의 저역 통과, 음악 고리를 브라우저가 직접 돌리게 하는 패치), `ui.gd`(메일·클립보드), `world.gd`(웹판만의 낮은 품질 단계), `music.gd`(샘플 미리 만들기) | `Gfx.fplus`(Forward+일 때): `world.gd`(달 그림자 지도, 화질 사다리), `gfx.gd`, `moonshadow.gd`, `botlook.gd` | `OS.has_feature("mobile")`: `main.gd`(처음부터 터치, 화면 단위 `phone_ratio`, 뒤로 버튼 `back_action`, 백그라운드에서 일시정지, 카메라 구멍을 피하는 `insets_of`·`touch_rects_for`·`touch_buttons_for`), `store.gd`(자동 사격 기본값) |
| 버전에 맞춘 시험 | `tests/web_sound.js` (빌드된 웹판을 크로미엄에서) | 리눅스판의 `--smoke` (같은 데스크톱 코드) | `tests/run.gd`의 `_mobile()` |

앱판은 1.81.0 뒤로 만들지 않습니다(이 판의 주인이 정함, 12월 17일: PC에서만 서비스). 파일, 만드는 도구, 내보내기 설정, 앱에서만 도는 코드와 시험은 지우지 않고 남겨 둡니다.

터치 조작(가상 방향 패드, 버튼, 자동 사격·근접)은 휴대폰 브라우저와 앱이 같은 코드(`look_mode == "touch"`)를 씁니다.
`project.godot`의 `display/window/handheld/orientation`(가로), `application/config/quit_on_go_back`(뒤로 버튼은 게임이 받음),
`rendering/textures/vram_compression/import_etc2_astc`(안드로이드 내보내기가 요구)는 앱판에만 영향이 있습니다.

## 코드 묶음

묶음 하나는 AI와의 대화 하나에 올리기 좋게 약 130k 토큰(470 KB)을 넘지 않습니다. 그보다 큰 묶음은 스크립트가 함수의 경계에서
잘라 `part19_tests_1of7.md`, `part19_tests_2of7.md`처럼 나눕니다(지금은 시험 묶음이 일곱, 적과 AI·장난감 방·거실의 적·화면·소리 도구 묶음이 둘로 나뉩니다). 묶음은 서로 기대지
않으니 필요한 것만 골라 봐도 됩니다.

0. **플랫폼·빌드·저장·소리**: `project.godot`, `export_presets.cfg`, `main.tscn`, 빌드 스크립트 넷(`tools/build_godot.sh`,
   `build_windows.sh`, `windows_installer.nsi`, `build_android.sh`), 설치 파일과 앱을 GitHub의 컴퓨터가 만들어 릴리스에 올리는 `tools/release/release.sh`와 `.github/workflows/release.yml`(1.100.1: 시험한 파일과 바이트까지 같을 때만), 앱에 서명을 붙이는 `tools/release/apk.py`(1.107.0), 계정 서버(`server/src/index.js`, 코인 상점 `server/src/shop.js`(1.86.0), `schema.sql`, `wrangler.toml`), `store.gd`(설정·저장), `cloud.gd`(계정),
   `savecode.gd`(저장 코드), `meta.gd`(상점·대여·권장 스펙), `weapons.gd`, `custom.gd`(총 꾸미기), `snd.gd`(효과음과 버스),
   `music.gd`(배경 음악: 스테이지 1의 테마곡, 스테이지 2의 「문 두드리는 밤」(1.94.0), 스테이지 3·3-1·3-2의 「사바나의 난감한 조련사」(1.96.0), 스테이지 5의 행진곡과 5-3 거실의 왈츠, 종족 전투와 6-2의 음악, 4-2 여왕벌의 스킬 BGM(1.102.0, 틀고 맞추는 것은 묶음 3의 `queenmusic.gd`))
1. **게임 루프와 전투**: `main.gd`(화면 상태, 입력, 터치, 프레임), `pad.gd`(게임패드: 버튼이 대신하는 키의 표, 스틱 데드존, 버튼 이름, 1.71.0), `game.gd`(스테이지 진행, 처치·돈·결과), `player.gd`,
   `guns.gd`, `proj.gd`(유탄·로켓·적의 탄), `loot.gd`, `phys.gd`(충돌 상자·길 찾기 격자·광선), `picture.gd`(3D를 따로 그리는 뷰포트), `reward.gd`(보스 상자에서 나온 새 총과 6-A 전리품을 크게 보여 주는 카드), `errorwatch.gd`(스크립트 오류를 지켜봐 오류 카드를 띄움, 1.74.0)
2. **맵과 스테이지 1~4**: `world.gd`(스테이지 짓기, 조명, 품질; 스테이지 1·1-1·1-2·1-3의 부두), `yard_ultra.gd`(1.82.0: 스테이지 1을, 1.83.0: 1-1·1-2도 주인의 파일대로(분위기: 스테이지 1은 눈 오는 밤, 1-1·1-2는 1.85.0부터 원본 밤; 1.84.0까지 푸른 새벽, 비 온 뒤 밤): 그림 `art/stage1/`, 밤·바다·배, 가로등 빛 10개, 빛기둥, 눈과 안개 알갱이; 1.107.0: 주인의 말대로 바래고 녹슬고 반짝이지 않는 컨테이너와 크레인과 나무 상자, `CONT_SHADER`·`CRANE_SHADER`·`CRATE_SHADER`; 그림 굽기 `tools/stage1_ultra/`, 낡은 것들의 그림은 그 안의 `worn.py`와 `worn_yard.py`; 1.121.0: 낡은 노란 선과 바닥의 01, `LINE_SHADER`, 그림은 `worn_lines.py`), `cranewreck.gd`(곧 쓰러질 듯한 크레인 넷: 휜 기둥의 부딪히는 상자, 총알이 철판에서 멈추는 셈, 낮음의 가벼운 모양; 모양은 `tools/stage1_ultra/crane_wreck.py`; 1.121.0), `bootprints.gd`(스테이지 1 눈 위의 내 발자국, 1.85.0), `village.gd`(2), `rampart.gd`·`rampartart.gd`(2-1의 5 m 방벽과 벽 위·마당·벌판, 그 재질과 흐린 하늘; 1.102.0; 해 질 녘의 2-N도 이 파일이 지음), `gates.gd`(2-N의 부서지는 관문 셋)·`gunposts.gd`(2-N의 고정 기관총 아홉 자루: 자리, 도는 폭, 잡고 놓기, 모래주머니 진지)·`mgart.gd`(그 기관총 셋의 모델과 움직임, 1인칭의 손)(1.107.0), `ruins.gd`·`ruinsart.gd`(2-2의 폐허 도시: 부서지는 벽과 차, 고가도로, 거인과 좀비의 길, 비·번개·불, 그 재질; 1.102.0), `lab.gd`(3, 3-2), `safari.gd`(3-1), `ship.gd`(4-1·4-2·4-3의 한 척의 배: 부딪히는 상자, 문, 계단, 로봇의 자리), `shipart.gd`(그 배 안의 모습, 1.107.0: 주인의 복도를 본뜬 황금색 벽과 갈색 뼈대; 메시와 미리 계산한 빛은 `art/ship/`, 만드는 도구는 `tools/ship/`), `cutscene.gd`(들어갈 때와 나올 때의 컷신)
3. **적과 AI: 스테이지 1~4**: `enemies.gd`(사람·좀비와 공통 처리), `elderart.gd`(스테이지 1의 100명과 1-1의 99명인 할아버지 조직원의 모습과 몸짓: 주인의 그림대로 만든 몸, 뼈 43개, 디딘 자리에 서는 발, 두 손으로 겨누고 쏘기, 1.100.0, 1.107.0; 뼈의 자리는 `elderbones.gd`, 메시와 그림은 `art/elder/`, 만드는 도구는 `tools/elder/`), `saberart.gd`(스테이지 1-2의 100명과 1-1·1-3의 보스인 광선검 남자의 모습과 몸짓: 주인의 그림과 영상대로 만든 몸, 뼈 60개, 사람의 움직임 기록에서 온 베기와 달리기, 끊기지 않게 이어지는 움직임, 칼빛과 자취, 1.102.0, 1.107.0; 뼈의 자리는 `saberbones.gd`, 메시와 그림과 몸짓은 `art/saber/`, 만드는 도구는 `tools/saber/`), `wieldart.gd`(그가 광선검 말고 드는 총·방망이·단검·수류탄·화염방사기와 입는 것, 쥐는 자리와 자세와 쓰는 동작, 1-1의 헬멧, 1.107.0; 메시는 `art/wield/`, 만드는 도구는 `tools/wield/`), `manrig.gd`(할아버지와 그가 함께 쓰는 것: 백 명의 자세를 프레임마다 나눠 셈하고 그 사이를 고르게 잇기, 쓴 헬멧, 1.107.0), `zombieart.gd`(스테이지 2 좀비의 모습: 주인의 그림대로 깎은 몸과 뼈, 맞은 자리와 피, 1.84.0), `headpop.gd`(그 좀비의 머리가 터질 때 튀는 조각과 핏자국, 1.102.0), `horde.gd`(2-1의 좀비 200마리: 벽 앞 칸마다 쌓여 올라와 넘어오기, 무너지기, 시체, 뚫림, 1.102.0), `endless.gd`(2-N의 끝없는 웨이브: 2-1의 `Horde`를 이어받아 웨이브 계획, 관문 두드리기, 질주·덩치 좀비, 쉬는 때의 보급; 1.107.0), `colossus.gd`(2-2의 시체 거인이 싸우는 법: 공격, 무리의 울부짖음, 좀비를 먹고 회복, 급소, 둘레의 좀비)·`colossusrig.gd`(그 몸짓과 디딘 자리에 서는 발)·`colossusart.gd`(모델과 셰이더: 머리 200개와 팔 171개가 저마다 움직임; 뼈의 자리는 만들어진 파일 `colossusbones.gd`, 1.102.0), `animals.gd`(동물·고릴라·탈것), `rhinoart.gd`(스테이지 3·3-1·3-2 코뿔소의 모습과 몸짓: 주인의 사진대로 깎은 몸, 뼈 42개, 디딘 자리에 서는 발, 뿔로 받기, 1.98.0; 메시와 그림은 `art/rhino/`, 만드는 도구는 `tools/rhino/`), `zebraart.gd`(얼룩말의 모습과 몸짓: 주인의 영상대로 깎은 몸, 뼈 48개, 걷기부터 갤럽까지, 풀 뜯기, 안장, 1.99.0; `art/zebra/`, `tools/zebra/`), `lionart.gd`(사자의 모습과 몸짓: 주인의 사진대로 깎은 몸과 털 묶음을 겹겹이 얹은 갈기, 뼈 52개, 걷기부터 갤럽까지, 덮치기, 영상의 박자대로 하는 포효, 1.103.0; `art/lion/`, `tools/lion/`), `gorillaart.gd`(고릴라의 모습과 몸짓: 주인의 사진대로 깎은 몸과 털 묶음, 뼈 71개, 주먹을 짚는 걷기와 달리기, 영상의 박자대로 두 주먹으로 가슴 두드리기, 포효, 주먹, 돌진, 뛰어 내리찍기, 몸짓마다의 소리, 1.121.0; 두목과 졸개와 3-1의 것이 모두 이 몸; `art/gorilla/`, `tools/gorilla/`), `blood.gd`(동물이 맞으면 튀는 피: 방울, 바닥과 벽의 얼룩, 흘린 자국, 웅덩이, 몸의 상처, 1.99.0), `tameline.gd`(길들인 동물의 둘레에 긋는 초록 선: 그 동물만 따로 그린 작은 그림에서 가장 가까운 점을 찾아 다 그려진 화면 위에 그음, 1.104.0), `robots.gd`(우주선 로봇·보스 드론), `droneart.gd`(스테이지 4 드론 A의 모습·비행 몸짓·부서져 떨어지는 모션: 주인의 사진대로 지은 모델, 부분 23개, 1.100.0; 메시와 그림은 `art/drone/`, 만드는 도구는 `tools/drone/`)·`droneboom.gd`(그 폭발의 불·연기·불꽃·그을음·빛), `patrolart.gd`(스테이지 4 격투 순찰 로봇의 모습·몸짓·쓰러지기: 주인의 사진과 영상대로 지은 모델, 자세를 적은 숫자 44개에서 셈하는 뼈 23개, 1.107.0; 메시와 그림은 `art/patrol/`, 만드는 도구는 `tools/patrol/`)·`patrolfx.gd`(그 발차기의 금빛 가닥·불꽃·고리·먼지·불빛), `botlook.gd`, `bees.gd`·`beeart.gd`(4-2의 벌: 여왕벌과 수컷벌의 싸움, 수컷벌의 모습), `queenart.gd`(4-2 여왕벌드론의 모습·표정·몸짓·쓰러지기: 주인의 그림과 영상대로 지은 모델, 뼈 58개, 겹쳐 그리는 털, 1.102.0; 메시와 그림은 `art/queen/`, 만드는 도구는 `tools/queen/`)·`queenfx.gd`(그 스킬의 빛·번개·불길·꿀·꽃잎과 소리의 때)·`queenmusic.gd`(그 스킬의 BGM),
   `mite.gd`·`miteart.gd`(4-3의 보스 응애), `mitepal.gd`(살려 준 동료 응애, 1.77.0; 1.85.0부터 땅을 걷고 협동·자율 AI와 레이저 포인터 라이플, 1.121.0부터 넣어 두는 수납), `hpbar.gd`(모든 스테이지에서 머리 위에 뜨는 체력 막대)
4. **스테이지 5: 장난감 방**: `toyroom.gd`(방: 부딪치는 것과 쓰임), `roomart.gd`·`roomkit.gd`·`roomtex.gd`(방의 모습, 1.67.0), `catart.gd`(투석기의 모습과 던질 때의 움직임, 1.72.0), `lampart.gd`(책상 스탠드의 모습과 오르는 디딤판, 1.73.0), `roomlight.gd`(방이 가리는 빛을 방의 모양에서 미리 구워 둔 것 `data/room_light.res`, 1.81.0; 굽기는 `tests/room_light_bake.tscn`), 그 집의 주방인 5-1(안쪽 번호 17, 1.87.0)의 `toy_kitchen.gd`(부딪치는 것·장치·길)·`kitchen_art.gd`(모습, `roomart.gd`를 이어받음)·`kitchen_tex.gd`(그림)·`sinkwater.gd`(싱크대의 물: 떨어질 때의 물보라·물결·소리, 1.97.0)와 그 빛 `data/kitchen_light.res`(`room_light_bake.tscn -- --kitchen`), 그 집의 욕실인 5-2(안쪽 번호 19, 1.89.0; 1.92.0까지 5-3)의 `toy_bathroom.gd`(부딪치는 것·장치·고무 오리 보트·길)·`bath_art.gd`(모습, `roomart.gd`를 이어받음)·`bath_tex.gd`(그림)와 그 빛 `data/bath_light.res`(`room_light_bake.tscn -- --bathroom`). 5-2였던 뒷마당(안쪽 번호 18, 1.88.0)은 주인의 요청으로 1.92.0에 지웠고, 욕실과 거실이 빌려 쓰던 그림과 모양 함수는 `roomtex.gd`·`roomart.gd`로 옮겼습니다
5. **스테이지 5: 장난감 적**: `toyfoes.gd`(네 종류의 움직임과 기술), `toyart.gd`(플라스틱 군인), `toybot.gd`(태엽 로봇), `brickart.gd`(조립 블록 피규어), `figureart.gd`(액션 피규어), `toybreak.gd`(피 대신 부서지는 모습)
6. **스테이지 5-3: 거실**(안쪽 번호 20, 1.90.0; 1.92.0까지 5-4): `toy_living.gd`(부딪치는 것·장치: 괘종시계, 축음기, 벽난로, 피아노, TV·길·숨는 곳·상자), `living_art.gd`(모습, `roomart.gd`를 이어받음), `living_tex.gd`(그림), `living_fx.gd`(빛줄기·먼지·TV 빛·벽난로 불처럼 움직이는 것)와 그 빛 `data/living_light.res`(`room_light_bake.tscn -- --living`)
7. **스테이지 5-3: 거실의 적과 왈츠**: `living_foes.gd`(처음 나오는 장난감 적 아홉의 공통 틀: 맞은 부위, 예고, 멀리 갈수록 줄이는 메시), `waltz_clock.gd`(괘종시계의 3/4박자: 예고와 공격이 박에 맞음), `living/keepsake_art.gd`·`living/ks_base.gd`(모습의 바탕과 메시 줄이기), `living/ks_*.gd`(오뚝이·깜짝 상자·배틀 팽이·종이학·호두까기 인형·꼭두각시 곡예사·오르골 발레리나·비눗방울 개구리·마트료시카 대모의 모델과 움직임), `living/living_break.gd`(부서짐), `living/living_shots.gd`(쏘는 것), 균형 봇 셋 `tests/living_bots.gd`
8. **스테이지 5: 장난감 총과 던질 것**: `toys.gd`(장난감 총의 규칙), `darts.gd`·`pistoldarts.gd`·`tacks.gd`·`squirts.gd`·`bands.gd`(방 안을 날아가는 다트·압정·물줄기·고무줄), `rulerart.gd`(근접 공격의 30 cm 자),
   `throws.gd`·`throwart.gd`(던질 것 셋: 콩알탄·탄산음료 캔 폭탄·분필 지우개)
9. **스테이지 5: 장난감 총 모델 1**: `dartgunart.gd`(다트 권총), `waterart.gd`(펌프 물총), `nerfart.gd`(너프 블래스터), `capart.gd`(연발 딱총), `xbowart.gd`(압정 쇠뇌), `slingart.gd`(탱탱볼 새총)
10. **스테이지 5: 장난감 총 모델 2**: `laserart.gd`(레이저 포인터 라이플), `gatlingart.gd`(고무줄 개틀링건), `bottleart.gd`(병로켓 발사기), `torchart.gd`(장난감 화염방사기)
11. **스테이지 5: 팀전과 싸울 때의 화면**: `match.gd`(팀전 뼈대), `toymode.gd`(모드의 바탕), `mode_rush.gd`, `mode_escort.gd`, `mode_freeze.gd`, `toyhud.gd`·`toykit.gd`(스테이지 5의 HUD와 그 조각)
12. **스테이지 6: 네 종족의 팀전**: `realm.gd`(판의 진행), `realmmode.gd`(모드의 바탕), `races.gd`(네 종족의 수치), `realmkit.gd`(무기·Shift·룬 단검·연금 폭탄·궁극기), `realmai.gd`(나머지 아홉),
    `realmlook.gd`(보이는 것), `ultart.gd`(네 비기의 모습과 범위의 선; 드워프의 보상도 씀; 1.107.0), `realmhud.gd`, `law.gd`·`lawui.gd`·`racestage.gd`(스테이지 6의 법칙: 고른 종족 하나로 끝까지, 그 화면들과 보상; 1.101.0), `farscope.gd`·`farart.gd`·`farstage.gd`(엘프 보상 천리안 조준경: 배율과 사거리·렌즈 화면, 모델, 완주 화면의 그림; 1.101.0), `turretart.gd`·`runetower.gd`·`herotower.gd`(드워프의 거대 룬 포탑: 모델과 움직임, 설 자리와 막는 것, 드워프로 완주한 주인공이 스테이지 1~5에서 세우는 것; 1.102.0), `windwalk.gd`·`cloak.gd`(엘프로 완주한 주인공의 바람걸음: 적의 차례에 내 자리를 대신하는 것, 유리 같은 모습; 1.107.0), `warcry.gd`(오크로 완주한 주인공의 전쟁의 포효; 피의 갈증은 `enemies.gd`의 `drain`; 1.107.0), `wings.gd`·`wingart.gd`(악마로 완주한 주인공의 악마의 날개: 언제 펴고 접는지, 등의 날개; 높은 점프와 이단 점프와 활강은 `player.gd`의 `WING`·`_leap`·`_spreads`, 1인칭에서 보이는 날개 끝은 `view3.gd`의 `_wing_ends`; 1.107.0), `whisper.gd`·`whisperart.gd`(악마의 속삭임의 세 방식: 날아다니는 것을 모아 쏜 이에게 돌려보내기 둘과 시간정지(날아다니는 것마다 `halts`·`still`을 물음), 구체·물결·줄기·멈춘 것의 문자판과 네 글자; 1.107.0), `mode_lone.gd`(6-1과 6-B의 단독 모드), `mode_sanctum.gd`(성소 각인전), `mode_siege.gd`(비전 핵 공성전), `mode_plain.gd`(6-2 네 깃발 평원)
13. **스테이지 6: 종족의 모습과 6-1·6-2**: `raceart.gd`(네 종족의 모습), `folk.gd`(6-1에서 싸우는 엘프), `elfwood.gd`(6-1 은빛 경계림과 대마법사의 탑), `plain.gd`(6-2 네 깃발 평원)
14. **스테이지 6: 악마의 땅 6-A·6-B**: `demonroad.gd`·`fiends.gd`·`mode_raid.gd`·`raidloot.gd`(6-A 타락한 마탑의 진격로, 그곳의 악마, 토벌전과 전리품), `caldera.gd`·`calderafield.gd`·`hellfolk.gd`(6-B 심연의 흑요석 제단,
    그곳의 팀전, 혼자 싸울 때의 악마), `mode_plain_caldera.gd`·`mode_sanctum_caldera.gd`·`mode_siege_caldera.gd`(칼데라판 모드)
15. **화면: 메뉴와 HUD**: `ui.gd`(초기화면·메인메뉴·상점·편성·도감·설정·브리핑·결과, 오류 카드·작전 포기 확인), `titleart.gd`(초기화면의 컨테이너 강판·표지판·꼬리표 그림과 셰이더, 1.75.0), `hud.gd`, `tele.gd`(위험 알림의 색과 고리, 1.74.0), `tacmap.gd`(작전 지도), `codex.gd`(도감 자료), `bossbook.gd`(도감의 보스 칸에서 "자세히 보기"로 여는 보스 패턴 화면)·`bosspages.gd`(보스 열다섯의 그 글; 숫자는 싸움의 상수를 읽고, `tests/bossfights.gd`가 싸움과 견줌; 둘 다 (1.111.0))
16. **그래픽**: `gfx.gd`(메시·재질 도우미, 톤 매핑, 안개와 하늘의 셰이더: 하늘은 깊이로 알아봄, 1.99.1), `grade.gd`(마무리 효과), `moonshadow.gd`(달빛 그림자), `aoview.gd`(AO),
    `renderer.gd`(낮음은 OpenGL로, 나머지는 Forward+로 켜기; 안 되면 스스로 돌아옴)·`rehearsal.gd`(처음 보이는 것을 작전 판 뒤에서 미리 그려 셰이더를 만들어 두기; 둘 다 1.105.0, 설치 파일로 하는 게임만),
    `finest.gd`(설정에서 최고를 직접 고른 설치판에만 더하는 것: 비치는 바닥, 등불의 그림자, 먼 달·해 그림자, 고운 가림; 끄면 모든 값이 제자리로)·`lawn.gd`(그때 땅에 나는 짧은 풀: 그래픽 카드가 카메라 둘레에 되풀이해 놓고, 뒤에 있는 땅의 깊이로 그려서 아무것도 가리지 않음; 둘 다 1.106.0),
    `fx.gd`(효과와 입자), `fxlayer.gd`(장난감 방의 효과를 셰이더가 움직이는 층), `artkit.gd`·`meshkit.gd`(모양을 한 메시로 모으는 도구)
17. **손에 든 총 모델: 스테이지 1~4**: `gunmodels.gd`, `pistolart.gd`, `sgart.gd`, `m4art.gd`, `smgart.gd`, `sniperart.gd`, `glart.gd`, `lmgart.gd`, `rocketart.gd`, `armart.gd`(그 총들을 쥔 1인칭의 두 팔: 장갑과 소매, 1.106.0; 메시와 그림은 `art/arms/`, 만드는 도구는 `tools/arms/`),
    `gunsmoke.gd`(총 둘레의 연기), `muzzleflash.gd`(총구 불꽃)
18. **3인칭과 주인공**(1.95.0): `view3.gd`(등 뒤의 카메라, 조준선 아래로 눈을 돌리기, 무기를 주인공의 손에), `hero.gd`(몸짓: 발·손·쓰러지기를 계산으로), `heroart.gd`(남자와 여자 모델; 주인의 사진이 올 때까지의 임시 모델), `herostage.gd`(메인메뉴의 주인공 화면에 서는 그림)
19. **시험**: `tests/run.gd`(자동 시험), `tests/final/final.gd`(최종 시험: 50번 넘게 돌고 한 번도 실패하지 않은 검사, 1.74.0 뒤)와 `tests/final/final_aim.gd`(조준 시험의 최종 시험)·`tests/final/final_touch.gd`(터치 시험의 것, 1.90.0)·`tests/final/final_fight.gd`(자동 플레이의 것, 1.101.0), `tests/ledger.gd`·`tests/ledger.js`와 `tools/final_tests.py`(검사마다 돈 횟수와 실패를 `tests/final/ledger.json`에 적는 기록 장치와, 그것으로 최종 시험에 옮기고 되돌리는 도구), `tests/watch.gd`(엔진의 기록을 듣고, 검사가 알리지 않은 스크립트·엔진 오류나 검사를 하나도 알리지 않은 실행을 실패로 함, 1.76.1), `tests/fight.gd`(스테이지마다 봇이 싸우는 자동 플레이), `tests/touch.gd`(휴대폰 크기 창의 손가락), `tests/aim.gd`(정조준),
    `tests/cloud.gd`(게임의 계정 코드), `tests/web_sound.js`·`web_touch.js`(빌드된 웹판), `server/test/`(계정 서버). 커서 여러 파일로 나뉩니다.
20. **소리·음악·글꼴을 만드는 도구**: `tools/make_music.py`(스테이지 5), `tools/make_yard_music.py`(스테이지 1), `tools/make_realm_music.py`(종족 전투와 6-2), `tools/make_living_music.py`·`check_living_music.py`(5-3 거실의 「괘종시계 왈츠」를 만들고 소리 파일 그대로 검사, 1.90.0), `tools/make_village_music.py`·`check_village_music.py`(스테이지 2의 「문 두드리는 밤」, 1.94.0), `tools/make_savanna_music.py`·`check_savanna_music.py`(스테이지 3의 「사바나의 난감한 조련사」, 1.96.0), `tools/make_sounds.py`,
    `tools/render_sounds.js`, `tools/make_zombie_sounds.py`(스테이지 2 좀비의 신음·끙 소리·총알이 박히는 소리, 1.84.0), `tools/make_rampart_sounds.py`(2-1의 함성·떼 소리·부딪침·철조망·사이렌, 1.102.0), `tools/make_post_sounds.py`(2-N의 고정 기관총·탄띠 갈기·관문·웨이브의 나팔, 1.107.0), `tools/make_colossus_sounds.py`(2-2 거인과 무리의 울부짖음·먹는 소리·폐허의 비와 천둥, 1.102.0), `tools/make_giant_sounds.py`(스테이지 5-2의 보스 전격의 거인과 그 컷씬의 소리와 짧은 곡, 1.102.0), `tools/make_toy_font.py`(스테이지 5의 손글씨 글꼴) (소리를 만드는 법과 화면 소리의 목록은 `godot/AUDIO.md`, 1.74.0)
21. **스테이지 5-1: 주방의 적**(1.101.0; 앞 묶음의 번호가 바뀌지 않게 맨 뒤에 둠): `kitchen_foes.gd`(주방에만 나오는 장난감 적 열 종의 공통 틀: `toyfoes.gd`에서 넘겨받아 종류마다 나눠 주기, 배치, 맞은 부위, 예고, 뛰기와 날기, 멀리서 깨어나고 쫓아오기, 처음 만날 때의 한 줄), `kitchen/kk_base.gd`(종류마다 갖추는 함수의 바탕), `kitchen/kk_*.gd`(찍찍이 과일·사탕통 병정·한글 자석·설거지 비행접시·달걀 기사·젤리 곰·재채기 후추통·얼음 펭귄·물 먹는 새·압력밥솥 대왕의 규칙과 움직임)와 `kitchen/*_art.gd`(그 모습; 메시 줄이기는 거실의 `living/keepsake_art.gd`를 함께 씀), `kitchen/kitchen_shots.gd`(쏘는 것), `kitchen/kitchen_haze.gd`(김·불꽃·얼음·후추), `kitchen/kitchen_break.gd`(부서짐), `kitchen/king_bar.gd`(대왕의 띠)
22. **스테이지 최종장**: `vulcanart.gd`(최종장의 견인 발칸의 모습과 움직이는 부위, 1.102.0: 주인의 사진을 보고 눈으로 비율을 맞춘 모형, 메시 하나에 뼈 48개, 재질 36가지를 셰이더 하나로; 1.110.0부터 최종장1에서 주인공이 앉음; 메시와 그림은 `art/vulcan/`, 만드는 도구는 `tools/vulcan/`), `tests/vulcan_show.gd`(세워 놓고 찍어 보는 장면; 시험이 아님),
    `an2art.gd`(최종장 1의 적 복엽기 AN-2의 모습과 움직이는 부위, 1.102.0: 주인의 그림과 사진에 맞춘 모형, 메시 하나에 뼈 30개, 겉면은 색 그림 없이 무늬·이음매·표식의 지도를 셰이더가 읽어 그 자리에서 그림; 메시와 그림은 `art/an2/`, 만드는 도구는 `tools/an2/`), `tests/an2_show.gd`(땅에 세우거나 하늘에 띄워 찍어 보는 장면; 시험이 아님).
    `saetbyolart.gd`(최종장의 드론 둘, 정찰용 샛별-4와 공격용 샛별-9의 모습과 움직이는 부위, 1.102.0: 주인의 그림에 맞춘 모형, 메시 하나에 뼈 33~34개, 겉면은 AN-2처럼 지도를 읽어 그 자리에서 그림; 샛별-9의 미사일 여덟 발은 `launch()`로 하나씩 떨어져 나감), `jetvoice.gd`(샛별-4가 나는 소리, 1.110.0부터 샛별-9와 AN-2의 것도: 저마다 고리 셋을 방향·거리·출력으로 섞고 소리가 오는 시간과 도플러를 셈함), `tests/saetbyol_show.gd`(찍어 보는 장면과 영상; 시험이 아님); 메시와 그림은 `art/saetbyol/`, 만드는 도구는 `tools/saetbyol/`.
    `singungart.gd`(최종장의 신궁의 모습과 움직이는 부위, 1.110.0: 주인의 사진을 보고 눈으로 비율을 맞춘 겉모습만의 모형, 메시 하나에 뼈 다섯, 발칸의 셰이더를 함께 씀; `launch()`가 날아갈 탄 하나를 돌려줌), `soldierart.gd`(그것을 2인 1조로 다루는 공군 병사 둘: 메시 하나씩에 뼈 43개, 미리 풀어 둔 자세의 표를 읽어 이음(손은 손잡이에, 눈은 접안부에), 발걸음·숨·눈 깜빡임·말하는 입은 그 위에 얹음; 흰 마스크를 썼고 얼굴은 지어낸 것), `tests/singung_show.gd`(찍어 보는 장면과 영상; 시험이 아님); 메시와 그림은 `art/singung/`, 만드는 도구는 `tools/singung/`
23. **스테이지 5-2: 보스 "전격의 거인"과 컷씬**(1.102.0; 보스전의 규칙은 아직 없음): 모두 `giant/`에 있습니다. `giant_art.gd`(모델과 살갗의 셰이더: 거리마다의 메시 셋, 뼈 77개, 표정과 살이 밀리는 표; 메시와 그림은 `tools/giant/`가 만든 `art/giant/`), `giant_bones.gd`(뼈의 자리; 도구가 만드는 파일), `giant_pose.gd`(자세를 짧은 말로 짓기), `giant_moves.gd`(걸음·앉기·주먹의 표), `giant_fx.gd`(김·먼지·전격·튀는 조각; 셰이더가 움직임), `giant_film.gd`(컷씬: 장면·카메라·빛·소리·대사의 표 `SHOTS`·`EVENTS`·`LIGHT`와 그것을 돌리는 것), `giant_city.gd`(무너지는 도시), `giant_room.gd`(`toyroom.gd`가 그리는 그대로 지은, 부서지는 장난감 방). 틀고 건너뛰고 무대를 돌려놓는 곳은 `cutscene.gd`(`start_giant`, `_giant`, `end_film`)와 `main.gd`의 `enter_play`입니다.
24. **스테이지 1-3: 광선검 결투**(1.107.0): `duel.gd`(규칙과 보스의 머리: 베기·막기·받아치기·피하기, 막힌 베기의 튕김(1.121.0), 보스의 네 공격과 알림, 이지모드의 도움), `duelist.gd`(보스의 몸: `saberart.gd`의 광선검 남자를 이어받아 자세와 미끄러지는 발과 공격마다의 몸짓을 더함), `duelring.gd`(컨테이너로 둘러싼 결투장), `duelmarks.gd`(바닥의 알림, 칼이 부딪치는 빛), `duelopen.gd`(시작 장면), `saberhand.gd`(내 손과 칼, 1인칭과 3인칭), `duelhud.gd`(화면과 터치 단추). 게임이 부르는 곳은 `Game.begin`, `Guns.update`, `Enemies.update`이고, 지켜보는 응애는 `mitepal.gd`의 `_watching`입니다.
25. **스테이지 최종장1: 강릉 공군 기지**(1.110.0): 모두 `final/`에 있습니다. `airbase.gd`(곳: 지어낸 기지, 노리는 건물 여섯, 폭격의 자국, 놓아주기), `basekit.gd`(건물·언덕의 진지를 짓는 것), `jetnear.gd`(주기장의 전투기: 가까운 것, 먼 것, 그림자), `airbaseart.gd`(그 재질과 하늘·바다·나무; 그림은 `tools/airbase/`), `airboom.gd`(폭발·연기·불: 한 장 한 장의 길을 그래픽 카드가 셈함), `flak.gd`(발칸포 자리: 포가 눈을 따라가기, 총알, 앞서 겨눌 자리, 탄띠의 1분과 열), `mount.gd`(언덕의 다섯 자리와 그 발칸), `battery.gd`(발칸 사기와 군인 고용, 저장의 `flak`), `batterycard.gd`(출동 준비의 그 카드), `gunner.gd`(고용한 군인이 고르고 쏘는 법), `ridgecrew.gd`(탄통을 나르는 장전병 둘, 보이기만 함), `tarp.gd`(사지 않은 발칸의 덮개), `airraid.gd`(물결의 표 `WAVES`, 적의 수치 `KINDS`, 일곱 가지가 하는 일, 신궁, 기지 방어도), `raidart.gd`(작은 드론 셋·낙하산병·폭탄의 메시), `jetart.gd`(영상 속의 폭격기, 타 버린 전투기), `finalhud.gd`(싸움 화면·레이더·터치 버튼), `basemap.gd`(작전 지도), `raidvoice.gd`(벌판의 거리와 늦게 오는 소리), `finalmusic.gd`(세 층의 음악), `finalfilm.gd`(30초 영상: 장면 `SHOTS`, 대사 `SAID`). 플레이어를 자리에 앉히는 것은 `player.gd`의 `seat`, 키는 `main.gd`의 `seat_key`(앉아 있을 때)와 `_ride`(앉기·내리기·사기), 영상을 트는 곳은 `cutscene.gd`의 `start_final`입니다. `tests/final_show.gd`(찍어 보기)·`raid_bot.gd`(솜씨를 정한 봇)·`gun_cover.gd`(포가 화면을 가리는 몫)는 시험이 아닙니다.
26. **스테이지 최종장2: 강릉 앞바다 해안 진지**(1.121.0, 밤의 발칸): 모두 `final/`에 있고 최종장1의 것을 이어받습니다. `coast.gd`(곳: `Airbase`를 이어받은 `Coast`; 언덕, 발칸 넷과 모래주머니, 신궁포대와 계단과 울타리, 걸어갈 수 있는 땅과 막이; 메시와 구운 빛은 `tools/coast/`가 만든 `art/coast/`), `coastland.gd`(땅의 높이와 물까지의 거리를 적어 둔 그림을 읽음), `coastart.gd`(그 재질과 바다와 하늘과 눈발), `coastmap.gd`(지도), `night.gd`(`NightSky`: 떠 있는 조명탄과 불의 목록, 한 곳에 빛이 얼마나 닿는지 `on()`), `nightlook.gd`(그 빛을 모델들에 곱하는 재질), `nightraid.gd`(`AirRaid`를 이어받은 싸움: 일곱 대목 `PARTS`, 적 `FOES`, 무전, 조명탄, 보이는 것 `seen()`), `raiderart.gd`(전투기의 모습), `rescue.gd`(비호 넷의 도착과 쏘기와 끝), `bihodrive.gd`(그 넷이 언덕까지 오는 길: 시계만으로 자리가 정해짐), `nightfilm.gd`(여는 영상), `nighthud.gd`(화면). 비호의 모델은 `scripts/bihoart.gd`(`BihoArt`; 만드는 것은 `tools/biho/`)이고, 결과 화면 앞에 비호를 보여 주는 장면은 `coast.gd`의 `LAST`를 `Main._last_look`이 컷씬으로 틉니다. 음악은 `finalmusic.gd`의 셋째 묶음입니다. 봇은 `tests/raid_bot.tscn -- --stage=30`, 볼 때는 `tests/final_show.tscn -- --stage=30`, 말할 글을 뽑는 것은 `tests/night_lines.gd`.
    **걸어 다니는 강릉 공군 기지**(맵만 보관함, 1.121.0): 역시 `final/`에 있습니다. 1.119.0까지의 최종장2(지상전)가 쓰던 곳이고 스테이지는 지웠습니다. `field.gd`(`Airbase`를 이어받아 미리 지은 메시와 구운 빛을 세움, 화질의 단계를 따라 풀과 보이는 거리를 바꿈), `fieldart.gd`(그 셰이더와 그림, `grade()`가 낮음·보통·고움의 셋), `fieldland.gd`(땅의 높이; `tools/field/ground.py`와 같은 셈), `fieldways.gd`(1 m 칸의 길 찾기), `covers.gd`(숨을 자리: 미리 셈한 표를 읽음), `fieldmap.gd`(지도의 그림). `trooperart.gd`(군인들의 모습과 몸짓)는 최종장1에서 고용한 군인이 씁니다. 볼 때는 `tests/final_show.tscn -- --stage=26`.
27. **협동**(1.112.0, 이 판의 주인이 정함: 최대 네 명이 방장의 게임을 함께): 모두 `coop/`에 있습니다. `coop.gd`(자동 로드 `Coop`: 방, 서로 건네기, 편지), `wire.gd`(전하는 길: 같은 공유기는 ENet, 다른 집은 중계 서버, 방 번호 하나로 둘 다), `crew.gd`(함께 싸우기: 적마다 누구를 노리고 누가 돌보는지, 맞은 것, 돈의 몫, 쓰러지기·코인·끝),
    `friend.gd`(친구의 몸과 총; 적의 차례에 나 대신 서는 `Stand`), `part.gd`(스테이지마다 제 것의 바탕)와 `heap.gd`(2-1·2-N의 산), `giant.gd`(2-2의 거인), `beasts.gd`(3·3-1·3-2의 동물·우리·타기·감시탑), `ship.gd`(4-1·4-2·4-3, 1.113.0), `toys.gd`(5·5-2의 장난감과 모든 장난감이 함께 쓰는 것)·`toykitchen.gd`(5-1)·`toyliving.gd`(5-3), `raid.gd`(최종장1의 공습과 저마다의 발칸, 1.114.0), `nightcrew.gd`(최종장2의 밤, 1.121.0: `raid.gd`를 이어받음), `realm.gd`(6-1과 6-B의 친구의 종족 전사, 1.115.0), `tower.gd`(6-A)·`plain.gd`(6-2)와 그 바탕 `hosted.gd`(상대는 방장의 게임만 생각함, 1.116.0), `play.gd`(메인 장면에서 달라지는 것: 멈추지 않는 메뉴, 기다리기, 구경하기), `camp.gd`(스테이지가 끝난 뒤 모두가 서는 내무반, 1.118.0; 싸움이 아니라서 `Coop.crew`는 비어 있음), `coopui.gd`·`coophud.gd`(화면). 돈과 코인은 저마다 자기 저장의 것이고(`store.gd`의 `own`·`purse`·`pay`), 빌려 온 방장의 저장(`Store.away`)에는 진행만 있습니다(1.118.0). 서로 건네는 것은 계정 서버가 옮깁니다(1.120.0): `Coop.give` → `Cloud.give` → `../server/src/give.js`, 친구의 게임에는 이름만 가고(`HAND`) 얼마인지는 서버에 묻습니다(`Cloud.give_state`).
    중계 서버는 `server/coop/`(Cloudflare Workers의 Durable Object), 시험은 `tests/coop_check.js`(게임 두 벌~네 벌을 정말로 켜서 이어 놓고 싸우게 함)와 `tests/coop.gd`·`coop_show.gd`, 규칙의 검사는 `run.gd`의 `_coop`
28. **스테이지 8: 한반도 전쟁**(1.117.0, Godot판에만; 이기고 지는 것이 없는, 최종장의 시네마틱을 찍는 시뮬레이션): `korea.gd`(입체 지도: 땅의 높이, 길, 도시, 휴전선), `koreaart.gd`(그 모습과 작전 지도의
    그림), `war.gd`(두 편 200개 부대의 싸움: 난수 번호가 같으면 전쟁도 같음), `wartown.gd`(건물이 부서지는 것), `warair.gd`(비행기와 미사일), `warsea.gd`(해군과 상륙), `warnuke.gd`(핵폭발), `warwin.gd`(깃발·
    백기·평양의 행진), `warfx.gd`(연기·불·빛), `warart.gd`·`warseaart.gd`(모형들), `warsky.gd`(날씨), `warsubs.gd`(영화 자막), `warmusic.gd`(세 곡), `warcam.gd`(카메라와 카메라 길), `warui.gd`(감독의 책상),
    `soldiers.gd`와 `data/soldiers*.json`(지휘관 200명), `koreaui.gd`(지휘관 명부: 메인메뉴·브리핑·일시정지·T). `main.gd`의 상태는 `"war"`입니다(`_go_war`, `_war_step`). `tests/korea_show.gd`·`war_film.gd`는 찍어 보는 도구, `stage8_speed.gd`는 빠르기를 재는 도구입니다.
29. **스테이지 8-1 주석궁, 8-2 내무반**(1.117.0, Godot판에만): `palace.gd`(700 m의 궁전: 문, 광장, 계단, 대전, 옥좌, 승강기, 전망대; 호위병과 김정은의 자리와 문), `palaceart.gd`(대리석·금·카펫의 셰이더), `leaderart.gd`(김정은과 두
    동상의 메시), `trooper.gd`(호위병과 그가 몸을 움직이는 법: 주인공의 뼈), `troopart.gd`(옷). 그가 쓰러지면 `Main._conquest`가 스테이지 8을 지어 점령의 결말을 보여 줍니다. `barracks.gd`는 내무반입니다(싸움 없음; 전우 열아홉, 대사는
    `data/barracks.json`). `tests/palace_bot.gd`는 세기를 재는 봇입니다.
30. **따로 받는 묶음**(1.110.0의 최종장, 1.117.0에 스테이지 8과 2-2): 웹판의 데이터가 100 MiB를 넘지 않게 큰 것을 떼어 둡니다. 무엇이 어느 묶음인지는 `packlist.gd`의 표 하나가 정하고, 받고 기다리는 창과 최종장을 미리 읽는 것은
    `stagepack.gd`, 만드는 것은 `tools/stage_packs.sh`입니다. 다른 판에는 모두 게임 안에 있습니다.

## 읽을 때 알아 둘 것

- 자동 로드: `Phys`(충돌·길 찾기), `Snd`(효과음), `Store`(설정·저장), `Music`(배경 음악), `Cloud`(계정), `Coop`(협동의 방, 1.112.0).
- 한 프레임: `main.gd`의 `_process` → `tick` → player, guns, enemies, proj, loot, game, fx, world 순서로 `update`(스테이지 5·6에서는
  player 다음에 그 장소: `world.toy`, `wood`, `plain`, `road`, `altar`).
  화면 상태는 `main.state`(menu, brief, playing, paused, down(쓰러진 순간), ask(응애의 질문), cont(이어하기, 1.80.0), cutscene, gameover)입니다. state가 menu일 때 `ui.cur`가 "title"이면
  초기화면(게임이 열리는 화면: 이지모드·하드모드·로그인, 1.68.0), "menu"면 메인메뉴(스테이지 판)입니다(`main.to_title`, `main.to_menu`).
  이지모드·하드모드는 `Store.mode()`, 그 효과는 `main.apply_settings`(자동 사격(스테이지 6에서는 `realmkit.gd`의 `by_itself`, 1.107.0), 좀비 시체 자동 사격, 컴퓨터 이지모드의
  화면 흔들림 없음 `Guns.calm`)에 있습니다. 안드로이드 앱과 태블릿은 `Store.easy_only`(이지모드만, "게임시작" 상자 하나).
  진행 상황은 모드마다 따로입니다(1.70.0): 저장 맨 위가 지금 모드의 것(`save.top`), 다른 모드는 `save.stash`, 바꾸기는
  `Store.align`(스테이지 중에는 안 함), 둘 다 읽기는 `Store.by_mode`(계정의 비교 `Cloud.shape`도 이것으로).
  모드 상자의 "누구를 위한 모드인지"(1.69.0)는 `Ui.TITLE_HINT`: 마우스는 0.3초 뒤 `Ui._title_hover`·`title_tick`, 키보드는
  `Ui._title_focus`, 휴대폰 브라우저는 상자 안의 작은 줄(`Ui.title_sub`)입니다(1.70.0).
  무적은 개발자 모드가 아니면 판이 끝날 때와 게임을 켤 때 꺼집니다(`main.god_off`, `Store._ready`, 1.70.0).
- 코인(1.80.0, 주인이 정함): 혼자 하는 싸움에서 쓰러지면 `Game.over`가 판을 끝내지 않고 이어하기 화면(`main`의 "cont",
  `Ui.show_cont`)을 띄웁니다. 그동안 그 판의 돈과 빌린 총은 그대로이고, 포기나 10초(`Game.give_up`)에야 몰수되며, 코인을 쓰면
  (`Game.use_coin` → `revive`, `Enemies.coin_push`, `Fx.revive_burst`, `Ui.revive_fx`) 그 자리에서 일어납니다. 코인 수는 저장의
  `coin`(처음 날과 기기마다 쓴 수: `Store.coin_fix`·`coin_count`·`coin_merge`)에서 세고, 두 모드가 함께 쓰며(`Store.SHARED`),
  계정의 기기끼리는 `Cloud._coin_merge`로 묻지 않고 합칩니다.
- 코인 상점(1.86.0, 주인이 정함: 1개 500원, 3개 1달러; 1·3·10·30·100개): 메인메뉴 레일의 여덟째 줄(`Ui.open_coins`·`render_coins`).
  결제는 서버(`server/src/shop.js`)의 결제 페이지에서 토스페이먼츠로 하고, 게임은 주문(`Cloud.order`)을 보내며 브라우저를 연 뒤
  결제됐는지 묻기만 합니다(`Cloud.order_state`, `Ui.coins_tick`·`coins_wake`). 산 코인은 저장의 `coin.buy`(시험 결제는 `tbuy`)에
  서버가 넣고(`putBuy`·`withPaid`: 게임이 보낸 것은 쓰지 않음), 기기는 그 가운데 쓴 수(`spent`·`tspent`)만 셉니다(`Store.coin_paid`·
  `use_coin`: 무료 코인부터). 게스트에게는 남지 않습니다(`Store.coin_own`, `Cloud._guest_coins`). 키를 넣기 전까지 상점은 닫혀 있습니다.
- 코인 내역(1.91.0, 주인이 정함): 코인 상점 아래의 "코인 내역"(`Ui.open_coinlog`·`render_coinlog`). 줄은 `Store.coin_history`가
  만듭니다: 처음 5개(저장의 `coin.t0`), 날마다의 무료 코인(한국 시각 자정), 쓴 코인(저장의 `coin.log`: 시각·스테이지·종류, 최근
  100번, `Store.use_coin(stage)`가 쓰고 `_log_fix`·`coin_merge`가 다듬고 합침), 산 코인과 환불(서버가 `GET /shop/orders`로 줌,
  `Cloud.orders`). 옛 게임이 `log`·`t0` 없이 올려도 서버의 `withPaid`가 그전 것을 지킵니다.
- 기록과 순위(1.93.0, 주인이 정함): 쓴 코인이 적은 순, 같으면 빠른 순으로 스테이지와 모드마다 다섯까지(`Store.rec_add`·`records`·`rec_before`).
  저장의 `rec`(이름마다 글 하나: "코인,초,날;…")이고 `best`는 늘 1위의 시간이라 게임 곳곳과 옛 게임이 전처럼 읽습니다. 판이 끝날 때
  `Game._keep_record`가 넣고, 결과 화면(`Ui._over_recs`)과 메인메뉴의 "최고 기록" 칸·기록 창(`Ui._rec_cell`, `render_records`)이 보입니다.
- 스테이지 2의 음악(1.94.0, 주인이 준 설계서대로): `music.gd`의 `z` 세트. 돌아다닐 때 88 BPM(`z`), 싸울 때 124 BPM(`zh`)의 두 벌이고
  바람(`z_cabin`)은 한 벌이 두 벌 위로 이어집니다. 네 상태(`idle`·`near`·`hunt`·`breach`)는 `_z_next`가, 다음 박에 들어가고 두 마디마다의
  경계에서 나오는 일은 `_z_cue_set`·`_z_open`·`_z_switch`가 합니다. 마을이 알려 주는 것(가까운 좀비, 뚫림)은 `main.gd`의 `village_now`입니다.
- 스테이지 3·3-1·3-2의 음악(1.96.0, 주인이 준 설계서를 참고함): `music.gd`의 `s` 세트. 24마디 한 곡(네 층)이고, 상황에 맞는 마디로 건너뜁니다. 어디로 언제
  갈지는 `_s_plan`(다음 반 마디나 마디 줄), 다른 한 벌을 그 자리에 미리 틀어 두고 바꾸는 일은 `_s_cue_to`·`_s_open`·`_s_switch`, 구간은 `S_PARTS`·`s_part_at`·
  `_s_enter`, 층의 크기는 `_s_mix`가 합니다. 동물이 알려 주는 것(덤비는 동물, 탈 수 있는 동물, 길들임)은 `main.gd`의 `savanna_now`입니다.
- 스테이지 2-1(1.102.0, 주인이 정함: 5 m 방벽에 좀비 200마리가 쌓여 올라오고 벽 위에서 막음): 벽 밖의 좀비가 하는 일은 모두 `Horde.tick`이 합니다(`Enemies.update`는
  `e.mob`이 있으면 건너뜀). 벽 앞은 칸(`NX` × `NR`)이고, 칸마다 `stack`(아래부터 선 좀비), `mound`(시체의 높이), `tops`(둘의 합)입니다. 좀비 하나의 상태는 `WAIT`·`RUN`·`HOLD`·`STEP`·
  `GRAB`·`HAUL`·`LAND`·`FALL`·`LIE`이고, 벽 안에 내려서면 `_free`가 `e.mob`을 비워 스테이지 2의 좀비로 돌려놓습니다. 산 넷의 높이와 밀어붙이는 세기는 `_heaps`(`high`, `drive`), 지는 법은
  스테이지 2와 같고(`Game.bitten`·`Game.poison`; 1.107.0, 주인이 정함), `_within`은 벽 안의 수를 5마리와 10마리에서 알리기만 합니다(`ALARM`; 2-N은 `limit` = 30에서 지고 `forgive`가 코인). 화면의 띠는 `Hud._heaped`, 지도의 산은 `TacMap._heaps`입니다. 싸움의 난수는 `R`(시작할 때 게임 난수 하나로 씨앗을 정함)만 씁니다.
- 스테이지 2-N(1.107.0, 주인이 정함: 2-1의 맵에서 끝없는 웨이브, 영내의 기관총 진지에 엎드려서 쏘기, 고정 기관총 포대 여럿): `Endless`가 `Horde`를 이어받고 `rampart.more`가 참입니다.
  웨이브의 수와 빠르기는 모두 `Endless.plan(k)` 하나이고 브리핑·도감·배너의 숫자가 거기서 나옵니다(시험이 견줌). 상태는 `Horde`의 것에 `DOOR`(관문 두드리기)와 `PASS`(지나가기)를 더했습니다.
  고정 기관총을 잡으면 `guns.post`와 `player.post`가 그 자리의 `GunPosts`이고, 그동안 `guns.cur`는 `hmg`·`hmg2`·`gpmg`(`Weapons.EXTRA`)이며 탄과 열은 총마다의 `Post.st`입니다(`Guns.wstate`와 같은 모양).
  걷기 대신 `GunPosts.hold`가 자리를 잡아 주고, 그림은 `MgArt.pose`가 숫자(쏜 때, 갈기의 진행, 열)만 받아 그립니다. 꿰뚫는 탄은 `Guns._pierce`입니다(같은 좀비는 한 번만).
  2-N은 클리어가 없습니다(`Store.clearable`이 뺌): 막은 웨이브마다 `Game.wave_held`가 돈을 확정하고 `Store.run_put`이 `save.runs`에 적습니다. 싸움의 난수는 `Horde.R`만 씁니다.
- 벽 안의 좀비가 찾아오는 길(2-1과 2-N, 1.107.0): `Rampart.flow_at`이 발판·초소·마당의 자리를 걷는 칸의 물음으로 바꾸고 `Rampart.straight`가 똑바로 갈 수 있는지 봅니다. 벽 위나 마당의 막이를 옮기면
  `--only=endless`가 두 스테이지의 여덟 자리에서 찾아오는지 다시 봅니다.
- 스테이지 2-2(1.102.0, 주인이 정함: 좀비 수백 마리가 뭉친 거인, 울부짖으면 온몸의 좀비가 함께, 주변 좀비를 먹고 회복): 거인은 `Enemies`의 적 하나(`Foe.big`)이고
  그 몸은 `ColossusRig`(뼈 43개)와 `ColossusArt`(메시 셋: 살, 머리, 팔)입니다. 총알은 뼈가 든 막대와 머리에 맞습니다(`Colossus.ray`; 상자나 물리 엔진 없음). 머리 200개는 셰이더가 돌리는 그대로 `skull()`이 다시 셈한 타원(`SKULL`)이라(1.107.0), `ColossusArt.FOLK_SHADER`의 고갯짓을 고치면 `skull()`도 고칩니다.
  둘레의 좀비는 스테이지 2의 좀비이고, 거인을 따르는 동안에는 `Enemies.update`가 아니라 `Colossus.tick`이 움직입니다(`Dead.st`: 오기, 맴돌기, 미끼, 쫓기,
  손, 입, 날기). 때리는 순간은 모두 `ColossusRig.HITS`의 초이고, 어디까지 닿는지는 `Colossus`의 상수입니다(도감과 도움말의 숫자도 그 상수에서 나옴). 울부짖음은
  `in_the_open`(머리와 무릎이 둘 다 거인의 입에서 보임)일 때만 다칩니다. 벽을 옮기거나 더하면 숨을 곳을 시험이 다시 잽니다(`--only=colossus`의 도시 검사). 거인의 메시는
  `Gfx.LAMPLESS` 층에만 있습니다: 등불의 빛을 받지 않고(가까운 불 셋을 `Ruins._light_him`이 셰이더에 줌), 등불의 `light_cull_mask`와 `aoview.gd`의 `SOLID`가 그 층을 압니다. 그 층의 것은 `MoonShadow.caster`가 그림자 드리우는 층에 붙이지 않습니다(붙었다 떨어지면 엔진이 등불을 떼어 주지 않음; 1.105.0).
- 협동(1.112.0, 주인이 정함): 게임마다 싸움을 통째로 돌리고, 서로 맞아야 하는 것만 알립니다. 적마다 노리는 사람(`Foe.whom`)을 방장이 정하고, 노려지는 사람의 게임이 그 적을 돌보며(`Crew.keeps`) 나머지는 그 자리로 끌려갑니다(`Crew.pull`).
  맞은 것은 "같은 일을 저쪽에서도 한 번 더"로 알립니다(`Enemies.damage` → `Crew.hit`). 내가 다치는 것은 내 게임만 정합니다. 혼자 하는 게임은 하나도 달라지지 않아야 하므로 모두 `enemies.crew != null`, `co.on()`, `Store.away` 뒤에 있습니다.
  팀원의 게임에서 그동안의 저장은 방장의 진행(`Store.GUESTS`)에 제 가방(`Store.BAG`: 돈, 물건, 총; 1.119.0)을 얹은 손님용이고(`Store.visit`), 나갈 때 제 것으로 돌아옵니다(`Store.come_home`). 되는 스테이지는 `Crew.PLAYED`입니다.
- 설치판의 최고(1.106.0, 주인이 정함: "최고그래픽은 화질과 그래픽을 사양상관없이 최고로"): `Finest.dress`가 단계를 정한 뒤와 스테이지를 지은 뒤에 불려, 최고를 직접 골랐을 때만(자동의 맨 위에는 아님)
  비치는 바닥, 등불의 그림자, 먼 그림자, 풀, 고운 가림을 켜고, 아니면 모두 제 값으로 되돌립니다. 바닥의 재질은 스테이지를 지으면서 `Finest.polish`에 맡깁니다(최고의 값과 원래 값을 함께 기억).
  풀(`Lawn`)은 땅의 깊이로 그려지므로 경고 고리나 물건을 가리지 않습니다. 총알 자국의 수(`Finest.HOLES`)도 여기 있습니다.
- 게임을 끌 때(1.106.0): Godot 4.7의 `WorkerThreadPool`은 낮은 순위의 일(뒤에서 만드는 셰이더)이 둘 넘게 줄에 남은 채 닫으면 끝나지 않습니다. `main`이 나무에서 빠질 때 `Gfx.wait_looks`가 줄이 빌 때까지 기다립니다.
- 음악의 층이 함께 시작하기(1.96.0): 한 벌은 `Music._begin`이 소리 섞개를 붙잡고(`AudioServer.lock`) 모두 튼 뒤에 놓습니다. 새 세트를 만들면 층을 하나씩 `play`하지 말고
  이것을 씁니다. 웹판은 `Snd.music_together`(한 순간), `Snd.music_moment`(정한 순간)를 쓰고, 다른 스테이지의 준비된 음악은 `_let_go`가 놓아줍니다.
- 3인칭(1.95.0, 주인이 정함): 카메라가 둘입니다. `main.cam`은 내 눈이고 싸움(총알, 적이 보는 것, 소리의 귀)은 모두 이것으로 합니다. `main.vcam`은 그림을 그리는
  카메라이고 1인칭이면 `cam`, 3인칭이면 `v3.cam`(등 뒤)입니다. 화면에 자리를 맞추는 것(체력 막대, 표시, 카메라를 보는 판)은 `vcam`을 씁니다. `main.tick`은
  `player.update` 다음, 총보다 먼저 `v3.look`을 불러 눈을 조준선 아래에 있는 것으로 돌립니다. 그림만의 일(무기 자리, 주인공의 몸)은 싸움 뒤의 `main._pose_you`에서 합니다.
  1인칭의 손은 3인칭에서도 보이지 않게 움직이며 주인공의 손이 갈 자리를 알려 줍니다(`View3.grips`). 설정 `view3`·`hero`는 기기의 것이고 계정 저장에 없습니다.
- 시험: 모든 시험(대규모 시험)은 가운데 숫자가 10의 배수인 버전에서만(바로 전 버전이 돌렸으면 그 버전도 관련 시험만), 그 밖에는 바꾼 것에 관련된 시험만 돌립니다(1.78.1 뒤; 저장소 맨 위 `CLAUDE.md`의 "시험").
  최종 시험(`tests/final/`, 1.74.0 뒤)은 주인이 "최종 테스트 돌려"라고 할 때와 가운데 숫자가 30의 배수인 버전의 대규모 시험에서 돌립니다. 50번 넘게 돌고 한 번도 실패하지 않은 검사는 그때마다
  최종 시험으로 옮깁니다(앞으로도 계속 적용하는 규칙; 모든 시험이 `tests/final/ledger.json`에 횟수를 적고, `python3 tools/final_tests.py move`·`back`). `run.gd`·`aim.gd`·`touch.gd`(1.90.0)·`fight.gd`(1.101.0)의 `final_check(...)`와 `run.gd`의 `if final_mode:` 아래는
  최종 시험의 것입니다: 평소 시험은 그 검사를 알리지 않고 그 준비를 건너뛰며, 최종 시험은 `_ready`를 그대로 다 돌립니다(`tests/final/README.md`).
  묶음만 돌리는 선택지는 `run.tscn -- --only=accounts`(그 밖에 `font`, `ladder`, `toyroom`, `skill`, `toyorder`, `noshop`, `steady`, `pal`, `coin`, `coinshop`, `coinlog`, `records`(1.93.0), `roomlook`, `ultra`, `zombie`, `headpop`·`rampart`·`colossus`(1.102.0), `endless`(2-N, 1.107.0), `undead`(좀비 스테이지의 지는 규칙과 거기서 듣지 않는 룬 갑주, 1.107.0), `replay`, `steps`, `kitchen`·`kfoes`(주방의 적 열 종, 1.101.0), `bath`, `living`·`lscreens`·`lmusic`·`lfoes`, `zmusic`(1.94.0), `smusic`(1.96.0), `view3`(1.95.0), `rhino`·`sky`(1.98.0), `zebra`·`blood`(1.99.0), `drone`·`elder`(1.100.0), `release`(1.100.1), `law`(스테이지 6의 법칙과 엘프의 두 보상, 1.101.0), `pc`(설치판의 낮음, 1.105.0), `arms`(1인칭의 두 팔)·`finest`(설치판의 최고)·`shut`(게임을 끌 때)·`edge`(싸우는 화면의 큰 글과 빛을 더하는 셰이더)·`starting`(켜지는 동안과 처음 가는 스테이지; 다섯 다 1.106.0), `men`(부두의 조각한 사람들이 들고 입는 것), `bugs`(버그 노트의 날짜), `duel`(1-3의 광선검 결투), `worn`(부두의 낡은 컨테이너와 크레인과 나무 상자; 넷 다 1.107.0), `cranes`(부두의 곧 쓰러질 듯한 크레인)·`lines`(낡은 노란 선과 바닥의 01; 둘 다 1.121.0)), `aim.tscn`·`touch.tscn`의 `-- --only=title`(1.74.0의 것은 `--only=skill`; `aim.tscn`의 `--only=sky`는 넓은 지도에서 본 하늘이고 두 렌더러 모두로 돌림, 1.99.1), `fight.tscn`의 `-- --one=...`입니다.
- 1.74.0(스킬 `game-detail-bar` 적용): 설정은 저장과 따로 두고 읽을 때 `Store.fix_settings`가 종류와 범위를 확인합니다. 저장은 옆 파일에 쓰고 옮기며(`Store._put`), 바꾸기 전 것을 `save.bak`로 남기고, 못 읽으면 `Store.load_save`가 백업을 읽습니다. 스크립트 오류는 `ErrorWatch`(엔진의 기록을 지켜보는 Logger)가 잡아 `main`이 게임을 멈추고 오류 카드(`Ui.show_error`)를 띄웁니다. 화면 흔들림·시선 밀림·줌 펀치는 `Player`(`shake_k`, `hit_kick`, `punch`; 흔들림과 밀림은 한 단계가 끝난 뒤 그림에만 얹는 `feel_view`), 위험 알림은 `Tele`와 `Hud._dangers`·`Hud._noticed`입니다.
- 단위는 미터와 초, y가 위입니다. 스테이지는 안쪽 번호(1, 6 = 1-1, 5 = 1-2, 24 = 1-3(1.107.0), 2, 21 = 2-1·22 = 2-2(1.102.0), 23 = 2-N(1.107.0), 3, 7 = 3-1, 8 = 3-2, 4 = 4-1, 14 = 4-2, 15 = 4-3,
  9 = 5, 17 = 5-1, 19 = 5-2, 20 = 5-3(1.92.0부터; 18은 지운 마당), 10 = 6-1, 11 = 6-2, 12 = 6-3(아직 없음), 13 = 6-A, 16 = 6-B)로 다루고 화면에는 `Store.STAGE_TAG`로 나옵니다.
- 브라우저판과 같게 맞춘 수치와 순서가 많습니다(같은 난수를 같은 순서로 써서 맵과 적 자리를 만드는 것 등). 일부러 다르게 한
  것은 `godot/README.md`의 "브라우저판과 다른 것"에 있고, 소유자가 정한 규칙(모든 수입 2배 `Store.PAY`, 사자의 수와 크기,
  스테이지 4는 보스 드론을 잡으면 끝 등)도 의도된 것입니다.
- 코드 주석은 영어, 화면 글자는 한국어입니다.
- 묶음에 없는 것: 소리(`sounds/*.wav`)·음악(`music/*.ogg`)·글꼴·아이콘 같은 바이너리(만드는 도구는 묶음 20), 브라우저판 원본(`src/`)과
  그 빌드 도구, 예전 웹뷰 앱(`android/`), 서명 키(저장소에도 없음). 시험의 기준 자료(`tests/reference_stage1.json`,
  `tests/balance_overrides.json`), 시험 기록(`tests/final/ledger.json`)과 문서(`godot/README.md`, `godot/BUGS.md`, `godot/AUDIO.md`)는 압축 파일에만 있습니다.
- 돌려 보기: `godot --headless --path godot res://tests/run.tscn`(자동 시험의 평소 시험; 최종 시험은 `res://tests/final/final.tscn`, 조준 시험의 것은 `res://tests/final/final_aim.tscn`, 터치 시험의 것은 `res://tests/final/final_touch.tscn`, 자동 플레이의 것은 `res://tests/final/final_fight.tscn`, 웹판 소리의 것은 `node godot/tests/web_sound.js --final`),
  `godot --headless --path godot res://tests/fight.tscn`(자동 플레이), 웹 빌드 뒤 `node godot/tests/web_sound.js`. 전체 프로젝트(바이너리 포함)는 GitHub에 있습니다.

## 리뷰를 부탁할 점 (제안)

알려진 버그와 고친 버그는 `godot/BUGS.md`(압축 파일에)에 있습니다. 거기 있는 것은 다시 짚지 않아도 됩니다.

1. 정확성 버그: 화면 상태 전환(일시정지, 결과, 다시 하기), 세이브 포인트, 팀 모드의 다시 나옴과 점수, 경계 값.
2. 버전마다의 위험: 웹(샘플 재생과 `WEB_MIX` 패치가 Godot 웹 런타임이 바뀔 때 깨질 수 있는지, 메모리), Windows(Forward+ 화질 사다리),
   Android(뒤로 버튼, 안전 영역, 화면 단위, 발열·배터리, 저장 위치).
3. 성능: 적 100마리와 팀전의 프레임당 GDScript 비용, 길 찾기, 매 프레임의 할당과 노드 만들기·지우기, 휴대폰의 그리기 호출.
4. 견고성: 저장 자료와 저장 코드(바깥에서 들어오는 문자열) 읽기, 리소스 누수, 지워진 노드나 널 참조.
5. 보안: 저장 코드 해독, 개발자 모드(비밀번호는 해시로만 있음), 빌드 스크립트의 비밀 다루기.
6. 시험이 놓친 곳.
