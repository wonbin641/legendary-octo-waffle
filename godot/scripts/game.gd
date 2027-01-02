class_name Game
extends RefCounted
## One run of a stage: who stands where, what a kill pays, the boss's chest, clearing and falling. Ported from Game in src/08b_game.js.

const STAGES := {
	1: {"name": "컨테이너 부두", "enemy": "thug", "goal": 100, "unit": "명", "label": "조직원", "intro": "밀수 조직원 100명 · 총소리를 들으면 몰려옵니다"},
	6: {"name": "헬멧 부두", "enemy": "thug", "goal": 100, "unit": "명", "label": "조직원", "intro": "오토바이 헬멧 쓴 조직원 100명 · 헬멧은 머리를 한 번 맞히면 벗겨집니다 · 보스는 광선검"},
	5: {"name": "무장 부두", "enemy": "thug", "goal": 100, "unit": "명", "label": "조직원", "intro": "단검 27 · 야구방망이 23 · 소총 12 · 자폭맨 10 · 저격 5 · 보스는 기관총"},
	24: {"name": "결투 부두", "enemy": "thug", "goal": 1, "unit": "명", "label": "두목", "intro": "컨테이너로 둘러싼 결투장에서 쌍검 두목과 일대일 · 총도 던지는 것도 못 쓰고, 1-1에서 얻은 광선검 한 자루로만 싸웁니다"},   # (1-3, 1.107.0, the owner's: Duel)
	2: {"name": "불타는 마을", "enemy": "zombie", "goal": 100, "unit": "마리", "label": "좀비", "intro": "좀비 100마리 · 체력은 없고 감염과 중독뿐 · 해독약은 오두막 안의 나무 상자에서 · 좀비는 총소리를 멀리서도 듣습니다"},
	21: {"name": "최후의 방벽", "enemy": "zombie", "goal": 200, "unit": "마리", "label": "좀비", "intro": "좀비 200마리가 5m 방벽으로 몰려와 서로를 밟고 쌓아 올라옵니다 · 벽 위에서 막아 내세요 · 체력은 없고 감염과 중독뿐 · 아래에 깔린 좀비를 쏘면 위에 있던 좀비들이 무너집니다"},   # (2-1, 1.102.0)
	22: {"name": "폐허 도시", "enemy": "zombie", "goal": 1, "unit": "마리", "label": "좀비", "intro": "폭풍이 몰아치는 폐허 도시 · 좀비 수백 마리가 한 덩어리로 뭉친 16m 거인 하나 · 주변 좀비를 움켜쥐어 먹으면 체력을 되찾으니 그 손이나 입을 쏘아 떨어뜨리세요 · 숨을 들이마시면 온몸의 머리가 함께 울부짖습니다: 벽이나 차 바로 뒤로 · 빨간 상처를 계속 맞히면 무릎을 꿇습니다 · 체력 1,000에 감염과 중독까지"},   # (2-2, 1.102.0)
	23: {"name": "무한 웨이브", "enemy": "zombie", "goal": 0, "unit": "마리", "label": "좀비", "intro": "해 질 녘의 방벽으로 좀비가 끝없이 몰려옵니다 · 웨이브마다 수가 늘고 더 질기고 빨라집니다 · 고정 기관총 포대 6곳과 엎드려서 쏘는 진지 3곳 · 관문 셋을 두드려 부수고 마당으로 들어옵니다 · 웨이브 사이에 탄약 보급과 수리"},   # (2-N, 1.107.0: it is never cleared, how far you held is what counts)
	25: {"name": "강릉 공군 기지", "enemy": "raid", "goal": 100, "unit": "대", "label": "적기", "intro": "남북전쟁의 첫 아침 · 주인공은 발칸포 부사수, 일병 " + HERO + " · 폭격이 휩쓸고 간 공군 기지로 드론과 적기 100대가 다섯 번에 나눠 옵니다 · 발칸포 자리에 앉아 막아 내세요 · 큰 표적은 신궁에 맡길 수 있습니다 · 기지 방어도가 0이 되면 패배"},   # (최종장1, 1.110.0: the owner's)
	26: {"name": "강릉 공군 기지 탈환", "enemy": "para", "goal": 0, "unit": "명", "label": "공수부대원", "intro": "공습은 막았지만 낙하산으로 내려온 공수부대가 기지 안에 들어왔습니다 · 발칸에서 내려와 총을 들고 되찾으세요 · 작전본부 → 탄약고 → 레이더 기지 → 엄체호 → 관제탑 · 적은 엄폐물 뒤에 숨어 쏘고, 옆으로 돌아오고, 수류탄을 던집니다 · 작전본부에서 구한 의무병과 통신병이 함께 싸웁니다"},   # (최종장2, on foot: Assault, 1.110.0)
	3: {"name": "동물 연구소", "enemy": "animal", "goal": 48, "unit": "마리", "label": "동물", "intro": "우리 10개 · 10초 뒤 첫 우리가 열리고 15초마다 하나씩 · 얼룩말 → 기린 → 코끼리 순서로 올라탈 수 있음 · 보스 고릴라는 방탄유리 우리에"},
	7: {"name": "사파리 감시탑", "enemy": "animal", "goal": 93, "unit": "마리", "label": "동물", "intro": "넓은 사파리의 동물 93마리 · 5분 뒤 모두 가운데 감시탑으로 습격 · 탑 체력 10,000 · 기린은 긴 목으로 탑 위까지 칩니다"},
	8: {"name": "차례 연구소", "enemy": "animal", "goal": 84, "unit": "마리", "label": "동물", "intro": "우리 10개를 하나씩 · 앞 우리의 동물을 다 잡아야 원숭이 박사가 다음 우리를 엽니다 · 모든 우리가 방탄유리 · 마지막은 거대 고릴라"},
	9: {"name": "장난감 방", "enemy": "toy", "goal": 100, "unit": "개", "label": "장난감", "intro": "아이 방 전체가 싸움터 · 침대, 책상, 블록 다리, 책장 꼭대기 · 플라스틱 군인 42, 액션 피규어 22, 태엽·RC 유닛 12, 조립 블록 피규어 24"},
	10: {"name": "은빛 경계림", "enemy": "elf", "goal": 61, "unit": "명", "label": "엘프", "intro": "서쪽 숲 경계에서 동쪽 끝 대마법사의 나선형 탑까지 · 지하 수로, 뿌리 길, 수관 다리 세 층 · 회복은 달샘에서 · 탑 꼭대기의 대마법사를 쓰러뜨리면 끝"},
	11: {"name": "네 깃발 평원", "enemy": "realm", "goal": 0, "unit": "명", "label": "종족", "intro": "정사각형 평원의 네 모서리에 엘프·드워프·오크·악마의 상징 건물 · 고른 종족의 건물은 아군을, 나머지 셋은 적을 소환합니다 · 적 건물 셋과 남은 적을 모두 쓰러뜨리면 끝"},
	17: {"name": "주방", "enemy": "toy", "goal": 100, "unit": "개", "label": "장난감", "intro": "부엌 전체가 싸움터 · 가스레인지 불판, 냉장고 꼭대기, 아일랜드 식탁 밑 굴, 싱크대 · 로봇 청소기가 바닥을 돎 · 불과 물로 싸우는 방: 찍찍이 과일 28, 사탕통 병정 16, 한글 자석 8, 설거지 비행접시 10, 달걀 기사 8, 젤리 곰 8, 후추통 8, 얼음 펭귄 10, 물 먹는 새 3, 그리고 식탁 위에서 잠든 압력밥솥 대왕"},   # (5-1, 1.87.0: the owner's guide; 1.101.0: its own ten kinds)
	19: {"name": "욕실", "enemy": "toy", "goal": 100, "unit": "개", "label": "장난감", "intro": "욕실 전체가 싸움터 · 세면대와 거울 선반, 샤워 부스와 타일 벤치, 김 오르는 욕조, 변기 벽과 세탁기 · 고무 오리 보트가 욕조를 돎 · 플라스틱 군인 44, 액션 피규어 26, 태엽·RC 유닛 16, 조립 블록 피규어 14"},   # (5-3, 1.89.0: the owner's guide)
	20: {"name": "거실", "enemy": "toy", "goal": 100, "unit": "개", "label": "장난감", "intro": "거실 전체가 싸움터 · 해 질 녘, 괘종시계의 왈츠에 맞춰 집안의 추억이 깨어납니다 · 오뚝이 10, 깜짝 상자 8, 배틀 팽이 14, 종이학 24, 호두까기 인형 18, 꼭두각시 곡예사 8, 오르골 발레리나 5, 비눗방울 개구리 12, 그리고 일곱 시에 깨어나는 마트료시카 대모"},   # (5-3, 1.90.0: the owner's guide)
	12: {"name": "오크", "enemy": "orc", "goal": 0, "unit": "명", "label": "오크", "intro": "준비 중"},
	13: {"name": "타락한 마탑의 진격로", "enemy": "demon", "goal": 0, "unit": "명", "label": "악마", "intro": "숲속 캠프 → 무너진 외성문의 경비병 → 용암 칼데라 위 사슬 다리의 정예병 → 탑 안 나선 계단의 중간 수호자 → 꼭대기 심연의 제단 · 심연의 대군주 바알을 쓰러뜨리면 끝"},
	16: {"name": "심연의 흑요석 제단", "enemy": "demon", "goal": 0, "unit": "명", "label": "악마", "intro": "끓는 용암 위 세 층의 칼데라 · 위는 고문관의 감시 회랑, 가운데는 쇠사슬에 매달린 혈월의 심연 제단, 아래는 유황 균열 협곡의 징검다리 · 혈약의 차원문이 층을 잇습니다 · 악마를 모두 쓰러뜨리면 끝"},
	4: {"name": "우주선 복도", "enemy": "robot", "goal": 100, "unit": "대", "label": "로봇", "intro": "에어록에서 북쪽으로 곧게 가다 오른쪽으로 꺾이는 ┌자 복도 · 로봇 100대: CCTV 포탑, 격투 순찰 로봇, 드론 떼, 바리케이드 뒤에 숨은 스파이더 마인 · 상자도 회복 물약도 없습니다 · 복도 끝 운전실 문 앞까지 가면 클리어(경비 로봇 넷이 문을 지킵니다) · 로봇을 모두 처치해도 클리어 · 문 너머 운전실은 4-2"},
	14: {"name": "운전실", "enemy": "robot", "goal": 16, "unit": "대", "label": "로봇", "intro": "┌자 복도 끝 2층 운전실 · 여왕벌드론과의 결전 · 드론 A 10대가 여왕벌 둘레를 떼 지어 맴돌며 지키고 수컷벌 드론 5마리가 호위 · 창 돌진, 벌집에서 수컷벌 소환, 꿀 마시기 · 문을 열고 들어가면 잠김 · 계단은 문 쪽에서 안쪽으로 올라가고 계단 위에 상자 4개, 2층 회랑에 상자 3개 · 여왕벌을 쓰러뜨리면 호위도 함께 떨어지고 메인홀 열쇠를 얻으며 클리어 · 그때 왼쪽 계단 아래 벽의 문이 열려 메인홀로 가는 통로가 열림"},
	15: {"name": "메인홀", "enemy": "robot", "goal": 1, "unit": "대", "label": "로봇", "intro": "운전실 왼쪽 계단 아래 문 너머 통로 끝, 유리 천장 너머로 우주가 보이는 메인홀 · 벌 유충에 기생해 벌들을 조종해 온 최종 보스 응애 · 1페이즈: 역피라미드 구덩이 속 거대 로봇(새끼 응애·등 가시 미사일은 총으로 부술 수 있음·다리로 바닥을 내려찍으면 바닥을 따라 퍼지는 충격파는 점프로 넘기) · 체력 30%에 로봇이 중력 유지 장치를 내려찍어 함께 터지며 무중력 · 2페이즈: 비행접시를 탄 응애의 레이저 라이플과 별 탄막(화물과 벽 뒤로 피하기) · 체력이 다하면 맨몸의 응애가 살려 달라고 빕니다"},
	28: {"name": "주석궁", "enemy": "thug", "goal": 0, "unit": "명", "label": "호위병", "intro": "가로·세로·높이 700 m의 주석궁 · 광장의 두 동상과 대전, 옥좌의 방을 지나 560 m 전망대까지 · 김정은이 쓰러지면 북한이 항복하고 모든 국토를 되찾습니다"},
	29: {"name": "내무반", "enemy": "thug", "goal": 0, "unit": "명", "label": "전우", "intro": "주인공과 전우들이 사는 곳 · 싸움은 없습니다 · 다가가서 말을 걸어 보세요"},
	27: {"name": "한반도 전쟁", "enemy": "thug", "goal": 0, "unit": "부대", "label": "부대", "intro": "국군과 북한군 200개 부대가 한반도 전체에서 스스로 싸우는 전쟁 시뮬레이션 · 최종장의 시네마틱을 찍는 촬영장"},   # (stage 8, 1.117.0: War; nothing to win)
}
## whose body the men of the yard's three stages have (1.107.0, the owner's: all hundred of stage 1 the old man of his
## pictures, 24 of them since 1.100.0; 1-1's men too; every one of 1-2's the light-saber man of his films, whatever he carries,
## and 1-3's one man he himself, with a blade in each hand)
const MEN := {1: "elder", 6: "elder", 5: "saber", 24: "saber"}
## who you are in 최종장 (1.110.0, the owner's: a private first class, the Vulcan's assistant gunner): his name, written here and nowhere else
const HERO := "봉준서"
const BOSS := {
	1: {"type": "thug", "name": "조직 두목", "josa": "이", "scale": 1.35, "hp": 1600, "dmgMul": 1.6},
	6: {"type": "thug", "name": "헬멧 두목", "josa": "이", "scale": 1.11, "hp": 1600, "dmgMul": 1.0, "helmet": true, "look": "saber", "kit": "saber"},   # (1.107.0, the owner's: the man with one light-saber, about 2 m tall; one cut of it is the 300 every light-saber's is)
	2: {"type": "zombie", "name": "거대 좀비", "josa": "가", "scale": 1.7, "hp": 2200, "dmgMul": 1.0},
	3: {"type": "gorilla", "name": "거대 로랜드고릴라", "josa": "가", "scale": 3.0, "hp": 5200, "dmgMul": 1.0, "kong": true},
	8: {"type": "gorilla", "name": "거대 로랜드고릴라", "josa": "가", "scale": 3.0, "hp": 5200, "dmgMul": 1.0, "kong": true},
	15: {"type": "mite", "name": "응애", "josa": "가", "scale": 1.0, "hp": 27000, "dmgMul": 1.0},   # (4-3: in the ship's main hall, 1.39.0; three times its health since 1.40.0, the owner's)
	22: {"type": "giant", "name": "시체 거인", "josa": "이", "scale": 1.3, "hp": 30000, "dmgMul": 1.0},   # (2-2: Colossus, 1.102.0)
	28: {"type": "thug", "name": "김정은", "josa": "이", "scale": 1.0, "hp": 6000, "dmgMul": 1.0, "kit": "deagle"},   # (8-1, 1.117.0: on his throne, Palace.populate)
	5: {"type": "thug", "name": "무장 두목", "josa": "이", "scale": 1.4, "hp": 2600, "dmgMul": 1.0, "kit": "lmg"},
	24: {"type": "thug", "name": "쌍검 두목", "josa": "이", "scale": 1.2, "hp": 5000, "dmgMul": 1.0, "look": "saber", "kit": "duel"},   # (1-3, 1.107.0: fought with the light-saber alone, Duel; about 2.2 m)
	10: {"type": "archmage", "name": "대마법사", "josa": "가", "scale": 1.0, "hp": 6500, "dmgMul": 1.0},   # (stood by ElfWood on top of its tower)
	16: {"type": "inquisitor", "name": "심연의 고문관", "josa": "이", "scale": 1.0, "hp": 8000, "dmgMul": 1.0},   # (stood by Caldera on the north gallery)
}

