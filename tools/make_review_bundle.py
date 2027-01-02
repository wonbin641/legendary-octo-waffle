#!/usr/bin/env python3
"""다른 AI(또는 사람)에게 코드 리뷰를 맡길 묶음을 build/review/ 에 만듭니다. 파이썬 표준 라이브러리만 씁니다.
  00_REVIEW.md                    안내 (godot/REVIEW.md: 세 버전이 한 코드라는 것, 버전마다 다른 곳, 읽는 법, 부탁할 점)
  part00_....md ~ part24_....md   분야별 코드 묶음 (파일마다 경로와 코드 블록; AI에게 하나씩 올리기 좋은 크기)
                                  CAP보다 큰 묶음은 함수의 경계에서 잘라 part16_tests_1of4.md처럼 나눕니다
  yarr07-code-review.zip          위의 것들과 소스 트리 (godot/의 코드·장면·설정·시험, tools/의 빌드·소리 도구; 소리·음악·글꼴 같은 바이너리는 뺌)
                                  download/에도 같은 것을 씁니다: GitHub Pages에서 내려받는 주소(README.md)
WATCH에 드는 파일(게임 스크립트, 시험, 도구, 계정 서버의 코드와 시험)이 PARTS·EXTRA·SKIP 어디에도 없으면 멈춥니다(새 파일을
빠뜨리지 않게). 비밀이 섞이지 않았는지도 봅니다: android/app/keystore.properties의 비밀번호(있으면), 환경 변수 YARD_DEV_PW(개발자
비밀번호, 있으면)."""
import functools, glob, os, re, shutil, sys, zipfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
OUT = os.path.join(ROOT, 'build', 'review')
S = 'godot/scripts/'
CAP = 480_000   # bytes in one part file at most: about 133k tokens by the estimate printed at the end (bytes / 3.6), so a part and
                # the guide (about 10k) fit a chat that takes 200k tokens with room for the answer. A bigger part is cut into
                # pieces of about the same size (1/2, 2/2, ...), between top-level functions where it can be
