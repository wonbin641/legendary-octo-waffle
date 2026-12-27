# 국방온라인: 야르07 · Claude 작업 규칙

이 파일은 새 세션이 시작될 때 자동으로 읽힙니다. 긴 세션 하나에 쌓여 있던 규칙을 여기로 옮겼습니다.

## 프로젝트

- **게임의 제목은 "국방온라인: 야르07"입니다** (이 판의 주인이 정함, 1.108.0, C-28): 주인의 말 "이 게임의 제목을 바꾼다. 국방온라인 :야르07 로." 1.107.0까지는 야르 07, 영어로 Yarr! 07이었습니다. 쌍점은 앞말에 붙이고, 야르와 07은 붙여 씁니다. 게임 코드에서는 `Ui.GAME`을 씁니다.
  - 사람이 읽는 곳은 모두 새 제목입니다(창과 화면, 설치 파일, 앱, 웹 페이지, 코인 상점의 결제 화면, 릴리스, 아티팩트). `run.tscn -- --only=name`이 봅니다.
  - 이름이 아니라 주소나 자리인 것은 그대로 둡니다: `Yarr07-Setup.exe`·`Yarr07.apk`·`Yarr07.exe`, 받는 주소, 설치 폴더와 제거 목록의 자리(`Yarr07`), 앱의 고유 이름(`app.yard07.game`). 바꾸면 옛 판 위에 업데이트로 깔리지 않습니다.
  - **저장 폴더의 이름(`Yarr! 07`)은 절대 바꾸지 않습니다**(`project.godot`의 `custom_user_dir_name` 두 줄). Godot는 PC의 저장 폴더를 게임 이름으로 만들어서, 이 두 줄이 없으면 모두의 저장이 사라진 것처럼 보입니다. 웹판의 저장은 브라우저의 `yarr07.godot.save`라 이름과 상관없지만, 이 열쇠도 바꾸지 않습니다.
  - 영어 제목은 주인이 아직 정하지 않았습니다. 지어서 쓰지 않습니다(스팀에 올릴 때 필요하니 그때 묻습니다).
- **이 게임의 전체 설정** (이 판의 주인이 정함, 1.108.0, C-28): 주인의 말 "이 게임의 전체 설정을 알려줄게. 2028년 가상현실로 들어갈수있는 VR기기가 나오고 2028년 국군은 훈련에 가상현실과 증강현실을 사용하게 됨."
  - 스테이지, 적, 대사, 브리핑, 컷씬, 도감, 스토어 글을 새로 쓸 때 이 설정과 어긋나지 않게 합니다.
  - 주인이 말한 것은 여기까지입니다. 플레이어가 누구인지, 스테이지들이 훈련 속의 일인지 같은 것은 정해진 것처럼 쓰지 말고 주인에게 묻습니다. 1.108.0의 게임 안에는 이 이야기가 아직 나오지 않습니다.