var world: World; var player: Player; var enemies: Enemies; var guns: Guns; var proj: Proj; var loot: Loot; var fx: Fx
var banner: Callable = Callable(); var feed: Callable = Callable(); var on_result: Callable = Callable()   # on_result(kind) shows the result sheet
var on_down: Callable = Callable()   # on_down(kind): you have fallen (not in a team mode): the fight stops there and then
var on_saber: Callable = Callable()    # on_saber(gun): 1-1's light-saber is yours, shown big, and then the gun ("" for none) (1.107.0, Reward)
var on_reward: Callable = Callable()   # on_reward(gun): a boss's chest gave you a gun you did not have: shown big (Reward)
var on_spoils: Callable = Callable()   # on_spoils(list, rank, diff): 6-A won: what it gave, shown big (Reward)
var on_card: Callable = Callable()     # on_card(name, colour, at, height): a lord of stage 6 wakes: his name over a look at him (Cut.start_card)
var on_ask: Callable = Callable()      # on_ask(mite): 응애 begs for its life (4-3): the question, the fight held still (main, Ui.show_ask)
var spoils: Array = []                 # what the raid just won gave (RaidLoot.grant): the result sheet says it too
## what a chest's opening is given to be seen before the stage can end: the new gun's card (Reward.LONG), or the banner saying
## you have every gun already
const PARTY := 4.8
const PARTY_ALL := 2.2
const PARTY_SABER := 3.6   # 1-1's light-saber, before the gun (Reward.LONG_SABER)
var party_t := 0.0
var stage := 1
var goal := 100
var kills := 0
var ended := false
var result := ""
var replay := false
var boss: Enemies.Foe = null
var boss_msg := ""
## stage 6's shared throwable: the alchemist's bomb. One in the hand; FLASK.cd seconds after a throw the next is ready (a rack
## of white jade takes FLASK.rack seconds off the wait as you pass it: ElfWood.update). For stage 6 with your guns, which nothing
## is any more since its law (1.101.0, Law: every stage of it is fought as one of the peoples, whose own bombs those are)
const FLASK := {"cd": 12.0, "dmg": 240.0, "splash": 5.0, "rack": 2.0, "speed": 17.0}
var flask_cd := 0.0; var flasks := 0   # the wait left; how many you have thrown this stage
var stats := {"shots": 0, "hits": 0, "kills": 0, "heads": 0, "earned": 0, "time": 0.0}
var bonus_guns: Array = []   # in your hands till the stage is over, and never among yours: what the host's chest held (협동, open_chest, 1.119.0)
var _result_t := -1.0
var _result_kind := ""
var _chest_wait := false
var flow_t := 0.0
var mid: Enemies.Foe = null   # the gold commander drone
var flow_budget := 3000   # microseconds of the walking grid's search a frame (the checks: -1, all of it at once, so that a seeded fight is the same on every computer)
var deployed := false         # out of the briefing into the stage: rented guns go back only then
var spawned := 0
var clock := 0.0
var calm := 0   # animals you have ridden: tamed, and counted as dealt with
# stage 2: a bite infects (5 s), a dash poisons (8 s); an antidote, a moment to inject, clears both
var infected := false
var infect_t := 0.0
var poison_t := 0.0
var burn_t := 0.0; var _burn_tick := 0.0   # (6-B) set alight: it burns on you till it goes out, or you wade through a quench trough
var _heal_due := false   # (6-B) a health potion owed: the next demon to fall over solid ground leaves it
const BURN := {"dps": 8.0, "max": 6.0, "every": 0.5}
var antidotes := 0
var inject_on := false
var inject_t := 0.0
var _inject_cured := false
var _inject_snd := false
const INJECT_DUR := 1.35
const CURE_AT := 0.82
var hint: Callable = Callable()
var on_flash: Callable = Callable()   # (amount, from): the red flash and the direction of a bite
var on_pay: Callable = Callable()     # (money): it pops out under the box at the top
var tm: ToyMatch = null               # stage 5's team modes (battery rush, train escort, bedtime): the two sides and the rules
var duel: Duel = null                 # stage 1-3's duel, blade to blade (Duel, 1.107.0)
var rm: Realm = null                  # stage 6's team battles (the sanctum, the siege): five a side, each one of the four peoples
# ---------------- 코인: 이어하기 (1.80.0, the owner's) ----------------
# The owner's words: "죽으면 10초를 세고 그안에 코인을 쓰지않으면 죽는거지. 코인을 썼다고 응애는 살아나지 않아. … 기관총은
# 120/1200 이런식인데 왼쪽 120이 장전된 총알이고 1200이 예비 탄창인데 둘다 코인쓰면 최대수치로 회복된다는거야. 중독,출혈 상태
# 등도 회복되고. … 코인을 쓰면 이펙트와 함께 주위 적들에게 약간의 넉백, 중간보스나 보스에겐 약간의 경직(0.5초정도)를 줘." (and
# 1.76.0's: "죽은 상태에서 사용하면 0.5초간 무적, 탄창 풀, 장전 풀, 체력 풀"). A fall on your own holds the stage over the continue
# screen (main's "cont", CONT_T s): what the stage gave you stays till you give up or the count runs out. Not in a team mode (you
# are back at your base there anyway) nor 6-1 on your own (its warriors are its lives): can_continue
const CONT_T := 10.0        # the continue screen's count
const CONT_SAFE := 0.5      # out of harm's way once up again: no hurt, no bite, no poison
const CONT_PUSH := 7.0      # how far round you the burst throws the enemies back (Enemies.coin_push)...
const CONT_REEL := 0.35     # ...and how long they reel, their minds off
const CONT_STUN := 0.5      # a boss, the middle boss or 응애's giants held still where they stand instead (the owner's "경직(0.5초정도)")
var cont_on := false        # the continue screen is up: fallen, the stage not over yet
var cont_why := ""          # what felled you
var conts := 0              # coins used in this run
var safe_t := 0.0           # CONT_SAFE counting down
var _jet_was := false       # (the jetpack was lit as you fell: lit again as you get up, what fuel it had left)
var skill_how := Callable()   # skill_how(which): how to use one of Hud.SKILL's (바람걸음 "wind", 전쟁의 포효 "cry" …) now, in words, likewise (1.107.0)
var turret_how: Callable = Callable()   # turret_how(): how to set your giant turret up now ("X 키로", a pad's or the touch screen's button: main, 1.102.0)
var pal_how: Callable = Callable()   # pal_how(): how to change 응애's mind now ("T 키로", a pad's button, the pause menu on a touch screen: main, 1.85.0)
var on_revive: Callable = Callable()   # on_revive(): up again (main: back to the fight, the view rising, the burst on the screen)
## the realm battle as a match of sides (the team battles, 6-2, 6-A), not 6-1 or 6-B on your own, which is the stage as it
## always was, only fought as the people you swore to (its screens are the stage's own)
func team_rm() -> Realm: return rm if rm != null and not (rm.mode is ModeLone) else null
## whether you sit at a gun that is no hand gun (최종장1's Vulcan): whatever your loadout, your hands are full, (1.110.0)
func seated() -> bool: return player != null and player.seat != null
func lone() -> bool: return rm != null and rm.mode is ModeLone

func _say(c: Callable, a: Array) -> void:
	if c.is_valid(): c.callv(a)
func say_banner(title: String, sub: String, sec: float) -> void: _say(banner, [title, sub, sec])
func say_feed(text: String) -> void: _say(feed, [text, 0])
func say_red(text: String) -> void: _say(feed, [text, 0, true])
func say_hint(text: String, sec: float) -> void: _say(hint, [text, sec])
## a lord of stage 6 waking (6-A's Karnok and Baal, 6-B's Inquisitor): his name, big, over a short look at him (h: his height)
func boss_card(title: String, col: Color, at: Vector3, h: float) -> void: _say(on_card, [title, col, at, h])

## (6-B) set alight for t seconds (a burn already on you goes on as long as the longer of the two, six seconds at most)
func set_burn(t_: float) -> void:
	if ended or Store.god() or player.resists("화상"): return
	if burn_t <= 0.0: _burn_tick = float(BURN.every)
	burn_t = minf(float(BURN.max), maxf(burn_t, t_))
## (6-B) through a quench trough: the burning is out
func quench() -> void:
	if burn_t <= 0.0: return
	burn_t = 0.0; Snd.play("rd_cool"); say_hint("연금술 냉각 수조 · 화상이 꺼졌습니다", 1.8)

func layout() -> Array:
	if stage == Store.ST_DUEL: return (Store.save.loadout as Array).map(func(_id): return null)   # (1-3: swords only, the owner's: "주인공은 광선검밖에 못씀", 1.107.0)
	if stage == Store.ST_BARRACKS: return [null, null, null, null, null, null, null]   # (8-2: the guns stay in their rack, 1.117.0)
	if Store.is_toy(stage): return Store.toys()   # every toy gun in hand (keys 1-9), in the order you put them in 무기 편성 (1.76.0)
	var out: Array = (Store.save.loadout as Array).map(func(id): return id if (id != null and Store.gun_available(id, bonus_guns)) else null)
	if stage == Store.ST_FINAL2 and Assault.lends_to(bonus_guns) and out.has(null): out[out.find(null)] = "rifle"   # (최종장2 is fought at a rifle's range: one of the airmen's is lent to whoever brings none, 1.110.0)
	for id: String in bonus_guns:
		if not out.has(id) and out.has(null): out[out.find(null)] = id
	return out