# each part: its file name after partNN_, its title after "N · ", what it holds (for the reviewer), its files. The numbers come from the order
PARTS = [
    ('platform_build_save_audio', '플랫폼·빌드·저장·소리',
     '세 버전(웹·다운로드·앱)이 갈리는 곳: 프로젝트와 내보내기 설정, 빌드 스크립트 넷, 새 버전마다 GitHub의 컴퓨터가 설치 파일과 안드로이드 앱(테스트용, apk.py; 1.107.0)을 만들어 릴리스에 올리는 스크립트와 그 자동 작업(release.sh, release.yml; 1.100.1. 어디서 만들어도 바이트까지 같은 묶음이 되게 다듬는 pack.py; 1.102.0). 그리고 설정·저장(Store), 계정(Cloud와 server/의 계정 서버; 1.86.0부터 코인 상점 server/src/shop.js: 토스페이먼츠 결제와 산 코인), 저장 코드, 상점 규칙, 총 수치, 효과음(Snd, 웹판의 WEB_MIX 포함)과 배경 음악(Music: 스테이지 1의 테마곡, 스테이지 5의 행진곡, 종족 전투와 6-2의 음악).',
     ['godot/project.godot', 'godot/export_presets.cfg', 'godot/main.tscn', 'tools/build_godot.sh', 'tools/pack_res.sh', 'tools/pack_res.gd', 'tools/half_pictures.py', 'tools/light_mesh.gd', 'tools/build_windows.sh', 'tools/windows_installer.nsi',
      'tools/build_android.sh', 'tools/release/release.sh', 'tools/release/pack.py', 'tools/release/apk.py', 'tools/release/windows.sh', 'tools/release/windows_look.ps1', '.github/workflows/release.yml', 'server/src/index.js', 'server/src/shop.js', 'server/schema.sql', 'server/wrangler.toml', S + 'store.gd', S + 'cloud.gd', S + 'savecode.gd', S + 'meta.gd', S + 'weapons.gd', S + 'custom.gd', S + 'snd.gd', S + 'music.gd']),
    ('loop_combat', '게임 루프와 전투',
     '화면 상태·입력·터치·프레임(main.gd, 앱판의 뒤로 버튼과 안전 영역 포함), 게임패드(pad.gd), 스테이지 진행과 처치·돈·결과(game.gd), 플레이어, 총, 날아가는 것, 전리품, 충돌과 길 찾기, 3D 뷰포트, 보스 상자에서 나온 새 총과 6-A의 전리품을 크게 보여 주는 카드(reward.gd), 스크립트 오류를 지켜보는 errorwatch.gd(1.74.0), 설치 파일로 하는 게임을 가벼운 렌더러로 다시 켜는 renderer.gd(1.105.0).',
     [S + 'main.gd', S + 'pad.gd', S + 'game.gd', S + 'player.gd', S + 'guns.gd', S + 'proj.gd', S + 'loot.gd', S + 'phys.gd', S + 'picture.gd', S + 'reward.gd', S + 'errorwatch.gd', S + 'renderer.gd']),
    ('world_stages', '맵과 스테이지 1~4',
     '스테이지를 짓는 world.gd(스테이지 1·1-1·1-2·1-3의 부두, 조명·품질, 웹판과 Forward+의 갈림 포함), 스테이지 1을 이 판의 주인이 준 파일대로 그리는 yard_ultra.gd(1.82.0: 눈 오는 밤, 그림·밤·빛·눈; 1.85.0부터 1-1·1-2는 원본 밤; 1.107.0: 바래고 녹슨 컨테이너와 크레인, 낡은 나무 상자의 셰이더 CONT_SHADER·CRANE_SHADER·CRATE_SHADER; (다음 버전): 낡은 노란 선과 바닥의 01 LINE_SHADER)와 부두의 찌그러지고 휜 크레인 cranewreck.gd((다음 버전): 모델을 세우고 다리의 부딪히는 상자와 총알이 맞는 철판을 맡음)와 스테이지 1 눈 위의 발자국 bootprints.gd(1.85.0), 스테이지 2(마을), 2-1(5 m 방벽: rampart.gd와 그 재질·하늘 rampartart.gd, 1.102.0), 2-N(같은 방벽의 해 질 녘: 관문 gates.gd, 고정 기관총 아홉 자루 gunposts.gd와 그 모델 mgart.gd, 1.107.0), 2-2(폐허 도시: ruins.gd와 그 재질·비·불 ruinsart.gd, 1.102.0), 3·3-2(연구소), 3-1(사파리), 4-1·4-2·4-3(한 척의 우주선; 그 안의 모습과 빛은 shipart.gd, 1.107.0), 그리고 들어갈 때와 나올 때의 컷신(cutscene.gd).',
     [S + 'world.gd', S + 'yard_ultra.gd', S + 'cranewreck.gd', S + 'bootprints.gd', S + 'village.gd', S + 'rampart.gd', S + 'rampartart.gd', S + 'gates.gd', S + 'gunposts.gd', S + 'mgart.gd', S + 'ruins.gd', S + 'ruinsart.gd', S + 'lab.gd', S + 'safari.gd', S + 'ship.gd', S + 'shipart.gd', S + 'cutscene.gd']),
    ('enemies_ai', '적과 AI: 스테이지 1~4',
     '사람·좀비와 적 공통 처리, 스테이지 1의 100명과 1-1의 99명인 할아버지 조직원의 모습과 몸짓(elderart.gd, 1.100.0, 1.107.0: 주인의 그림대로 만든 몸, 두 손으로 겨누고 쏘기; 뼈의 자리는 elderbones.gd), 스테이지 1-2의 100명과 1-1·1-3의 보스인 광선검 남자의 모습과 몸짓(saberart.gd, 1.102.0, 1.107.0: 주인의 그림과 영상대로 만든 몸, 움직임 기록에서 온 베기와 달리기, 칼빛; 뼈의 자리는 saberbones.gd), 그가 드는 다른 무기와 입는 것과 헬멧(wieldart.gd, 1.107.0), 두 사람이 함께 쓰는 자세 나눠 셈하기(manrig.gd, 1.107.0), 스테이지 2 좀비의 모습(zombieart.gd, 1.84.0: 주인의 그림대로 깎은 몸, 뼈, 맞은 자리와 피; 머리가 터지는 headpop.gd, 1.102.0), 2-1에서 벽을 쌓아 올라오는 좀비 200마리(horde.gd, 1.102.0)와 2-N의 끝없는 웨이브(endless.gd, 1.107.0), 2-2의 보스 시체 거인(colossus.gd: 싸움, 무리의 울부짖음, 먹고 회복하기; colossusrig.gd: 몸짓; colossusart.gd: 모델과 셰이더; 뼈의 자리는 colossusbones.gd, 1.102.0), 동물·고릴라·탈것, 스테이지 3 코뿔소의 모습과 몸짓(rhinoart.gd, 1.98.0: 주인의 사진대로 깎은 몸, 디딘 자리에 서는 발, 뿔로 받기)과 얼룩말의 모습과 몸짓(zebraart.gd, 1.99.0: 주인의 영상대로)과 사자의 모습과 갈기와 몸짓(lionart.gd, 1.103.0: 주인의 사진과 동영상대로, 스킬 포효)와 고릴라의 모습과 털과 몸짓(gorillaart.gd, (다음 버전): 주인의 사진과 동영상대로, 주먹을 짚는 걸음, 가슴 두드리기·포효·주먹·돌진·뛰어 내리찍기), 동물이 맞으면 튀는 피(blood.gd, 1.99.0), 길들인 동물의 둘레에 긋는 초록 선(tameline.gd, 1.104.0), 우주선 로봇과 보스 드론, 스테이지 4 드론 A의 모습·비행 몸짓·부서져 떨어지는 모션(droneart.gd, 1.100.0: 주인의 사진대로 지은 모델, 부분 23개)과 그 폭발(droneboom.gd), 격투 순찰 로봇의 모습과 연달아 때리는 몸짓(patrolart.gd)과 발차기의 빛줄기·이펙트(patrolfx.gd; 1.107.0), 나머지 로봇의 모양, 4-2의 벌(bees.gd, 수컷벌의 모습은 beeart.gd), 4-2 여왕벌드론의 모습·표정·몸짓(queenart.gd, 1.102.0: 주인의 그림과 영상대로 지은 모델, 뼈 58개, 겹쳐 그리는 털)과 그 스킬의 빛·불길·꿀·소리의 때(queenfx.gd), 스킬 BGM을 몸짓에 맞추는 것(queenmusic.gd), 4-3의 보스 응애(mite.gd, 모습은 miteart.gd)와 살려 주면 곁에서 싸우는 동료 응애(mitepal.gd, 1.77.0; 1.85.0에 땅을 걷고 협동·자율 AI와 레이저 포인터 라이플로), 모든 스테이지에서 머리 위에 뜨는 체력 막대(hpbar.gd).',
     [S + 'enemies.gd', S + 'elderart.gd', S + 'elderbones.gd', S + 'saberart.gd', S + 'saberbones.gd', S + 'wieldart.gd', S + 'manrig.gd', S + 'zombieart.gd', S + 'headpop.gd', S + 'horde.gd', S + 'endless.gd', S + 'colossus.gd', S + 'colossusrig.gd', S + 'colossusart.gd', S + 'colossusbones.gd', S + 'animals.gd', S + 'rhinoart.gd', S + 'zebraart.gd', S + 'lionart.gd', 'godot/tests/lion_show.gd', S + 'gorillaart.gd', 'godot/tests/gorilla_show.gd', S + 'blood.gd', S + 'tameline.gd', S + 'robots.gd', S + 'droneart.gd', S + 'droneboom.gd', S + 'botlook.gd', S + 'bees.gd', S + 'beeart.gd', S + 'queenart.gd', S + 'patrolart.gd', S + 'patrolfx.gd', S + 'queenfx.gd', S + 'queenmusic.gd', S + 'mite.gd', S + 'miteart.gd', S + 'mitepal.gd', S + 'hpbar.gd']),
    ('stage5_room', '스테이지 5: 장난감 방',
     '아이 방 하나가 싸움터인 스테이지 5(Godot판에만 있음). 부딪치는 것과 쓰임은 toyroom.gd, 모습은 roomart.gd와 그 메시·그림 도구(roomkit.gd, roomtex.gd, 1.67.0), 투석기의 모습과 던질 때의 움직임(catart.gd, 1.72.0), 책상 스탠드의 모습과 오르는 디딤판(lampart.gd, 1.73.0), 방이 가리는 빛을 방의 모양에서 미리 구워 둔 것(roomlight.gd, 1.81.0; 굽는 장면은 tests/room_light_bake.gd). 그 집의 주방인 스테이지 5-1(안쪽 번호 17, 1.87.0): 부딪치는 것·장치·길은 toy_kitchen.gd, 모습은 kitchen_art.gd(roomart.gd를 이어받음)와 그 그림 kitchen_tex.gd, 싱크대의 물은 sinkwater.gd(1.97.0). 그 집의 욕실인 스테이지 5-2(안쪽 번호 19, 1.89.0; 1.92.0까지 5-3, 그때 5-2였던 뒷마당은 1.92.0에 지움): 부딪치는 것·장치·고무 오리 보트·길은 toy_bathroom.gd, 모습은 bath_art.gd(roomart.gd를 이어받음)와 그 그림 bath_tex.gd.',
     [S + 'toyroom.gd', S + 'roomart.gd', S + 'roomkit.gd', S + 'roomtex.gd', S + 'catart.gd', S + 'lampart.gd', S + 'roomlight.gd', 'godot/tests/room_light_bake.gd', S + 'toy_kitchen.gd', S + 'kitchen_art.gd', S + 'kitchen_tex.gd', S + 'sinkwater.gd', S + 'toy_bathroom.gd', S + 'bath_art.gd', S + 'bath_tex.gd']),
    ('stage5_toy_foes', '스테이지 5: 장난감 적',
     '장난감 적 네 종류의 움직임과 기술(toyfoes.gd)과 모습: 플라스틱 군인(toyart.gd), 태엽 로봇(toybot.gd), 조립 블록 피규어(brickart.gd), 액션 피규어(figureart.gd). 그리고 피 대신 부서지는 것(toybreak.gd: 맞은 자국, 물·탄산음료·불이 남기는 것, 쓰러지고 조각나는 모습).',
     [S + 'toyfoes.gd', S + 'toyart.gd', S + 'toybot.gd', S + 'brickart.gd', S + 'figureart.gd', S + 'toybreak.gd']),
    ('stage5_living_room', '스테이지 5-3: 거실',
     '그 집의 거실인 스테이지 5-3(안쪽 번호 20, 1.90.0, 1.92.0까지 5-4; 해 질 녘). 부딪치는 것·장치(괘종시계, 축음기, 벽난로, 피아노, TV)·길·숨는 곳·상자는 toy_living.gd, 모습은 living_art.gd(roomart.gd를 이어받음)와 그 그림 living_tex.gd, 빛줄기·먼지·TV 빛·벽난로 불처럼 움직이는 것은 living_fx.gd.',
     [S + 'toy_living.gd', S + 'living_art.gd', S + 'living_tex.gd', S + 'living_fx.gd']),
    ('stage5_living_foes', '스테이지 5-3: 거실의 적과 왈츠',
     '거실에서 처음 나오는 장난감 적 아홉(오뚝이, 깜짝 상자, 배틀 팽이, 종이학, 호두까기 인형, 꼭두각시 곡예사, 오르골 발레리나, 비눗방울 개구리, 마트료시카 대모)이 괘종시계의 3/4박자(waltz_clock.gd)에 맞춰 예고하고 치는 것: 아홉의 공통 틀·맞은 부위·멀리 갈수록 줄이는 메시(living_foes.gd), 모습의 바탕(living/keepsake_art.gd, living/ks_base.gd)과 종류마다의 모델·움직임(living/ks_*.gd), 부서짐(living/living_break.gd)과 쏘는 것(living/living_shots.gd). 균형을 보는 봇 셋(tests/living_bots.gd: 잘하는·보통·서툰 플레이어)도 함께.',
     [S + 'living_foes.gd', S + 'waltz_clock.gd', S + 'living/keepsake_art.gd', S + 'living/ks_base.gd', S + 'living/ks_tumbler.gd', S + 'living/ks_jackbox.gd',
      S + 'living/ks_spintop.gd', S + 'living/ks_origami.gd', S + 'living/ks_nutcracker.gd', S + 'living/ks_marionette.gd', S + 'living/ks_ballerina.gd',
      S + 'living/ks_bubblefrog.gd', S + 'living/ks_matryoshka.gd', S + 'living/living_break.gd', S + 'living/living_shots.gd', 'godot/tests/living_bots.gd']),
    ('stage5_toy_guns', '스테이지 5: 장난감 총과 던질 것',
     '장난감 총의 규칙(toys.gd: 같은 여덟 자루를 장난감으로, 그리고 이 스테이지에만 있는 화염방사기)과 방 안을 날아가는 것: 너프 다트(darts.gd), 다트 권총의 다트(pistoldarts.gd), 압정(tacks.gd), 물줄기(squirts.gd), 고무줄(bands.gd). 그리고 근접 공격의 30 cm 자(rulerart.gd)와 던질 것 셋(throws.gd: 콩알탄·탄산음료 캔 폭탄·분필 지우개, 모습은 throwart.gd).',
     [S + 'toys.gd', S + 'darts.gd', S + 'pistoldarts.gd', S + 'tacks.gd', S + 'squirts.gd', S + 'bands.gd', S + 'rulerart.gd', S + 'throws.gd', S + 'throwart.gd']),
    ('stage5_toy_gun_models_1', '스테이지 5: 장난감 총 모델 1',
     '손에 든 장난감 총의 3D 모델과 움직이는 부분(이 판의 주인이 준 사진과 영상대로): 다트 권총(dartgunart.gd), 펌프 물총(waterart.gd), 너프 블래스터(nerfart.gd), 연발 딱총(capart.gd), 압정 쇠뇌(xbowart.gd), 탱탱볼 새총(slingart.gd).',
     [S + 'dartgunart.gd', S + 'waterart.gd', S + 'nerfart.gd', S + 'capart.gd', S + 'xbowart.gd', S + 'slingart.gd']),
    ('stage5_toy_gun_models_2', '스테이지 5: 장난감 총 모델 2',
     '레이저 포인터 라이플(laserart.gd, 응애를 잡으면 얻는 총), 고무줄 개틀링건(gatlingart.gd), 병로켓 발사기(bottleart.gd), 장난감 화염방사기(torchart.gd)의 3D 모델과 움직이는 부분.',
     [S + 'laserart.gd', S + 'gatlingart.gd', S + 'bottleart.gd', S + 'torchart.gd']),
    ('stage5_teams', '스테이지 5: 팀전과 싸울 때의 화면',
     '팀전의 뼈대(match.gd: 두 편의 장난감, 쓰러지면 다시 나옴)와 모드의 바탕(toymode.gd), 모드 세 가지(AA 배터리 쟁탈전, 장난감 기차 호위전, 취침 시간 술래잡기). 그리고 스테이지 5에서 싸울 때의 화면(toyhud.gd: 책상 위 물건을 화면 구석에 붙인 HUD, 그 조각은 toykit.gd).',
     [S + 'match.gd', S + 'toymode.gd', S + 'mode_rush.gd', S + 'mode_escort.gd', S + 'mode_freeze.gd', S + 'toyhud.gd', S + 'toykit.gd']),
    ('stage6_realm', '스테이지 6: 네 종족의 팀전',
     '스테이지 6(Godot판에만 있음)의 다섯 대 다섯 종족 전투: 판의 진행(realm.gd), 모드의 바탕(realmmode.gd), 네 종족의 수치(races.gd), 무기·Shift·룬 단검·연금 폭탄·궁극기(realmkit.gd), 나머지 아홉의 길 찾기와 싸움(realmai.gd), 보이는 것(realmlook.gd), 화면(realmhud.gd). 모드는 6-1과 6-B의 단독 모드(mode_lone.gd, 1.101.0), 성소 각인전, 비전 핵 공성전과 6-2의 네 깃발 평원. 스테이지 6의 법칙(고른 종족 하나로 끝까지, 1.101.0: law.gd, 그 화면 lawui.gd·racestage.gd)과 엘프로 끝까지 깬 보상인 천리안 조준경(farscope.gd, 모델 farart.gd, 받는 화면의 그림 farstage.gd), 드워프로 끝까지 깬 보상인 거대 룬 포탑과 룬 망치(herotower.gd, 6판의 포탑과 함께 쓰는 셈 runetower.gd, 모델 turretart.gd; 1.102.0). 1.107.0에 더한 것: 네 비기의 모습과 범위의 선(ultart.gd), 엘프의 바람걸음(windwalk.gd, 유리 같은 모습 cloak.gd), 오크의 전쟁의 포효(warcry.gd), 악마의 날개(wings.gd, 모델 wingart.gd)와 악마의 속삭임(whisper.gd, 구체와 물결 whisperart.gd).',
     [S + 'realm.gd', S + 'realmmode.gd', S + 'races.gd', S + 'realmkit.gd', S + 'realmai.gd', S + 'realmlook.gd', S + 'realmhud.gd', S + 'law.gd', S + 'lawui.gd', S + 'racestage.gd', S + 'farscope.gd', S + 'farart.gd', S + 'farstage.gd', S + 'herotower.gd', S + 'runetower.gd', S + 'turretart.gd', S + 'ultart.gd', S + 'windwalk.gd', S + 'cloak.gd', S + 'warcry.gd', S + 'wings.gd', S + 'wingart.gd', S + 'whisper.gd', S + 'whisperart.gd', S + 'mode_lone.gd', S + 'mode_sanctum.gd', S + 'mode_siege.gd', S + 'mode_plain.gd']),
    ('stage6_peoples_places', '스테이지 6: 종족의 모습과 6-1·6-2',
     '네 종족의 모습(raceart.gd, 원화 설정대로), 6-1에서 싸우는 엘프(folk.gd: 석궁병·바람검사·저격수 들, 스테이지 6의 종족이 적으로 나올 때의 바탕), 6-1 은빛 경계림과 대마법사의 탑(elfwood.gd), 6-2 네 깃발 평원(plain.gd).',
     [S + 'raceart.gd', S + 'folk.gd', S + 'elfwood.gd', S + 'plain.gd']),
    ('stage6_demons', '스테이지 6: 악마의 땅 6-A·6-B',
     '6-A 타락한 마탑의 진격로(demonroad.gd)와 그곳의 악마(fiends.gd), 네 종족이 한 편이 되는 토벌전(mode_raid.gd)과 그 전리품(raidloot.gd). 6-B 심연의 흑요석 제단(caldera.gd), 그곳의 팀전(calderafield.gd와 칼데라판 모드 셋), 총을 들고 혼자 싸울 때의 악마(hellfolk.gd).',
     [S + 'demonroad.gd', S + 'fiends.gd', S + 'mode_raid.gd', S + 'raidloot.gd', S + 'caldera.gd', S + 'calderafield.gd', S + 'hellfolk.gd', S + 'mode_plain_caldera.gd', S + 'mode_sanctum_caldera.gd', S + 'mode_siege_caldera.gd']),
    ('ui_hud', '화면: 메뉴와 HUD',
     '초기화면·메인메뉴·상점·편성·도감·설정·브리핑·결과(ui.gd, 오류 카드와 작전 포기 확인 포함), 초기화면의 컨테이너 강판·표지판·꼬리표 그림과 셰이더(titleart.gd, 1.75.0), 싸울 때의 화면 표시(hud.gd), 위험 알림의 색과 고리(tele.gd, 1.74.0), 작전 지도(tacmap.gd), 도감 자료(codex.gd).',
     [S + 'ui.gd', S + 'titleart.gd', S + 'hud.gd', S + 'tele.gd', S + 'tacmap.gd', S + 'codex.gd', S + 'bossbook.gd', S + 'bosspages.gd']),
    ('graphics', '그래픽',
     '코드로 만드는 그림과 메시 도우미, 톤 매핑(gfx.gd), 마무리 효과(grade.gd), 달빛 그림자(moonshadow.gd), AO(aoview.gd), 스테이지마다 처음 보일 것을 작전 판 뒤에서 미리 그려 두는 rehearsal.gd(1.105.0), 설치판의 최고에만 더하는 것(finest.gd: 비치는 바닥, 등불의 그림자, 먼 그림자; 1.106.0)과 그때 땅에 나는 짧은 풀(lawn.gd), 효과와 입자(fx.gd), 장난감 방의 효과를 셰이더가 움직이는 층(fxlayer.gd), 모양을 한 메시로 모으는 도구 둘(artkit.gd: 종족의 무기·몸과 여러 총 모델이 씀, meshkit.gd: 스테이지 5·6의 장소가 씀).',
     [S + 'gfx.gd', S + 'grade.gd', S + 'moonshadow.gd', S + 'aoview.gd', S + 'fx.gd', S + 'fxlayer.gd', S + 'artkit.gd', S + 'meshkit.gd', S + 'rehearsal.gd', S + 'finest.gd', S + 'lawn.gd']),
    ('gun_models', '손에 든 총 모델: 스테이지 1~4',
     '손에 든 총 여덟 자루와 부품(gunmodels.gd: 브라우저판의 상자 모델)과 참고 사진대로 다시 만든 모델: 권총(pistolart.gd), 산탄총(sgart.gd), 돌격소총(m4art.gd), 기관단총(smgart.gd), 저격총(sniperart.gd), 유탄 발사기(glart.gd), 기관총(lmgart.gd), 로켓 발사기(rocketart.gd). 진짜 총을 쥔 1인칭의 두 팔(armart.gd, 1.106.0: 장갑과 소매, 만드는 도구는 tools/arms/). 그리고 총 둘레의 연기(gunsmoke.gd)와 총구 불꽃(muzzleflash.gd).',
     [S + 'gunmodels.gd', S + 'pistolart.gd', S + 'sgart.gd', S + 'm4art.gd', S + 'smgart.gd', S + 'sniperart.gd', S + 'glart.gd', S + 'lmgart.gd', S + 'rocketart.gd', S + 'armart.gd', S + 'gunsmoke.gd', S + 'muzzleflash.gd']),
    ('third_person_hero', '3인칭과 주인공',
     '1.95.0에 더한 3인칭 시점과 남녀 주인공. 등 뒤의 카메라, 조준선 아래로 눈을 돌려 1인칭과 똑같은 싸움이 되게 하는 것, 1인칭의 무기를 주인공의 손에 들려 주는 것(view3.gd), 발·손·쓰러지기를 녹화 없이 계산하는 몸짓(hero.gd), 두 모델(heroart.gd: 이 판의 주인이 사진을 주기 전까지의 임시 모델, 뼈 23개), 메인메뉴의 주인공 화면에 서는 그림(herostage.gd).',
     [S + 'view3.gd', S + 'hero.gd', S + 'heroart.gd', S + 'herostage.gd']),
    ('tests', '시험',
     '자동 시험(run.gd, 브라우저판에서 뽑은 기준 자료와 비교하는 것 포함; 50번 넘게 돌고 한 번도 실패하지 않은 검사는 주인이 부탁할 때만 도는 최종 시험(final/final.gd와 run.gd의 final_check, 조준 시험은 final/final_aim.gd와 aim.gd의 final_check)으로 옮김; 모든 시험이 검사마다 돈 횟수와 실패를 final/ledger.json에 적고(ledger.gd·ledger.js), tools/final_tests.py가 옮길 것을 알려 줌; 1.76.1부터 watch.gd가 엔진의 기록을 들어, 검사가 알리지 않은 스크립트·엔진 오류나 검사를 하나도 알리지 않은 실행을 실패로 함), 스테이지마다 봇이 싸우는 자동 플레이(fight.gd), 휴대폰 크기 창에서 손가락으로 메뉴를 써 보는 시험(touch.gd), 정조준한 총이 조준점을 가리지 않는지 보는 시험(aim.gd), 게임의 계정 코드를 서버에 붙여 보는 것(cloud.gd), 빌드된 웹판의 소리·음악(web_sound.js), 터치 판단(web_touch.js) 시험, 계정 서버의 시험(server/test/). run.gd가 커서 이 묶음은 여러 파일로 나뉩니다.',
     ['godot/tests/run.gd', 'godot/tests/final/final.gd', 'tools/final_tests.py', 'godot/tests/ledger.gd', 'godot/tests/ledger.js', 'godot/tests/watch.gd', 'godot/tests/unseen.gd', 'godot/tests/fight.gd', 'godot/tests/bossfights.gd', 'tools/run_side.py', 'godot/tests/touch.gd', 'godot/tests/aim.gd', 'godot/tests/bench.gd', 'godot/tests/close.gd', 'godot/tests/final/final_aim.gd', 'godot/tests/final/final_touch.gd', 'godot/tests/final/final_fight.gd', 'godot/tests/cloud.gd', 'godot/tests/web_sound.js', 'godot/tests/web_touch.js', 'godot/tests/web_packs.js',
      'server/test/server.test.mjs', 'server/test/shop.test.mjs', 'server/test/game.test.mjs', 'server/test/web.test.mjs', 'server/test/live.py']),
    ('audio_font_tools', '소리·음악·글꼴을 만드는 도구',
     '배경 음악을 만드는 도구 일곱(make_music.py: 스테이지 5의 행진곡, make_yard_music.py: 스테이지 1의 테마곡, make_realm_music.py: 종족 전투와 6-2의 음악, make_queen_music.py: 4-2 여왕벌드론의 스킬 BGM 두 곡; 1.102.0, make_living_music.py: 5-3 거실의 「괘종시계 왈츠」와 대모의 단조 세트; 1.90.0, make_village_music.py: 스테이지 2의 「문 두드리는 밤」; 1.94.0, make_savanna_music.py: 스테이지 3·3-1·3-2의 「사바나의 난감한 조련사」; 1.96.0)과 뒤의 셋을 소리 파일 그대로 검사하는 check_living_music.py·check_village_music.py·check_savanna_music.py, 효과음(make_sounds.py: 장난감·종족·화면의 소리, render_sounds.js: 브라우저판 Sound 코드로 굽기, make_zombie_sounds.py: 스테이지 2 좀비의 신음·끙 소리·총알이 박히는 소리, make_drone_sounds.py: 스테이지 4 드론 A의 윙윙 소리·폭발·조각이 떨어지는 소리, 1.100.0, make_queen_sounds.py: 4-2 여왕벌드론의 스킬·목소리·날갯짓, make_lion_sounds.py: 스테이지 3 사자의 포효와 울음(1.103.0), make_rampart_sounds.py: 2-1의 함성·떼 소리·부딪침·철조망·사이렌, make_colossus_sounds.py: 2-2 거인과 무리의 울부짖음·먹는 소리·폐허의 비와 천둥, make_giant_sounds.py: 5-2의 보스 전격의 거인과 그 컷씬의 소리와 짧은 곡 셋; 1.102.0), 스테이지 5의 손글씨 글꼴을 쓰는 글자만 남기는 도구(make_toy_font.py), 그림 둘을 만드는 도구(make_holes.py: 총알 자국의 깨진 구멍 네 가지, make_boot.py: 설치 파일로 하는 게임이 켜지는 동안의 그림; 1.106.0). 소리를 만드는 법과 화면 소리의 목록은 압축 파일의 godot/AUDIO.md에 있습니다.',
     ['tools/make_music.py', 'tools/make_yard_music.py', 'tools/make_realm_music.py', 'tools/make_living_music.py', 'tools/check_living_music.py', 'tools/make_village_music.py', 'tools/check_village_music.py', 'tools/make_savanna_music.py', 'tools/check_savanna_music.py', 'tools/make_sounds.py', 'tools/render_sounds.js', 'tools/make_zombie_sounds.py', 'tools/make_drone_sounds.py', 'tools/make_queen_sounds.py', 'tools/make_patrol_sounds.py', 'tools/make_hanja_font.py', 'tools/make_queen_music.py', 'tools/make_lion_sounds.py', 'tools/make_rampart_sounds.py', 'tools/make_post_sounds.py', 'tools/make_colossus_sounds.py', 'tools/make_giant_sounds.py', 'tools/make_toy_font.py', 'tools/make_holes.py', 'tools/make_boot.py']),
    ('stage5_kitchen_foes', '스테이지 5-1: 주방의 적',
     '주방에만 나오는 장난감 적 열 종(1.101.0; 찍찍이 과일, 사탕통 병정, 한글 자석, 설거지 비행접시, 달걀 기사, 젤리 곰, 재채기 후추통, 얼음 펭귄, 물 먹는 새, 중간 보스 압력밥솥 대왕): 불(장난감 화염방사기)과 물(펌프 물총)이 종류마다 다르게 듣는 싸움. 열 종의 공통 틀·배치·예고·뛰기와 날기(kitchen_foes.gd), 종류마다 갖추는 함수의 바탕(kitchen/kk_base.gd), 종류마다의 규칙과 움직임(kitchen/kk_*.gd)과 모습(kitchen/*_art.gd; 메시 줄이기는 거실의 living/keepsake_art.gd를 함께 씀), 쏘는 것(kitchen/kitchen_shots.gd), 김·불꽃·얼음·후추(kitchen/kitchen_haze.gd), 부서짐(kitchen/kitchen_break.gd), 대왕의 체력과 압력을 보이는 띠(kitchen/king_bar.gd). 싸움터는 스테이지 5의 묶음에 있는 toy_kitchen.gd입니다.',
     [S + 'kitchen_foes.gd', S + 'kitchen/kk_base.gd', S + 'kitchen/kk_fruit.gd', S + 'kitchen/kk_candybox.gd', S + 'kitchen/kk_hangul.gd', S + 'kitchen/kk_mugsaucer.gd',
      S + 'kitchen/kk_panegg.gd', S + 'kitchen/kk_gummy.gd', S + 'kitchen/kk_pepper.gd', S + 'kitchen/kk_icepenguin.gd', S + 'kitchen/kk_dipbird.gd', S + 'kitchen/kk_cooker.gd',
      S + 'kitchen/fruit_art.gd', S + 'kitchen/candy_art.gd', S + 'kitchen/hangul_art.gd', S + 'kitchen/saucer_art.gd', S + 'kitchen/egg_art.gd',
      S + 'kitchen/gummy_art.gd', S + 'kitchen/pepper_art.gd', S + 'kitchen/penguin_art.gd', S + 'kitchen/dip_art.gd', S + 'kitchen/cooker_art.gd',
      S + 'kitchen/kitchen_shots.gd', S + 'kitchen/kitchen_haze.gd', S + 'kitchen/kitchen_break.gd', S + 'kitchen/king_bar.gd']),
    ('final_chapter', '스테이지 최종장',
     '최종장의 견인 발칸(1.102.0, 이 판의 주인이 준 사진을 보고 눈으로 비율을 맞춘 모형; 1.110.0부터 최종장1에서 주인공이 앉음): 메시 하나와 뼈 48개, 재질과 셰이더, 움직이는 부위(vulcanart.gd). 그것을 낮의 빛이나 게임의 스테이지에 세워 찍어 보는 장면(vulcan_show.gd). 최종장 1의 적 복엽기 AN-2(1.102.0, 이 판의 주인이 준 그림과 사진에 맞춘 모형): 메시 하나와 뼈 30개, 겉면을 지도로 그리는 셰이더, 움직이는 부위(an2art.gd). 그것을 땅에 세우거나 하늘에 띄워 찍어 보는 장면(an2_show.gd). 최종장의 드론 둘, 정찰용 샛별-4와 공격용 샛별-9(1.102.0, 이 판의 주인이 준 그림에 맞춘 모형): 메시 하나씩과 뼈 33~34개, 지도로 그리는 겉면, 움직이는 부위, 하나씩 떨어져 나가는 미사일 여덟 발(saetbyolart.gd), 샛별-4가 나는 소리: 고리 셋을 방향·거리·출력으로 섞고 소리가 오는 시간과 도플러를 셈함(jetvoice.gd), 찍어 보는 장면과 영상(saetbyol_show.gd). 최종장의 신궁과 그것을 2인 1조로 다루는 공군 병사 둘(1.110.0, 이 판의 주인이 준 사진을 보고 눈으로 비율을 맞춘 겉모습만의 모형; 얼굴은 지어낸 것): 신궁은 메시 하나와 뼈 5개(singungart.gd), 병사는 메시 하나씩과 뼈 43개에 미리 풀어 둔 자세의 표, 발걸음과 숨과 눈 깜빡임(soldierart.gd), 찍어 보는 장면과 영상(singung_show.gd). 메시와 그림과 소리를 만드는 도구는 저장소의 tools/vulcan/, tools/an2/, tools/saetbyol/, tools/singung/에 있습니다.',
     [S + 'vulcanart.gd', 'godot/tests/vulcan_show.gd', S + 'an2art.gd', 'godot/tests/an2_show.gd', S + 'saetbyolart.gd', S + 'jetvoice.gd', 'godot/tests/saetbyol_show.gd', S + 'singungart.gd', S + 'soldierart.gd', 'godot/tests/singung_show.gd']),
    ('stage5_giant', '스테이지 5-2: 보스 전격의 거인과 컷씬',
     '욕실의 보스 "전격의 거인"과 싸움 앞의 컷씬(1.102.0; 보스전의 규칙은 아직 없음). 모델과 살갗의 셰이더(giant/giant_art.gd: 키 43 m, 거리마다의 메시 셋, 표정과 살이 밀리는 표; 뼈의 자리 giant_bones.gd는 tools/giant/game.py가 만듦), 자세를 짧은 말로 짓는 것(giant_pose.gd), 걸음·앉기·주먹의 표(giant_moves.gd), 김·먼지·전격·튀는 조각(giant_fx.gd). 컷씬은 장면·카메라·빛·소리·대사의 표 하나와 그것을 돌리는 giant_film.gd이고, 무대 둘은 무너지는 도시(giant_city.gd)와 부서지는 장난감 방(giant_room.gd: 스테이지 5의 toyroom.gd가 그리는 그대로 지음)입니다. 게임이 컷씬을 틀고 건너뛰고 무대를 돌려놓는 곳은 cutscene.gd의 start_giant·_giant·end_film(묶음 2)과 main.gd의 enter_play(묶음 1)입니다.',
     [S + 'giant/giant_art.gd', S + 'giant/giant_bones.gd', S + 'giant/giant_pose.gd', S + 'giant/giant_moves.gd', S + 'giant/giant_fx.gd', S + 'giant/giant_film.gd', S + 'giant/giant_city.gd', S + 'giant/giant_room.gd']),
    ('stage1_duel', '스테이지 1-3: 광선검 결투',
     '총 없이 광선검 하나로 보스 한 명과 싸우는 스테이지(1.107.0). 규칙과 보스의 머리는 duel.gd(베기·막기·받아치기·피하기, 보스의 네 공격과 그 알림, 이지모드의 도움), 보스의 몸은 duelist.gd(광선검 남자 saberart.gd를 이어받음: 자세, 미끄러지는 발, 공격마다의 몸짓), 결투장은 duelring.gd, 바닥의 알림과 칼이 부딪치는 빛은 duelmarks.gd, 시작 장면은 duelopen.gd, 내 손과 칼(1인칭과 3인칭)은 saberhand.gd, 화면은 duelhud.gd. 게임이 부르는 곳은 game.gd의 begin(묶음 1), guns.gd의 update(묶음 1), enemies.gd의 update(묶음 3), 지켜보는 응애는 mitepal.gd의 _watching(묶음 3)입니다.',
     [S + 'duel.gd', S + 'duelist.gd', S + 'duelring.gd', S + 'duelmarks.gd', S + 'duelopen.gd', S + 'saberhand.gd', S + 'duelhud.gd']),
    ('final_stage1', '스테이지 최종장1: 강릉 공군 기지',
     '발칸포 자리에 앉아 드론과 적기 100기를 다섯 물결에 걸쳐 막는 스테이지(1.110.0). 곳: 지어낸 공군 기지와 건물 여섯, 폭격의 자국(airbase.gd), 건물과 주기장의 전투기와 언덕의 모래주머니를 짓는 것(basekit.gd), 그 재질과 하늘·바다·나무(airbaseart.gd), 폭발·연기·불을 그래픽 카드가 움직이는 층(airboom.gd). 싸움: 포가 눈을 따라가고 총알이 날아가고 앞서 겨눌 자리를 알려 주는 자리(flak.gd), 언덕의 다섯 자리(mount.gd)와 사지 않은 발칸의 덮개(tarp.gd), 발칸 사기와 군인 고용과 그 카드(battery.gd, batterycard.gd), 고용한 군인이 고르고 쏘는 법(gunner.gd), 보이기만 하는 장전병(ridgecrew.gd), 물결의 표와 일곱 가지 적이 하는 일, 신궁, 기지 방어도(airraid.gd), 작은 드론과 낙하산병의 메시(raidart.gd), 영상 속의 폭격기(jetart.gd), 주기장의 전투기(jetnear.gd). 보이고 들리는 것: 싸움 화면과 레이더(finalhud.gd), 작전 지도(basemap.gd), 거리와 늦게 오는 소리(raidvoice.gd), 층으로 나눈 음악(finalmusic.gd). 30초 영상(finalfilm.gd: 장면·대사·폭탄의 표와 그것을 돌리는 것). 게임이 부르는 곳은 main.gd의 enter_play·seat_key·final_for(묶음 1), cutscene.gd의 start_final(묶음 2), player.gd의 seat입니다. 시험이 아닌 것 셋: 찍어 보는 장면(final_show.gd), 솜씨를 정한 봇(raid_bot.gd), 포가 화면을 가리는 몫을 재는 것(gun_cover.gd).',
     [S + 'final/' + f for f in ('airbase.gd', 'basekit.gd', 'airbaseart.gd', 'airboom.gd', 'flak.gd', 'mount.gd', 'tarp.gd', 'battery.gd', 'batterycard.gd', 'gunner.gd', 'ridgecrew.gd', 'airraid.gd', 'raidart.gd', 'jetart.gd', 'jetnear.gd', 'finalhud.gd', 'basemap.gd', 'raidvoice.gd', 'finalmusic.gd', 'finalfilm.gd')]
     + ['godot/tests/final_show.gd', 'godot/tests/raid_bot.gd', 'godot/tests/gun_cover.gd']),
    ('final_stage2', '스테이지 최종장2: 강릉 앞바다 해안 진지 (밤의 발칸)',
     '밤의 바닷가 언덕에서 발칸 네 대 가운데 하나에 앉아 무전을 듣고 조명탄으로 밝히며 5분을 버티는 스테이지((다음 버전)). 최종장1의 것(묶음 final_stage1)을 이어받음. 곳: 언덕과 모래주머니와 신궁포대와 걸어갈 수 있는 땅(coast.gd), 땅의 높이(coastland.gd), 재질과 바다와 하늘(coastart.gd), 지도(coastmap.gd). 빛: 떠 있는 조명탄과 불이 어디에 얼마나 닿는지(night.gd), 그것을 모델에 곱하는 재질(nightlook.gd). 싸움: 일곱 대목과 128기, 무전, 보이는 것과 안 보이는 것(nightraid.gd), 전투기의 모습(raiderart.gd), 비호의 도착과 끝(rescue.gd; 비호의 모델은 아직 없음). 여는 영상(nightfilm.gd), 화면(nighthud.gd). 말할 글을 뽑는 것(night_lines.gd)은 시험이 아님. 언덕과 소리와 목소리와 음악을 만드는 도구(tools/coast)는 이 묶음에 없음.',
     [S + 'final/' + f for f in ('coast.gd', 'coastland.gd', 'coastart.gd', 'coastmap.gd', 'night.gd', 'nightlook.gd', 'nightraid.gd', 'raiderart.gd', 'rescue.gd', 'nightfilm.gd', 'nighthud.gd')]
     + ['godot/tests/night_lines.gd']),
    ('final_field', '걸어 다니는 강릉 공군 기지 (맵만 보관함)와 최종장의 군인들',
     '1.119.0까지의 최종장2(지상전)가 쓰던 맵. 스테이지는 (다음 버전)에 지웠고 맵은 뒤에 쓰려고 남긴 것이라 지금은 갈 수 있는 스테이지가 없음(Store.ST_FIELD, PackList.KEPT). 미리 지은 메시와 구운 빛으로 세우는 기지(field.gd), 그 셰이더와 화질의 세 단계(fieldart.gd), 땅의 높이(fieldland.gd), 1 m 칸의 길 찾기(fieldways.gd), 숨을 자리의 표(covers.gd), 지도(fieldmap.gd). 군인들의 모습과 몸짓(trooperart.gd)은 최종장1에서 고용한 군인이 씀. 찍어 보는 장면(troop_show.gd)은 시험이 아님. 기지와 사람을 만드는 도구(tools/field, tools/troops)는 이 묶음에 없음.',
     [S + 'final/' + f for f in ('field.gd', 'fieldart.gd', 'fieldland.gd', 'fieldways.gd', 'covers.gd', 'trooperart.gd', 'fieldmap.gd')]
     + ['godot/tests/troop_show.gd']),
    ('coop', '협동',
     '최대 네 명이 방장의 게임을 함께 하는 협동(1.112.0; 이 판의 주인이 정한 법칙은 CLAUDE.md의 "협동의 법칙", 이 세션이 대신 정한 것은 godot/STORY.md, 만들어진 모양은 godot/README.md의 "협동"). 게임마다 싸움을 통째로 돌리고 서로 맞아야 하는 것만 알립니다: 방과 나눠 주기(coop.gd), 전하는 길(wire.gd: 같은 공유기의 ENet과 인터넷의 중계를 한 번호로), 함께 싸우기(crew.gd: 적마다 누구를 노리는지와 누가 돌보는지, 맞은 것, 돈의 몫, 쓰러지기와 코인), 친구의 몸(friend.gd), 스테이지마다 제 것(part.gd의 heap·giant·beasts·ship·toys·realm·raid·plain …), 화면(coopui.gd, coophud.gd), 메인 장면에서 달라지는 것(play.gd). 중계 서버는 server/coop/ (Cloudflare Workers의 Durable Object). 시험은 게임 두 벌~네 벌을 정말로 켜서 이어 놓고 싸우게 합니다(coop_check.js). 봐 줄 점: 한 벌에서만 저절로 정해지는 것, 늦거나 잃은 소식에 어긋나는 곳, 남의 컴퓨터에서 온 값을 그대로 믿는 곳, 방장의 저장이 아닌 저장을 건드리는 곳.',
     [S + 'coop/' + f for f in ('coop.gd', 'wire.gd', 'crew.gd', 'friend.gd', 'part.gd', 'heap.gd', 'giant.gd', 'beasts.gd', 'ship.gd', 'toys.gd', 'toykitchen.gd', 'toyliving.gd', 'nightcrew.gd', 'realm.gd', 'hosted.gd', 'raid.gd', 'plain.gd', 'tower.gd', 'play.gd', 'coopui.gd', 'coophud.gd')]
     + ['godot/tests/coop.gd', 'godot/tests/coop_check.js', 'godot/tests/coop_show.gd', 'godot/tests/coop.sh', 'godot/tests/coop_apart.py', 'server/coop/src/index.js', 'server/coop/wrangler.toml', 'server/test/coop.test.mjs', 'server/test/coop_live.mjs']),
    ('stage8_war', '스테이지 8: 한반도 전쟁',
     '두 편 200개 부대가 스스로 싸우는 것을 보고 찍는 시뮬레이션(1.117.0; 이기고 지는 것, 총, 기록, 코인이 없음). 곳: 한반도의 입체 지도(korea.gd, 모습은 koreaart.gd). 전쟁: 부대의 싸움과 길(war.gd: 난수 번호가 같으면 전쟁도 같음), 건물이 부서지는 것(wartown.gd), 비행기와 미사일(warair.gd), 해군과 상륙(warsea.gd), 핵폭발(warnuke.gd), 점령과 행진(warwin.gd). 보이고 들리는 것: 연기와 빛(warfx.gd), 모형(warart.gd, warseaart.gd), 날씨(warsky.gd), 자막(warsubs.gd), 음악(warmusic.gd), 카메라(warcam.gd). 감독의 책상(warui.gd)과 지휘관 명부(koreaui.gd, soldiers.gd; 이야기는 data/soldiers*.json). 봐 줄 점: 같은 난수에서 전쟁이 달라지는 곳, 전쟁이 끝난 뒤에도 붙잡혀 있는 것, 프레임마다 모든 부대를 훑는 곳.',
     [S + f for f in ('korea.gd', 'koreaart.gd', 'koreaui.gd', 'soldiers.gd', 'war.gd', 'warair.gd', 'warart.gd', 'warcam.gd', 'warfx.gd', 'warmusic.gd', 'warnuke.gd', 'warsea.gd', 'warseaart.gd', 'warsky.gd', 'warsubs.gd', 'wartown.gd', 'warui.gd', 'warwin.gd')]
     + ['godot/tests/korea_show.gd', 'godot/tests/war_film.gd', 'godot/tests/stage8_speed.gd', 'tools/make_war_music.py', 'tools/make_war_sounds.py']),
    ('stage8_palace', '스테이지 8-1 주석궁과 8-2 내무반',
     '700 m의 궁전을 올라가 김정은을 쓰러뜨리면 북한이 항복하고 스테이지 8의 전쟁이 점령으로 끝나는 스테이지(1.117.0): 곳과 문과 승강기와 숨을 곳(palace.gd), 그 모습(palaceart.gd), 김정은과 두 동상(leaderart.gd), 호위병의 몸짓(trooper.gd)과 옷(troopart.gd). 내무반(barracks.gd)은 싸움이 없는 곳으로, 주인공의 자리와 전우 열아홉이 있음. 세기를 재는 봇(palace_bot.gd)과 찍어 보는 장면(palace_show.gd)은 시험이 아님.',
     [S + f for f in ('palace.gd', 'palaceart.gd', 'leaderart.gd', 'trooper.gd', 'troopart.gd', 'barracks.gd')] + ['godot/tests/palace_bot.gd', 'godot/tests/palace_show.gd']),
    ('stage_packs', '웹판이 따로 받는 묶음',
     '웹판의 데이터가 GitHub이 파일 하나에 받는 100 MiB를 넘지 않게 최종장, 스테이지 8과 8-1, 2-2의 큰 것을 떼어 그 스테이지를 처음 시작할 때 받는 것(1.110.0, 1.117.0): 무엇이 어느 묶음인지의 표(packlist.gd), 받고 읽는 창(stagepack.gd), 만드는 도구. 봐 줄 점: 받다가 끊기거나 엉뚱한 쪽이 왔을 때, 묶음이 오기 전에 그 안의 것을 부르는 곳.',
     [S + 'packlist.gd', S + 'stagepack.gd', 'tools/stage_packs.sh', 'tools/stage_packs.gd']),
]
EXTRA = ['godot/README.md', 'godot/REVIEW.md', 'godot/BUGS.md', 'godot/AUDIO.md', 'godot/tests/run.tscn', 'godot/tests/fight.tscn', 'godot/tests/touch.tscn', 'godot/tests/aim.tscn', 'godot/tests/bench.tscn', 'godot/tests/close.tscn', 'godot/tests/cloud.tscn',
         'godot/tests/final/final.tscn', 'godot/tests/final/final_aim.tscn', 'godot/tests/final/final_touch.tscn', 'godot/tests/final/final_fight.tscn', 'godot/tests/living_bots.tscn', 'godot/tests/room_light_bake.tscn', 'godot/tests/vulcan_show.tscn', 'godot/tests/night_lines.tscn', 'godot/tests/an2_show.tscn', 'godot/tests/saetbyol_show.tscn', 'godot/tests/singung_show.tscn', 'godot/tests/lion_show.tscn', 'godot/tests/final_show.tscn', 'godot/tests/korea_show.tscn', 'godot/tests/war_film.tscn', 'godot/tests/stage8_speed.tscn', 'godot/tests/palace_bot.tscn', 'godot/tests/palace_show.tscn', 'godot/tests/coop.tscn', 'godot/tests/coop_show.tscn', 'godot/tests/raid_bot.tscn', 'godot/tests/troop_show.tscn', 'godot/tests/final/README.md', 'godot/tests/final/ledger.json',
         'godot/tests/reference_stage1.json', 'godot/tests/balance_overrides.json', 'server/README.md', 'server/package.json']   # in the zip only
