class_name Weapons
## The weapon catalogue: the same numbers as WEAPONS in src/06a_guns.js (tests/run.gd compares every one with the browser game's),
## but for those the owner of this port set apart (tests/balance_overrides.json): the rocket's price, the machine gun's box of 120
## (1.43.3; the browser game's held 240) and its words, and the submachine gun's and the machine gun's 15 shots a second (1.77.0;
## the browser game's 0.045 s and 0.05 s). Every gun fires as often as its rate says at any frame rate: the time a frame leaves
## over counts toward the next shot (Guns._late; 1.77.0 the two machine guns and 응애's laser rifle, 1.77.1 every gun, the
## owner's; the browser game's wait whole frames between shots, the review's E-13). (1.85.0, B-73, the owner's "모든 총
## 예비탄창 절반으로 줄여") every gun carries half the rounds in reserve the browser game's did (tests/balance_overrides.json):
## the shotgun and the rifle 240, the submachine gun 480, the sniper rifle 50, the grenade launcher 21, the machine gun 600 and
## the rocket launcher 5 (11's half, 5.5, put down: 6 in all where it held 12); 응애's laser rifle 300 and the toy room's
## flamethrower 240 too. The pistol's never run out, as before

const ORDER := ["pistol", "shotgun", "rifle", "smg", "sniper", "gl", "lmg", "rocket"]
const MELEE_DMG := 120.0
const MELEE_REACH := 2.3
const MELEE_T := 0.42
const CRATE_AUTO_RANGE := 12.0
## two prices for rounds, kept apart as in the browser game: AMMO100 is what the shop asks in the middle of a stage for 100 more
## rounds (one rocket; Meta.buy_ammo), and each gun's "ammoCost" is the browser game's own figure, kept as it has it (the checks
## compare every number with it) but used by nothing in either game
const AMMO100 := {"shotgun": 1000, "rifle": 800, "smg": 500, "sniper": 2000, "gl": 100000, "lmg": 800, "rocket": 10000, "laser": 1200}
## guns no shop has, each won only once (1.54.0, the owner's): 응애's laser pointer rifle, out of the chest at 4-3 when you
## finish 응애 off instead of letting it go (Game.open_chest). Not in the browser game: its numbers are this port's own. Kept
## out of the shop, the customisation and the codex until it is yours (the owner keeps what finishing 응애 brings a secret)
const PRIZE := ["laser"]