var rehearsal: Rehearsal = null   # (Main's; none in the browser)
func begin(stage_: int) -> void:
	if cont_on: give_up()   # (a fall still on the continue screen: it stands, what that run gave gone, before the next begins: 1.80.0)
	stage = stage_; spoils = []; HpBar.clear()   # (no number left over a bar from the fight before)
	var an := enemies.animals; an.player = player; an.game = self; an.world = world; an.fx = fx; player.rider = an; player.on_toss_land = an.toss_land
	var tf := enemies.toys; tf.player = player; tf.game = self; tf.world = world; tf.fx = fx; tf.proj = proj
	var rb := enemies.robots; rb.player = player; rb.game = self; rb.world = world; rb.fx = fx; rb.proj = proj
	var fk := enemies.folk; fk.player = player; fk.game = self; fk.world = world; fk.fx = fx; fk.proj = proj
	if tm != null: tm.clear()
	tm = null
	if rm != null: rm.clear()
	if duel != null: duel.clear()
	duel = null; rm = null; player.max_hp = Player.MAX_HP; player.eye = Player.EYE; player.air_max = 0; player.realm = false; player.realm_hurt = Callable()
	enemies.clear(); proj.clear(); loot.clear(); fx.clear()
	if ToyMatch.offered(stage) and ToyMatch.picked() != "sweep":   # a team mode in the toy room: its things are built with the room (only the room's yet: 1.87.0)
		tm = ToyMatch.create(ToyMatch.picked(), Store.toy_map(stage)); tm.game = self; tm.world = world; tm.en = enemies; tm.toys = tf; tm.player = player; tm.guns = guns; tm.proj = proj; tm.fx = fx
	world.toy_tm = tm; tf.tm = tm; proj.tm = tm; enemies.vis_r = 160.0 if tm != null else 0.0
	if stage == Store.ST_ELF:   # a team battle on the Silverwood, or on your own as your people (1.101.0; the four in turn from 1.30.0 till then)
		rm = Realm.create(Realm.picked()); rm.game = self; rm.world = world; rm.en = enemies; rm.player = player; rm.guns = guns; rm.fx = fx
	elif stage == Store.ST_PLAIN:   # 6-2: you, one of the four peoples, against the other three's landmarks
		rm = Realm.create("plain"); rm.game = self; rm.world = world; rm.en = enemies; rm.player = player; rm.guns = guns; rm.fx = fx
	elif stage == Store.ST_ALTAR:   # 6-B: a team battle on the caldera (the same rules as the wood's), or on your own as your people (1.101.0: with your guns till then)
		rm = Realm.create(Realm.picked_altar(), true); rm.game = self; rm.world = world; rm.en = enemies; rm.player = player; rm.guns = guns; rm.fx = fx
	elif stage == Store.ST_ROAD:   # 6-A: a party of four, one of each people, up the road to the demons' lord
		rm = Realm.create("raid"); rm.game = self; rm.world = world; rm.en = enemies; rm.player = player; rm.guns = guns; rm.fx = fx
	world.build_stage(stage); calm = 0; mid = null
	if tm != null: tm.room = world.toy
	if world.toy != null: tf.brk.prepare()   # (the breakages' pictures and materials, made as the room is, not at the first hit)
	fk.wood = world.wood
	if world.wood != null: world.wood.player = player; world.wood.game = self; world.wood.enemies = enemies; world.wood.fx = fx; world.wood.proj = proj; world.wood.rm = rm
	if world.plain != null: world.plain.fx = fx; world.plain.rm = rm
	if world.altar != null: world.altar.player = player; world.altar.game = self; world.altar.enemies = enemies; world.altar.fx = fx; world.altar.proj = proj; world.altar.rm = rm
	fk.altar = world.altar
	if world.ship != null: world.ship.player = player; world.ship.game = self; world.ship.enemies = enemies; world.ship.fx = fx
	player.toss_ceil = Lab.CEIL if world.lab != null else INF
	if world.lab != null: world.lab.player = player; world.lab.game = self
	if world.rampart != null: world.rampart.player = player; world.rampart.game = self; world.rampart.enemies = enemies; world.rampart.fx = fx
	if world.palace != null: world.palace.player = player; world.palace.game = self; world.palace.enemies = enemies; world.palace.fx = fx
	if world.barracks != null: world.barracks.player = player; world.barracks.game = self; world.barracks.enemies = enemies
	if world.ruins != null: world.ruins.player = player; world.ruins.game = self; world.ruins.enemies = enemies; world.ruins.fx = fx
	if world.airbase != null: world.airbase.player = player; world.airbase.game = self; world.airbase.enemies = enemies; world.airbase.fx = fx
	if world.field != null: world.field.player = player; world.field.game = self; world.field.enemies = enemies; world.field.fx = fx
	guns.sky = null; proj.sky = null   # (최종장1: what flies, for a hand gun's shot: AirRaid.begin, 1.110.0)
	var eye: Camera3D = guns.cam   # (how far and how near you see: the base goes on for kilometres, and nothing of it is held before your eye, 1.110.0)
	if eye != null: eye.far = float(world.style.get("far", World.FAR)); eye.near = float(world.style.get("near", 0.05))
	if world.safari != null: world.safari.player = player; world.safari.game = self; world.safari.enemies = enemies; world.safari.fx = fx
	bonus_guns = []; replay = Store.save.best.has(tm.mode.record_key()) if tm != null else (Store.save.best.has(rm.mode.record_key()) if rm != null and not (lone() and stage == Store.ST_ALTAR) else Store.save.cleared.has(stage))   # (a team mode: once won, it pays no more)
	Store.replay_here = replay; Store.god_run = false   # (where 무적 works without developer mode, and whether it was on: 1.51.0)
	guns.reset(layout()); guns.stage = stage; enemies.stage = stage; enemies.down_hint = false; proj.stage = stage; guns.toy = Store.is_toy(stage)
	guns.throws.on = Store.is_toy(stage) and (tm == null or tm.key != "freeze"); guns.throws.tm = tm; guns.throws.phone = enemies.phone   # (stage 5's things to throw: not at bedtime, which has its own soda cans)
	stats = {"shots": 0, "hits": 0, "kills": 0, "heads": 0, "earned": 0, "time": 0.0}; run = {}
	Store.money_lock = Store.save.money; Store.ivory_lock = Store.save.items.ivory; Store.own_lock = (Store.save.owned as Array).duplicate()
	player.reset(world.start.x, world.start.z, world.start.yaw); player.invuln = 1.5
	if Store.is_toy(stage): player.pos.y = 42.0; player.grounded = false; player.chute = true   # you come down into the room (or the kitchen) under a parachute
	player.may_duck = world.field != null   # (최종장2: down behind the sandbags, 1.110.0)
	if world.start.has("y"): player.pos.y = float(world.start.y)   # (a start that is not on the ground: 6-1's terrace)
	infected = false; infect_t = 0.0; poison_t = 0.0; burn_t = 0.0; _heal_due = false; antidotes = (2 if stage == Store.ST_GIANT else 1) if Store.undead(stage) else 0; inject_on = false; inject_t = 0.0; player.stun_t = 0.0; player.no_hp = Store.bodiless(stage); player.undead = Store.undead(stage)
	kills = 0; ended = false; result = ""; _result_t = -1.0; _chest_wait = false; deployed = false; party_t = 0.0
	cont_on = false; cont_why = ""; conts = 0; safe_t = 0.0; _jet_was = false   # (1.80.0)
	flask_cd = 0.0; flasks = 0
	# 1-2 crowds the middle of the docks: its enemies stand where they stand for a drop at the south edge, and you always come
	# down in the corner at the bottom right of the map (the east and south ends), facing in
	if stage == Store.ST_ARMED:
		var d = open_spot(0.0, 58.0)
		if d != null: world.start = d; player.reset(d.x, d.z, d.yaw); player.invuln = 1.5
	populate()
	if enemies.crew != null: enemies.crew.crowd()   # (협동: as many more of them as there are more of us, 1.112.0)
	if stage == Store.ST_DUEL: duel = Duel.new(self); enemies.duel = duel   # (1-3: blade to blade, 1.107.0)
	if MitePal.joins(stage) and Coop.host_only(): enemies.pal = MitePal.make(self)   # (응애 at your side: spared in 4-3, stages 1 to 4 but 4-3, 1.77.0, the owner's)
	if HeroTower.joins(self): enemies.turret = HeroTower.make(self)   # (your giant turret: what stage 6 finished as the dwarf left you, 1.102.0)
	if WindWalk.joins(self): enemies.wind = WindWalk.make(self)   # (and the elf's unseen walk, the orc's cry of war)
	if WarCry.joins(self): enemies.cry = WarCry.make(self)
	if Wings.joins(self): enemies.wings = Wings.make(self)   # (or the demon's wings, and what turns their shots back)
	if Whisper.joins(self): enemies.whisper = Whisper.make(self)
	if world.toy != null: enemies.toys.warm()   # (the wind-up robots' poses and faces made now, not at the first sight of each)
	if Store.undead(stage) and Gfx.seem > 1.3: ZombieArt.specks()   # (낮음 on a computer: the far crowd's plainest meshes, 1.105.0)
	if Store.undead(stage): fx.heads_ready()   # (the heads' bursting: its pieces, its splats and their shaders made ready now, not at the first shot to a head, 1.102.0)
	if world.toy != null: fx.warm()   # (the bottle rockets' smoke, sparks and peonies: their layers and shaders made ready now, not at the first rocket)
	var tiny: Array = []; var kinds := {}
	for e in enemies.list:
		var kin: String = "el" + (e.type if e.para else e.kit + e.troop)
		if e.el != null and not kinds.has(kin): kinds[kin] = true; tiny.append_array(TrooperArt.warm(e.el) if e.para else (ElderArt.warm(e.el) if e.look == "elder" else (e.el.warm() if e.troop != "" else SaberArt.warm(e.el))))   # (the old man's shaders and meshes made ready now, not at the first sight of him, 1.100.0; and the light-saber man's, once for each weapon there is, 1.107.0)
		if e.type == "mite": tiny.append_array(enemies.robots._mite().warm())   # (its saucer and the rifle in it, not in the middle of the fight, 1.102.0)
		var kind: String = e.type + ("_mane" if e.art is LionArt.Rig and e.art.mane else "")
		if e.art == null or kinds.has(kind): continue
		kinds[kind] = true   # (the rhinos', the zebras' and the lions' shaders and meshes made ready now, not at the first sight of one, 1.98.0, 1.99.0, 1.103.0; stage 4's drones' likewise, and their bursts', 1.100.0; and the queen bee's, 1.102.0; and the fighting patrol robot's, 1.107.0)
		if e.type == "droneA": tiny.append_array(DroneArt.warm(e.art)); enemies.robots.boom().warm(e.pos)
		elif e.type == "gdrone": tiny.append_array(QueenArt.warm(e.art))
		elif e.type == "patrol": tiny.append_array(PatrolArt.warm(e.art)); enemies.robots.kicks().warm(e.pos)
		elif e.art is GorillaArt.Rig: tiny.append_array(GorillaArt.warm(e.art))   # (the ones he calls come down in the middle of the fight, (다음 버전))
		else: tiny.append_array(ZebraArt.warm(e.art) if e.type == "zebra" else (LionArt.warm(e.art) if e.art is LionArt.Rig else RhinoArt.warm(e.art)))
	if duel != null: tiny.append_array(duel.marks.warm())
	if enemies.colossus != null: tiny.append_array(enemies.colossus.warm())   # (2-2's giant: his other meshes, the road's wave and what he breaks, 1.102.0)
	if enemies.list.any(func(e: Enemies.Foe) -> bool: return Blood.of(e)):   # (1.99.0: and their blood, not at the first shot)
		var b := fx.blood_ready(enemies); b.stage(world.lab != null, Safari.WATER if world.safari != null else null); tiny.append_array(b.warm())
	if world.field != null: tiny.append_array(world.field.fight.warm())   # (최종장2: the AN-2, the parachutes, the charges, the flag, our two jets, 1.110.0)
	if world.airbase != null: tiny.append_array(world.airbase.raid.warm())   # (최종장1: the AN-2, the big drones, their missiles and the swarms, 1.110.0)
	tiny.append_array(world.tame.warm())   # (the green line round a tamed animal, not as you first get on one, 1.104.0)
	if not tiny.is_empty(): fx.unseen(tiny)
	if rehearsal != null: rehearsal.begin(fx.get_parent(), self)   # (the computer's own game: every look there is made ready behind the briefing, 1.105.0)
	if world.village != null: world.village.drop_ghosts()   # (stage 2: the crates out in the village only kept the zombies where the browser game puts them)
	if stage == Store.ST_ARMED:
		var c = open_spot(Phys.HALF - 6.0, Phys.HALF - 6.0)
		if c != null: set_drop(c)
	var B: Dictionary = BOSS.get(stage, {})
	boss_msg = ("보스 " + B.name + B.josa + (" 10번 우리에 있습니다" if world.lab != null else (" 탑 꼭대기 천문대에 있습니다" if world.wood != null else (" 메인홀에 있습니다" if world.ship != null else (" 북쪽 감시 회랑에서 내려다봅니다" if world.altar != null else (" 네거리에 웅크리고 있습니다" if world.ruins != null else (" 결투장에서 기다립니다" if stage == Store.ST_DUEL else (" 옥좌의 방에 있습니다" if world.palace != null else " 어딘가에 있습니다"))))))) + (" · 다시 하기라 보상은 없습니다" if replay else " · " + Store.won(boss_pay(B)))) if not B.is_empty() else ""
	if B.get("type", "") == "mite": boss_msg = "보스 " + B.name + B.josa + " 메인홀에 있습니다"   # (4-3: what comes of finishing 응애 is not told before, the owner's, 1.41.0)
	if Store.ship(stage) == "bridge":   # 4-2: the queen bee is what the stage is about (paying as a commander does: ten times a robot)
		var bee: Dictionary = Robots.ROBOTS.gdrone; boss_msg = str(bee.name) + "이 운전실에 있습니다" + (" · 다시 하기라 보상은 없습니다" if replay else " · " + Store.won(int(bee.get("money", 1000)) * 10 * Store.PAY))
	if tm != null: boss_msg = tm.mode.brief_line() + (" · 다시 하기라 보상은 없습니다" if replay else "")
	if team_rm() != null: boss_msg = rm.mode.brief_line() + ((" · 다시 하기라 돈은 없고, 토벌 보상은 그대로" if rm.mode is ModeRaid else " · 다시 하기라 보상은 없습니다") if replay else "")   # (6-A's spoils come with every win)
	var wf := _flow_at(); Phys.update_flow(wf.x, wf.y); flow_t = 0.3