WATCH = ['godot/scripts/*.gd', 'godot/scripts/living/*.gd', 'godot/scripts/kitchen/*.gd', 'godot/scripts/giant/*.gd', 'godot/scripts/final/*.gd', 'godot/scripts/coop/*.gd', 'godot/tests/*', 'godot/tests/final/*', 'tools/*', 'server/src/*', 'server/test/*', 'server/coop/*', 'server/coop/src/*']   # every file here is in PARTS, EXTRA or SKIP
SKIP = ['tools/windows_icon.ico', 'tools/make_review_bundle.py', 'tools/chat_list.py', 'tools/slim_history.py', 'tools/build.sh', 'tools/build_app.sh', 'tools/build_site.sh', 'tools/subset_fonts.py']   # this script; the session's list of the owner's messages (no game in it, 1.78.1); what takes old big files out of the repository's past (nor in that, after 1.109.0); the browser game's (src/): its build, its old app (android/) and that app's font cutter, its Pages site
LANG = {'.gd': 'gdscript', '.py': 'python', '.js': 'javascript', '.mjs': 'javascript', '.sql': 'sql', '.toml': 'toml', '.sh': 'bash', '.nsi': 'nsis', '.cfg': 'ini', '.godot': 'ini', '.tscn': 'ini', '.md': 'markdown', '.json': 'json', '.html': 'html', '.yml': 'yaml'}
DECL = re.compile(r'(static func|func|class) ')