- 지금 만드는 것은 `godot/`의 **Godot 4.7(GDScript) 판**입니다. 브라우저판(`src/`, three.js)을 옮긴 것이고, 스테이지 5·6 등은 Godot판에만 있습니다.
- 웹판(`godot-web/`), Windows 설치 파일(GitHub 릴리스의 `Yarr07-Setup.exe`; 1.100.0까지는 `download/`), Android 앱(GitHub 릴리스의 `Yarr07.apk`, 1.107.0부터 테스트용; 1.81.0까지는 `download/`)은 같은 코드에서 내보내기 설정(`godot/export_presets.cfg`)만 바꿔 만듭니다.
- **PC에서만 서비스** (이 판의 주인이 정함, 1.81.0 뒤(12월 17일)): 주인의 말 "이제 야르07은 Pc에서만 서비스할 생각이니까 모바일앱은 더이상 만들지 말고. 하지만 삭제는하지마."
  - **Android 앱은 테스트용으로 다시 만듭니다** (이 판의 주인이 정함, 1.107.0, C-26): 주인의 말 "그리고 안드로이드 앱은 상업용이 아니로 테스트용으로라도 있어야겠어. 다시 내놓아." 1.81.0 뒤로 1.106.0까지는 만들지 않았습니다. 상업용이 아니라 테스트용이고, 서비스하는 것은 여전히 PC판입니다. 같은 게임을 그대로 담아 내놓을 때마다 설치 파일과 함께 만들고, GitHub 릴리스의 `Yarr07.apk`로 올립니다(받는 주소, 늘 가장 새 버전: <https://github.com/wonbin641/legendary-octo-waffle/releases/latest/download/Yarr07.apk>). 같은 이름과 같은 키라 예전 앱 위에 업데이트로 깔립니다.
  - 앱은 150 MB라 저장소에 넣지 않습니다(GitHub는 파일 하나에 100 MB까지). 서명 키는 GitHub에 보내지 않습니다: 이 컴퓨터가 서명하고 서명만(`tools/release/apk.sig`, 5 KB, 비밀이 아님) 저장소에 넣으면, GitHub의 컴퓨터가 바이트까지 같은 앱을 만들어 그 서명을 붙입니다(`tools/release/apk.py`의 첫머리).
  - 지우지 않는 것: 지금 버전의 앱(GitHub 릴리스), `tools/build_android.sh`, `export_presets.cfg`의 "Android" 설정, 게임 안의 앱·태블릿 코드와 그 시험(`run.gd`의 `_mobile()`), 비공개 저장소 fps-의 서명 키. 저장소에 있던 1.81.0의 앱은 1.109.0 뒤(12월 26일)에 지웠습니다(C-31, 아래의 "GitHub 용량").
  - 웹판은 지울 때까지 지금처럼 만듭니다(아래의 "최종 목표는 스팀"). 휴대폰 브라우저에서도 열리므로 아래의 터치 화면 규칙과 터치 시험(`touch.tscn`)도 그대로입니다.
  - 휴대폰 브라우저의 웹판은 막지 않습니다(주인의 말 "막지마", 1.82.0 때(12월 17일)). 휴대폰으로 들어와도 차단하거나 PC로 가라는 안내를 띄우지 않고 지금처럼 엽니다.
  - 이미 깔린 옛 앱(1.81.0)이 같은 계정의 클라우드 저장을 쓸 수 있습니다. 저장 형식을 바꿀 때는 옛 앱이 그 저장을 받아 다시 올려도 진행이 사라지지 않는지 살핍니다.
- **최종 목표는 스팀(Steam)에 올리는 PC판** (이 판의 주인이 정함, 1.105.0): 주인의 말 "이제 마이작판은 아에 만들지도 말고 사실 최종은 스팀에 올릴거라 pc다운로드 판이 아닌 웹버전은 삭제될거야. 그러니까 pc다운로드 판에 많은 노력을 기울여. 최고그래픽은 화질과 그래픽을 사양상관없이 최고로 하는것에 신경쓰고 낮은 그래픽은 최적화에 신경을 많이써. 렉이 안걸리고 낮은 사양에서도 원활하게 돌아가도록"
  - 힘은 **PC 다운로드판**(Windows 설치 파일)에 씁니다. 새 그림과 이펙트는 Windows판(Forward+)에서 먼저 보고 정합니다.
  - **웹판은 스팀에 올릴 때 지웁니다.** 그때까지는 지우지 않고 지금처럼 함께 만들어 내놓지만, 웹판만을 위한 새 일은 하지 않습니다. 지우는 때는 주인이 정합니다.
  - **마이작판은 만들지 않습니다.** 1.104.1이 마지막입니다. 만들던 스크립트와 틀과 시험, 옛 주소의 쪽은 1.109.0 뒤(12월 26일)에 지웠습니다(C-31, 아래의 "GitHub 용량").
- **그래픽의 목표와 화질 기준** (이 판의 주인이 정함, 1.107.0, C-26; 단계마다의 기준은 1.109.1, C-32): 주인의 말 "최고그래픽은 사양 상관없이 화질과 그래픽을 최고로 하고 낮은 화질은 낮은 사양에서도 끊기지 않게하는것을 목표로 한다고claude.md에 적어놔."(C-26), "화질 기준을 claude.md에도 적고 게임 안에도 적어놔. … 최고는 가능한 최고의 그래픽이라고 적고, 매우 높음은 gtx5060에서 144hz로 원활이 실행, 높음은 gtx4060에서 144hz로 원활히 실행, 보통은 gtx3060에서 144hz로 원활히 실행, 낮음은 gtx2060에서 144hz로 원활히 실행."(C-32), "응 프레임 우선을 모니터 주사율에 맞추게 바꿔. 그리고 자동은60hz에 맞추고. 둘다 claude.md와 인게임내 똑같이 적어 놔야한다."(C-33, 1.110.0)

    | 설정의 "그래픽" | 기준 (게임에 적힌 말과 똑같음) |
    | --- | --- |
    | 자동 | 60Hz에 맞춤 |
    | 프레임 우선 | 모니터 주사율에 맞춤 |
    | 최고 | 가능한 최고의 그래픽. 컴퓨터 사양과 상관없고, 무거워도 됩니다 |
    | 매우 높음 | RTX 5060에서 144Hz로 원활히 실행 |
    | 높음 | RTX 4060에서 144Hz로 원활히 실행 |
    | 보통 | RTX 3060에서 144Hz로 원활히 실행 |
    | 낮음 | RTX 2060에서 144Hz로 원활히 실행. 더 약한 컴퓨터에서도 끊기지 않는 것이 그림보다 먼저입니다(C-26) |

  - 게임의 설정에도 "자동(60Hz에 맞춤)"처럼 똑같이 적혀 있습니다(`Ui.GFX`). 그 아래에 이 말도 있습니다(`Ui.GFX_SAY`): "자동은 초당 60프레임, 프레임 우선은 모니터 주사율만큼의 프레임이 나오는 가장 좋은 단계를 스스로 고릅니다. 60Hz 모니터에서는 둘이 같습니다."
  - 기준을 바꾸면 이 표와 게임의 글을 함께 고칩니다. 서로 다르면 시험(`run.tscn -- --only=ladder`)이 실패합니다. 표의 칸은 게임의 말로 시작하고, 덧붙일 말은 마침표 뒤에 적습니다. 네 카드(GeForce)의 이름은 GTX가 아니라 RTX라서 RTX로 적었습니다.
  - "144Hz로 원활히"의 잣대(주인이 말한 것은 144Hz까지이고 나머지는 세션이 정함): 1920 × 1080 창에서 초당 144프레임(한 프레임 6.9 ms)이 나오고, 싸움이 붐벼도 120 아래로 내려가지 않는 것. 단계를 이보다 무겁게 만드는 그림은 그 위 단계에 넣습니다. 1.109.0까지는 초당 60프레임(붐벼도 50)을 잣대로 보았습니다(매우 높음만, C-28).
  - **아직 어느 카드에서도 재지 못했습니다.** 클라우드 세션에는 그래픽 카드가 없습니다. 그 카드가 있는 컴퓨터에서 F3을 눌러 찍은 화면이 있어야 압니다. 확인하지 못했으면 보고서에 그렇게 적습니다.
  - 144Hz는 프로세서도 맞춰야 합니다. 그림 없이 게임의 셈만으로 붐비는 여섯 곳(1, 2-1, 3-1, 5-1, 5-3, 최종장2)의 느린 프레임이 클라우드의 컴퓨터에서 7~8 ms입니다(`godot/README.md`의 "화질 기준"). 적이나 장치를 더하면 이 시간도 봅니다(`tests/bench.tscn`을 그림 없이).
  - 자동과 프레임 우선은 단계가 아니라 단계를 스스로 고르는 것이고, 다른 것은 몇 프레임에 맞추느냐뿐입니다(1.110.0, C-33). 둘 다 낮음부터 최고까지 오르내립니다. 그래서 144Hz 모니터의 프레임 우선은 위의 표대로 그 카드의 단계를 찾아갑니다(RTX 5060이면 매우 높음). 1.109.1까지는 둘 다 60에 맞추고 프레임 우선만 보통까지였습니다. 프레임 우선이 낮음보다 낮은 화질인 것은 아닙니다.
    - 프레임 제한을 걸거나 60Hz보다 느린 모니터면 그만큼에 맞춥니다. 모니터가 주사율을 알려 주지 않으면 60입니다.
    - 프로세서가 모니터를 못 따라가는 붐비는 곳에서는 단계를 내리지 않습니다: 그림을 낮춰도 프레임이 늘지 않습니다(초당 50이 넘고 카드에 여유가 있을 때만).
    - 웹판은 모니터 주사율을 알 수 없어서 프레임 우선도 60에 맞추고 보통까지만 올립니다(웹판만을 위한 새 일은 하지 않음).
  - Windows판의 화질은 다섯 단계입니다: 낮음, 보통, 높음, 매우 높음, 최고. 설정에서 고를 것은 자동과 프레임 우선까지 일곱입니다.
  - 새 스테이지나 새 모델을 넣거나 합치면 두 끝을 모두 봅니다: 최고의 그림과, 낮음에서 드는 시간(`tests/bench.tscn`, `godot/README.md`의 "얼마나 무거운지 재기").
- **그래픽 오차는 5퍼센트포인트까지 허용합니다** (이 판의 주인이 정함, 1.107.0, C-26): 주인의 말 "그래픽 오차5퍼센트포인트까지 허용한다고 claude.md 에 적어놔."
  - 그림에서 재는 비율(하얗게 날아간 넓이, 참고 사진이나 목표와의 밝기·색 차이 같은 것)이 목표나 기준에서 벗어나도 5퍼센트포인트 안이면 괜찮은 것으로 봅니다. 그런 흠은 고치느라 내놓기를 미루지 않고 보고서에 한 줄로 적습니다.
  - 이미 있는 시험의 기준은 그대로 둡니다(이 규칙을 까닭으로 시험을 느슨하게 하지 않음).
- 구조 안내는 `godot/REVIEW.md`(짧음)를 먼저 보세요. `godot/README.md`는 270 KB가 넘으니 **통째로 읽지 말고** `grep`이나 줄 범위로 필요한 부분만 읽습니다. 버그 목록은 `godot/BUGS.md`.
- **버그에는 발생한 날짜도 적습니다** (이 판의 주인이 정함, 1.107.0, C-ㅁ-7): 주인의 말 "좀비 경고같은건 버그노트에 적어놓고(참고로 발생한 날짜도 같이 기록하도록.이건 모든버그에 적용)". 맡은 일 밖에서 본 버그나 엔진 경고처럼 작은 것도 `godot/BUGS.md`에 적습니다. 버그마다(고친 것도) 제목 바로 옆에 그 문제를 처음 본 날을 한국 날짜로 `발생 2026-12-24`처럼 적고, 고친 버그의 묶음 제목에는 고친 날을 적습니다. 빠진 곳은 `run.tscn -- --only=bugs`가 찾습니다.
- 세션 B가 넘긴 인계 요약은 `godot/HANDOFF.md`(1.92.0, 12월 22일, 주인의 말 B-88)입니다. 스테이지 5 방들, 음악·효과음을 만드는 길, 시험과 내놓기, 남은 일이 기계용 형식으로 있습니다. 스테이지 다듬기나 BGM 작업 전에 읽고, 코드와 다르면 코드를 믿고 그 파일을 고칩니다.
- 계정 서버는 `server/`(Cloudflare Workers + D1). 비밀값과 서명 키는 저장소에 없고 환경 변수로만 건넵니다.

## 용어 (이 판의 주인이 정함, 1.68.0; 1.70.0과 1.76.0과 1.80.0과 1.86.0과 1.91.0과 1.93.0과 1.95.0과 1.101.0과 1.102.0에 더함)

- **이지 버전**(이지모드): 안드로이드 앱에 있던 **자동 사격**과 **좀비 시체 자동 사격**을 켠 판. 하드모드는 둘 다 끈 판입니다. 휴대폰·PC·웹 어디서든 고를 수 있습니다.
  - 웹판·윈도우판(안드로이드 앱과 태블릿이 아닌 곳): 이지모드의 자동 사격은 끌 수 없고 좀비 시체 자동 사격은 끌 수 있습니다. 하드모드에서는 둘 다 절대 쓸 수 없습니다(1.70.0).
  - 안드로이드 앱과 태블릿: 이지모드만 있고, 자동 사격과 좀비 시체 자동 사격을 둘 다 끌 수 있습니다(1.70.0: 앱에 아직 버그가 많아서).
  - 스테이지 6에서는 총 대신 고른 종족의 무기가 저절로 나갑니다(1.107.0, C-ㄷ-14: 주인의 말 "근데 6스테이지는 왜 이지모드가 적용안되는거지?"). 비기, 폭탄, Shift는 저절로 쓰지 않습니다.
  - 진행 상황(기록, 클리어, 가방의 돈, 무기 등)은 두 모드가 함께 쓰지 않고 모드마다 따로 저장합니다(1.70.0).
- **초기화면**: 게임을 켜면 처음 나오는 화면. 화면 가운데에 직사각형 상자 3개가 세로로 있습니다: 이지모드, 하드모드, 로그인. 로그인하면 바로 전에 하던 모드의 메인메뉴로 들어가고, 로그인하지 않고 이지모드·하드모드를 누르면 비로그인(게스트)으로 합니다. 안드로이드 앱과 태블릿은 "게임시작" 상자 하나만 있고 이지모드로 들어갑니다(1.70.0).
- **메인메뉴**: 스테이지 지도(스테이지 판)가 있는 화면. 초기화면에서 모드를 고르면 들어옵니다.
- **코인** (이 판의 주인이 정함, 1.76.0에 기록; 1.80.0에 만듦; 1.86.0에 코인 상점; 1.91.0에 코인 내역): 주인의 말 "코인 : 죽은 상태에서 사용하면 0.5초간 무적, 탄창 풀, 장전 풀, 체력 풀(full)"(1.76.0), "코인은 처음시작할때 모든플레이어에게 5개를 주고, 하루에 1개씩 무료로 제공되. 쌓이는 한계는 없어. … 죽으면 10초를 세고 그안에 코인을 쓰지않으면 죽는거지. 코인을 썼다고 응애는 살아나지 않아. … 120이 장전된 총알이고 1200이 예비 탄창인데 둘다 코인쓰면 최대수치로 회복 … 중독,출혈 상태 등도 회복 … 주위 적들에게 약간의 넉백, 중간보스나 보스에겐 약간의 경직(0.5초정도)"(1.80.0).
  - 혼자 하는 싸움에서 쓰러지면 이어하기 화면이 10초를 세고, 그 안에 코인을 쓰면 그 자리에서 일어납니다(체력·탄창·예비탄 가득, 상태 이상 풀림, 0.5초 무적, 주위 넉백, 보스·중간 보스 0.5초 경직). 응애는 되살아나지 않고, 스테이지 5의 팀 모드와 스테이지 6의 종족 전투에는 없습니다.
  - 처음 5개, 한국 시각 자정마다 1개(한계 없음). 두 모드와 계정의 모든 기기가 함께 씁니다. 자세한 것은 `godot/README.md`의 "코인과 이어하기".
  - **코인 상점**(1.86.0, 주인의 말 "과금상점 만들어. 코인하나는 원화 500원이고 3개에1달러야.1개,3개,10개,30개,100개 이렇게 팔아."): 1개 500원·$0.33, 3개 1,500원·$1.00, 10개 5,000원·$3.33, 30개 15,000원·$10.00, 100개 50,000원·$33.33. 메인메뉴 레일의 "코인 상점"에서 사고, 결제는 토스페이먼츠(원화는 카드·간편결제, 달러는 PayPal)입니다. 1.80.0에 기록한 "1개에 100원"은 이 값으로 바뀌었습니다.
  - 산 코인은 계정의 것이라 서버만 씁니다(저장의 `coin.buy`, 서버의 `orders`). 로그인해야 살 수 있고, 로그아웃하거나 계정을 지우면 기기에 남지 않습니다. 쓸 때는 무료 코인부터 씁니다.
  - 주인이 사업자 등록·통신판매업 신고·토스페이먼츠 계약을 마치고 키를 Cloudflare에 넣기 전까지 상점은 닫혀 있습니다("코인 판매를 준비하고 있어요"). 키와 비밀값은 저장소와 채팅에 적지 않습니다. 자세한 것은 `server/README.md`의 "코인 상점".
  - **코인 내역**(1.91.0, 주인의 말 "코인 내역 볼수있는곳 만들어. 언제 몇시 몇분 몇초에 코인을 샀고 어디스테이지에서 몇시에 코인 몇개를 썼고 언제 코인이 매일 들어오는 것때문에 몇시에 들어왔는지."): 코인 상점 맨 아래의 "코인 내역"에서 처음 받은 5개, 매일 무료 코인(한국 시각 자정), 쓴 코인(스테이지·모드·어떤 코인), 산 코인과 환불을 날짜마다 최근 것부터 한국 시각으로 초까지 봅니다. 쓴 기록은 저장의 `coin.log`(최근 100번)와 `coin.t0`(처음 시각), 산 시각은 서버의 `orders.paid`(`GET /shop/orders`)입니다. 옛 게임이 이 두 칸 없이 올려도 서버가 지킵니다. 자세한 것은 `godot/README.md`의 "코인과 이어하기".
- **기록**(순위) (이 판의 주인이 정함, 1.93.0): 주인의 말 "스테이지 깨면 기록에 가장 적게 쓴 코인으로 하고 코인이 같으면 빨리깬 순으로 적어놔." 스테이지(와 모드, 종족, 난이도)마다 그 판에서 쓴 코인이 적은 순, 코인이 같으면 빨리 깬 순으로 다섯까지 남깁니다. 1위가 최고 기록입니다. 깼을 때의 결과 화면과 메인메뉴의 "최고 기록" 칸(누르면 순위)에서 봅니다. 코인을 쓸 수 없는 팀 모드와 종족 전투는 빠른 순입니다.
  - 저장의 `rec`이고, `best`는 늘 1위의 시간입니다. 1.93.0 전의 기록은 코인을 몰라 "—"일 수 있고, 저장 코드는 1위의 시간만 담습니다. 자세한 것은 `godot/README.md`의 "기록과 순위".
- **시점**(1인칭·3인칭)과 **주인공**(남자·여자) (이 판의 주인이 정함, 1.95.0): 주인의 말 "지금 게임이 1인칭인데 3인칭으로도 바꿀수있게하고, 주인공 캐릭터 3d 모델도 남자,여자 2개 만들어놔. 나중에 내가 고화질 사진줄게. 지금은 대충만들어." 싸우는 중에 H 키, 그리고 일시정지·설정·메인메뉴의 "주인공"에서 바꿉니다. 처음은 1인칭과 남자입니다.
  - 두 모델은 주인의 사진이 올 때까지 쓰는 **임시 모델**입니다. 사진을 받으면 `godot/scripts/heroart.gd`의 `LOOKS`를 고치거나 뼈 23개에 맞춘 메시로 바꿉니다. 몸짓(`hero.gd`), 카메라(`view3.gd`), 고르는 화면(`herostage.gd`)은 그대로 씁니다.
  - 3인칭은 그림만 바꿉니다. 이동·총알·적·난이도는 1인칭과 똑같아야 하고(`View3.look`이 눈을 조준선 아래로 돌림), 설정(`view3`, `hero`)은 기기의 것이라 계정 저장에 넣지 않습니다. 자세한 것은 `godot/README.md`의 "시점과 주인공".
- **스테이지 6의 법칙** (이 판의 주인이 정함, 1.101.0, C-ㄷ-1): 주인의 말 "스테이지6의 법칙은 시작하기전에 네 종족중 하나를 골라서 스테이지 6종류들 끝까지 그 종족으로만플레이하게되는거야. 일단엘프로깨면 패시브스킬 주인공이속10프로 회피율50프로. 그리고총기파츠를얻는데 총기하나에만 장착가능하고 못바꿈. 무한사거리와무한줌을가진 조준경. 마우스휠로 확대가능."
  - 스테이지 6에 처음 출동할 때 엘프·드워프·오크·악마 중 하나를 고르고, 만들어진 스테이지(6-1, 6-2, 6-A, 6-B; 6-3은 만들면 더해짐)를 그 종족으로만 끝까지 깹니다. 싸우는 도중에 다른 종족으로 바꾸는 것(6-1의 교대 모드, 6-A의 Tab)은 없앴고, 6-1과 6-B를 혼자 하는 것은 **단독 모드**(고른 종족의 전사들이 차례로 싸움)입니다.
  - 한 게임에 한 종족(1.107.0, C-ㄷ-8): 주인의 말 "플레이어는 절대 한 게임에서 여러종족의 스킬을 얻지 못한다. 처음선택한 종족으로 끝까지 가는거야." 처음 고른 종족은 도중에도, 끝까지 깬 뒤에도 바꿀 수 없습니다. 게임은 모드마다 하나이고, 진행을 초기화하면 새 게임이라 다시 고릅니다. 1.101.0과 1.102.0에 여러 종족으로 깬 저장은 하나만 남깁니다(`Law.fix`, `Law.due`). 두 종족의 보상이 함께 있는 것을 전제로 코드나 시험을 만들지 않습니다.
  - 엘프의 보상은 액티브 스킬 **바람걸음**과 총기 파츠 **천리안 조준경**(총 하나에만 달고, 한 번 달면 떼거나 옮길 수 없음; 들여다보는 동안 사거리와 배율에 끝이 없고 마우스 휠로 확대)입니다. 바람걸음은 1.101.0에 늘 켜진 패시브(이동 속도 +10%, 회피 50%)였다가 1.107.0에 바뀌었습니다(C-ㄷ-6): 주인의 말 "엘프 패시브 스킬을 액티브로 바꾸고 지속시간20초에 지속시간지난이후로 쿨타임 3분. 투명,이속30프로 증가,회피율 50프로,발,총기 소리0이 됨. 그렇지만 몸에 맞는 피격판정은 그대로임. 즉 적은 자신을 인식 못하지만 허공에 쏘다가 내가 맞을수 있음." 스테이지 1~5에서 Q입니다.
  - 드워프의 보상(1.102.0, C-ㄷ-4): 주인의 말 "드워프 보상은 액티브 스킬은 지금 드워프의 궁극기와 같아. 포탑을 건설하고, 드워프에게 망치도 주고 망치로 포탑을 때리면 포탑체력이 회복돼. 패시브는 5초간 안맞으면 방어막 200이 생성돼. 그리고 상태이상을 안당해. 기절, 화상, 출혈 등등. 포탑은 첨부파일을 참고해서 만들어. 이 포탑은 거대포탑이고 사람키의 3배이다." 액티브 스킬 **거대 룬 포탑**(스테이지 1~5에서 X; 게이지와 수치는 스테이지 6의 드워프 비기 그대로), 포탑 앞에서 V가 되는 **룬 망치**(한 번에 포탑 체력 15%), 패시브 **룬 갑주**(5초 동안 안 맞으면 방어막 200, 상태 이상 면역)입니다. 스테이지 6의 드워프도 같은 포탑(높이 5.4 m)과 망치를 씁니다.
    - 좀비 스테이지(2, 2-1, 2-2, 2-N)에서는 룬 갑주가 없는 것과 똑같습니다(1.107.0, C-ㅂ-12): 주인의 말 "드워프도 감염과 중독을 막지 못해. 좀비스테이지에서는 패시브가 없는것과 똑같아." 감염·중독·기절에 걸리고 방어막도 없습니다. 포탑과 망치, 엘프의 바람걸음은 거기서도 씁니다(바람걸음도 끌지 물었고 주인이 "바람걸음 그대로 두기"로 정함, C-ㅂ-13).
  - 오크의 보상(1.107.0, C-ㄷ-6): 주인의 말 "오크 패시브스킬. 자신의 반경 10M내에서 생명력 흡수함. 자신과 근접한 적에게는 100퍼센트. 10미터에서는 10퍼센트. 가까울수록 흡수율 높아짐. 상대가 받은데미지(자신이 가한데미지 아님. 드론체력이 100이면 생명력흡수 100%일때 로켓런처 쏴도 최대한 체력100만 흡수함.)액티브스킬:전쟁의 포효. 크게 포효하여 모든 아군들이 사기를 얻는다.  30초간 슈퍼아머(경직,밀림없음.총기 반동없음.)공격속도50%증가.초당 체력 50 회복. 스테이지당 한번만쓸수있음." 패시브 **피의 갈증**(이름은 이 판이 지음)과 액티브 스킬 **전쟁의 포효**(스테이지 1~5에서 B)입니다.
  - 악마의 보상(1.107.0, C-ㄷ-8, C-ㄷ-10, C-ㄷ-12, C-ㄷ-13): 주인의 말 "악마는  패시브 스킬은 상시 날아다니는거야. 끌 수도 있고. 액티브스킬의 이름은 악마의 속삭임:관계역전(한자로표기).근데 일단 스킬내용은 두가지중 하나를 선택할건데 밸런스때문에 고민중이야. 하나는 악마가 5초간 360도 구를만들어 자신을 감싸는 배리어를 만들고 자신에게 오는 모든 투사체들을 쏜 물체에게로 돌려주는거야. 두번째 방식은 스킬을 쓴 순간 전 맵에 있는 모든 투사체들이 다시 자신을 발사한 존재에게 돌아가서 데미지를 주는거임. 두 방식 각각 토글식으로 만들어봐."(C-ㄷ-8), "일단 액티브의 두방식은 그대로 놔두고,하나더 추가해봐. 시간정지. 모든 적의 투사체를 멈춘다. 5초간. 그때 적이 발사해도 1m를 못가고 멈춤. 쿨타임은 30초.  그리고 악마의 나는 방식을 변경해. 패시브 스킬이고 점프하면 기존보다 몇배의 높이로 점프한다.한4~5m정도. 그리고 이단점프가 가능하다. 이단점프하면 10m는 올라가겠지.  높은곳에서 떨어져도 자동으로 날개가 펴져서 서서히 내려온다."(C-ㄷ-10), "방식2 적에게 되돌리는걸 쿨타임을 아에 없애."(C-ㄷ-12), 방식 2가 내가 쏜 로켓과 아군이 쏜 것까지 돌려보내던 것에 "아군과 나는 해당 안돼게 해"(C-ㄷ-13) 패시브 **악마의 날개**(이름은 이 판이 지음; 스테이지 1~5에서 점프 5 m, 이단 점프 10 m, 떨어지면 저절로 활강, B로 끄고 켬; 늘 떠 있던 C-ㄷ-8의 방식은 없앰)와 액티브 스킬 **악마의 속삭임: 關係逆轉**(스테이지 1~5에서 Q)입니다.
  - 악마의 속삭임의 세 방식(방식 1 구체 배리어, 방식 2 전체 되돌리기, 방식 3 시간정지 時間停止; 쿨타임은 40초, 없음, 30초; 설정과 일시정지에서, 싸우는 중에는 J로 바꿈)은 주인이 하나를 고를 때까지 모두 둡니다. 고르면 나머지와 바꾸는 곳을 뺍니다. 세 방식 모두 적이 쏜 것에만 통합니다: 내가 쏜 것과 아군이 쏜 것은 멈추지도 돌아가지도 않고, 되돌아간 것이 터져도 나와 아군은 다치지 않습니다(C-ㄷ-13).
  - 네 종족의 비기(궁극기)의 모습(1.107.0, C-ㄷ-14): 주인의 말 "솔직히 각 종족들의 궁극기가 이펙트가 불분명하고 범위도 잘 모르겠어. 좀 눈에 띄게 해봐." 비기마다 범위의 끝에 선이 그려지고(나와 우리 편은 종족의 색, 적은 빨강과 빗금), 조준선 아래에 범위가 몇 m인지, 적의 비기 안이면 바깥까지 몇 m인지 나옵니다. 선은 규칙의 범위와 늘 같아야 합니다(시험이 견줌). 자세한 것은 `godot/README.md`의 "비기의 모습과 범위".
  - 저장의 `law`이고 모드마다 따로입니다. 자세한 것은 `godot/README.md`의 "스테이지 6의 법칙".

## 건드리지 않는 것

- `src/`, 저장소 맨 위의 `index.html`·`game.js`(브라우저판과 그 결과물), `android/`는 고치지 않습니다.

## 브랜치와 내놓기

- 작업 브랜치는 `demon-maps`입니다(메인 세션만. 보조 세션과 메타 세션은 아래의 "여러 세션이 함께 일할 때"를 따름).
- 내놓기는 `main`을 fast-forward 합니다: `git push origin demon-maps:main`.
- 끝난 작업은 묻지 말고 바로 내놓습니다(메인 세션만):
  1. 버전 올리기(`godot/export_presets.cfg`의 `version/name`; 기능은 마이너, 고침은 패치)와 릴리스 글 `tools/release/notes.md`(첫 줄은 `# 버전 (한국 날짜)`, 그 아래에 새로워진 것 두세 줄; 빌드 전에 씀: 그 날짜가 설치 파일 속의 날짜도 됨)
  2. 웹판: `GODOT=... ./tools/build_godot.sh` → `godot-web/`(GitHub Pages; 최종장이 따로 받는 `final.pck`도, 1.110.0)와 `build/godot-artifact/`(그 조각 `f….wasm`들도 함께 올림) (마이작 묶음은 1.105.0부터 만들지 않음)
  3. Windows: `./tools/build_windows.sh` → `build/windows/Yarr07-Setup.exe`
  4. Android(테스트용, 1.107.0부터 다시): `./tools/build_android.sh` → `build/android/Yarr07.apk`와 그 서명 `tools/release/apk.sig`. 그다음 `tools/release/release.sh tested`로 설치 파일과 앱의 해시를 `tools/release/sha256.txt`에 적음
  5. Linux 스모크 시험: `build/linux/Yarr07.x86_64 --headless -- --smoke`
  6. claude.ai 아티팩트 "국방온라인: 야르07"(1.107.0까지 "Yarr 07 Godot")을 `build/godot-artifact/`로 새 버전 올리기
  7. 커밋은 지금까지처럼: 기능 커밋 하나("Stage 5: ... (1.48.0)", 영어, 본문에 무엇을 왜), 그다음 "Release x.y.z: web, Windows installer and Android app"(`godot-web/`과 `tools/release/sha256.txt`, `tools/release/apk.sig`)
  8. `main`에 올린 뒤: GitHub의 컴퓨터가 설치 파일과 앱을 만들어 릴리스 `v버전`에 올립니다(6분쯤). 앱이 시험한 것과 다르게 나오면 앱만 빠지고 설치 파일은 나옵니다: `status`가 "NOT the tested file: Yarr07.apk"라고 알립니다. 만드는 스크립트의 잘못이면(게임은 그대로) 고쳐서 `main`에 올리면 GitHub의 컴퓨터가 그 릴리스에 앱만 더하고(1.107.0에 그렇게 함), 게임을 고쳐야 하면 다음 패치로 냅니다. `tools/release/release.sh status`로 릴리스가 나왔는지, 올라간 파일이 시험한 것과 같은지, 받는 주소가 열리는지 봅니다. 릴리스가 나오지 않으면 받는 주소는 앞 버전을 가리키니, Actions의 기록을 보고 고쳐서 다시 올립니다. 그다음 GitHub의 Windows 컴퓨터가 그 설치 파일을 설치하고 켜 봅니다(1.106.0; 릴리스를 막지는 않음): `tools/release/release.sh windows`로 결과와 화면 그림을 보고, 잘못된 것이 있으면 고쳐서 다음 패치로 내놓습니다
- **설치 파일은 GitHub 릴리스에 있습니다** (이 판의 주인이 정함, 1.100.0 뒤(12월 24일), 1.100.1부터): 주인의 말 "릴리스로 옮기기", "GitHub이 올리게 하기". 클라우드 세션은 릴리스를 만들 수 없어서(403) `main`에 새 버전이 올라오면 `.github/workflows/release.yml`이 `tools/release/release.sh`로 만들어 올립니다.
  - 받는 주소(늘 가장 새 버전): <https://github.com/wonbin641/legendary-octo-waffle/releases/latest/download/Yarr07-Setup.exe>.
  - 시험한 파일과 바이트까지 같을 때만 올라갑니다. 그래서 `godot/music/`에 새 곡을 더하면 Godot가 만든 `.import` 파일도 함께 커밋합니다(그 안에 고유 번호가 있음). 글꼴(`godot/fonts/`)의 것도 저장소에 있습니다(1.101.0: 글자를 더한 글꼴의 번호가 GitHub에서 달라져 첫 릴리스가 멈췄음). 모델의 그림처럼 들여오는 설정을 고친 폴더의 것도 `godot/.gitignore`에 그 폴더를 적고 함께 커밋합니다(1.110.0: 최종장의 두 폴더가 빠져 있어서 다른 컴퓨터에서는 최종장2에 땅이 없었음; `run.tscn -- --only=packs`가 봄). 그 밖의 것은 넣지 않아도 됩니다: `build_godot.sh`가 만들기 전에 지우고 새로 만듭니다.
  - `download/Yarr07-Setup.exe/`는 옛 주소로 온 사람을 릴리스로 보내는 쪽입니다. 지우지 않습니다.
- **GitHub 용량** (이 판의 주인이 정함, 1.109.0 뒤(12월 26일), C-31): 주인의 말 "깃허브 용량이 부족하다는데 웹버전,마이작,안드로이드 옛버전 다 삭제해." 그때 저장소는 6.4 GB였고 거의 모두 지난 버전들의 기록이었습니다. 파일을 지우고 커밋하는 것만으로는 줄지 않고, 지난 기록에서도 빼야 줄어듭니다.
  - 지금 열려 있는 웹판은 그대로 두고 새 버전마다 계속 만듭니다(주인의 답 "옛 버전만 삭제").
  - 지운 것(12월 26일): 저장소의 1.81.0의 앱(`download/Yarr07.apk`)과 마이작의 것, 릴리스의 마이작 ZIP 7개와 1.107.0·1.108.0의 앱(주인의 답 "GitHub 자동 작업으로"). 되살리지 않습니다(저장소의 것은 `run.tscn -- --only=release`가 봄). 지금 버전의 앱과 릴리스의 Windows 설치 파일은 모두 그대로입니다.
  - **지난 기록에서도 이 셋의 옛 버전을 뺍니다**(주인의 답 "말씀하신 셋만": 옛 Windows 설치 파일 84개는 기록에 남겨 둠). **아직 하지 않았습니다.** 지금 일하는 보조 세션(C-ㄹ, C-ㄴ)의 일을 합친 뒤, 주인이 `main` 보호 규칙을 잠깐 꺼 주면 메인 세션이 `tools/slim_history.py`로 합니다(복사본에서 연습해 둠: 6.4 → 4.8 GB). 순서와 주의할 것은 `godot/README.md`의 "GitHub 용량과 지난 기록".
  - 기록을 빼고 나면 커밋의 번호가 바뀝니다. 그 뒤에는 어느 세션도 그 전에 받아 둔 저장소에서 합치거나 올리지 않습니다(지운 파일이 모두 되살아남). 새로 받아서 이어 갑니다.
- 기능을 바꾸면 `godot/README.md`의 해당 부분도 함께 고칩니다(버전 번호와 "이 판의 주인이 정함" 같은 출처를 적는 기존 방식 그대로).

### 여러 세션이 함께 일할 때 (이 판의 주인이 정함, 1.97.0 뒤(12월 23일))

- 세션은 세 종류입니다. 주인의 말: "너는 메타세션이야. 야르07프로젝트의 세션들을 총괄하는세션이다. 기호는ㄱ,ㄴ,ㄷ 이렇게 가고 지금너는 ㄱ 세션이다. 내가앞으로만들 보조세션은 메인세션C와 병렬로가는세션이고 올리는권한은없고 C-ㄱ,C-ㄴ 이렇게간다. 나중에D세션이 메인이되면그때추가된 보조 세션은D-ㄱ 이렇게되는거지."
  - **메인 세션** (A, B, C, D…): 게임을 만들고 내놓습니다. 한 번에 하나뿐입니다.
  - **보조 세션** (C-ㄱ, C-ㄴ…): 메인 세션과 나란히 맡은 일을 합니다. 내놓지 않습니다. 기호는 그때의 메인 세션 글자에 ㄱ, ㄴ, ㄷ을 차례로 붙입니다. 메인이 D로 바뀌면 그 뒤에 더하는 보조 세션은 D-ㄱ부터이고, 있던 C-ㄱ은 그대로 C-ㄱ입니다.
  - **메타 세션** (ㄱ, ㄴ, ㄷ…): 프로젝트의 세션들을 총괄합니다(규칙 정리, 세션들의 상태 보기, 세션 사이에 전할 말 만들기). 내놓지 않습니다.
- **지금 메인 세션: C.** 메인 세션만 내놓습니다(주인의 말 "현재는세션C만 내놓게하자"). 메인은 주인만 바꾸고, 바뀌면 이 줄을 고칩니다. C가 끝난 것 같아도 다른 세션이 스스로 내놓지 말고 누가 내놓을지 주인에게 묻습니다.
- 새 세션의 종류와 기호는 주인이 첫 말에서 정해 줍니다. 말이 없으면 보조 세션으로 보고, 아래 "답의 맨 앞에 라벨 한 번"의 표에서 다음 기호를 고릅니다(동시에 연 세션과 겹치지 않게 다른 브랜치의 표도 봄).
- 메인 세션만 하는 일: `main`과 `demon-maps`에 push, 버전 올리기(`export_presets.cfg`, `project.godot`), 웹판·Windows·Android·리뷰 묶음 만들기(`godot-web/`, `download/`)와 릴리스 글·해시(`tools/release/`), 아티팩트 "국방온라인: 야르07" 올리기, 계정 서버 배포, `godot/tests/final/ledger.json`과 `godot/HANDOFF.md` 고치기.
- **보조 세션과 메타 세션**은 자기 브랜치에서 고치고 시험까지만 합니다.
  - 최신 `main`에서 브랜치를 만들고(예: `stage1`, 클라우드가 정해 준 `claude/…`도 됨) 커밋은 그 브랜치에만 올립니다.
  - 관련 시험만 돌립니다. 대규모 시험과 최종 시험은 메인 세션이 버전 번호에 따라 돌립니다. 시험이 바꾼 장부는 커밋하지 않고 되돌립니다: `git checkout -- godot/tests/final/ledger.json`.
  - 버전은 내놓을 때 정하므로 커밋 제목에는 적지 않고, 문서·코드 주석·시험 이름의 버전 자리에는 `(다음 버전)`이라고 적습니다.
  - 새 시험 묶음은 `run.gd` 맨 끝(`_finish()` 바로 앞)에서 부릅니다. 앞에 넣으면 그 뒤 시험들의 난수 차례가 바뀝니다(`BUGS.md` 10번).
  - 보고서에는 내놓은 링크 대신 브랜치와 커밋을 적고, 아직 내놓지 않았다고 밝힙니다.
- **메인 세션**은 주인이 합치라고 한 브랜치를 하나씩 합칩니다(`git fetch` 뒤 `git merge origin/<브랜치>`). 라벨 표의 줄이 부딪치면 둘 다 남깁니다. `git grep -nF "(다음 버전)"`으로 찾아 번호로 바꾸고(이 절의 설명은 그대로 둠), 합친 코드로 시험을 돌린 뒤 위의 차례대로 내놓습니다. `godot-web/`과 `download/`, `tools/release/sha256.txt`는 합치지 않고 새로 만듭니다.
- 한 파일에 몰린 일은 두 세션이 함께 하지 않습니다: 배경음악(`music.gd`), 메뉴와 화면(`ui.gd`), 총(`guns.gd`). 맡은 일이 겹치는 것을 알면 먼저 주인에게 알립니다.

## 시험

- **돌린 시험은 모두 통과해야 합니다.** 시험을 지우거나 느슨하게 만들지 않습니다.
- 사용자가 요청한 동작으로 바뀐 경우에만 기대값을 고칠 수 있습니다. 그때는 보고서에 적습니다.
- 새 기능에는 시험을 더합니다(보통 `godot/tests/run.gd`).
- **최종 시험 (이 판의 주인이 정함, 1.74.0 뒤; 앞으로도 계속 적용하는 규칙)**: 50번 넘게 돌고 한 번도 실패하지 않은 시험은 `godot/tests/final/`의 최종 시험으로 옮깁니다. 한 번 옮기고 끝나는 것이 아니라 시험이 50번을 채울 때마다 옮깁니다. 최종 시험은 주인이 "최종 테스트 돌려"라고 할 때와, 중간 숫자가 30의 배수인 버전에서 대규모 시험을 돌릴 때(아래 "어떤 시험을 돌릴지") 돌리고, 그 밖에는 돌리지 않습니다.
  - 돌리기: `godot --headless --path godot res://tests/final/final.tscn` (1,565개, 5분쯤), 조준 시험의 최종 시험 `xvfb-run ... res://tests/final/final_aim.tscn` (14개, 진짜 창 필요), 손가락 시험의 최종 시험 `xvfb-run ... res://tests/final/final_touch.tscn` (24개, 2400 × 1080 창; 1.90.0), 자동 플레이의 최종 시험 `godot --headless --path godot res://tests/final/final_fight.tscn` (6개, 1분쯤; 1.101.0), 웹판 소리 시험의 최종 시험 `node godot/tests/web_sound.js --final` (21개, 5분쯤; 1.108.0). 무엇을 옮겼고 어떻게 셌는지는 `godot/tests/final/README.md`.
  - 세기: 모든 시험이 끝날 때 검사마다 돈 횟수와 실패를 `godot/tests/final/ledger.json`에 적습니다(`tests/ledger.gd`, `tests/ledger.js`). 시험을 돌려 바뀐 이 파일은 그 작업의 커밋에 함께 넣습니다(메인 세션만).
  - 옮기기: 평소 시험 끝에 `N checks have run 50 times or more and never failed`가 나오면 `python3 tools/final_tests.py`로 보고, `python3 tools/final_tests.py move`로 옮기고, 평소 시험을 다시 돌려 통과를 확인한 뒤 보고서에 적습니다. 최종 시험에서 실패한 최종 검사는 규칙대로 평소 시험으로 되돌립니다(`back`). `run` 말고 다른 시험에서 처음으로 옮길 검사가 생기면 그 시험에도 최종 모드를 만듭니다(`godot/tests/final/README.md`의 "옮기기"). 지금 최종 모드가 있는 시험은 `run`, `aim`, `touch`(1.90.0), `fight`(1.101.0), `web_sound`(1.108.0)입니다.
  - 아래의 "대규모 시험"(모든 시험)과 주요 명령은 평소 시험입니다. `run.tscn`은 평소 검사(`check`)만 알리고, 최종 검사(`final_check`)와 그것에만 필요한 준비(`if final_mode:` 아래, `final.gd`의 함수)는 건너뜁니다. `aim.tscn`과 `touch.tscn`, `fight.tscn`도 최종 검사는 알리지 않습니다(그 일은 평소에도 함).
  - 새 검사는 평소 시험에 `check(...)`로 넣습니다. 최종 검사가 지키는 동작을 바꾸면 보고서에 적고 최종 시험을 권합니다(최종 시험을 돌리는 버전이 아니면 돌리지는 않음).
- **어떤 시험을 돌릴지 (이 판의 주인이 정함, 1.69.0; 1.71.0에 고침; 1.78.1 뒤(12월 16일)에 다시 정함)**: 주인의 말 그대로 "앞으로 버전 중간숫자가 10의 배수일경우에만 대규모 시험을 돌리고, 바로 전 버전에 대규모 시험을 돌렸으면 중간숫자가 10의 배수여도 관련 시험만 돌려. 그리고 중간숫자가 30의 배수일경우에 최종시험까지 돌려."
  - 중간 숫자는 버전의 가운데 숫자입니다. 1.80.0과 1.80.1은 80, 1.79.2는 79입니다(2.0.0처럼 0이면 10과 30의 배수로 봅니다).
  - **대규모 시험**: 아래 주요 명령의 평소 시험을 모두 돌립니다(웹·계정 시험까지). 중간 숫자가 10의 배수인 버전(1.80, 1.90, 1.100 …)에서만 돌리고, 바꾼 것의 크기는 따지지 않습니다.
  - 다만 바로 전에 내놓은 버전이 대규모 시험을 돌렸으면, 중간 숫자가 10의 배수라도 관련 시험만 돌립니다. 예: 1.80.0이 대규모 시험을 돌렸으면 1.80.1은 관련 시험만 돌리고, 1.80.2는 바로 전(1.80.1)이 관련 시험만 돌렸으니 다시 대규모 시험을 돌립니다.
  - **최종 시험까지**: 중간 숫자가 30의 배수인 버전(1.90, 1.120 …)에서 대규모 시험을 돌릴 때는 최종 시험(`final.tscn`, `final_aim.tscn`, `final_touch.tscn`, `final_fight.tscn`, `web_sound.js --final`)도 돌립니다. 바로 전 버전 때문에 관련 시험만 돌리는 버전은 최종 시험도 돌리지 않습니다.
  - 그 밖의 모든 버전: 그 버전에서 고치거나 만든 것에 관련된 시험만 돌립니다.
  - 1.78.1까지 쓰던 규칙(짝수 버전의 대규모 변경에서 모든 시험; 1.71.0의 소규모 기준 넷과 "짝수 버전이 두 번 소규모로 지나가면 모두" 안전망)은 이 규칙으로 바뀌었습니다. 그 내용은 `godot/README.md`의 "만들기와 시험"에 남겨 두었습니다.
  - 마지막으로 대규모 시험을 돌린 버전은 `godot/README.md`의 "만들기와 시험"에 적어 둡니다. 바로 전 버전이 돌렸는지는 그것으로 봅니다.
  - 버전과 상관없이 늘 돌리는 것:
    - 화면에 나오는 글을 바꾸면 글꼴 검사(`run.tscn -- --only=font`, 몇 초)를 돌립니다(1.69.0의 새 글에서 두 글자가 빠졌는데 건너뛴 시험이라 못 봤음).
    - 내놓기 5단계의 Linux 스모크 시험(몇 초)은 내놓는 판이 켜지는지 보는 것이라 언제나 돌립니다.
  - 관련 시험 고르기:
    - 초기화면·계정·저장: `run.tscn -- --only=accounts`, `touch.tscn -- --only=title`, `aim.tscn -- --only=title`. 서버를 바꾸면 `(cd server && npm test)`.
    - 코인·이어하기·코인 상점·코인 내역: `run.tscn -- --only=coin,coinshop,coinlog,accounts`(1.91.0). 계정 코드(`cloud.gd`)나 서버를 바꾸면 `(cd server && npm test)`와 `GODOT=... node test/game.test.mjs`, 실제 서버에 올린 뒤에는 `python3 server/test/live.py https://accounts.yarr07.workers.dev`.
    - 기록·순위(결과 화면, 메인메뉴의 "최고 기록" 칸): `run.tscn -- --only=records,replay`, `touch.tscn -- --only=records`, `aim.tscn -- --only=records`(1.93.0). 저장의 모양을 바꾸면 `accounts`와 `(cd server && GODOT=... node test/game.test.mjs)`도.
    - 화면의 글: `run.tscn -- --only=font`.
    - 게임의 제목과 저장 폴더(1.108.0; `ui.gd`의 `GAME`·`_draw_name`·`_draw_mark`, `project.godot`, 설치 파일의 바로 가기): `run.tscn -- --only=name`(15초쯤), 웹판은 `node godot/tests/web_sound.js`가 봅니다.
    - 버그 노트(`godot/BUGS.md`): `run.tscn -- --only=bugs`(바로 끝남; 1.107.0).
    - 총의 예비탄(1.109.0; `weapons.gd`의 `reserve`, 권총 1,080발, 총알이 다 떨어졌을 때의 안내): `run.tscn -- --only=rounds,rampart,colossus,endless`(좀비 스테이지의 보급도 이 수로 셈). 브라우저판과 다른 수는 `godot/tests/balance_overrides.json`에도 적습니다(`run.tscn`을 통째로 돌릴 때 견줌).
    - 스테이지·적·싸움: 그 판만 `fight.tscn -- --one="fight 5"`처럼.
    - 스테이지 5 방의 모습(빛·재질·모양): `run.tscn -- --only=roomlook,toyroom`, `aim.tscn -- --only=toy`(눈부심 기준 포함; 1.81.0).
    - 5-1·5-2·5-3의 눈부심은 방 하나만 볼 수 있습니다: `--only=toy`나 `--only=fplus` 뒤에 `--room=kitchen`(`bath`, `living`)(1.97.0; Forward+는 이 컨테이너에서 방마다 2분쯤).
    - 스테이지 5-1 주방: `run.tscn -- --only=kitchen,kfoes`(`kfoes`는 적 열 종, 1.101.0; 적만 바꾸면 그것만), `fight.tscn -- --one="fight 17"`, 싱크대의 물과 씨리얼은 `fight.tscn -- --one="sink"`(1.97.0), `aim.tscn -- --only=toy`와 `--only=fplus`(둘 다 주방의 눈부심; 1.87.0). 주방의 모양을 바꾸면 빛을 다시 굽습니다(`room_light_bake.tscn -- --kitchen`).
    - 스테이지 5-2 욕실(1.92.0까지 5-3; 5-2였던 마당은 1.92.0에 지움): `run.tscn -- --only=bath`, `fight.tscn -- --one="fight 19"`, `aim.tscn -- --only=toy`와 `--only=fplus`(둘 다 욕실의 눈부심; 1.89.0). 욕실의 모양을 바꾸면 빛을 다시 굽습니다(`room_light_bake.tscn -- --bathroom`; 색만 바꾸면 굽지 않아도 됨). 작전 판의 칸을 바꾸면 `--only=bath,kitchen`(다섯 줄의 판을 다섯 크기로 봄).
    - 스테이지 5-2의 보스 "전격의 거인"과 그 컷씬(1.102.0; 모델·몸짓·두 무대·소리·대사, `scripts/giant/`, `cutscene.gd`의 `start_giant`): `run.tscn -- --only=giant`, `fight.tscn -- --one="giant"`(메인메뉴에서 출동해 컷씬을 보고 건너뛰기). 대사를 바꾸면 `--only=font`도, 소리를 바꾸면 `node godot/tests/web_sound.js`도. 스테이지 5의 방(`toyroom.gd`, `roomart.gd`)의 모양을 바꾸면 컷씬의 방도 바뀌니 `--only=giant`도 돌립니다. 모양이나 칠을 바꾸면 `tools/giant/build.sh`로(주인의 그림 넷이 있어야 함, `tools/giant/README.md`), 소리는 `python3 tools/make_giant_sounds.py`로 다시 만듭니다.
    - 스테이지 5-3 거실(1.92.0까지 5-4): `run.tscn -- --only=living`(곳·적·화면·음악 모두; 화면만 `--only=lscreens`, 음악만 `--only=lmusic`, 적만 `--only=lfoes`), `fight.tscn -- --one="fight 20"`, 균형 봇 셋 `living_bots.tscn`(3분쯤; 적의 수치·배치를 바꾸면), `aim.tscn -- --only=toy`와 `--only=fplus`(둘 다 거실의 눈부심; 1.90.0). 거실의 모양을 바꾸면 빛을 다시 굽습니다(`room_light_bake.tscn -- --living`; 색만 바꾸면 굽지 않아도 됨). 음악을 바꾸면 `python3 tools/check_living_music.py`와 `node godot/tests/web_sound.js`.
    - 스테이지 2의 음악(1.94.0): `run.tscn -- --only=zmusic`, `fight.tscn -- --one="fight 2"`, `node godot/tests/web_sound.js`. 음악을 다시 만들면 `python3 tools/check_village_music.py`도.
    - 스테이지 3·3-1·3-2의 음악(1.96.0): `run.tscn -- --only=smusic`, `fight.tscn`의 `-- --one="fight 3"`·`"fight 7"`·`"fight 8"`, `node godot/tests/web_sound.js`. 음악을 다시 만들면 `python3 tools/check_savanna_music.py`도. 여러 음악이 함께 쓰는 것(`music.gd`의 `_begin`, 웹의 준비와 놓아주기)을 바꾸면 `--only=smusic,zmusic,lmusic`(1.96.0).
    - 스테이지 1과 1-1의 할아버지 조직원(1.100.0의 24명, 1.107.0부터 스테이지 1의 100명 모두와 1-1의 99명; 모습·몸짓·쏘기·쓰러지기, `elderart.gd`): `run.tscn -- --only=elder,men`, `fight.tscn`의 `-- --one="fight 1"`·`"fight 6"`·`"third 1"`. 모양이나 칠을 바꾸면 `tools/elder/build.sh`로 다시 만듭니다(주인의 그림 셋과 MakeHuman의 자료가 있어야 함, `tools/elder/README.md`).
    - 스테이지 1-2의 광선검 남자(1.102.0의 15명, 1.107.0부터 1-2의 100명 모두와 1-1·1-3의 보스; 모습·몸짓·베기·칼빛·쓰러지기, `saberart.gd`): `run.tscn -- --only=saber,men`, `fight.tscn`의 `-- --one="fight 5"`·`"fight 6"`. 그가 드는 다른 무기와 그 몸짓, 조끼·탱크·주머니·헬멧(`wieldart.gd`)을 바꿔도 같습니다. 모양이나 칠이나 몸짓을 바꾸면 `tools/saber/build.sh`로(주인의 그림 셋, MakeHuman의 자료, CMU의 움직임 기록이 있어야 함, `tools/saber/README.md`), 무기와 입는 것은 `tools/wield/pack.gd`로 다시 만듭니다(자료 없이도 됨, `tools/wield/README.md`).
    - 스테이지 1-3의 광선검 결투(1.107.0; 규칙·보스의 공격과 몸짓·결투장·시작 장면·내 손과 칼·화면·지켜보는 응애, `duel.gd`·`duelist.gd`·`duelring.gd`·`duelmarks.gd`·`duelopen.gd`·`saberhand.gd`·`duelhud.gd`): `run.tscn -- --only=duel`(1분 15초쯤; `duelyou`, `duelhim`, `duelsee`로 나눠 함께 돌리면 30초쯤), `fight.tscn`의 `-- --one="fight 24"`·`"third 24"`·`"duelkeys"`, `touch.tscn -- --only=duel`. 광선검 남자의 몸(`saberart.gd`)을 바꾸면 이것도 돌립니다. 1-1의 광선검 카드(`reward.gd`)는 `--only=duelsee`가 봅니다. 소리를 바꾸면 `node godot/tests/web_sound.js`도.
    - 두 사람이 함께 쓰는 것(`ElderArt`의 뼈 셈, `Enemies`의 `e.el`과 `e.look`, 자세 계산을 프레임마다 나누는 `manrig.gd`)을 바꾸면 `run.tscn -- --only=elder,saber,men,law`와 싸움 넷(`"fight 1"`·`"fight 5"`·`"fight 6"`·`"third 1"`)(1.107.0).
    - 스테이지 3·3-1·3-2의 코뿔소(1.98.0; 모습·몸짓·먼지·소리·맞는 공, `rhinoart.gd`): `run.tscn -- --only=rhino`, `fight.tscn`의 `-- --one="fight 3"`·`"fight 7"`·`"fight 8"`. 소리를 바꾸면 `node godot/tests/web_sound.js`도. 모양이나 피부를 바꾸면 `tools/rhino/build.sh`로 다시 만듭니다(주인의 사진 다섯 장이 있어야 함, `tools/rhino/README.md`).
    - 스테이지 3·3-1·3-2의 얼룩말(1.99.0; 모습·걸음·몸짓·안장·소리·맞는 공, `zebraart.gd`): `run.tscn -- --only=zebra`, `fight.tscn`의 `-- --one="fight 3"`·`"fight 7"`·`"fight 8"`, 타는 모습을 바꾸면 `"view3 places"`도. 코뿔소와 함께 쓰는 것(`RhinoArt`의 셰이더 조각, 그늘, `tiny`)을 바꾸면 `--only=rhino,zebra,lion,blood`(사자도 씀, 1.103.0). 모양이나 줄무늬를 바꾸면 `tools/zebra/build.sh`로 다시 만듭니다(주인의 영상 둘이 있어야 함, `tools/zebra/README.md`).
    - 스테이지 3·3-1·3-2의 사자(1.103.0; 모습·갈기·걸음·몸짓·포효·소리·맞는 공, `lionart.gd`): `run.tscn -- --only=lion`, `fight.tscn`의 `-- --one="fight 3"`·`"fight 7"`·`"fight 8"`. 얼룩말과 함께 쓰는 것(`ZebraArt.SKIN_GLSL`, `Blood.WOUND_GLSL`, 동물의 울음 `Animals.cry`)을 바꾸면 `--only=zebra,lion,rhino,blood`. 눈으로 볼 때는 `lion_show.tscn`(쓰는 법은 그 스크립트의 첫머리). 소리는 `tools/make_lion_sounds.py`로 다시 만들고 `node godot/tests/web_sound.js`도 돌립니다. 모양이나 갈기나 털빛을 바꾸면 `tools/lion/build.sh`로 다시 만듭니다(주인의 사진 다섯 장이 있어야 함, `tools/lion/README.md`).
    - 스테이지 3·3-1·3-2의 길들인 동물에 두르는 초록 테두리(1.104.0; `tameline.gd`): `run.tscn -- --only=tame`(15초쯤), `aim.tscn -- --only=tame`(두 렌더러 다: opengl3와 vulkan), `fight.tscn`의 `-- --one="fight 3"`·`"fight 7"`·`"fight 8"`, 타는 것을 바꾸면 `"view3 places"`도. 탈 수 있는 동물의 몸(메시와 그 `body` 표시, 안장), 카메라의 층, 그려진 순서(`Gfx.PRIO_*`)를 바꾸면 이것도 돌립니다.
    - 동물의 피(1.99.0; `blood.gd`, `fx.gd`의 `blood`): `run.tscn -- --only=blood`, 위의 스테이지 3 싸움 셋. 소리를 바꾸면 `node godot/tests/web_sound.js`도.
    - 스테이지 2 좀비의 머리가 터지는 연출(1.102.0; `Enemies._behead`, `ZombieArt.Rig.pop`, `headpop.gd`): `run.tscn -- --only=headpop,zombie`, `fight.tscn -- --one="fight 2"`.
    - 스테이지 2-1 방벽(1.102.0; `rampart.gd`, `rampartart.gd`, `horde.gd`): `run.tscn -- --only=rampart`(30초쯤), `fight.tscn -- --one="fight 21"`. 지는 법은 스테이지 2와 똑같습니다(1.107.0, 주인의 말 "스테이지 2와 같은 규칙을 적용하라는거였어": 물리면 5초, 중독되면 8초 안에 해독약; 벽 안의 수로는 지지 않음). 이 규칙(`Game.bitten`·`poison`)이나 좀비 스테이지의 룬 갑주를 바꾸면 `--only=undead`(몇 초)도. 좀비의 수·체력·떼의 시각(`Horde.WAVES`, `HP`, `ALARM`)을 바꾸면 브리핑과 도감의 숫자(`ui.gd`의 `NOTE[21]`, `codex.gd`)도 고칩니다(시험이 견줌). 벽 위나 초소의 모양·막이를 바꾸면 `fight.tscn -- --one="view3 camera"`(3인칭의 카메라)도. 소리를 바꾸면 `node godot/tests/web_sound.js`도.
    - 스테이지 2-N 무한 웨이브(1.107.0; `endless.gd`, `gunposts.gd`, `mgart.gd`, `gates.gd`, 곳은 2-1의 `rampart.gd`): `run.tscn -- --only=endless`(50초쯤), `fight.tscn`의 `-- --one="endless"`(키와 마우스로 처음부터 기록까지)·`"view3 posts"`(3인칭으로 고정 기관총 아홉 자루), `touch.tscn -- --only=posts`(터치의 알약 버튼; 좀비 스테이지의 해독약 버튼도). 2-1과 함께 쓰는 것(`rampart.gd`, `horde.gd`, `Enemies._zombie`)을 바꾸면 `--only=endless,rampart`와 `"fight 21"`도, 거꾸로도. 웨이브의 수(`Endless.plan`)나 기관총의 수치(`Weapons.EXTRA`의 `hmg`·`hmg2`·`gpmg`)를 바꾸면 브리핑(`ui.gd`의 `NOTE[23]`)과 `godot/README.md`의 표도 고칩니다(도감은 스스로 따라옴). 소리를 바꾸면 `node godot/tests/web_sound.js`도(`tools/make_post_sounds.py`로 다시 만듦). 기록의 모양(저장의 `runs`)을 바꾸면 `accounts,records`와 `(cd server && GODOT=... node test/game.test.mjs)`도.
    - 스테이지 2-2 시체 거인(1.102.0; `colossus.gd`, `colossusrig.gd`, `colossusart.gd`, `ruins.gd`, `ruinsart.gd`): `run.tscn -- --only=colossus`(1분 30초쯤), `fight.tscn -- --one="fight 22"`. 벽·차·건물·컨테이너를 옮기면 숨을 곳, 거인이 갈 수 있는 곳, 걸어서 끊긴 곳이 없는지를 `--only=colossus`가 다시 잽니다. 보이는 땅은 모두 갈 수 있고 경계는 봉쇄 장벽 하나여야 합니다(1.107.0, 주인의 말 "보이는곳 다 갈 수 있게 만들어. 맵의 경계를 분명히 해야해."). 거인의 머리 모양을 바꾸면 총알이 맞는 자리(`Colossus.SKULL`)도 고칩니다(시험이 모델에서 다시 재서 견줌). 재질·안개·비·불의 셰이더를 바꾸면 `--only=sky`(아래)를 두 렌더러로. 소리를 바꾸면 `node godot/tests/web_sound.js`도. 모양이나 칠을 바꾸면 `tools/colossus/build.sh`로 다시 만듭니다(그림 없이도 됨, `tools/colossus/README.md`).
    - 스테이지 8 한반도 전쟁((다음 버전); 최종장의 시네마틱을 찍는 전쟁 시뮬레이션: `korea.gd`, `koreaart.gd`, `war*.gd`, `soldiers.gd`, `koreaui.gd`, `data/soldiers*.json`): `run.tscn -- --only=korea`(5분쯤; 바다와 상륙만 `--only=ksea`, 날씨와 자막만 `--only=ksky`), `fight.tscn`의 `-- --one="fight 27"`와 `"roster"`. 전쟁이 붙잡는 것을 새로 만들면 `--only=closing`, 하늘·바다·때(`World.relight`)를 바꾸면 `--only=sky`를 두 렌더러로. 소리는 `tools/make_war_sounds.py`로, 음악(`warmusic.gd`)은 `tools/make_war_music.py`로 다시 만들고 `node godot/tests/web_sound.js`. `music.gd`를 바꾸면 `--only=smusic,zmusic,lmusic,queen`도. 도시나 평양의 큰길(`Korea.PARADE`)을 옮기면 점령 장면(`warwin.gd`)도 `--only=korea`가 봅니다. 빠르기(8과 8-1)는 진짜 창에서 `stage8_speed.tscn`으로 재고 README의 표를 고칩니다. 눈으로 볼 때는 `korea_show.tscn`, 영상 파일로 찍을 때는 `war_film.tscn`(쓰는 법은 두 스크립트의 첫머리).
    - 스테이지 8-1 주석궁((다음 버전); `palace.gd`, `palaceart.gd`, 김정은과 동상 `leaderart.gd`, 호위병 `trooper.gd`·`troopart.gd`, 결말 `Main._conquest`): `run.tscn -- --only=palace`, `fight.tscn -- --one="fight 28"`. 호위병이나 숨을 곳이나 물약이나 김정은의 수치를 바꾸면 무적 없이 끝까지 가는 봇 `palace_bot.tscn`으로 난수 몇 개를 재서 README의 "세기"를 고칩니다(쓰는 법은 그 스크립트의 첫머리). 전쟁의 결말(`War.conquer`, `warwin.gd`)을 바꾸면 이것도 돌립니다. 주인공의 몸이나 옷(`heroart.gd`, `hero.gd`)을 바꾸면 `--only=view3,palace,barracks`. 붙잡는 것을 새로 만들면 `--only=closing`. 김정은과 동상은 `tools/leader/build.sh`로 다시 만들고(주인의 사진이 있어야 함, `tools/leader/README.md`) `--only=packs`. 눈으로 볼 때는 `palace_show.tscn`.
    - 스테이지 8-2 내무반((다음 버전); `barracks.gd`, 대사 `data/barracks.json`): `run.tscn -- --only=barracks`(글꼴도 봄), `fight.tscn -- --one="fight 29"`.
    - 하늘(돔의 크기와 자리, `world.gd`의 `SKY_K`; 1.98.0)과 안개·그늘·반투명한 것의 셰이더(`gfx.gd`의 `FOG_SHADER`·`SHOWN_GLSL`·`SKY_BACK`, `aoview.gd`), 카메라가 보는 거리(`World.FAR`): `run.tscn -- --only=sky`와 `aim.tscn -- --only=sky`를 두 렌더러로(`opengl3`, `vulkan`; 1.99.1). 대규모 시험에서도 `vulkan`의 `--only=sky`를 `--only=fplus`와 따로 돌립니다. Forward+의 연기만 볼 때는 `--only=fplus --room=smoke`(1.99.1).
    - 스테이지 4의 드론 A(1.100.0; 모습·비행 몸짓·떨어지고 터지는 모션·이펙트·소리, `droneart.gd`·`droneboom.gd`): `run.tscn -- --only=drone`, `aim.tscn -- --only=drone`(두 렌더러 다: opengl3와 vulkan), `fight.tscn -- --one="fight 4"`. 소리를 바꾸면 `node godot/tests/web_sound.js`도. 모양이나 칠을 바꾸면 `tools/drone/build.sh`로 다시 만듭니다(사진 없이도 됨, `tools/drone/README.md`).
    - 스테이지 4의 격투 순찰 로봇(1.107.0; 모습·몸짓·연계기·날아차기·이펙트·소리·쓰러지기, `patrolart.gd`·`patrolfx.gd`, `robots.gd`의 `_patrol`): `run.tscn -- --only=patrol`, `aim.tscn -- --only=patrol`(두 렌더러 다: opengl3와 vulkan), `fight.tscn`의 `-- --one="fight 4"`·`"third 4"`. 드론 A와 함께 쓰는 것(`DroneArt.HALL_GLSL`)을 바꾸면 `--only=drone,queen,patrol`. 피해나 때나 거리(`ROBOTS.patrol`, `BLOWS`, `FLY`)를 바꾸면 도감(`codex.gd`)과 `README.md`의 표도. 소리를 바꾸면 `node godot/tests/web_sound.js`도(`tools/make_patrol_sounds.py`로 다시 만듦). 모양이나 칠을 바꾸면 `tools/patrol/build.sh`로 다시 만듭니다(사진 없이도 됨, `tools/patrol/README.md`).
    - 스테이지 4-2의 여왕벌드론(1.102.0; 모습·표정·비행 몸짓·두 스킬의 모션과 이펙트·소리·스킬 BGM·쓰러지기, `queenart.gd`·`queenfx.gd`·`queenmusic.gd`): `run.tscn -- --only=queen`, `aim.tscn -- --only=queen`(두 렌더러 다: opengl3와 vulkan), `fight.tscn`의 `-- --one="fight 4"`·`"fight 14"`. 드론 A와 함께 쓰는 것(`DroneArt.HALL_GLSL`, `DroneBoom`의 셰이더, `Robots._hum`)을 바꾸면 `--only=drone,queen`. 소리나 음악을 바꾸면 `node godot/tests/web_sound.js`도(소리는 `tools/make_queen_sounds.py`, 음악은 `tools/make_queen_music.py`로 다시 만듦). 모양을 바꾸면 `tools/queen/build.sh`로 다시 만듭니다(그림 없이도 됨, `tools/queen/README.md`).
    - 스테이지 4-3 응애의 2페이즈(1.102.0; 비행접시·별·레이저 라이플·끝: `mite.gd`, `miteart.gd`): `run.tscn -- --only=saucer`(30초쯤). 응애의 얼굴이나 몸을 바꾸면 동료 응애의 `--only=pal`도. 비행접시의 칠을 바꾸면 `aim.tscn -- --only=ship`도(두 렌더러 다). 1페이즈의 거대 로봇, 별 탄막의 모양, 돌진, 무중력, 질문은 최종 검사가 봅니다.
    - 스테이지 4의 우주선 내부(1.107.0; 벽·바닥·천장·문·창·콘솔·메인홀의 모습과 빛, 보이는 것만 그리기, 총알 자국의 자리, 화질마다의 가벼움: `ship.gd`·`shipart.gd`): `run.tscn -- --only=ship`(30초쯤), `aim.tscn -- --only=ship`(두 렌더러 다: opengl3와 vulkan). 부딪히는 상자를 바꾸면 `fight.tscn`의 `-- --one="fight 4"`·`"fight 14"`·`"third 4"`(3인칭)도. 모양이나 재질이나 빛을 바꾸면 `tools/ship/build.sh`로 다시 만듭니다(주인의 복도 파일 없이도 됨, `tools/ship/README.md`).
    - 스테이지 6의 법칙(종족 고르기, 진행, 단독 모드, 6-A의 관전, 완주와 보상: `law.gd`, `lawui.gd`, `mode_lone.gd`): `run.tscn -- --only=law`, `fight.tscn`의 `-- --one="lonekeys"`·`"raidkeys"`·`"fight 10"`·`"fight 16"`·`"law"`, `touch.tscn -- --only=realm`(1.101.0). 드워프의 거대 룬 포탑·망치·방어막·면역(1.102.0; `herotower.gd`, `runetower.gd`, `turretart.gd`, `player.gd`의 `ward`와 `immune`)을 바꾸면 `run.tscn -- --only=law,undead`, `fight.tscn`의 `-- --one="forge"`와 스테이지 1~5의 싸움(`"fight 1"`~`"fight 20"`), `aim.tscn -- --only=law`(두 렌더러), `touch.tscn -- --only=law`; 스테이지 6의 것이면 `"raidkeys"`·`"fight 10"`·`"fight 16"`과 드워프로 하는 팀전(`"caldera siege dwarf 260"` 등)도(1.102.0). 바람걸음·피의 갈증·전쟁의 포효(1.107.0; `windwalk.gd`, `cloak.gd`, `warcry.gd`, `enemies.gd`의 `drain`, `player.gd`의 `swift`·`dodge`·`firm`·`haste`)를 바꾸면 `run.tscn -- --only=law`, `fight.tscn`의 `-- --one="skills"`와 스테이지 1~5의 싸움(2-1과 2-2 포함), `aim.tscn -- --only=law`(두 렌더러), `touch.tscn -- --only=law`; 주방과 거실의 적이 때리는 코드면 `--only=kfoes,lfoes`도, 적이 나를 보는 코드(`Foe.gaze`, `Enemies.sought`)면 그 적의 묶음(`elder`, `saber`, `zombie`, `rampart`, `colossus`, `rhino`, `zebra`, `drone`, `queen`, `saucer`)도, 소리면 `node godot/tests/web_sound.js`도(1.107.0). 악마의 날개·악마의 속삭임(1.107.0; `wings.gd`, `wingart.gd`, `whisper.gd`, `whisperart.gd`, `player.gd`의 `WING`, `view3.gd`의 `_wing_ends`, `proj.gd`의 `by`·`take`)을 바꾸면 `run.tscn -- --only=law`, `fight.tscn -- --one="demon"`, `aim.tscn -- --only=law`(두 렌더러; 구체의 셰이더는 Forward+에서만 깨진 적이 있음), `touch.tscn -- --only=law`; 적이 쏘거나 던지는 것을 새로 만들면 누가 쏘았는지를 함께 적고 `Whisper._gather`에 더해야 악마의 속삭임이 그것도 돌려보내고(시험은 `run.gd`의 `_law_whisper2`에), 그것을 옮기는 곳에서 `Whisper.halts`·`still`을 물어야 시간정지가 그것도 멈춥니다(시험은 `_law_whisper3`·`_law_whisper4`에); 화면에 다른 한자를 쓰면 `tools/make_hanja_font.py`로 글꼴을 다시 만들고 `--only=font`(1.107.0). 네 비기의 모습과 범위의 선(1.107.0; `ultart.gd`, `realmlook.gd`의 `_ults`·`_area`·`star`, `realmhud.gd`의 `reach`·`peril`)이나 이지모드의 자동 사격(`realmkit.gd`의 `by_itself`)을 바꾸면 `run.tscn -- --only=law`, `aim.tscn -- --only=law`(두 렌더러; 그려진 선의 끝을 위에서 잼), `fight.tscn`의 `-- --one="fight 10"`·`"fight 16"`·`"forge"`, 비기의 범위나 모양의 수치를 바꾸면 `Races.ULT`만 고침(선과 글은 따라옴). 엘프의 천리안 조준경(`farscope.gd`, `farart.gd`, `farstage.gd`)을 바꾸면 `run.tscn -- --only=law`, `fight.tscn -- --one=law`, `aim.tscn -- --only=law`(호환 렌더러)와 `--rendering-driver vulkan … aim.tscn -- --only=law --fplus`(Forward+), `touch.tscn -- --only=law`. 저장의 `law`를 바꾸면 `accounts,records`와 `(cd server && GODOT=... node test/game.test.mjs)`도.
    - 최종장의 모형 발칸(1.102.0; 모습과 움직이는 부위, `vulcanart.gd`): `run.tscn -- --only=vulcan`. 눈으로 볼 때는 `vulcan_show.tscn`(쓰는 법은 그 스크립트의 첫머리). 모양·때·글씨를 바꾸면 `tools/vulcan/build.sh`로 다시 만듭니다(`tools/vulcan/README.md`; 색만 바꾸면 만들지 않아도 됨).
    - 최종장 1의 적 복엽기 AN-2(1.102.0; 모습과 움직이는 부위, `an2art.gd`): `run.tscn -- --only=an2`. 눈으로 볼 때는 `an2_show.tscn`(쓰는 법은 그 스크립트의 첫머리). 모양·무늬·때·글씨를 바꾸면 `tools/an2/build.sh`로 다시 만듭니다(`tools/an2/README.md`; 색만 바꾸면 만들지 않아도 됨). 발칸과 함께 쓰는 것(`VulcanArt.LIGHT_GLSL`, 결 그림, `vulcan_show.gd`, `tools/vulcan/`의 `kit.py`·`mesh.py`·`bake.py`·`noise.py`·`build.py`)을 바꾸면 `--only=vulcan,an2,saetbyol,singung`(드론 둘과 신궁도 씀).
    - 최종장의 드론 샛별-4와 샛별-9(1.102.0; 모습과 움직이는 부위, 샛별-9의 미사일 여덟 발, 두 드론과 AN-2가 나는 소리(1.110.0), `saetbyolart.gd`·`jetvoice.gd`): `run.tscn -- --only=saetbyol`. 눈으로 볼 때는 `saetbyol_show.tscn`(쓰는 법은 그 스크립트의 첫머리). 모양·때·이음매·글씨를 바꾸면 `tools/saetbyol/build.sh`로, 소리를 바꾸면 `tools/saetbyol/sound.py`(AN-2의 것은 `tools/an2/sound.py`)로 다시 만듭니다(그림 없이도 됨, `tools/saetbyol/README.md`; 색만 바꾸면 만들지 않아도 됨). 최종장1이 이 소리를 쓰므로 소리를 바꾸면 `node godot/tests/web_sound.js`도(1.110.0). `Snd.hum`을 바꾸면 `--only=drone,saetbyol`.
    - 최종장의 신궁과 그것을 다루는 두 군인(1.110.0; 모습과 움직이는 부위, 두 사람의 자세와 몸짓, `singungart.gd`·`soldierart.gd`): `run.tscn -- --only=singung`. 눈으로 볼 때는 `singung_show.tscn`(쓰는 법은 그 스크립트의 첫머리). 모양·옷·얼굴·자세·때·글씨를 바꾸면 `tools/singung/build.sh`로 다시 만듭니다(MakeHuman의 자료가 있어야 함, `tools/singung/README.md`; 색만 바꾸면 만들지 않아도 됨).
    - 스테이지 최종장1 강릉 공군 기지(1.110.0; 곳·발칸포 자리·공습·30초 영상·화면·소리·음악·따로 받는 묶음, `scripts/final/`): `run.tscn -- --only=airbase,battery,afilm,ascreens`(3분쯤; 싸움만 `airbase`, 발칸 사기·군인·탄띠의 1분·내려서 걷기만 `battery`, 영상만 `afilm`, 화면·소리·묶음만 `ascreens`), `fight.tscn -- --one="fight 25"`(1분쯤). 적의 수치나 물결을 바꾸면 `raid_bot.tscn`으로 솜씨가 다른 봇들을 견줍니다(쓰는 법은 그 스크립트의 첫머리). 눈으로 볼 때는 `final_show.tscn`. 소리를 바꾸면 `tools/airbase/sound.py`, 음악은 `tools/airbase/music.py`로 다시 만들고(영상의 장면 시각 `CUTS`를 바꾸면 둘을 함께) `node godot/tests/web_sound.js`도. 최종장의 모델·그림·소리·음악을 더하거나 옮기면 `--only=packs`와 `tools/final_pack.sh`도. 발칸·AN-2·샛별·신궁의 모델이나 `Snd.hum`을 바꾸면 이것도 돌립니다.
    - 스테이지 최종장2 강릉 공군 기지 탈환(1.110.0; 걸어 다니는 기지·공수부대원의 싸움·다섯 목표·전우 둘·숙이기·지도·영상 둘, `scripts/final/`의 `field*.gd`·`assault*.gd`·`skirmish.gd`·`mates.gd`·`covers.gd`): `run.tscn -- --only=ground,goals,gscreens`(2분쯤; 곳과 싸움만 `ground`, 목표만 `goals`, 화면·영상·소리만 `gscreens`), `fight.tscn -- --one="fight 26"`(1분 30초쯤). 적의 수치나 목표를 바꾸면 `ground_bot.tscn`으로 솜씨가 다른 봇들을 견줍니다. 기지를 바꾸면 `tools/field/build.sh`로 다시 짓고(`tools/field/README.md`; 5분쯤), 벽을 옮겼으면 `tools/field/holes.py`로 뚫린 곳이 없는지, 지도의 그림은 `tools/field/map.py`로. 소리는 `tools/airbase/sound2.py`, 음악은 `tools/airbase/music2.py`(그다음 `node godot/tests/web_sound.js`도).
    - 최종장의 군인들(1.110.0; 고용한 군인·장전병·전우·공수부대원의 모습과 몸짓, `trooperart.gd`): `run.tscn -- --only=troops`. 눈으로 볼 때는 `troop_show.tscn`. 모양·옷·얼굴을 바꾸면 `tools/troops/build.sh`로 다시 만듭니다(`tools/troops/README.md`).
    - 최종장의 화질 두 끝(1.110.0; 낮음의 가벼운 모델 `*_low.res`와 그림 `*_s.webp`, 최고의 촘촘한 풀, `Gfx.shape`·`Gfx.pic`·`FieldArt.grade`): `run.tscn -- --only=grades`(30초쯤). 최종장의 모델이나 그림을 다시 만들면 `tools/light_mesh.gd`와 `tools/half_pictures.py`로 짝도 다시 만듭니다(명령은 그 도구들의 첫머리).
    - 3인칭과 주인공(카메라, 두 모델과 몸짓, 손에 든 무기의 자리, 주인공 화면): `run.tscn -- --only=view3`, `fight.tscn`의 `-- --one="view3 camera"`·`"view3 hands"`·`"view3 keys"`·`"view3 places"`와 봇이 3인칭으로 싸우는 `"third 1"`·`"third 2"`·`"third 4"`·`"third 9"`, `aim.tscn -- --only=view3`, `touch.tscn -- --only=view3`(1.95.0). 총이나 장난감 총의 모양·재장전을 바꾸면 `"view3 hands"`(손이 총에 붙어 있는지)도 돌립니다.
    - 부두(스테이지 1·1-1·1-2·1-3)의 낡은 컨테이너와 노란 크레인과 나무 상자(1.107.0; 페인트·녹·글자·나무와 셰이더, `yard_ultra.gd`의 `CONT_SHADER`·`PAINT`, `CRANE_SHADER`·`CRANE`·`CRATE_SHADER`): `run.tscn -- --only=worn,ultra`, `aim.tscn -- --only=worn`(두 렌더러 다: opengl3은 1분쯤, vulkan은 1.106.0의 최고로 봐서 3분쯤). 그림을 바꾸면 `python3 tools/stage1_ultra/worn.py godot/art/stage1`(컨테이너)이나 `worn_yard.py`(크레인과 상자)로 다시 만들고 가져온 뒤 돌립니다. 컨테이너 셰이더의 수는 두 렌더러가 서로 달라서(`PLAIN`·`PALE`·`MUD`) 함께 고치고, 크레인과 상자의 것은 한 벌입니다.
    - 스테이지 1·1-1·1-2의 모습과 발자국: `run.tscn -- --only=ultra,steps`(1.85.0). 동료 응애: `run.tscn -- --only=pal`. 결과 화면의 작은 줄: `--only=replay`. 스테이지 5 브리핑의 뜯긴 포장: `--only=torn`(1.102.0).
    - 그림자만 그리는 메시와 3인칭에서 감추는 것의 층(1.103.0; `gfx.gd`의 `stand_layers`; Windows판에서 어느 층에도 두지 않으면 게임을 끌 때 엔진이 멈출 수 있음): `run.tscn -- --only=closing`(25초쯤). 새 몸에 그림자용 메시를 만들면 `layers`를 0으로 하지 말고 `Gfx.stand_layers`를 씁니다.
    - 스테이지를 다시 시작할 때 앞 판의 것이 메모리에서 사라지는지(1.103.0; 열여섯 스테이지: 1.107.0에 4-1·4-3, 1-3, 2-N을, 1.110.0에 최종장1과 최종장2를 더함): `run.tscn -- --only=closing`. 적을 붙잡는 새 몸이나 떼, 맵을 만들면 서로 놓아주게 하고(`Foe.gone()`, `Rig.gone()`, `World.dispose()`, `Realm.clear()`), 새 스테이지는 이 검사의 목록(`_closing`, `_whose`)에 더합니다.
    - 총·조준·사격·게임패드: `aim.tscn`(스테이지 1의 총·열·체력 막대·레이저만은 `--only=guns`, 1.102.0). 터치 화면: `touch.tscn`.
    - 설치 파일로 하는 게임의 낮음과 PC 설정(1.105.0; 화질 단계와 설정에 적힌 그 기준(`Ui.GFX`, 1.109.1), 그 아래 단계, 가벼운 렌더러로 다시 켜기, 가벼운 그림자, 수직 동기화와 프레임 제한, 처음 보이는 것 미리 그려 두기: `world.gd`의 `GFX_LEVELS`·`GFX_PC`·`UNDER_PC`·`SEEM`·`govern`, `renderer.gd`, `moonshadow.gd`, `picture.gd`, `rehearsal.gd`): `run.tscn -- --only=pc,ladder`(1분쯤), `aim.tscn -- --only=pc`(두 렌더러 다: opengl3와 vulkan). 무슨 일이 생겨야 나오는 것(총알 자국, 파편, 새 이펙트)을 새로 만들면 그 클래스의 `first()`에 더합니다. 빠뜨리면 설치한 뒤 처음 나올 때 게임이 멈칫하니, `tests/bench.tscn`의 `--first`로 봅니다(`godot/README.md`의 "얼마나 무거운지 재기").
    - 설치 파일로 하는 게임의 최고(1.106.0; 비치는 바닥, 등불의 그림자, 먼 달·해 그림자, 짧은 풀, 고운 가림, 400개까지 남는 총알 자국: `finest.gd`, `lawn.gd`, `aoview.gd`의 `set_fine`, `fx.gd`의 `decal`): `run.tscn -- --only=finest`(30초쯤), `aim.tscn -- --only=finest`(vulkan으로만). 최고를 직접 고를 때만 켜지고 다른 단계의 모습과 빠르기는 그대로여야 합니다(시험이 봄). 스테이지의 땅·길·물·건물을 옮기면 풀이 나는 자리(`Lawn.Plot`을 만드는 곳: `village.gd`, `safari.gd`, `elfwood.gd`, `plain.gd`, `demonroad.gd`)도 고치고, 스테이지 5의 방의 재질을 바꾸면 `Finest.ROOMS`와 눈부심(`aim.tscn -- --only=fplus --room=…`)을 봅니다.
    - 1인칭의 두 팔(1.106.0; 진짜 총 여덟을 쥔 장갑과 소매, `armart.gd`): `run.tscn -- --only=arms,view3,packs`, `fight.tscn -- --one="view3 hands"`, `aim.tscn -- --only=law`(두 렌더러; 바람걸음 때 팔도 유리가 되는지, 1.107.0). 총의 모양이나 손의 자리(`gunmodels.gd`의 `M.hands`)를 바꾸면 `tools/arms/build.sh`로 다시 만듭니다(MakeHuman의 자료가 있어야 함, `tools/arms/README.md`).
    - 게임을 끌 때(1.106.0; 엔진이 셰이더를 만드는 중에 꺼도 게임이 끝나는지: `Gfx.wait_looks`): `run.tscn -- --only=shut`(15초쯤).
    - 싸우는 화면(HUD)의 큰 숫자와 글이 하얀 바닥과 눈 위에서도 읽히는지(1.106.0; `hud.gd`의 `_t`와 `EDGE_FROM`): `run.tscn -- --only=edge`(몇 초). 빛을 더하는 셰이더(`blend_add`)를 새로 쓰면 `render_mode`에 `fog_disabled`도 적습니다. 빠지면 엔진의 안개가 그 네모만큼 비쳐 보입니다(같은 묶음의 시험이 봄).
    - 설치 파일로 하는 게임이 켜지는 동안과, 설치한 뒤 처음 가는 스테이지의 작전 판(1.106.0; 이름이 적힌 시작 그림 `boot.png`, "처음 한 번만 그림을 준비합니다 · n%": `Ui.making`, `Rehearsal.share`): `run.tscn -- --only=starting`(몇 초). 시작 그림은 `python3 tools/make_boot.py`로 다시 만듭니다(Pillow가 있어야 함).
    - 웹 페이지: `node godot/tests/web_sound.js`.
    - 모델과 구운 빛의 파일, 내보내기에서 빼는 것(1.102.0; `tools/pack_res.sh`, `export_presets.cfg`의 `exclude_filter`): `run.tscn -- --only=packs`(몇 초). 모델을 새로 만들거나 빛을 다시 굽거나 그런 브랜치를 합치면 `./tools/pack_res.sh`를 돌리고 커밋합니다. 웹판과 앱에는 가벼운 그림만 담고 낮음도 그것을 씁니다(1.107.0): 로봇·드론 A·광선검 조직원·코뿔소의 큰 그림을 새로 만들면 `tools/half_pictures.py`로 절반 크기의 짝(`*_s.webp`)도 다시 만듭니다. 웹판의 데이터(`godot-web/index.pck`)는 100 MiB(104,857,600바이트)를 넘으면 GitHub이 받지 않습니다. 최종장의 모델·그림·소리·음악은 "Web" 설정에서만 빼고(`FinalPack.OWN`과 같은 줄) 웹판이 최종장을 처음 시작할 때 `final.pck`로 따로 받습니다(1.110.0, `godot/README.md`의 "묶음의 크기").
    - 설치 파일을 받는 주소(메뉴의 링크, 옛 주소의 쪽)와, 마이작 묶음을 더 만들지 않고 지운 것(마이작, 1.81.0의 앱)이 되살아나지 않았는지: `run.tscn -- --only=release`(1.100.1, 1.105.0, 1.109.0 뒤). 만드는 스크립트를 바꾸면 새 폴더에서도 같은 파일이 나오는지 봅니다(`godot/README.md`의 "릴리스").
    - 관련된 묶음에 선택지가 없으면 그 시험을 통째로 돌리거나 선택지를 더합니다.
  - 돌린 시험과 건너뛴 시험, 그리고 그렇게 고른 까닭(중간 숫자, 바로 전 버전이 대규모 시험을 돌렸는지)을 보고서의 "확인한 것"에 적습니다.
- 주요 명령(자세한 목록은 `godot/README.md`의 "만들기와 시험"):
  - `godot --headless --path godot res://tests/run.tscn` (평소 시험 920개, 15분쯤). 같은 검사를 넷으로 나눠 나란히: `python3 tools/run_side.py` (7분쯤, 1.110.0)
  - `godot --headless --path godot res://tests/fight.tscn` (자동 플레이; 한 판만은 `-- --one="fight 5"`)
  - `xvfb-run ... res://tests/touch.tscn`, `res://tests/aim.tscn` (진짜 창 필요)
  - `node godot/tests/web_sound.js`, `(cd server && npm test)`
  - 최종 시험 `godot --headless --path godot res://tests/final/final.tscn` (1,565개, 5분쯤), `xvfb-run ... res://tests/final/final_aim.tscn` (14개), `xvfb-run ... res://tests/final/final_touch.tscn` (24개, 1.90.0), `godot --headless --path godot res://tests/final/final_fight.tscn` (6개, 1.101.0), `node godot/tests/web_sound.js --final` (21개, 1.108.0): 주인이 "최종 테스트 돌려"라고 할 때와, 중간 숫자가 30의 배수인 버전의 대규모 시험에서만

## 스킬과 터치 UI 규칙 (이 판의 주인이 정함, 1.71.0; 1.74.0 뒤에 더함)

- 스킬 두 개가 `.claude/skills/`에 있어 일에 맞으면 자동으로 읽힙니다. 출처는 github.com/Xyloforge/claude-game-skills(5bbdcce, MIT, 폴더마다 LICENSE 함께)입니다.
  - `game-detail-bar`: 게임 완성도의 기준입니다. 1.71.0에 31aa45e 판을 넣었고, 1.74.0 뒤(12월 14일)에 새 판으로 바꿨습니다(초기화면·메뉴 안내 `menus.md`, "손으로 해 보기" 규칙). 보고하기 전에 바꾼 화면을 모두 찍어 보라는 내용은 지웠습니다(이 판의 주인이 정함, 1.97.0 뒤(12월 23일)). 새 판으로 바꿀 때도 다시 지웁니다.
  - `game-asset-pipeline`: 그림·효과음·음악을 구하고 다듬는 안내와 도구입니다(1.74.0 뒤, 12월 14일). `game-detail-bar`가 효과음 목록, 그림 만들기, 참고 영상 재기에서 이 스킬을 가리킵니다.
  - 이 파일과 다르면 이 파일이 이깁니다. 이 게임은 FPS라서 스킬의 2D·캐주얼 규칙(예: "HUD의 모든 것이 움직인다")은 조준과 시선을 방해하지 않는 만큼만 따릅니다.
  - "손으로 해 보기": 클라우드 세션은 사람 손으로 해 볼 수 없습니다. 자동 조작으로 확인한 것은 보고서에 그렇게 밝힙니다. 플레이어가 지루하거나 거슬린다고 할 만한 약점을 알면 숨기지 않고, 보고서의 절 가운데 맨 앞("알고 있는 약점")에 적습니다.
  - `game-detail-bar`의 `SKILL.md`만 59 KB(약 1만 5천 토큰)라 읽힐 때마다 세션이 그만큼 무거워집니다. 너무 무거우면 지우거나 설명(description)을 좁힙니다.
- 터치 화면을 고칠 때 따르는 규칙(1.65.0·1.66.0에 고른 "추천 2"):
  1. 배치 기준: 휴대폰(915 × 412, 페이지 단위)으로 짓습니다. 큰 태블릿은 `main.touch_zoom`으로 통째로 키우고, 컴퓨터 화면은 따로 둡니다.
  2. 색: 주황은 누를 것과 고른 것에만 씁니다. 나머지 선과 테두리는 흰 잉크와 회색입니다.
  3. 정보는 버튼 위에: 탄창과 남은 탄은 사격 버튼, 예비탄과 장전은 장전 버튼, 든 총은 교체 버튼, 보스 현상금은 출동 버튼에 있습니다. 같은 정보를 다른 곳에 또 그리지 않습니다.
  4. HUD 자리: 체력 판은 왼쪽 위 일시정지 옆, 위 상자는 가운데 위, 배너는 위 상자 아래(조준점까지 내려오지 않음), 지도 안내는 지도 버튼 옆, 처치 줄은 체력 판 아래에서 방향 패드 위까지입니다. 새 HUD도 자리를 정해 넣고, 버튼과 겹치지 않는지 `run.gd` 시험으로 확인합니다.
  5. 누르는 것은 44 px 이상입니다(일시정지·지도는 46 px에 둘레 4 px). 높이가 모자라면 줄이지 말고 스크롤을 넣습니다. 누르는 동안 작아지거나 밝아지고, 할 수 없는 것을 누르면 흔듭니다(`Ui.shake`).
  6. 글자는 11 px 아래로 줄이지 않고, 넘치면 …로 끝냅니다(`_fit_text`, `_cut`). 그래도 모자라면 쪽을 나누거나 덜 중요한 줄부터 줄입니다(`_fit_detail`). 조작 버튼 위 글자에는 어두운 테두리를 두릅니다.
  7. 터치 화면 메뉴에는 키를 누르기 전까지 포커스 테두리를 그리지 않습니다.
  8. 확인: 바꾼 화면은 그림을 찍어 넘침·겹침·잘림을 보고, `ui.audit()`(화면 밖, 줄어듦, 44 px보다 작음, 겹침)을 시험에 넣습니다. 크기는 휴대폰 915 × 412, 갤럭시 780 × 360, 낮은 휴대폰 740 × 320, 태블릿 1280 × 800(확대), 컴퓨터 1280 × 720, 카메라 구멍(`Ui.safe`, 예: 왼 32 · 오 24)입니다.

## 말투와 진행 방식

- 답과 상태 줄 모두 **한국어 해요체**로 씁니다.
- 대화가 압축(compaction)된 뒤에도 묻지 말고 이어서 합니다. 애매한 것은 스스로 정해서 진행하고, 다른 방법은 보고서에서 제안합니다.
- **답의 맨 앞에 라벨 한 번** (이 판의 주인이 정함, 1.78.0 때 번호로; 1.78.1에 세션 글자를 붙임; 1.78.1 뒤(12월 16일)에 한 번만으로): 주인의 말에 답할 때, 그 답에서 처음 쓰는 글의 첫 줄에만 그 말의 라벨을 굵게 적습니다(예: **B-62**). 같은 답에서 뒤에 쓰는 상태 줄과 긴 작업 끝의 보고서에는 다시 적지 않습니다. 대화가 압축된 뒤에 이어 쓰는 글도 같은 답이면 적지 않습니다. 주인의 말: "지금 라벨을 매 문장마다 붙이고 있어. 앞에 한번만 붙여." (그 전에는 상태 줄과 보고서마다 적어서 B-61의 답 하나에 라벨이 26번 나왔습니다.)
  - 라벨은 세션의 기호와 그 세션에서 주인이 보낸 말의 번호입니다(메인 C-7, 보조 C-ㄱ-7, 메타 ㄱ-7). 기호는 위의 "여러 세션이 함께 일할 때"를 따르고, 번호는 세션마다 1부터 셉니다(시스템 알림, 명령, 도구 결과, "Tool loaded." 같은 것은 세지 않음). 대화가 압축된 뒤에도 이어서 셉니다. 주인의 말: "솔로 슈팅 게임 FPS 도 넘버링해야함. 사실 거기서부터 A-1로 라벨링해. … 여기라벨링은 B-1부터 … 새 세션을 만들면 C-1부터 라벨링(넘버링)하는거야."

    | 기호 | 세션 제목 | 세션 id | 때 |
    | --- | --- | --- | --- |
    | A | 솔로 슈팅 게임 FPS | session_01Kp9ZNfHKKobtXCs89apwEj | 2026년 11월 7일 ~ 12월 6일 |
    | B | 스테이지5 기차 경로 변경 | session_01Kp9ZNhnbGpidhnYuQazbVY | 12월 6일 ~ 12월 22일 |
    | C | 야르07 세번째 세션(완성도 높이기) | session_01Kp9ZNga79SaHbShc4kcPTK | 12월 22일부터 |
    | C-ㄱ (보조) | 드론A 3D 모델 및 폭파 이펙트 | session_01Kp9ZNfsuShovsmupeKmxwa | 12월 23일부터(스테이지 4) |
    | C-ㄴ (보조) | 스테이지 최종장 | session_01Kp9ZNg1SP5oJzwkzksveti | 12월 23일부터(스테이지 최종장) |
    | C-ㄷ | 스테이지6 종족 법칙 | session_01Kp9ZNeseXvMs4QfnjGjxBn | 12월 23일부터 |
    | C-ㅁ | 스테이지 1 야쿠자 할아버지화 | session_01Kp9ZNdHf74jDLKMj9L6gSf | 12월 23일부터 |
    | C-ㅂ | 스테이지 2 좀비 게임플레이 | session_01Kp9ZNeo6SS2yJDfdnbezJo | 12월 23일부터 |
    | ㄱ (메타) | GitHub 저장소 점검 | session_01Kp9ZNfzusaBeXQe3GAG6xP | 12월 2일부터(메타 세션은 12월 23일부터) |
    | C-ㄹ | 스테이지 5-1 주방 적 아이디어 | session_01Kp9ZNePqTb2iDNJ8rCkhLJ | 12월 23일부터 |
    | C-ㅅ (보조) | 스테이지 8 테스트용 무적 | d32261e2-c8c9-44e8-b8b0-0619cfc64e98 (주인의 컴퓨터) | 12월 25일부터(스테이지 8) |
    | C-ㅇ (보조) | 스테이지 8을 1.110.0에 맞추기 | 17385f18-1a5f-400b-8206-e660a26ef506 (주인의 컴퓨터) | 12월 27일부터(스테이지 8) |
    | C-ㅈ (보조) | 스테이지 8 마무리 | f7549a20-d561-4cb0-a374-2481dc851eef (주인의 컴퓨터) | 12월 27일부터(스테이지 8) |

  - 새 세션은 첫 답을 쓰기 전에 기호를 받아 이 표에 자기 줄을 더합니다(제목과 id는 `get_session`으로 봄; 그 세션의 첫 커밋에 넣음).
  - 지금 말의 라벨은 `python3 tools/chat_list.py --label B --count`로 봅니다(B 대신 그 세션의 기호: C, C-ㄱ, ㄱ).
  - **차례** (1.78.1, 주인의 말 "이 세션 왼쪽위에 차례가 보이네. … 다른세션도 보였으면 좋겠어"): 주인의 말마다 답을 시작할 때 장 표시(MarkChapter)를 하나 합니다. 제목은 "라벨 · 짧은 내용"(예: "B-61 · 심장 소리·별 지우기", 40자 아래)이고, 세션 왼쪽 위의 차례에 보입니다.
    - 세션의 첫 말(C-1 같은)에는 표시하지 않습니다. 그 도구가 첫 말에는 하지 말라고 하고, 세션의 시작이 곧 첫 장입니다.
    - 장은 표시하는 그 자리에만 생겨서 지난 말에 나중에 붙일 수 없습니다. 그래서 A와 B-1~B-60에는 차례가 없고, 아래 목록 md가 차례 노릇을 합니다.
  - **목록**: 주인이 목록을 달라고 하면 `python3 tools/chat_list.py --label B -o <스크래치패드 경로>`로 만들어 보내고, 비공개 저장소 fps-의 `yard07-chat/session-B.md`(세션의 기호)에도 넣습니다(그 저장소의 작업 브랜치에 커밋하고 push). 목록에는 주인의 말이 그대로 있으니 이 공개 저장소에는 넣지 않습니다.
  - A의 목록은 만들지 못했습니다(1.78.1). A의 대화는 그 세션의 서버 기록에만 온전히 있는데, 그 기록은 도구 결과까지 섞인 채 100개씩 넘겨 보는 수밖에 없고 A가 너무 커서(출력만 3천만 토큰쯤) 끝까지 세지 못합니다. A 세션의 컨테이너에는 뒷부분만 남아 있습니다.

## 보고서 형식

내놓은 뒤 한국어 보고서를 그림과 함께 남깁니다.

1. 첫머리: 무엇을 했는지 두세 문장
2. 링크: 웹판, Windows 설치 파일(릴리스의 주소), 아티팩트(버전 번호 포함). Android 앱(테스트용, 릴리스의 주소; 1.107.0부터)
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