## stage 6 needs nothing the earlier stages gave (the owner's wish, 1.30.0): its battles are the peoples' own, 6-B on your
## own too since the law (1.101.0)
const ST6_GEAR := "스테이지 6에는 보스전에서 얻은 총이나 헬멧·방탄복·제트팩 같은 아이템이 전혀 필요 없습니다"
static func st6_gear(_stage: int) -> String: return ST6_GEAR + " · 종족의 무기와 기술로 싸웁니다"

## what the stage's boss pays: twenty times one of its kind (a man, a zombie: 1,000), and then twice that, as all pay here
static func boss_pay(B: Dictionary) -> int:
	var t: String = B.type; var base := 1000
	if Animals.ANIMALS.has(t): base = int(Animals.ANIMALS[t].money)
	elif Robots.ROBOTS.has(t): base = int(Robots.ROBOTS[t].get("money", 1000))
	elif Folk.KINDS.has(t): base = int(Folk.KINDS[t].money)
	elif t == "giant": base = int(Enemies.ETYPES.giant.money)   # (2-2: there is nothing else there that pays, 1.102.0)
	elif ToyFoes.TOYS.has(t): base = int(ToyFoes.TOYS[t].get("money", 1000))   # (1.90.0: a toy's own, as the guide asks; none is a stage's boss yet)
	return base * 20 * Store.PAY

## the bounty the menu shows on a stage's 출동 (1.66.0): what its boss pays as the stage begins (as its briefing says), 0 where it
## pays none (a replay, a team mode, 4-3's 응애, whose end is not told before) or it has no boss
static func bounty(st: int) -> int:
	if Store.ship(st) == "bridge": return 0 if Store.save.cleared.has(st) else int(Robots.ROBOTS.gdrone.get("money", 1000)) * 10 * Store.PAY   # (4-2's queen bee)
	var B: Dictionary = BOSS.get(st, {})
	if B.is_empty() or B.type == "mite": return 0
	if st == Store.ST_ELF: return 0 if Realm.picked() != "solo" or Store.save.best.has("t10") else boss_pay(B)   # (6-1 on your own: ModeLone, its record t10)
	if st == Store.ST_ALTAR and Realm.picked_altar() != "solo": return 0   # (6-B's team battles)
	return 0 if Store.save.cleared.has(st) else boss_pay(B)

## the nearest open ground to a point on the map: room to land, not on a container, inside the fence; you face the middle of the docks.
## level, when given: only ground seen level from (x, level, z), nothing taller between (a chest off a cargo stack never lands past a wall)
func open_spot(x: float, z: float, level := NAN):
	var rr := 0.0
	while rr <= 9.0:
		var n := maxi(8, roundi(rr * 6.0)) if rr > 0.0 else 1
		for i in n:
			var a := (float(i) / n) * TAU; var px := x + cos(a) * rr; var pz := z + sin(a) * rr
			if absf(px) > Phys.HALF - 4 or absf(pz) > Phys.HALF - 4 or Phys.collide_at(px, 0.05, pz, 1.1, 2) != null or Phys.ground_at(px, 0.3, pz, 0.5) > 0.1: continue
			if not is_nan(level) and not Phys.line_of_sight(Vector3(x, level, z), Vector3(px, level, pz)): continue
			return {"x": px, "z": pz, "yaw": atan2(px, pz) if Vector2(px, pz).length() > 3.0 else 0.0}
		rr += 0.5
	return null

## where a boss's chest is put: under where it fell (a gorilla's on the ground). On the ship, up on a cargo stack (5.0-5.8 m, where 응애
## can float in 4-3's weightless ending), it could be neither climbed nor jumped to, and 4-3 ends only once it is open: there it goes
## to the nearest open floor seen level from up there, as the browser game's (1.76.1, the bug notes' 1). Anywhere else a boss up high
## was fought up there (6-1's tower top, 6-B's gallery over the lava): its chest stays where it fell
func chest_spot(e: Enemies.Foe) -> Vector3:
	var at := Vector3(e.pos.x, 0.0 if e.kong else e.pos.y, e.pos.z)
	if e.duel != null: return e.duel.chest_spot()   # (1-3: beside him, where he does not fall on it, 1.107.0)
	if e.big != null: return e.big.chest_spot()   # (2-2: beside where he comes down, not under him: 1.102.0)
	if world.ship == null: return at
	var gy := Phys.ground_at(at.x, at.y + 0.6, at.z, 0.6)
	if gy <= 1.0: return at
	var d = open_spot(at.x, at.z, gy + 0.5)
	return at if d == null else Vector3(d.x, 0.0, d.z)

func set_drop(d: Dictionary) -> void:
	world.start = {"x": d.x, "z": d.z, "yaw": d.yaw}; player.pos = Vector3(d.x, 0, d.z); player.yaw = d.yaw; player.pitch = 0.0; Phys.update_flow(d.x, d.z)

## the same stage always puts the same enemies in the same places
func populate() -> void:
	enemies.helmet_hint = false
	var SR := World.Rng.new(5150 + Store.map_of(stage) * 101); var st := world.start; var placed: Array = []; var half := Phys.HALF   # (4-2 and 4-3 draw as 4-1: the one ship's)
	var ok := func(x: float, z: float, min_start: float, gap: float, rad: float) -> bool:
		if absf(x) > half - 4 or absf(z) > half - 4 or Vector2(x - st.x, z - st.z).length() < min_start or Phys.collide_at(x, 0, z, rad, 2) != null: return false
		for p in placed:
			if Vector2(p.x - x, p.z - z).length() < gap: return false
		return true
	var find := func(min_start: float, gap: float, rad: float, near = null, spread := 0.0):
		for k in 300:
			var x: float = near.x + SR.rng(-spread, spread) if near != null else SR.rng(-half + 6, half - 6)
			var z: float = near.z + SR.rng(-spread, spread) if near != null else SR.rng(-half + 6, half - 6)
			if ok.call(x, z, min_start, gap, rad): var p := {"x": x, "z": z}; placed.push_back(p); return p
		return null
	var n := [0]; var cap := 140 if world.lab != null else (Horde.COUNT if world.rampart != null else 100)
	if world.rampart != null and enemies.crew != null: cap = roundi(cap * enemies.crew.more)   # (협동: Horde.many)
	var put := func(type: String, p, opts: Dictionary):
		if p != null and n[0] < cap:
			var o := {"yaw": SR.rng(0, TAU), "y": p.get("y", 0.0)}; o.merge(opts, true)
			if MEN.has(stage) and not o.has("look"): o.look = MEN[stage]
			var e := enemies.spawn(type, p.x, p.z, o); e.sid = n[0]; n[0] += 1; return e
		return null
	if world.lab != null or world.safari != null or world.ship != null or world.toy != null or world.wood != null or world.plain != null or world.road != null or world.altar != null or world.rampart != null or world.ruins != null or world.airbase != null or world.field != null or world.korea != null or world.palace != null or world.barracks != null:
		var alone := lone()
		if alone:   # (on your own: the elves or the demons at their posts as they always were, and you as your people)
			if world.wood != null: world.wood.populate(put)
			else: world.altar.populate(put)
			rm.setup()
		elif (world.wood != null or world.plain != null or world.road != null or world.altar != null) and rm != null: rm.setup()   # (a team battle: the two sides, not the wood's own elves; 6-2's landmarks and you)
		elif world.rampart != null: world.rampart.populate(put, SR)   # (stage 2-1: the two hundred out in the field)
		elif world.ruins != null: world.ruins.populate(put, BOSS[stage])   # (stage 2-2: the giant at the crossing, the dead about him)
		elif world.airbase != null:   # (최종장1: the gun manned; what it is to stop comes by the clock, AirRaid)
			world.airbase.populate(); goal = AirRaid.total(); boss = null; return
		elif world.field != null:   # (최종장2, 1.110.0: the paratroopers at their posts, you at the goal you got to; it is won when Assault says so)
			world.field.populate(); goal = 0; boss = null; return
		elif world.palace != null: world.palace.populate(put, BOSS[stage])   # (stage 8-1: his guard, and he on his throne)
		elif world.barracks != null: world.barracks.populate()   # (stage 8-2: friends, none of them a Foe)
		elif world.korea != null: world.korea.muster()   # (stage 8: the two armies, War: nobody here is an enemy of yours)
		elif world.lab != null: world.lab.populate(put, SR, BOSS[stage])
		elif world.ship != null: world.ship.populate(put, SR, BOSS.get(stage, {}))
		elif world.toy != null and tm != null: tm.mode.populate()   # (a team mode: the two sides, not the hundred toys)
		elif world.toy != null: enemies.toys.populate(put, SR)
		else:
			world.safari.populate(put, find, SR)
			for e in enemies.list:
				e.wild = true
				if e.type == "zebra": e.fury = true; enemies.animals.wake(e); e.bs = "graze"; e.bt = SR.rng(0.5, 4)   # zebras just live their quiet life, and never bolt here
		goal = (n[0] if world.ruins != null else enemies.list.size()) if (tm == null and (rm == null or alone) and stage != Store.ST_ENDLESS) else 0; boss = null; spawned = n[0]   # (2-2: him alone; those who run about him are counted by nobody)
		for e in enemies.list:
			if e.boss: boss = e
			if e.T.get("mid", false): mid = e
		return
	var B: Dictionary = BOSS.get(stage, {})
	if stage == Store.ST_DUEL:   # (1-3: he alone, across the ring from you, 1.107.0)
		var him := B.duplicate(); him.boss = true; him.yaw = 0.0; boss = put.call(B.type, {"x": DuelRing.HIM.x, "z": DuelRing.HIM.z}, him); goal = 1; return
	if stage == Store.ST_ARMED: _populate_armed(SR, ok, find, put, placed, n)
	elif not B.is_empty():
		var bp = find.call(55.0, 8.0, 2.5)
		if bp == null: bp = find.call(30.0, 4.0, 1.5)
		var bo := B.duplicate(); bo.boss = true; put.call(B.type, bp, bo)
	# guard posts of 2-4 people, or packs of 2-6 zombies
	var helmet := stage == 6; var yard := stage != 2; var kind: String = STAGES[stage].enemy
	while n[0] < 100 and stage != Store.ST_ARMED:
		var center = find.call(36.0 if yard else 22.0, 5.0, 0.8)
		if center == null: break
		put.call(kind, center, {"helmet": helmet})
		var grp := int(floor(SR.rng(2, 5))) if yard else int(floor(SR.rng(2, 7)))
		for i in range(1, grp): put.call(kind, find.call(33.0 if yard else 20.0, 1.6, 0.6, center, 5.0), {"helmet": helmet})
	while n[0] < 100 and stage != Store.ST_ARMED:   # anyone still missing goes wherever there is room
		var p = find.call(18.0, 1.2, 0.6)
		if p == null: break
		put.call(kind, p, {"helmet": helmet})
	goal = enemies.list.size(); boss = null
	for e in enemies.list:
		if e.boss: boss = e