const LIST := {
	"pistol": {"name": "권총", "model": "P9", "short": "권총", "tab": "권총", "cls": "9mm 반자동 권총", "price": 0, "real": 770000, "dmg": 34, "rate": 0.15, "auto": false, "mag": 12, "reserve": INF, "reload": 1.1,
		"spread": 0.01, "adsSpread": 0.002, "moveSpread": 0.018, "pellets": 1, "recoil": 0.024, "kick": 0.07, "range": 90, "adsFov": 60, "sound": "pistol", "flash": 2.2, "head": 2.5, "bloom": 0.012, "adsSpeed": 7, "ammoCost": 0, "moveMul": 1},
	"shotgun": {"name": "산탄총", "model": "S-12", "short": "산탄총", "tab": "산탄", "cls": "12게이지 펌프액션 산탄총", "price": 7000, "real": 700000, "dmg": 19.5, "rate": 0.8, "auto": false, "mag": 6, "reserve": 240, "reload": 2.3,
		"spread": 0.10, "adsSpread": 0.07, "moveSpread": 0.012, "pellets": 9, "recoil": 0.06, "kick": 0.13, "range": 40, "adsFov": 64, "sound": "shotgun", "flash": 3.6, "head": 1.6, "bloom": 0, "falloff": [7, 24], "adsSpeed": 7, "ammoCost": 360, "moveMul": 1,
		# (1.79.0, the owner's: "산탄총은 근접했을때 치명적인 피해를 줘야 하는데 못 주고있어". The browser game's nine pellets of 19.5
		# made 175.5 at most, short of a zombie's 180 even point-blank, and its spread of 0.14 (0.10 aimed) let half of them past
		# a man 4 m off. Now each pellet strikes twice as hard within 3 m, back to once by 7 m (Guns.reach_mul; the fall-off
		# beyond as it was), and the shot spreads 0.10 from the hip, 0.07 aimed: tests/balance_overrides.json)
		"close": [3, 7, 2.0], "note": "가까울수록 셈 · 3 m 안에서는 피해 2배 · 멀면 약해짐"},
	"rifle": {"name": "돌격소총", "model": "AR-7", "short": "소총", "tab": "소총", "cls": "5.56mm 돌격소총", "price": 17000, "real": 1700000, "dmg": 42, "rate": 0.11, "auto": true, "mag": 30, "reserve": 240, "reload": 2.0,
		"spread": 0.012, "adsSpread": 0.0008, "moveSpread": 0.042, "pellets": 1, "recoil": 0.021, "kick": 0.05, "range": 240, "adsFov": 42, "sound": "rifle", "flash": 3.0, "head": 2.5, "bloom": 0.0045, "ammoCost": 1400, "moveMul": 0.96, "adsSpeed": 6,
		"note": "한 발이 세고 정확함 · 움직이며 쏘면 많이 퍼짐"},
	"smg": {"name": "기관단총", "model": "V-9", "short": "기관단총", "tab": "SMG", "cls": "9mm 기관단총", "price": 28000, "real": 2800000, "dmg": 19, "rate": 1.0 / 15.0, "auto": true, "mag": 40, "reserve": 480, "reload": 1.0,
		"spread": 0.03, "adsSpread": 0.012, "moveSpread": 0.006, "pellets": 1, "recoil": 0.0085, "kick": 0.022, "range": 60, "adsFov": 60, "sound": "smg", "flash": 2, "head": 2, "bloom": 0.0035, "falloff": [10, 38], "ammoCost": 1050, "moveMul": 1.12, "adsSpeed": 12,
		"note": "아주 빠른 연사·재장전·이동 · 움직여도 정확 · 멀면 약해짐"},
	"sniper": {"name": "저격총", "model": "L-308", "short": "저격총", "tab": "저격", "cls": "7.62mm 볼트액션 저격총", "price": 42000, "real": 4200000, "dmg": 125, "rate": 1.3, "auto": false, "mag": 5, "reserve": 50, "reload": 2.6,
		"spread": 0.06, "adsSpread": 0, "moveSpread": 0.04, "pellets": 1, "recoil": 0.07, "kick": 0.16, "range": 320, "adsFov": 16, "scope": true, "sound": "sniper", "flash": 3.2, "head": 2.5, "bloom": 0, "adsSpeed": 7, "ammoCost": 600, "moveMul": 0.92},
	"gl": {"name": "유탄발사기", "model": "G-40", "short": "유탄", "tab": "유탄", "cls": "40mm 6연발 유탄발사기", "price": 70000, "real": 7000000, "dmg": 170, "splash": 5, "grenade": true, "rate": 0.85, "auto": false, "mag": 6, "reserve": 21, "reload": 3.6,
		"spread": 0.01, "adsSpread": 0.004, "moveSpread": 0.01, "pellets": 1, "recoil": 0.05, "kick": 0.12, "range": 120, "adsFov": 60, "sound": "gl", "flash": 2.4, "head": 1, "bloom": 0, "adsSpeed": 7, "ammoCost": 18000, "moveMul": 0.95},
	"lmg": {"name": "기관총", "model": "M-200", "short": "기관총", "tab": "기관총", "cls": "5.56mm 분대지원 기관총", "price": 110000, "real": 11000000, "dmg": 28, "rate": 1.0 / 15.0, "auto": true, "mag": 120, "reserve": 600, "reload": 5.2,
		"spread": 0.03, "adsSpread": 0.012, "moveSpread": 0.03, "pellets": 1, "recoil": 0.009, "kick": 0.03, "range": 150, "adsFov": 52, "sound": "lmg", "flash": 3.2, "head": 2, "bloom": 0.0025, "ammoCost": 2400, "moveMul": 0.9, "adsSpeed": 4.5,
		"heavy": true, "heat": true, "note": "탄창 120발 · 한 발에 1°C씩 달아올라 100°C가 되면 6초 동안 멈춤(연기) · 쏘지 않으면 초당 40°C씩 식음 · 다른 총으로 바꾸면 바로 식음 · 이동속도 10% 감소"},
	"rocket": {"name": "유도로켓발사기", "model": "R-12", "short": "유도로켓", "tab": "로켓", "cls": "유도 로켓발사기 · 한 발씩 장전", "price": 150000, "real": 30000000, "dmg": 1000, "splash": 6, "splashDmg": 500, "rocket": true,
		"rate": 0.6, "auto": false, "mag": 1, "reserve": 5, "reload": 2.2, "spread": 0.004, "adsSpread": 0.002, "moveSpread": 0.012, "pellets": 1, "recoil": 0.06, "kick": 0.16, "range": 200, "adsFov": 50, "sound": "rocket",
		"flash": 3.4, "head": 1, "bloom": 0, "ammoCost": 0, "moveMul": 0.88, "adsSpeed": 5, "note": "쏠 때 조준선에 가장 가까운 적을 쫓아감 · 직격 1,000 · 폭발 반경 6 m (나도 맞음) · 한 발마다 재장전 · 최대 6발"},
	# (PRIZE: stage 5's laser pointer rifle of 1.53.0, made a gun of its own in 1.54.0 and firing as the owner's film does: a burst
	# every 0.09 s. 2.6 s to change its magazine, as the film's (LaserArt.RELOAD); its scope sees 2.5 times closer)
	"laser": {"name": "레이저 포인터 라이플", "model": "LZ-532", "short": "레이저", "tab": "레이저", "cls": "532nm 초록 레이저 자동소총", "price": 0, "real": 0, "dmg": 40, "rate": 0.09, "auto": true, "mag": 30, "reserve": 300, "reload": 2.6,
		"spread": 0.01, "adsSpread": 0.0005, "moveSpread": 0.03, "pellets": 1, "recoil": 0.01, "kick": 0.035, "range": 300, "adsFov": 30, "scope": true, "sound": "laser", "flash": 2.6, "head": 2.5, "bloom": 0.003, "adsSpeed": 6, "ammoCost": 0, "moveMul": 0.95,
		"note": "응애를 처치하고 얻은 총 · 초록 빛줄기 연사, 맞은 곳이 탐 · 늘 켜진 포인터의 초록 점이 조준점 · 조준경 2.5배"},
}