@functools.lru_cache(maxsize=None)
def read(rel):
    with open(os.path.join(ROOT, rel), encoding='utf-8') as f: return f.read()

def lines_of(rel): return read(rel).rstrip('\n').split('\n')

def secrets():
    out = []
    kp = os.path.join(ROOT, 'android', 'app', 'keystore.properties')
    if os.path.exists(kp):
        for line in open(kp, encoding='utf-8'):
            k, _, v = line.strip().partition('=')
            if k.strip().lower().endswith('password') and v.strip(): out.append(v.strip())
    if os.environ.get('YARD_DEV_PW'): out.append(os.environ['YARD_DEV_PW'])
    return out

def ranks(lines):
    """How good a place each line is to begin a piece: 3 a top-level func or class (with the comments over it), 2 a comment in a
    function's body (the long test functions go in sections), 1 any other statement of a function's body, 0 elsewhere."""
    r = [2 if t.startswith('\t#') else 1 if t[:1] == '\t' and t[1:2] not in ('', '\t', ' ') else 0 for t in lines]
    for i, t in enumerate(lines):
        if DECL.match(t):
            j = i
            while j > 0 and lines[j - 1].startswith('#'): j -= 1
            r[j] = 3
    return r

def pieces(files):
    """A part's files in as few pieces as keep each under CAP, of about the same size: each piece a list of [file, first line,
    last line] (lines counted from 1). Each cut is the best place ranks() names near an even share; a file's start is best of all."""
    rows = []   # (file, line, bytes, rank)
    for f in files:
        ls = lines_of(f)
        rows += [(f, i + 1, len(t.encode('utf-8')) + 1, 4 if i == 0 else r) for i, (t, r) in enumerate(zip(ls, ranks(ls)))]
    at = [0]   # the bytes before each row
    for row in rows: at.append(at[-1] + row[2])
    room = CAP - 16_000   # each piece's head (its title, what it holds, its list of files) and the fences round its files
    k = max(1, -(-at[-1] // room))
    cuts = [0]
    for j in range(1, k):
        share = at[-1] * j / k
        lo = max(share - 0.15 * at[-1] / k, at[-1] - (k - j) * room)   # near the share, and leaving no more for the rest than they can hold
        hi = min(share + 0.15 * at[-1] / k, at[cuts[-1]] + room)
        near = [i for i in range(cuts[-1] + 1, len(rows)) if lo <= at[i] <= hi]
        if not near: near = [min(range(cuts[-1] + 1, len(rows)), key=lambda i: abs(at[i] - min(share, hi)))]
        cuts.append(max(near, key=lambda i: (rows[i][3], -abs(at[i] - share))))
    cuts.append(len(rows))
    out = []
    for a, b in zip(cuts, cuts[1:]):
        segs = []
        for f, n, _, _ in rows[a:b]:
            if segs and segs[-1][0] == f: segs[-1][2] = n
            else: segs.append([f, n, n])
        out.append(segs)
    return out

def main():
    listed = {f for _, _, _, fs in PARTS for f in fs}
    known = listed | set(EXTRA) | set(SKIP)
    found = {os.path.relpath(p, ROOT).replace(os.sep, '/') for w in WATCH for p in glob.glob(os.path.join(ROOT, w)) if os.path.isfile(p) and not p.endswith('.uid')}
    missing = sorted(found - known)
    if missing: sys.exit('files in no part (put each in PARTS, EXTRA or SKIP): ' + ', '.join(missing))
    gone = sorted(f for f in listed | set(EXTRA) if not os.path.isfile(os.path.join(ROOT, f)))
    if gone: sys.exit('listed but not there: ' + ', '.join(gone))
    twice = sorted(f for f in listed if sum(f in fs for _, _, _, fs in PARTS) > 1)
    if twice: sys.exit('in more than one part: ' + ', '.join(twice))
    os.makedirs(OUT, exist_ok=True)
    for old in glob.glob(os.path.join(OUT, '*')): os.remove(old)
    texts = {'00_REVIEW.md': read('godot/REVIEW.md')}
    n = len(PARTS)
    for p, (key, label, about, files) in enumerate(PARTS):
        ps = pieces(files)
        for j, segs in enumerate(ps):
            one = len(ps) == 1
            lines = ['# 국방온라인: 야르07 Godot판 코드 · 묶음 %d · %s%s' % (p, label, '' if one else ' (%d/%d)' % (j + 1, len(ps))), '',
                     '이 파일은 코드 묶음 %d개(0~%d) 가운데 %d번%s입니다. 세 버전(웹·다운로드·앱)이 한 코드라는 것과 읽는 법은 `00_REVIEW.md`를 먼저 봐 주세요.'
                     % (n, n - 1, p, '' if one else '의 %d/%d(한 번에 올리기 좋게 나눈 것)' % (j + 1, len(ps))), '',
                     about, '', '이 파일에 든 것:', '']
            for f, a, b in segs:
                total = len(lines_of(f))
                lines.append('- `%s` (%d줄)' % (f, total) if (a, b) == (1, total) else '- `%s`의 %d~%d줄 (모두 %d줄)' % (f, a, b, total))
            for f, a, b in segs:
                body = '\n'.join(lines_of(f)[a - 1:b])
                fence = '````' if '```' in body else '```'
                head = '## `%s`' % f if (a, b) == (1, len(lines_of(f))) else '## `%s` (%d~%d줄)' % (f, a, b)
                lines += ['', '---', '', head, '', fence + LANG.get(os.path.splitext(f)[1], ''), body, fence]
            texts['part%02d_%s%s.md' % (p, key, '' if one else '_%dof%d' % (j + 1, len(ps)))] = '\n'.join(lines) + '\n'
    bad = [s for s in secrets() if any(s in t for t in texts.values()) or any(s in read(f) for f in EXTRA)]
    if bad: sys.exit('a secret is in the bundle: stopped')
    for name, t in texts.items():
        with open(os.path.join(OUT, name), 'w', encoding='utf-8') as f: f.write(t)
    z = os.path.join(OUT, 'yarr07-code-review.zip')
    with zipfile.ZipFile(z, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for name in texts: zf.write(os.path.join(OUT, name), 'yarr07-code-review/' + name)
        for f in sorted(listed | set(EXTRA)): zf.write(os.path.join(ROOT, f), 'yarr07-code-review/source/' + f)
    for name, t in texts.items():
        b = len(t.encode('utf-8')); print('%-40s %7.0f KB  ~%3.0fk tokens%s' % (name, b / 1024, b / 3.6 / 1000, '  over CAP' if b > CAP else ''))
    print('%-40s %7.0f KB' % ('yarr07-code-review.zip', os.path.getsize(z) / 1024))
    shutil.copyfile(z, os.path.join(ROOT, 'download', 'yarr07-code-review.zip'))   # (GitHub Pages serves it: the link in README.md)
    print('and download/yarr07-code-review.zip: https://wonbin641.github.io/legendary-octo-waffle/download/yarr07-code-review.zip')
    print('%d parts in %d files (each at most %.0f KB, about %.0fk tokens)' % (n, len(texts) - 1, CAP / 1024, CAP / 3.6 / 1000))

if __name__ == '__main__':
    main()