## 1-2: 5 snipers up on container stacks, 9 gold desert eagles, 10 suicide bombers, 3 flamethrowers, 12 rifles, 27 knives, 10 grenade throwers, 23 aluminium bats, and the
## boss with a machine gun: 100 in all. Nobody has a light-saber there any more (1.107.0, the owner's: the man with two is 1-3's boss, Duel): where the 15 who had one stood, 7 more have a knife
## and 8 more a bat; everyone else stands where he stood, for the list is as long and as mixed as it was.
## 70 of them, the boss among them, are packed into the middle nine blocks; the other 30 are spread round the outside
func _populate_armed(SR: World.Rng, ok: Callable, find: Callable, put: Callable, placed: Array, n: Array) -> void:
	var half := Phys.HALF; var B: Dictionary = BOSS[5]
	var inside := func(x: float, z: float) -> bool: return absf(x) < 36.0 and absf(z) < 33.0
	var find_r := func(want_in: bool, min_start: float, gap: float, rad: float, near = null, spread := 0.0):
		for k in 400:
			var x: float = near.x + SR.rng(-spread, spread) if near != null else (SR.rng(-35, 35) if want_in else SR.rng(-half + 6, half - 6))
			var z: float = near.z + SR.rng(-spread, spread) if near != null else (SR.rng(-32, 32) if want_in else SR.rng(-half + 6, half - 6))
			if inside.call(x, z) != want_in or not ok.call(x, z, min_start, gap, rad): continue
			var p := {"x": x, "z": z}; placed.push_back(p); return p
		return null
	var inner := [0]
	var put_n := func(p, opts: Dictionary) -> bool:   # returns whether someone was placed
		var before: int = n[0]; put.call("thug", p, opts); return n[0] > before
	var bp = find_r.call(true, 20.0, 8.0, 2.5)
	if bp == null: bp = find.call(30.0, 4.0, 1.5)
	var bo := B.duplicate(); bo.boss = true
	if put_n.call(bp, bo): inner[0] += 1
	var kits := []
	for r in [["sniper", 5], ["deagle", 9], ["bomber", 10], ["flame", 3], ["rifle", 12], ["dagger", 27], ["bat", 8], ["nade", 10], ["bat", 15]]:
		for i in r[1]: kits.push_back(r[0])
	for i in range(kits.size() - 1, 0, -1): var j := int(floor(SR.next() * (i + 1))); var t = kits[i]; kits[i] = kits[j]; kits[j] = t
	# the snipers on stacks in the middle, looking out over the rest
	var tops: Array = Phys.colliders.filter(func(b): return b.kind == "metal" and b.maxy > 2 and b.maxy < 9 and (b.maxx - b.minx) * (b.maxz - b.minz) > 10 and inside.call((b.minx + b.maxx) / 2, (b.minz + b.maxz) / 2))
	var snipers: int = kits.count("sniper"); var left: Array = kits.filter(func(k): return k != "sniper")
	for i in snipers:
		var spot = null; var k := 0
		while k < 40 and not tops.is_empty() and spot == null:
			k += 1; var b: Phys.Box = tops.pop_at(int(floor(SR.next() * tops.size()))); var q := {"x": (b.minx + b.maxx) / 2, "z": (b.minz + b.maxz) / 2, "y": b.maxy}
			if placed.all(func(o): return Vector2(o.x - q.x, o.z - q.z).length() > 6.0): spot = q
		if spot != null:
			placed.push_back(spot)
			if put_n.call(spot, {"kit": "sniper", "y": spot.y}): inner[0] += 1
		else: left.push_back("sniper")
	# posts of 2-5 in the middle until it holds 70, then posts of 2-3 outside for the rest
	var guard := 0
	while inner[0] < 70 and not left.is_empty() and guard < 200:
		guard += 1; var center = find_r.call(true, 20.0, 4.5, 0.8)
		if center == null: break
		if put_n.call(center, {"kit": left.pop_front()}): inner[0] += 1
		var grp := int(floor(SR.rng(2, 6)))
		for i in range(1, grp):
			if left.is_empty() or inner[0] >= 70: break
			if put_n.call(find_r.call(true, 18.0, 1.6, 0.6, center, 5.0), {"kit": left[0]}): left.pop_front(); inner[0] += 1
	guard = 0
	while n[0] < 100 and not left.is_empty() and guard < 200:
		guard += 1; var center = find_r.call(false, 26.0, 5.0, 0.8)
		if center == null: break
		put.call("thug", center, {"kit": left.pop_front()})
		var grp := int(floor(SR.rng(2, 4)))
		for i in range(1, grp):
			if left.is_empty(): break
			if put_n.call(find_r.call(false, 24.0, 1.6, 0.6, center, 5.0), {"kit": left[0]}): left.pop_front()

func update(dt: float) -> void:
	if not ended: stats.time += dt
	safe_t = maxf(0.0, safe_t - dt)
	if not ended and Store.god_no_record(): Store.god_run = true   # (무적 on in this run without developer mode, at any time: no record, no prize)
	flask_cd = maxf(0.0, flask_cd - dt)
	# the enemies' way to you, every 0.3 s as the browser game's, the enemies keeping the last way till it is found: another of the
	# computer's cores looks for it (Phys.flow_thread, 1.105.0), or with none free at most 3 ms of the search a frame; the next once it is done
	if world.toy == null and world.wood == null and world.plain == null and world.road == null and world.altar == null and world.airbase == null and world.field == null:   # (stage 5's toys and stage 6's peoples find their own ways: nobody there reads this search)
		flow_t -= dt
		if flow_t <= 0.0 and not Phys.flow_busy: flow_t = 0.3; var wf := _flow_at(); Phys.flow_start(wf.x, wf.y, flow_budget >= 0)
		if Phys.flow_busy: Phys.flow_step(flow_budget)
	if lone() and rm.me != null: stats.shots = rm.me.atk; stats.hits = rm.me.atk_hits   # (your people's attacks, and those that struck one of theirs)
	else: stats.shots = guns.shots; stats.hits = guns.hits
	party_t = maxf(0.0, party_t - dt)
	if _chest_wait and loot.pending() == null and party_t <= 0.0: _chest_wait = false; finish()   # (once what the chest gave has been seen)
	result_tick(dt)
	if not ended and player.hp <= 0.0:
		if tm != null: tm.player_down()   # (a team mode: you are back at your base in a few seconds)
		elif rm == null: over("dead")   # (a realm battle sees to your fall itself)
	clock += dt
	if tm != null and not ended: tm.update(dt)
	if rm != null: rm.update(dt)
	if world.lab != null: world.lab.update(dt)
	if world.ship != null: world.ship.update(dt, clock)
	if world.safari != null: world.safari.update(dt)
	if world.rampart != null: world.rampart.update(dt)
	if world.ruins != null: world.ruins.update(dt)
	if world.airbase != null: world.airbase.update(dt)
	if world.field != null: world.field.update(dt)
	if world.palace != null: world.palace.update(dt)
	if world.barracks != null: world.barracks.update(dt)
	if enemies.pal != null: enemies.pal.update(dt)
	if enemies.turret != null: enemies.turret.update(dt)
	if enemies.wind != null: enemies.wind.update(dt)
	if enemies.cry != null: enemies.cry.update(dt)
	if enemies.wings != null: enemies.wings.update(dt)
	if enemies.whisper != null: enemies.whisper.update(dt)
	enemies.animals.bleed_update(dt); enemies.animals.roar_cd -= dt
	# the needle: lower the gun, in it goes, and at 0.82 s the antidote takes
	if inject_on:
		inject_t += dt; guns.busy = maxf(0.0, INJECT_DUR - inject_t)
		if not _inject_snd and inject_t >= 0.3: _inject_snd = true; Snd.play("inject")
		if not _inject_cured and inject_t >= CURE_AT: _inject_cured = true; cure(); Snd.play("cured")
		if inject_t >= INJECT_DUR: inject_on = false; guns.busy = 0.0
	# a bite and poison both count down to the end, and both hold while the needle is in
	if not ended and infected and not inject_on:
		infect_t -= dt
		if infect_t <= 0.0: infect_t = 0.0; over("zombie")
	if burn_t > 0.0:   # (6-B) what burns on you: a little every half second, till it goes out
		burn_t = maxf(0.0, burn_t - dt); _burn_tick -= dt
		if ended: burn_t = 0.0
		elif _burn_tick <= 0.0: _burn_tick = float(BURN.every); player.hurt(float(BURN.dps) * float(BURN.every), player.pos, "fire")
	if not ended and poison_t > 0.0 and not inject_on:
		poison_t = maxf(0.0, poison_t - dt)
		if poison_t <= 0.0: over("poison")

## where the walking grid's search starts: you (2-1's and 2-N's wall: Rampart.flow_at)
func _flow_at() -> Vector2:
	var to: Vector3 = enemies.wind.known if enemies.unseen() else player.pos   # (unseen: to where they last knew of you, 1.107.0)
	return Rampart.flow_at(to) if world.rampart != null else Vector2(to.x, to.z)

## the wait before the result sheet: counted in the fight's frame, and once you have fallen in main's (the fight stands still)
func result_tick(dt: float) -> void:
	if _result_t <= 0.0: return
	_result_t -= dt
	if _result_t <= 0.0: _say(on_result, [_result_kind])

func _god() -> bool:
	return Store.god()

func bitten(e: Enemies.Foe) -> void:
	if enemies.crew != null and enemies.crew.spares(e): return   # (협동: it goes for a friend, here and below)
	if enemies.turret != null and enemies.turret.took(e, HeroTower.BITE): return   # (it goes for your giant turret: its blow lands on that, here and below)
	if enemies.wind != null and enemies.wind.wide(e): return   # (or at the empty air, where it takes you to be: WindWalk)
	if ended or _god() or safe_t > 0.0 or player.out or player.slip(e.pos): return   # (just up again with a coin: nothing takes, 1.80.0)
	if guns.post != null: guns.post.leave(true)   # (2-N: thrown off the gun)
	player.shake = maxf(player.shake, 0.35); _say(on_flash, [30.0, e.pos]); Snd.buzz(90)
	var d := Vector2(player.pos.x - e.pos.x, player.pos.z - e.pos.z); var l := maxf(d.length(), 0.001)
	player.vel.x += d.x / l * 6.0; player.vel.z += d.y / l * 6.0
	Snd.play("bite")
	if infected: infect_t = maxf(0.6, infect_t - 1.0); return
	infected = true; infect_t = 5.0
	_say(feed, ["좀비에게 물렸습니다 · 5초", 0])

## stage 2 has no health: a zombie's dash poisons, and the poison kills in 8 seconds unless an antidote goes in, just like a bite
func poison(e: Enemies.Foe) -> void:
	if enemies.crew != null and enemies.crew.spares(e, true): return   # (its dash takes in whoever is in its way)
	if enemies.turret != null and enemies.turret.took(e, HeroTower.BITE): return
	if enemies.wind != null and enemies.wind.wide(e): return
	if ended or _god() or safe_t > 0.0 or player.out or player.slip(e.pos): return
	if guns.post != null: guns.post.leave(true)
	Snd.play("bite"); Snd.buzz(120); _say(on_flash, [30.0, e.pos]); player.shake = maxf(player.shake, 0.35)
	if poison_t > 0.0: poison_t = maxf(0.6, poison_t - 1.5); _say(feed, ["또 중독 · 남은 시간이 줄었습니다", 0, true]); return
	poison_t = 8.0
	_say(feed, ["중독 · 8초 안에 해독약을 주사하세요", 0, true])

## a charge that connects knocks you out: the enraged zombie boss for 2 s
## an animal you have ridden is tamed: it never fights you again and counts as dealt with, like a kill (but pays nothing)
func tame(e: Enemies.Foe) -> void:
	var by := enemies.crew.name_of(enemies.crew.who) + " · " if enemies.crew != null and enemies.crew.who >= 0 else ""
	calm += 1; say_feed(by + e.T.name + " 길들임 · 처치한 것으로 칩니다")
	if kills + calm >= goal: finish()

## 응애's health is gone: it begs (Mite), and the question is put to you
func ask_mite(e: Enemies.Foe) -> void:
	if ended: return
	_say(on_ask, [e])
## your answer: spare it (it comes to your side, your friend from now on, 1.77.0, the owner's: no chest, no pay) or finish it
## (the boss's chest, its laser rifle in it, 1.54.0, and its pay)
func mite_answer(spare: bool) -> void:
	if ended or boss == null or not boss.alive: return
	enemies.robots._mite().answer(boss, spare)
	say_feed("응애를 살려 주었습니다" if spare else "응애를 처치하기로 했습니다")