# guns only the toy room has
const EXTRA := {
	"flame": {"name": "장난감 화염방사기", "model": "TOY", "short": "화염방사기", "tab": "화염", "cls": "가스통 + 라이터", "price": 0, "real": 0, "dmg": 2.5, "rate": 0.05, "auto": true, "mag": 120, "reserve": 240, "reload": 2.4,
		"spread": 0.24, "adsSpread": 0.18, "moveSpread": 0.0, "pellets": 8, "recoil": 0.0, "kick": 0.004, "range": 15.0, "adsFov": 66, "sound": "flame", "flash": 0, "head": 1, "bloom": 0, "adsSpeed": 7, "ammoCost": 0, "moveMul": 0.95, "flame": true},
	# (1.107.0) the guns of stage 2-N that stay where they are put (GunPosts; MgArt their shapes): shot only there. heat_shot, cool: how
	# many degrees a shot, how many a second; jam: s; pierce: so many more behind the first; sure: what it fells does not get up
	"hmg": {"name": "고정 기관총", "model": "HB-50", "short": "고정 기관총", "tab": "포대", "cls": "12.7mm 고정 기관총", "price": 0, "real": 0, "dmg": 125, "rate": 1.0 / 9.0, "auto": true, "mag": 100, "reserve": 400, "reload": 4.6,
		"spread": 0.012, "adsSpread": 0.0035, "moveSpread": 0.0, "pellets": 1, "recoil": 0.0055, "kick": 0.0, "range": 220.0, "adsFov": 54, "sound": "hmg", "flash": 5.0, "head": 2.5, "bloom": 0.0012, "adsSpeed": 5.0, "ammoCost": 0, "moveMul": 1.0,
		"heat": true, "heat_shot": 1.6, "cool": 24.0, "jam": 5.0, "pierce": 3, "sure": true},
	"hmg2": {"name": "쌍열 기관총", "model": "HB-50 × 2", "short": "쌍열 기관총", "tab": "포대", "cls": "12.7mm 쌍열 기관총", "price": 0, "real": 0, "dmg": 100, "rate": 1.0 / 15.0, "auto": true, "mag": 200, "reserve": 600, "reload": 5.8,
		"spread": 0.016, "adsSpread": 0.005, "moveSpread": 0.0, "pellets": 1, "recoil": 0.0045, "kick": 0.0, "range": 220.0, "adsFov": 56, "sound": "hmg2", "flash": 4.6, "head": 2.5, "bloom": 0.0010, "adsSpeed": 4.5, "ammoCost": 0, "moveMul": 1.0,
		"heat": true, "heat_shot": 0.8, "cool": 24.0, "jam": 5.0, "pierce": 2, "sure": true},
	"gpmg": {"name": "거치 기관총", "model": "GP-60", "short": "거치 기관총", "tab": "포대", "cls": "7.62mm 다목적 기관총", "price": 0, "real": 0, "dmg": 72, "rate": 1.0 / 13.0, "auto": true, "mag": 200, "reserve": 800, "reload": 4.4,
		"spread": 0.012, "adsSpread": 0.0032, "moveSpread": 0.0, "pellets": 1, "recoil": 0.0035, "kick": 0.0, "range": 200.0, "adsFov": 52, "sound": "gpmg", "flash": 3.6, "head": 2, "bloom": 0.0008, "adsSpeed": 6.0, "ammoCost": 0, "moveMul": 1.0,
		"heat": true, "heat_shot": 0.7, "cool": 28.0, "jam": 4.5, "pierce": 2},
}
static func all_ids() -> Array:
	return ORDER + PRIZE + EXTRA.keys()
## the guns you can carry: the eight, and a prize once it is yours (or in developer mode, where every gun is)
static func carried() -> Array:
	return ORDER + PRIZE.filter(func(id): return Store.settings.dev or (Store.save.owned as Array).has(id))

## a stage's rent: 30% of the price, rounded to 100 won; the pistol is free
static func rent(id: String) -> int:
	return 0 if id == "pistol" else int(round(LIST[id].price * 0.3 / 100.0)) * 100