## what 응애 is to do, changed in a fight (1.85.0, the owner's: "AI 는 자율, 협동 2가지로 하고 게임중에도 바꿀수 있게해"; (다음 버전),
## the owner's: "아에 수납하고 혼자 싸울수 있게도 해줘. 자율,협동,수납"): the one picked in the pause menu (Ui), or the next of the
## three (T, a pad's D-pad left: main), kept with the settings; 응애 says so. Nothing without 응애; in 1-3, where it only looks on, T
## has it say that and no more
func pal_toggle(to := "") -> void:
	var p := enemies.pal
	if p == null: return
	if to == "" and p.looks_on: p.watches(); return
	var was := MitePal.mode(); var all := MitePal.MODES.keys()
	if not all.has(to): to = all[(all.find(was) + 1) % all.size()]
	Store.settings.palAi = to; Store.persist_settings()
	if to != was or p.stowed != (to == "stow"): p.mode_changed()
## spared, it has come to your side (Mite's "join"): 응애 walking by you from here (MitePal), cheering
func pal_join(at: Vector3, yaw: float) -> void:
	if enemies.pal == null: enemies.pal = MitePal.make(self, at)
	enemies.pal.yaw = yaw; enemies.pal.rotation.y = yaw; enemies.pal.joined()
## spared, it is at your side and the gravity is back: the ship is won (without its chest)
func spared_done() -> void:
	if ended: return
	boss = null; _say(banner, ["응애가 동료가 되었습니다", "스테이지 1~4에서 함께 싸웁니다 · 체력 1,000", 3.0])
	finish()

## the giant gorilla's leap: coming down on you is the end
func slam(e: Enemies.Foe) -> void:
	if enemies.crew != null and enemies.crew.spares(e, true): return
	if ended or player.invuln > 0.0 or player.out or _god() or player.slip(e.pos): return
	player.hp = 0.0; Snd.play("hurt"); over("slam")

## (false: slipped, and nothing came of it)
func stun(e: Enemies.Foe, secs := 2.0, dmg := -1.0) -> bool:
	if enemies.crew != null and enemies.crew.spares(e, true): return false
	if enemies.turret != null and enemies.turret.took(e, 90.0 * e.dmg_mul if dmg < 0.0 else dmg): return true
	if enemies.wind != null and enemies.wind.wide(e): return false
	if ended or player.invuln > 0.0 or player.out or _god(): return true
	if player.slip(e.pos): return false
	player.hurt(90.0 * e.dmg_mul if dmg < 0.0 else dmg, e.pos, "body", true)
	if ended or player.hp <= 0.0: return true
	var d := Vector2(player.pos.x - e.pos.x, player.pos.z - e.pos.z); var l := maxf(d.length(), 0.001)
	player.vel.x += d.x / l * 11.0; player.vel.z += d.y / l * 11.0; player.shake = maxf(player.shake, 0.6)
	if player.resists("기절"): Snd.buzz(120); return true   # (룬 갑주: hurt and thrown aside, and still awake)
	player.stun_t = maxf(player.stun_t, secs); guns.trigger = false; guns.ads_held = false; guns.reload_t = 0.0
	Snd.play("ring"); Snd.buzz(220)
	_say(feed, ["돌진에 맞아 기절 · %d초" % int(secs), 0, true]); return true

func cure() -> void:
	var inf := infected; var poi := poison_t > 0.0
	infected = false; infect_t = 0.0; poison_t = 0.0
	_say(feed, ["해독 완료 · " + ("감염과 중독" if (inf and poi) else ("감염" if inf else "중독")) + " 치료", 0])

## the antidote is a syringe: a moment to inject (no shooting), then infection and poison are gone
func use_antidote() -> void:
	if ended or inject_on or player.stun_t > 0.0: return
	if not infected and poison_t <= 0.0:
		if Store.undead(stage): _say(hint, ["감염되지도 중독되지도 않았습니다 · 해독약 %d개" % antidotes, 1.2])
		return
	if antidotes <= 0: _say(hint, ["해독약이 없습니다 · 상자를 부수세요", 1.4]); return
	if guns.post != null: guns.post.leave()   # (2-N: both hands for it)
	antidotes -= 1; inject_on = true; inject_t = 0.0; _inject_cured = false; _inject_snd = false
	guns.busy = INJECT_DUR; guns.trigger = false; guns.ads_held = false; guns.reload_t = 0.0

func take_antidote() -> bool:
	if antidotes >= 5: return false
	antidotes += 1; Snd.play("pickup_hp"); _say(feed, ["해독약 획득 · %d개" % antidotes, 0]); return true

func on_kill(e: Enemies.Foe, weak: bool) -> void:
	if ended or e.extra: return
	var crew := enemies.crew; var mine := crew == null or crew.who < 0   # (협동: whether it is my own doing)
	if enemies.turret != null and mine and not e.self_det and not e.no_pay and not e.bee_fall and not bool(e.k.get("by_ally", false)): enemies.turret.felled()   # (yours: your turret's gauge)
	if tm != null: tm.on_kill(e, weak); return
	kills += 1; stats.kills += 1
	if e.tamed: calm = maxi(0, calm - 1)   # it was already counted
	var base := int(e.T.get("money", 1000)) if ((e.animal and not e.minion) or e.robot or e.toy or e.folk or e.para or e.big != null) else 1000
	if weak and mine: stats.heads += 1
	if mine: stats.own = int(stats.get("own", 0)) + 1
	# a kill with a shot to the head pays 1.5 times; a boss twenty times; a stage you have already cleared pays nothing
	# so does a zombie finished off before it ever got back up (the two multiply)
	var fresh := e.type == "zombie" and not e.revived
	var pay := 0 if (replay or e.self_det or e.no_pay or e.k.get("old_wave", false) or (e.para and world.field != null and not world.field.fight.pays())) else roundi((base * 20 if e.boss else (base * 10 if e.T.get("mid", false) else base)) * (1.5 if weak else 1.0) * (1.5 if fresh else 1.0) * (Endless.PAY if stage == Store.ST_ENDLESS else 1.0)) * Store.PAY
	if crew != null: pay = crew.pay(pay, e)   # (협동: the host's alone, and no more in all than one alone would have; Coop's laws)
	Store.save.money += pay; stats.earned += pay; Store.persist()
	Snd.play("kill", 1.0 if mine else 0.35)
	if pay > 0: Snd.play("coin", 1.0 if mine else 0.5); _say(on_pay, [pay])
	# an elephant leaves its tusks: ivory, which the shop buys for a lot (not on a replay, like the money), as the browser game's
	if e.type == "elephant" and pay > 0 and not e.twin:
		Store.save.items.ivory = mini(63, int(Store.save.items.ivory) + 1); Store.persist()
		_say(banner, ["상아 획득", "상점에서 " + Store.won(Meta.ivory_price()) + "에 팔 수 있습니다", 2.6])
	if e.boss:
		player.punch(-0.7); player.shake = maxf(player.shake, 0.22)   # (its fall a moment of its own: the view zooms in a little and jolts, time running on, 1.74.0)
		_say(feed, ["보스 " + e.name + " 처치", pay, true])
		if world.palace != null:   # (8-1, 1.117.0, the owner's: "김정은이 죽으면 북한이 패배하는것이고": it is over there and then, no chest)
			boss = null; world.palace.fallen(); finish("전쟁이 끝났습니다 · "); if ended: _result_t = 4.2
			_say(banner, ["김정은 사망 · 북한 항복" + (" · +" + Store.won(pay) if pay > 0 else ""), "남은 호위병이 총을 버렸습니다 · 모든 국토를 되찾습니다", 4.0]); return
		_say(banner, ["보스 처치" + (" · +" + Store.won(pay) if pay > 0 else ""), "보물상자가 떨어졌습니다", 3.0])
		var cs := chest_spot(e)
		loot.chest(cs.x, cs.z, cs.y, "laser" if e.type == "mite" else "", 1.6 if e.duel != null else 0.0); boss = null   # (응애's: its laser rifle, 1.54.0)
		if e.kong: enemies.animals.unwarn()
		if world.lab != null: world.lab.monkey_mode = "panic"
		if e.type == "mite":   # (finished: anything of its left goes with it; the hall door opens)
			for o in enemies.list.duplicate():
				if o.extra: enemies.vanish(o)
			world.ship.on_down(e)
		if e.folk: enemies.folk.boss_down(e)
		if Store.ship(stage) == "hall" or world.wood != null: finish()   # 4-3 is won with 응애, the Silverwood with its Archmage: open the chest and you are out
	elif e.T.get("mid", false) and world.toy is ToyLiving:   # (5-3's matryoshka: the baby broken, the last of her five, 1.90.0)
		_say(feed, [e.name + " 처치", pay, true])
		_say(banner, [e.name + " 처치" + (" · +" + Store.won(pay) if pay > 0 else ""), "다섯 껍데기를 모두 깨뜨렸습니다", 2.6]); mid = null
	elif e.T.get("mid", false) and world.toy is ToyKitchen:   # (5-1's pressure cooker, 1.101.0)
		_say(feed, [e.name + " 처치", pay, true])
		_say(banner, [e.name + " 처치" + (" · +" + Store.won(pay) if pay > 0 else ""), "마지막 김까지 다 빠졌습니다", 2.6]); mid = null
	elif e.T.get("mid", false):
		_say(feed, [e.name + " 처치", pay, true])
		_say(banner, [e.name + " 처치" + (" · +" + Store.won(pay) if pay > 0 else ""), "운전실을 장악했습니다 · 메인홀 열쇠 획득", 2.4]); mid = null
		# her escort and the drone bees she called fall with her (they count, but pay nothing), the bridge door opens
		var fell := 0
		for o in enemies.list.duplicate():
			if o.alive and o.from_bee: o.no_pay = true; o.bee_fall = true; enemies.damage(o, 1e6, o.pos, Vector3(0, -1, 0), false, true); fell += 1
		if fell > 0: say_feed("여왕벌을 따르던 드론 %d대도 함께 떨어졌습니다" % fell)
		if world.ship != null: world.ship.on_down(e)
	elif e.bee_fall: pass   # counted in one line above
	elif e.self_det: _say(feed, ["스파이더 마인이 터졌습니다" if e.type == "mine" else "자폭맨이 터졌습니다", 0, true])
	elif e.no_pay and e.animal: _say(feed, ["타고 있던 " + str(e.T.name) + ("이" if Animals.batchim(str(e.T.name)) else "가") + " 쓰러졌습니다", 0, true])
	else: _say(feed, [(crew.name_of(crew.who) + " · " if not mine else "") + (str(e.T.name) if (e.animal or e.folk or e.para or (e.toy and KitchenFoes.owns(e.type))) else STAGES[stage].label) + (" · 머리 명중" if weak else " 처치"), pay, weak])
	if world.altar != null and goal > 0:   # (6-B) the rune chains beat faster as the demons fall; at half of them down the lava rises
		world.altar.pulse = clampf(float(kills) / float(goal), 0.0, 1.0)
		if kills * 2 >= goal: world.altar.rise()
		if kills % 3 == 0: _heal_due = true   # every third of them leaves a health potion where it fell (over the lava: the next one does)
		if _heal_due and not e.boss and Phys.ground_at(e.pos.x, e.pos.y + 0.6, e.pos.z, 0.2) > world.altar.lava_y + 0.5: _heal_due = false; loot.drop("hp", e.pos.x, e.pos.z, e.pos.y)
	var left := goal - kills - calm; var S: Dictionary = STAGES[stage]
	if not e.boss and (left == 50 or left == 25 or left == 10): _say(banner, ["%d%s 남음" % [left, S.unit], ("화살표 쪽에 있습니다 · 벽 바로 밑은 양쪽 초소에서 보입니다" if world.rampart != null else "화살표가 남은 적 쪽을 가리킵니다") if (left == 10 and Store.ship(stage) in ["", "corr"]) else "가방 " + Store.won(Store.purse()), 1.8])
	if kills + calm >= goal and goal > 0: finish()

## one of 최종장1's raid down (AirRaid.hit; there are no Foes there): its pay, and what is said of it. counts: one of the hundred
## (the men who jump and the missiles that are loosed pay, but are none of them)
## by: the number of the gun a hired man brought it down with (0: you): what they bring down pays as yours does
func raid_kill(what: String, base: int, big: bool, counts: bool, by := 0) -> void:
	if ended: return
	var crew := enemies.crew; var mine := by == 0 and (crew == null or crew.who < 0)   # (협동: a friend's is no doing of yours)
	stats.kills += 1; if counts: kills += 1
	if mine: stats.own = int(stats.get("own", 0)) + 1
	var pay := 0 if replay else base * Store.PAY
	if crew != null: pay = (crew.own as CrewRaid).pay(pay)
	Store.save.money += pay; stats.earned += pay; Store.persist(); Snd.play("kill", 1.0 if mine else 0.35)
	if pay > 0: Snd.play("coin", 1.0 if mine else 0.5); _say(on_pay, [pay])
	if big: player.punch(-0.5); _say(banner, [what + " 격추" + (" · +" + Store.won(pay) if pay > 0 else ""), "떨어지는 잔해를 조심하세요" if stage == Store.ST_FINAL else "", 1.8])
	_say(feed, [("%d번 발칸 · " % by if by > 0 else "" if mine else crew.name_of(crew.who) + " · ") + what + (" 처치" if what == "낙하산병" else " 격추"), pay, big])

## a broken crate: a health potion (10% of max health); in the zombie village, where there is no health, always an antidote instead
func on_crate(c: Dictionary) -> void:
	if enemies.crew != null: enemies.crew.crate(c)   # (협동: broken on every copy; each has what was in it for its own player)
	if str(c.get("trap", "")) != "" and tm != null: tm.mode.trap_broken(c); return   # (the train escort: a trap on the track, shot to bits)
	if c.get("wall", false): return   # a brick figure's little wall: nothing inside
	if c.get("puff", false):   # (stage 6-1) a gravity-spore puffball, burst: its spores lift whoever stands there
		if world.wood != null: world.wood.puffed(c)
		return
	loot.drop("anti" if Store.undead(stage) and (Store.bodiless(stage) or antidotes < 2) else "hp", c.x, c.z, c.y)   # (2-2 has both your health and the bites: an antidote while you have fewer than two, else a potion, 1.102.0)

func take_loot(kind: String) -> bool:
	if kind == "anti": return take_antidote()
	if kind == "ammo": return world.field != null and world.field.fight.take_ammo()   # (최종장2: what a paratrooper leaves, 1.110.0)
	if kind == "hp":
		if lone():   # (6-B on your own: a tenth of the warrior's health)
			var got := rm.heal(rm.me, roundf(rm.me.max_hp * 0.1)) if rm.me != null else 0.0
			if got <= 0.0: return false
			player.hp = maxf(0.0, rm.me.hp); Snd.play("pickup_hp"); say_feed("회복 물약 · 체력 +%d (최대 체력의 10%%)" % roundi(got)); return true
		var an := enemies.animals
		if player.hp >= Player.MAX_HP and an.bleed_n == 0: return false
		var heal := minf(roundf(Player.MAX_HP * 0.1), Player.MAX_HP - player.hp); player.hp += heal
		var stopped := an.bleed_n > 0; an.bleed_stop()   # the potion also stops bleeding
		Snd.play("pickup_hp"); _say(feed, ["회복 물약 · 체력 +%d (최대 체력의 10%%)" % int(heal) + (" · 출혈 멎음" if stopped else ""), 0]); return true
	return false

func has_flask() -> bool: return Store.realm(stage) != "" and tm == null and rm == null
## throw it the way you look, a little upwards (your own speed goes with it); false when there is none to throw
func throw_flask() -> bool:
	if not has_flask() or ended or flask_cd > 0.0 or player.hp <= 0.0 or player.out or player.stun_t > 0.0: return false
	var cam: Camera3D = guns.cam; var f: Vector3 = -cam.global_basis.z
	flask_cd = float(FLASK.cd); flasks += 1
	proj.flask(cam.global_position + f * 0.6 - cam.global_basis.y * 0.15, f * float(FLASK.speed) + Vector3(0, 4.5, 0) + Vector3(player.vel.x, 0, player.vel.z) * 0.5, FLASK)
	Snd.play("elf_swish"); enemies.noise(player.pos, 12.0); return true

## the boss's chest: a gun you do not own yet, yours for good (once you are out alive), and every gun's ammo filled. prize:
## the gun this chest holds (응애's, finished off at 4-3: its laser pointer rifle, the owner's reward for it since 1.54.0);
## once you have it, the chest is a boss's chest as any other
## told: (협동) what the host's copy found in it, null: not told, this copy looks for itself. What is in it is the host's, as the
## stage is: each of the others has his own guns with him, and has this one in his hands till the stage is over (the owner's C-40, 1.119.0)
func open_chest(prize := "", told = null) -> void:
	if ended: return   # (a run already over gets nothing from a chest: as there, you can no longer reach one)
	var crew := enemies.crew
	if crew != null and told == null and not crew.opens(prize): return   # (협동: whoever opens it, what is in it is the host's to say: Crew.chest)
	for id in guns.slots: guns.wstate[id].mag = Weapons.LIST[id].mag; guns.wstate[id].reserve = Weapons.LIST[id].reserve
	# 1-1's, beaten for the first time: its boss's light-saber comes to you with it, for 1-3's duel (1.107.0, the owner's: "1-1에서얻은 광선검"). Whoever
	# has 1-1 behind them has it (Store.save.cleared): nothing else is kept of it
	var sb: bool = stage == 6 and not Store.save.cleared.has(6); var wait_ := PARTY_SABER if sb else 0.0
	var his := Coop.who(0) if Store.away else ""   # (협동: whose it is, to one of the others)
	if sb: stats.saber = true; _say(feed, ["보물상자 · 광선검 획득 · " + ("1-3의 결투에서 씁니다" if his == "" else "%s의 게임에 남습니다" % his), 0, true])
	var pool: Array = Weapons.ORDER.filter(func(id): return id != "pistol" and not Store.save.owned.has(id))
	if Weapons.PRIZE.has(prize) and not Store.save.owned.has(prize): pool = [prize]
	if told != null: pool = [told] if Weapons.LIST.has(told) and told != "" else []
	if crew != null and told == null and pool.is_empty(): crew.chest("")
	if pool.is_empty() or Store.no_record():   # (invincible on a replay without developer mode: no new gun, the ammo all the same; 1.51.0)
		Snd.play("pickup_ammo"); _say(banner, ["보물상자", ("무적을 켠 판이라 새 총은 없습니다" if not pool.is_empty() else ("" if his == "" else Races.josa(his, "이가") + " ") + "모든 총을 이미 가지고 있습니다") + " · 모든 총 탄약 가득", 3.2 + wait_]); party_t = PARTY_ALL + wait_
		if sb and on_saber.is_valid(): on_saber.call("")
		return
	var id: String = pool[randi() % pool.size()]; var W: Dictionary = Weapons.LIST[id]
	if crew != null and told == null: crew.chest(id)
	var slot := -1; var lent := false
	if Store.away:   # (협동: the host's. In a free slot of yours till the stage is over, should you have none of your own, and nothing of it in your own game)
		lent = not Store.gun_available(id, bonus_guns)
		if lent: bonus_guns.push_back(id)
		slot = layout().find(id) if rm == null else -1
	else:
		if not Store.save.owned.has(id): Store.save.owned.push_back(id)
		slot = Store.save.loadout.find(id)
		if slot < 0:   # (a free slot takes it; a full layout keeps its guns, the new one waiting in 무기 편성 as a gun rented into a full
			# layout does: 1.76.1, the review's A-4, the 7th slot's gun had been dropped for it without a word)
			slot = Store.save.loadout.find(null)
			if slot >= 0: Store.save.loadout[slot] = id
		Store.persist()
	guns.wstate[id].mag = W.mag; guns.wstate[id].reserve = W.reserve
	guns.loadout = layout(); guns.slots = guns.loadout.filter(func(x): return x != null); guns.none = guns.slots.is_empty() or seated(); guns.switch_to(id)
	Snd.play("buy"); Snd.play("pickup_ammo"); stats.prize = id
	# shown big: the gun's card in the middle of the screen, confetti and fireworks, a fanfare (Reward); the stage waits for it
	party_t = PARTY + wait_
	if sb and on_saber.is_valid(): on_saber.call(id)
	elif on_reward.is_valid(): on_reward.call(id)
	else: _say(banner, ["보물상자 · " + W.name, W.model + " " + W.name + " 획득 · " + ("이제 영구히 내 총입니다(살아서 나가면)" if his == "" else "%s의 게임에 남습니다" % his) + " · 모든 총 탄약 가득", 3.6])
	_say(feed, ["보물상자 · 새 총 " + W.model + " " + W.name + " 획득" + ((" · %s의 게임에 남습니다" % his + (" · 이번 스테이지 동안 함께 씁니다" if lent and slot >= 0 else "")) if his != "" else "" if slot >= 0 else " · 빈 칸이 없어 무기 편성에서 넣어 주세요"), 0, true])

## (협동) the chest is open, and what the host found in it: here too
func chest_told(id: String) -> void:
	for c: Dictionary in loot.chests: c.open = true
	open_chest("", id)

## the stage cleared: why is the clear banner's line before the bag when it is not the usual way out (_way_out): 4-1 reached at
## the control room's door with robots left (Ship._reach_bridge, 1.78.0)
func finish(why := "") -> void:
	if ended: return
	if loot.pending() != null:   # the way out waits for the chest
		if not _chest_wait: _chest_wait = true; player.invuln = 1e9; enemies.animals.bleed_stop(true); player.fear_t = 0.0; infected = false; infect_t = 0.0; poison_t = 0.0; _say(banner, ["보물상자를 여세요", "상자를 열면 기지 탈환이 끝납니다" if world.field != null else "상자를 열면 우주선을 빠져나갑니다" if world.ship != null else "상자를 열면 탑을 떠납니다" if world.wood != null else "상자를 열면 칼데라를 떠납니다" if world.altar != null else "상자를 열어야 헬기가 옵니다", 3.0])
		return
	if party_t > 0.0:   # what the chest gave is still on the screen: the clear comes after it (update)
		if not _chest_wait: _chest_wait = true; player.invuln = 1e9; enemies.animals.bleed_stop(true); player.fear_t = 0.0; infected = false; infect_t = 0.0; poison_t = 0.0
		return
	if enemies.crew != null and not enemies.crew.may_finish(why): return   # (협동: won when the host's copy says so)
	_leave_animals()
	if player.jet_on:   # still in the air when the last one falls: the jetpack off and down for the way out, as there
		player.jet_end(); player.pos.y = Phys.ground_at(player.pos.x, player.pos.y, player.pos.z, Player.R); player.vel.y = 0.0
	ended = true; player.invuln = 1e9; infected = false; infect_t = 0.0; poison_t = 0.0; Store.money_lock = null; Store.ivory_lock = null; Store.own_lock = null
	if not Store.save.cleared.has(stage): Store.save.cleared.push_back(stage); Store.save.cleared.sort()
	return_rentals()
	if world.field != null: world.field.fight.won()   # (최종장2: what the runs before this one took, from the goal they had got to, counts in it, 1.110.0)
	if enemies.crew != null: cont_on = false; player.out = false; Store.save.money += enemies.crew.rest()
	_keep_record("t%d" % stage); _law_win()
	Store.persist()
	if enemies.crew != null: enemies.crew.won(why)
	if world.airbase == null and world.field == null: Snd.play("clear")   # (최종장's ends have their music: FinalMusic, 1.110.0)
	_say(banner, ["스테이지 " + Store.STAGE_TAG[stage] + " 클리어", _way_out(why) + (("다시 하기라 보상 없음" + (" · 무적을 켠 판이라 기록 없음" if Store.no_record() else "")) if replay else "가방 " + Store.won(Store.purse())), 2.5])
	result = "clear"; _result_kind = "clear"; _result_t = 1.7

## this clear put among its stage's records (or its mode's), in the owner's order (1.93.0: Store.rec_add; the fewest coins, and with
## as many the fastest; the shortest time alone until then), and what the result sheet says of it: stats.rec, whose records;
## stats.coins, the coins used in it; stats.rank, its place (0 the best; -1 none of those kept, or no record: 무적 on a replay,
## 1.51.0); stats.record, a record beaten (1.74.0: none on a first clear)
func _keep_record(key: String) -> void:
	var had: bool = Store.save.best.has(key)
	stats.rec = key; stats.coins = conts; stats.rank = -1 if Store.no_record() else Store.rec_add(key, conts, int(stats.time))
	stats.record = had and int(stats.rank) == 0
	var them: Array = world.field.fight.named if world.field != null else enemies.crew.coins() if enemies.crew != null else []   # (협동: who used how many of them)
	if not them.is_empty() and not Store.no_record(): Store.crew_put(key, conts, int(stats.time), them)

## a stage of 6 won: one more of the run's, if it was won as the people sworn to (stage 6's law, 1.101.0: Law; not with 무적 on
## without developer mode, which keeps no record either). For the result sheet, stats.law: {race, done, of, end: the run is done}
func _law_win() -> void:
	if Store.away: return   # (협동: the host's game is the one won)
	if rm == null or rm.me == null or Store.no_record() or Law.race() == "" or not Law.stages().has(stage): return
	var r := rm.me.race; var end := Law.win(stage, r)
	stats.law = {"race": r, "done": Law.stages().size() if end else Law.done().size(), "of": Law.stages().size(), "end": end}

## (2-N, 1.107.0) a wave held: what it paid is yours from here on (a fall takes back only what came after it), and how far
## you have come goes among the runs (Store.run_put), as far as the coins used till then. run: this one; stats.rank its place
## now, stats.record whether it is the best there has been
var run := {}
func wave_held(w: int) -> void:
	if ended: return
	Store.money_lock = Store.save.money; stats.waves = w; stats.kept = stats.earned
	if not Store.no_record():
		if not run.has("s"): run.s = int(floorf(Store.now_unix())); run.was = Store.runs_best()
		run.w = w; run.c = conts; _run_put()
	Store.persist()
func _run_put() -> void:
	run.k = kills; run.t = int(stats.time); stats.rank = Store.run_put(run); stats.record = int(run.was) > 0 and int(run.w) > int(run.was)
## ...and as it ends: with those felled since, if no coin went into them
func _run_end() -> void:
	stats.coins = conts
	if stage != Store.ST_ENDLESS or not run.has("s") or conts != int(run.c) or Store.no_record(): return
	_run_put()

## the clear banner's line before the bag: how you leave, as the ending then shows it (the browser game's: the lab's door, the
## ship's airlock, else the helicopter). Until 1.78.0 the lab and the ship's three parts said the helicopter's
func _way_out(why: String) -> String:
	if why != "": return why
	if world.wood != null: return "탑의 마력이 잦아듭니다 · "
	if world.altar != null: return "심연의 불길이 잦아듭니다 · "
	if world.airbase != null: return "공습 경보가 해제됩니다 · "
	if world.field != null: return "기지를 되찾았습니다 · "
	if world.lab != null: return "비상 출입문이 열립니다 · "
	if world.ship != null: return str({"corr": "운전실 문이 열립니다 · ", "bridge": "메인홀로 가는 문이 열립니다 · ", "hall": "에어록으로 빠져나갑니다 · "}.get(world.ship.part, ""))
	return "헬기가 데리러 옵니다 · "

## 6-A won: its spoils (already kept), shown big over the fight and said again on the result sheet
func show_spoils(list: Array, rank: String, diff: String) -> void:
	spoils = list
	if on_spoils.is_valid(): on_spoils.call(list, rank, diff)

## a team mode won: the record, the first win's bonus, and the result sheet (no helicopter: you are already home)
func win_match() -> void:
	if ended or (enemies.crew != null and not enemies.crew.may_finish("")): return   # (협동: won when the host's copy says so)
	ended = true; player.invuln = 1e9; Store.money_lock = null; Store.ivory_lock = null; Store.own_lock = null
	var md = tm.mode if tm != null else rm.mode
	var key: String = md.record_key(); var first: bool = not Store.save.best.has(key)
	var extra: int = md.bonus() if first and not Store.away else 0   # (협동: the prize is the host's alone)
	if md is RealmMode and (md as RealmMode).clears() and not Store.save.cleared.has(stage): Store.save.cleared.push_back(stage); Store.save.cleared.sort()   # (6-2: the stage cleared, and the next opens)
	Store.save.money += extra; stats.earned += extra
	_keep_record(key)
	if md is RealmMode and (md as RealmMode).clears(): _law_win()
	return_rentals(); Store.persist(); Snd.play("clear"); player.jet_end()
	if enemies.crew != null: enemies.crew.won("")
	if Store.away: _say(banner, [md.win_title(), "보상과 기록은 %s의 게임에 남습니다" % Coop.who(0), 2.6])
	else: _say(banner, [md.win_title(), ("첫 승리 보너스 +" + Store.won(extra) if extra > 0 else (("무적을 켠 판이라 등급 기록과 토벌 보상 없음" if Store.no_record() else "토벌 보상은 연금술 공방에") if md is ModeRaid else ("다시 하기라 보상 없음" + (" · 무적을 켠 판이라 기록 없음" if Store.no_record() else "")))) + " · 가방 " + Store.won(Store.purse()), 2.6])
	result = "clear"; _result_kind = "clear"; _result_t = 2.2

## a team mode lost: what you earned in it is gone, as when you fall anywhere else
func lose_match() -> void:
	if ended: return
	ended = true; player.invuln = 1e9; forfeit(); _leave_animals(); return_rentals(); player.jet_end()
	var md = tm.mode if tm != null else rm.mode
	_say(banner, [md.lose_stamp, md.lose_title, 2.6]); Snd.play("hurt")
	result = "lost"; _result_kind = "lost"; _result_t = 2.2
	if enemies.crew != null: enemies.crew.beaten()

func _leave_animals(keep_wounds := false) -> void:
	var an := enemies.animals
	if an.m != null: an.ride_off(true)
	an.bleed_stop(not keep_wounds); player.fear_t = 0.0   # (yours stop; the beasts' bleed on, kept still, while a coin can still carry the fight on: 1.80.0)
	if player.toss_on: player.toss_on = false; player.pos.y = Phys.ground_at(player.pos.x, player.pos.y, player.pos.z, Player.R); player.vel.y = 0.0

## rented guns go back when the stage ends, however it ends; a stage never deployed into (the briefing left, the app
## started again) keeps them for the next one, as the browser game's. So does stage 5: the toy room hands you its nine toy
## guns, not the layout, so what you rented is not used there and waits for the next stage
func return_rentals() -> void:
	if not deployed: return
	deployed = false
	if Store.is_toy(stage): return
	if (Store.save.rented as Array).is_empty(): return
	Store.save.rented = []; Store.persist()

## not getting out means not keeping what you earned in there
func forfeit() -> void:
	if Store.own_lock != null:   # (a gun got in the stage goes, and from the layout too: its slot as the stage found it; 1.76.1, the review's A-4)
		Store.save.loadout = Store.layout_without(Store.save.loadout, Store.gained()); var keep: Array = Store.own_lock
		Store.save.owned = Store.save.owned.filter(func(id): return keep.has(id)); Store.own_lock = null
	if Store.ivory_lock != null: Store.save.items.ivory = maxi(0, mini(Store.save.items.ivory, Store.ivory_lock)); Store.ivory_lock = null
	if Store.money_lock != null: Store.save.money = maxi(0, mini(Store.save.money, Store.money_lock)); Store.money_lock = null
	if world != null and world.field != null and world.field.fight != null: world.field.fight.lost()   # (최종장2: the goal it had got to is kept, with what it took, 1.110.0)
	Store.fix_save(); Store.persist()

func over(reason: String) -> void:
	if ended or enemies.crew != null and player.out: return
	if guns.post != null: guns.post.leave(true)   # (2-N: off the gun you were at)
	if Store.god(): infected = false; infect_t = 0.0; poison_t = 0.0; player.hp = maxf(player.hp, 1.0); return   # invincibility (developer mode's; a stage won before, 1.51.0)
	if enemies.crew != null: _down_among(reason); return
	ended = true; result = reason; _result_kind = reason
	if can_continue():   # (1.80.0: the continue screen first; what the stage gave waits on what you choose there: give_up, use_coin)
		_leave_animals(true); _jet_was = player.jet_on; player.jet_end()
		cont_on = true; cont_why = reason; _result_t = -1.0
		_say(on_down, [reason]); return
	_run_end(); forfeit(); _leave_animals(); player.jet_end()
	return_rentals(); _result_t = 1.0
	_say(on_down, [reason])   # (main stops the fight there and then, as the browser game's: no walking, shooting, chest or key in that second)

## (협동) you are down and the fight goes on around you (Crew): ten seconds for a coin of your own; the others cannot raise you
func _down_among(reason: String) -> void:
	_leave_animals(true); _jet_was = player.jet_on; player.jet_end()
	infected = false; infect_t = 0.0; poison_t = 0.0; burn_t = 0.0; inject_on = false; inject_t = 0.0; guns.busy = 0.0; player.stun_t = 0.0
	if not can_continue():   # (6-1 takes no coins, alone neither: you look on)
		enemies.crew.lay = player.pos; enemies.crew.quit(); _say(on_down, [reason]); return
	cont_on = true; cont_why = reason; enemies.crew.fall(reason); _say(on_down, [reason])

## whether a fall here is held over the continue screen: on your own (stages 1 to 4, stage 5's sweep, 6-B on your own; not
## 6-1's, whose warriors are its lives)
func can_continue() -> bool: return tm == null and (rm == null or (lone() and stage == Store.ST_ALTAR))

## the continue screen given up (포기, Esc), or its count run out: the fall stands. What the stage gave is gone, rented guns go
## back, and the result sheet follows a moment after
func give_up() -> void:
	if not cont_on: return
	if enemies.crew != null: cont_on = false; enemies.animals.bleed_stop(true); enemies.crew.quit(); return   # (협동: out of it, and looking on)
	cont_on = false; enemies.animals.bleed_stop(true); _run_end(); forfeit(); return_rentals(); _result_t = 0.6

## (협동) nobody left on their feet, nor with a coin to get up with (the host's word: Crew): lost, as a fall alone is
func lost_all(why := "dead") -> void:
	if ended: return
	if team_rm() != null: lose_match(); return
	ended = true; cont_on = false; result = why; _result_kind = why; player.invuln = 1e9
	_run_end(); forfeit(); _leave_animals(); player.jet_end(); return_rentals(); _result_t = 1.0

## (협동) won, by the host's word (Crew): here too, whatever this copy had still to do; what his result sheet says, for this one's
func won_with(info: Dictionary) -> void:
	if ended: return
	for c: Dictionary in loot.chests: c.open = true
	party_t = 0.0; _chest_wait = false
	if team_rm() != null: win_match()   # (6-A)
	else: finish(str(info.get("why", "")))
	for k: String in ["time", "earned", "kills", "rank", "record", "rec"]:
		if info.has(k): stats[k] = info[k]
	conts = int(info.get("used", conts)); stats.coins = conts

## a coin used on the continue screen (Store.use_coin): up again (revive). false, and nothing done, with none in hand
func use_coin() -> bool:
	if not cont_on or not Store.use_coin(stage): return false   # (where: the coin history's, 1.91.0)
	if enemies.crew != null: enemies.crew.coin(enemies.crew.me)
	revive(); return true

## up again where you fell: health full; every gun's magazine and reserve full (Guns.refill) and stage 5's things to throw;
## a bite, poison, fire and bleeding cured, a stun and a fright shaken off; CONT_SAFE s out of harm's way; the enemies round
## you thrown back and a boss held still (Enemies.coin_push); the pillar of light (Fx.revive_burst) and its sound. 응애 at
## your side, if it fell, stays fallen (the owner's: "코인을 썼다고 응애는 살아나지 않아")
func revive() -> void:
	cont_on = false; ended = false; result = ""; _result_kind = ""; _result_t = -1.0; conts += 1
	if enemies.crew != null: enemies.crew.rise()
	if lone(): (rm.mode as ModeLone).revive(CONT_SAFE)   # (6-B on your own: the warrior whole again, its weapon full)
	player.hp = player.max_hp; player.invuln = maxf(player.invuln, CONT_SAFE); safe_t = CONT_SAFE
	player.stun_t = 0.0; player.fear_t = 0.0; player.vel = Vector3(0.0, minf(player.vel.y, 0.0), 0.0); player.launched = false
	infected = false; infect_t = 0.0; poison_t = 0.0; burn_t = 0.0; inject_on = false; inject_t = 0.0
	enemies.animals.bleed_stop()
	guns.refill(); guns.throws.fill()
	if world.rampart != null and world.rampart.posts != null: world.rampart.posts.fill(); world.rampart.posts.cold()   # (2-N's guns too)
	if _jet_was and player.jet_t > 0.0: player.jet_on = true; Snd.jet(0.8)
	_jet_was = false
	var feet := player.pos
	enemies.coin_push(feet, CONT_PUSH, CONT_REEL, CONT_STUN)
	if duel != null: duel.again()   # (1-3: he stands back and waits for you to find your feet, 1.107.0)
	if world.airbase != null: world.airbase.raid.revived(cont_why == "breach")   # (최종장1: a fresh belt, those about to strike thrown off, and the base that had fallen holding a while longer, 1.110.0)
	if world.field != null: world.field.fight.revived(cont_why == "breach")   # (최종장2: the magazines had gone up: a minute on their clock again, 1.110.0)
	if cont_why == "breach" and world.rampart != null: world.rampart.horde.forgive()   # (2-N: the wall had fallen; it holds a while longer)
	fx.revive_burst(feet, 0.45 if bool(Store.settings.get("flashLess", false)) else 1.0)   # (번쩍임 줄이기: its light dimmer, as the screen's flashes are)
	Snd.play("coin_revive", 1.0, null, true); Snd.buzz(160); player.shake = maxf(player.shake, 0.25)
	_say(feed, ["코인 사용 · 남은 코인 %d개" % Store.coins(), 0])
	_say(on_revive, [])
