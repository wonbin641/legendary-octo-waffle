class_name Enemies
extends Node3D
## The enemies: people with guns and blades (stages 1, 1-1, 1-2) and zombies (stage 2). Ported from src/07a_enemies.js and src/07b_ai.js.
## Animals and robots join with their stages.

const ETYPES := {"thug": {"hp": 100, "speed": 3.6, "r": 0.35, "h": 1.8, "name": "조직원"}, "zombie": {"hp": 180, "speed": 1.6, "r": 0.35, "h": 1.8, "name": "좀비"},
	"giant": {"hp": 40000, "speed": 4.5, "r": 2.4, "h": 12.4, "name": "시체 거인", "money": 5000}}   # (giant: stage 2-2's boss, Colossus, 1.102.0; what he pays for is the stage: as much as the village's hundred)
const ROT := ["7d8f6a", "6f7f63", "8a9a7a", "75806a"]
const RAGS := ["3b3a35", "4a4038", "2f3536", "534a3f", "3e4a4c"]
const REVIVE := 3.0   # a zombie that drops gets back up after this long unless it is shot again
# what an armed man carries: the gun in his right hand (boxes laid along the arm) and how he fights.
# range: starts a fight inside it; near/far: the distance he tries to keep; end: how far the muzzle sits from the shoulder
const KITS := {
	"pistol": {"name": "권총", "gun": [[0.045, 0.1, 0.18, 0, -0.66, 0.06, "1d2024"]], "range": 32.0, "near": 8.0, "far": 20.0, "end": 0.62},
	"deagle": {"name": "데저트 이글", "gun": [[0.06, 0.3, 0.12, 0, -0.78, 0.02, "d9a531"], [0.05, 0.08, 0.07, 0, -0.64, -0.04, "b8861e"]], "range": 34.0, "near": 7.0, "far": 18.0, "end": 0.95, "gold": true},
	"dagger": {"name": "단검", "gun": [[0.04, 0.13, 0.045, 0, -0.66, 0.03, "2a1e16"], [0.035, 0.035, 0.11, 0, -0.73, 0.03, "8a8f98"], [0.018, 0.27, 0.05, 0, -0.88, 0.03, "d6dbe3"]], "range": 60.0, "near": 0.0, "far": 0.0, "end": 0.8, "melee": true, "run": 5.2},
	"bomber": {"name": "자폭맨", "gun": [], "range": 80.0, "near": 0.0, "far": 0.0, "end": 0.6, "melee": true, "vest": true, "run": 6.2},
	"saber2": {"name": "쌍광선검", "gun": [[0.05, 0.2, 0.05, 0, -0.7, 0.03, "bfc4cc"]], "range": 60.0, "near": 0.0, "far": 0.0, "end": 0.8, "melee": true, "blade": true, "dual": true, "run": 4.6},
	"duel": {"name": "쌍광선검", "gun": [[0.05, 0.2, 0.05, 0, -0.7, 0.03, "bfc4cc"]], "range": 60.0, "near": 0.0, "far": 0.0, "end": 0.8, "melee": true, "blade": true, "dual": true, "duel": true, "run": 5.4},   # (1-3's boss, 1.107.0: the same man, fought blade to blade; his mind is Duel's, his body Duelist)
	"bat": {"name": "야구방망이", "gun": [[0.036, 0.26, 0.036, 0, -0.75, 0.03, "26262a"], [0.05, 0.3, 0.05, 0, -1.03, 0.03, "b9bec6"], [0.066, 0.34, 0.066, 0, -1.34, 0.03, "d3d7dd"], [0.07, 0.03, 0.07, 0, -1.52, 0.03, "9ea3ab"]], "range": 50.0, "near": 0.0, "far": 0.0, "end": 0.8, "melee": true, "run": 4.5},
	"smg": {"name": "기관단총", "gun": [[0.06, 0.46, 0.12, 0, -0.84, 0.03, "24272c"], [0.04, 0.06, 0.16, 0, -0.8, -0.08, "1b1d20"]], "range": 30.0, "near": 6.0, "far": 14.0, "end": 1.07},
	"rifle": {"name": "돌격소총", "gun": [[0.06, 0.8, 0.12, 0, -0.98, 0.03, "2b2f26"], [0.05, 0.06, 0.18, 0, -0.86, -0.09, "1b1d20"]], "range": 40.0, "near": 8.0, "far": 22.0, "end": 1.38},
	"sniper": {"name": "저격총", "gun": [[0.05, 1.12, 0.09, 0, -1.12, 0.03, "2a2e24"], [0.06, 0.26, 0.06, 0, -0.86, -0.07, "111111"]], "range": 95.0, "near": 0.0, "far": 0.0, "end": 1.68, "still": true},
	"shotgun": {"name": "샷건", "gun": [[0.07, 0.84, 0.11, 0, -1.0, 0.03, "4a3424"], [0.06, 0.2, 0.07, 0, -1.05, 0.09, "2a2a2a"]], "range": 18.0, "near": 4.0, "far": 9.0, "end": 1.42},
	"gl": {"name": "유탄발사기", "gun": [[0.12, 0.58, 0.13, 0, -0.9, 0.03, "3d4430"], [0.13, 0.2, 0.13, 0, -1.25, 0.03, "2a2e24"]], "range": 45.0, "near": 10.0, "far": 28.0, "end": 1.35},
	"nade": {"name": "수류탄", "gun": [[0.08, 0.1, 0.08, 0, -0.68, 0.03, "3d4430"]], "range": 26.0, "near": 9.0, "far": 20.0, "end": 0.62, "belt": true},
	"flame": {"name": "화염방사기", "gun": [[0.07, 0.74, 0.09, 0, -0.98, 0.03, "3a3a3a"], [0.05, 0.1, 0.05, 0, -1.38, 0.03, "8a5a2a"]], "range": 30.0, "near": 2.5, "far": 6.5, "end": 1.45, "tank": true},
	"saber": {"name": "광선검", "gun": [[0.05, 0.2, 0.05, 0, -0.7, 0.03, "bfc4cc"]], "range": 60.0, "near": 0.0, "far": 0.0, "end": 0.8, "melee": true, "blade": true, "run": 4.3},
	"lmg": {"name": "기관총", "gun": [[0.1, 0.98, 0.16, 0, -1.06, 0.03, "2c2f28"], [0.14, 0.16, 0.12, 0, -0.8, -0.1, "3d4430"]], "range": 45.0, "near": 8.0, "far": 24.0, "end": 1.55},
}
# guns that fire bullets: shots per burst (from, to), gap between shots, damage, pause between bursts (from, to)
const BURST := {"pistol": [1, 3, 0.32, 9.0, 1.1, 2.3], "deagle": [1, 1, 0.3, 45.0, 1.3, 2.2], "smg": [6, 9, 0.08, 7.0, 1.3, 2.1], "rifle": [3, 5, 0.11, 11.0, 1.2, 2.0], "lmg": [12, 18, 0.075, 10.0, 1.0, 1.6], "shotgun": [1, 1, 0.3, 11.0, 1.2, 1.8]}
const JACKETS := ["2b3440", "3d4a33", "4a3b30", "2e2e34", "5a5248", "283a4a", "47302e"]
const SKIN := ["c99a7a", "a8775a", "e0b895", "7d5a44"]
const KEEP_PAD := 0.14
const NEAR9 := [-1025, -1024, -1023, -1, 0, 1, 1023, 1024, 1025]   # a 10 m square's key and its eight neighbours'
const FAR_SHOT := {"deagle": "far_deagle", "smg": "far_smg", "rifle": "far_rifle", "lmg": "far_rifle", "shotgun": "far_shotgun", "sniper": "far_sniper"}
const ACT_R := {1: 55.0, 6: 55.0, 5: 55.0, 24: 55.0, 2: 45.0, 3: 95.0, 8: 95.0, 7: 95.0, 4: 55.0, 10: 75.0, 21: 60.0, 22: 60.0, 23: 60.0, 26: 90.0, 27: 55.0, 28: 75.0, 29: 60.0}   # (21: stage 2-1's, once over the wall: 1.102.0)
const VIS_R := {1: 85.0, 6: 85.0, 5: 85.0, 24: 85.0, 2: 72.0, 3: 165.0, 8: 165.0, 7: 150.0, 4: 90.0, 10: 140.0, 21: 175.0, 22: 130.0, 23: 175.0, 26: 190.0, 27: 85.0, 28: 260.0, 29: 85.0}

class Foe:
	var type := "thug"; var T: Dictionary; var K: Dictionary; var kit := "pistol"
	var g: Node3D; var leg_l: Node3D; var leg_r: Node3D; var upper: Node3D; var arm_l: Node3D; var arm_r: Node3D; var bar: HpBar
	var pos := Vector3.ZERO; var vel := Vector3.ZERO; var vy := 0.0; var yaw := 0.0
	var boss := false; var name := ""; var scale := 1.0; var R := 0.35; var H := 1.8; var mass := 1.0
	var hp := 100.0; var max_hp := 100.0; var dmg_mul := 1.0; var diff := 0.0; var speed := 3.6
	var alive := true; var alert := false; var awake := false; var dist := 999.0; var lod := 0.0
	var lens := 1.0   # how far off it looks, as a part of how far it is: 1, or in the elf's scope as much less as that magnifies (1.101.0, Enemies.lensed)
	var state := "move"; var los := false; var los_t := 0.0; var no_los := 0.0; var react := 0.0
	var seen_t := 0.0; var seen0 := 0.0   # the "!" over it as it has just seen you: how long till it acts (its react), of how long (Hud, Tele, 1.74.0)
	var fire_t := 1.0; var burst := 0; var burst_t := 0.0; var strafe := 1.0; var strafe_t := 1.0
	var at_pal := false   # this burst goes at 응애 at your side, not at you (MitePal.lure, 1.77.0)
	var at_tower := false; var tower_t := 0.0   # it goes for your giant turret, not for you; till it thinks again (HeroTower.lure, 1.102.0)
	var gone_at := Vector3.ZERO; var gone_t := 0.0   # it cannot see you (바람걸음): where it takes you to be, how long it keeps at that (WindWalk.lose, 1.107.0)
	var gaze := Vector3.INF   # ...and where its eyes go meanwhile (WindWalk.looks); INF: to you
	func eyes(you: Vector3) -> Vector3: return gaze if gaze.is_finite() else you   # (what its head turns to, and its gun: the sculpted ones' sync)
	var walk := 0.0; var flinch := 0.0; var idle_t := 0.0; var idle_yaw := 0.0; var has_idle_yaw := false
	var dead_t := 0.0; var fall_dir := -1.0; var vanish := false; var sid := -1
	var beheaded := false; var stand := 0.0   # a zombie killed by a shot to the head: its head has burst, and how long the body stands before it drops (1.102.0)
	var foot := {}; var foot_r := 0.0; var parts: Array = []; var muzzle := Vector3(0.2, 1.42, 0.62)
	var extra := false; var self_det := false; var no_pay := false
	var fly := false; var head_x := 0.0
	var helmet := false; var helmet_node: Node3D = null; var vest_shot := false; var vest_light: Node3D = null
	var swing_cd := 0.0; var swing_t := 0.0; var swing_l := false; var stabbed := false; var bat_hit := false
	var downed := false; var down_t := 0.0; var rising := false; var revived := false; var down_parts: Array = []; var down_n := 0
	var dash_used := false; var rage := false; var charge_cd := 0.0; var state_t := 0.0; var hit_done := false; var cx := 0.0; var cz := 0.0; var attack_cd := 0.0; var moan_t := 0.0
	# robots (stage 4)
	var toy := false   # stage 5
	var folk := false  # stage 6: one of its peoples (an elf, a dwarf, an orc, a demon)
	var para := false  # one of 최종장2's paratroopers (Skirmish, 1.110.0)
	var flash_t := 0.0; var glow := ""   # a hit: 0.08 s of orange glow (people and zombies); the raging boss glows red
	var robot := false; var sealed := false; var from_bee := false; var bee_fall := false; var eye_h := 1.65; var bar_y := -99.0; var boss_guard := false
	var giant := false   # 응애's robot and saucer (4-3): too big to be shoved; it keeps you out of itself (Mite._shove)
	# animals (stages 3, 3-1)
	var animal := false; var kong := false; var minion := false; var wild := false; var tamed := false; var ridden := false; var caged := false; var glassed := false; var cage := {}
	var release_t := 0.0; var fury := false; var angry := false; var bs := ""; var bt := 0.0; var bt_max := 1.0; var buff := 1.0; var kneel_t := 0.0; var attack_t := 0.0; var pounce_cd := 0.0
	var roar_t := 0.0; var roar_cd := 0.0; var airborne := false; var windup := 0.0; var graze := 0.0; var home := Vector2.ZERO; var wx := 0.0; var wz := 0.0; var cstate := ""
	var detour_t := 0.0; var dx2 := 0.0; var dz2 := 0.0; var stuck_t := 0.0; var bx0 := 0.0; var bz0 := 0.0; var last_x := 0.0; var last_z := 0.0; var has_last := false; var pin_t := 0.0; var ghost_t := 0.0
	var zig_t := 0.0; var fx_ := 0.0; var fz_ := 0.0; var bit := false; var roared := false; var tossed := false; var v0 := 0.0; var pass_v := 0.0; var slot = null; var claim_t := 0.0; var sg_cd := 0.0
	var bleed_n := 0; var bleed_t := 0.0; var bleed_acc := 0.0; var k := {}; var legs: Array = []; var body: Node3D = null; var head: Node3D = null; var jaw: Node3D = null; var rig: Dictionary = {}; var neck_base: Array = []; var yaw_off := 0.0
	var burn_t := 0.0; var burn_tick := 0.0   # set alight by the toy flamethrower: how long it burns on, the next tick
	var fuse := 0.0; var beep2 := false; var flame_on := 0.0; var flame_acc := 0.0; var flame_snd := 0.0; var aim_t := 0.0; var laser: MeshInstance3D = null   # a flying thing; a head that takes more than the gun's usual headshot (0: the usual)
	var body_meshes: Array = []; var body_known := false   # the meshes of its body (a hit's glow goes on them), found once
	var far: MeshInstance3D = null; var is_far := false; var no_far := false; var casts := -1   # far away: one baked mesh (see bake_far); the moon's shadow (-1 not yet set)
	var way_t := 0.0; var side_t := 0.0   # (2-1 and 2-N, 1.107.0) a zombie inside the wall goes by the walking grid for so long yet, and steps aside: something stood in its way (_zombie)
	var hold_t := 0.0; var hold0 := 0.0; var held_big := false   # a coin's burst (1.80.0): thrown back reeling, or (a boss) held still, this long more (of hold0)
	var hit_part := {}; var hit_at := -1   # (1.90.0) the part the last ray met, and in which frame ({} or another frame's: the body, as a splash's, a fire's, a bleed's): LivingFoes.took reads it, damage() clears it
	var zb = null   # stage 2's zombie: its sculpted body (ZombieArt.Rig, 1.84.0); its five pivots above are empty then, posed as ever, and the body follows them
	var mob = null  # one of the horde out in front of the wall (Horde.Mob, stage 2-1, 1.102.0): what it does is the Horde's until it is over
	var duel = null  # stage 1-3's boss (Duel, 1.107.0): all he does is decided there
	var big = null  # stage 2-2's giant (Colossus, 1.102.0): what meets a shot, what a hit does and all he does are its own
	var herd = null   # one of the dead round him (Colossus.Dead): moved from there while it runs with him (wild), hangs in his hand or flies
	var art = null  # stage 3's rhino: its sculpted body (RhinoArt.Rig, 1.98.0), and its zebra (ZebraArt.Rig, 1.99.0) and its lions (LionArt.Rig, 1.103.0); the old pivots above are empty then, turned as ever
	var was := Vector3.INF; var go := Vector3.ZERO   # an animal: where it was a frame ago, how fast it goes (its blood goes with it: Blood, 1.99.0)
	var troop := ""   # stage 8-1's: whose body he has (TroopArt; "leader": LeaderArt), worn as `el` is ((다음 버전))
	var look := ""; var el = null   # whose sculpted body he has, and that body: "elder" the old man's (ElderArt.Rig: stage 1, 1.100.0), "saber" the light-saber man's (SaberArt.Rig: 1-2, 1.102.0), "" a man of boxes; the old pivots above are empty then, turned as ever
	# 협동 (Crew, 1.112.0): its number, the same on every copy of the game; whom of us it goes for; how it was made; a twin of another (Crew.crowd);
	# whose blow it felt last; what was last told of it here; and where the copy that keeps it has it
	var nid := 0; var whom := 0; var opts := {}; var twin := false; var hurt_by := -1; var hurt_at := -99.0; var told := Vector4.INF; var told_t := -9.0
	var heard := -1.0; var to := Vector3.ZERO; var to_v := Vector3.ZERO; var to_g := -INF; var to_yaw := 0.0; var to_f := 0; var to_bs := ""; var to_st := ""; var put := Vector3.ZERO; var put_t := -1.0; var to_was := ""; var to_sw := ""; var odd_t := 0.0; var told_w := -1; var again := 0
	## its body has left the stage for good (sunk into the ground, or the next stage begins): it lets go of what holds on to it in turn, or
	## neither would ever leave the memory (1.103.0; its sculpted body's Rig lets go of it in the same moment: LionArt.Rig.gone)
	func gone() -> void: cage = {}; mob = null; herd = null

var list: Array[Foe] = []
var dying: Array[Foe] = []
var downs: Array[Foe] = []   # zombies just knocked down, in the order they fell: stage 2's corpse shot takes them (Guns._corpse_shot)
var first_met := Callable()   # (Main._first_met: a man has just seen you, 1.74.0)
var skip_calm := false   # (the touch screen's aim help, while it is set, leaves alone what calm() says: Guns)
## what a touch screen's auto-fire and aim help leave alone (1.54.0, the owner's: a zebra kept dying before you could get
## on it): a zebra, and any animal you have tamed or are riding. A shot you aim at one yourself still strikes it
func calm(e: Foe) -> bool: return e.animal and (e.type == "zebra" or e.tamed or e.ridden)
## the browser game's isTouch, for drawing: on a phone no person, animal or robot casts the moon's shadow, and in the lab a beast
## is drawn baked from nearer (main sets it with the phone's settings)
var phone := false
## how far away they still cast it on a computer (Gfx.esh), by the quality ladder's step the frame rate leaves (main sets it;
## World.GFX_LEVELS' esh: 45 m from 높음 +1 up since 1.71.1, from 매우 높음 in the browser game's five)
const ESH := [0.0, 28.0, 28.0, 45.0, 45.0, 45.0, 45.0, 45.0]
var esh := 45.0
var gfx := World.TOP   # that step itself (World.gfx_level, less World.gfx_under), for what draws less of itself down there (1.102.0: QueenArt.WEIGHT)
var _far_meshes := {}
var player: Player
var cam: Camera3D
var proj: Proj
var pal: MitePal = null   # 응애 at your side, spared in 4-3 (1.77.0, the owner's): made by Game.begin, gone with the fight (clear)
var tower: RuneTower.Body = null   # the giant turret of your side, while one stands (1.102.0): what of the enemies' strikes it
var turret: HeroTower = null   # the 주인공's own, stages 1 to 5 (1.102.0, Law.REWARD.dwarf): made by Game.begin, gone with the fight (clear)
var wind: WindWalk = null   # the elf's walk, unseen, and the orc's cry, likewise the 주인공's own (1.107.0, Law.REWARD): made and gone as that, never more than one people's
var cry: WarCry = null
var wings: Wings = null   # (the demon's: five metres a jump, ten with the second, and slowly down)
var whisper: Whisper = null   # (...and what is shot at you goes back)
var horde: Horde = null    # stage 2-1's two hundred at the wall (1.102.0): made by Rampart.populate, gone with the fight (clear)
var duel: Duel = null   # stage 1-3's duel (1.107.0): made with the stage (Game.begin), its boss's mind
var colossus: Colossus = null   # stage 2-2's giant (1.102.0): made by spawn, gone with the fight (clear)
var crew: Crew = null   # 협동's (more than one of us in this fight, 1.112.0): null alone, and then nothing of it is asked
var fate := false      # what harms them now is nobody's doing (a vest's blast, a mine, lava): in 협동 it counts on the host's copy alone (Crew.hit)
## whether nobody of theirs can see you now (바람걸음): what looks for you, follows you or homes on you by sight then does not
func unseen() -> bool: return wind != null and wind.on and (crew == null or not crew.turned)   # (협동: one that goes for a friend looks for him, not for you)
## whom the enemies' code takes for you: you, or for one foe's turn who stands in for you (HeroTower.lure, WindWalk.lose)
func as_you(p: Player) -> void: player = p; animals.player = p; robots.player = p; toys.player = p; folk.player = p
## you as you really stand, for what meets a body and asks for no eyes; and what comes now has to do with you yourself, for the rest of its turn
func body() -> Player:
	if crew != null and crew.turned: return crew.you
	return wind.you if unseen() and player == wind.ghost else player
func here() -> void:
	if crew != null: crew.back()
	if unseen(): wind.back()
## where e takes you to stand, for one whose code looks for you by itself (2-2's giant, the dead round him: Colossus): where you are, or while you cannot be seen the place he tries now
func sought(e: Foe) -> Vector3: return wind.sought(e) if unseen() else player.pos
var struck: Foe = null    # the last one your own shots hurt (응애's 협동 fights him first: MitePal._pick, 1.85.0)
var on_kill: Callable = Callable()   # (foe, weak)
var say: Callable = Callable()       # a line for the feed
var hitmark: Callable = Callable()
var fx: Fx = null
var flying: Array = []                # helmets knocked off: [node, velocity, age]
var helmet_hint := false
var down_hint := false
var stage := 1
var vis_r := 0.0   # how far enemies are drawn, when a stage's own reach is not enough (stage 5's team modes: the whole room)
var on_bite: Callable = Callable()     # (foe): a zombie's bite landed
var on_poison: Callable = Callable()   # (foe): a zombie's dash landed
var on_stun: Callable = Callable()     # (foe): the boss's charge landed
var banner: Callable = Callable()
var animals: Animals
var robots: Robots
var toys: ToyFoes
var folk: Folk
var skirmish: Skirmish = null   # 최종장2's fight on foot (1.110.0): made by Assault, gone with the fight (clear)
var cause := ""        # what the hit being dealt right now comes from: a gun's name ("shotgun": stage 5's water gun), or nothing
var blast := false     # ...and whether it is a blast's (splash damage)
var yours := false     # ...and whether it is yours: what is left of its health then shows over its bar (HpBar.mark)
var _meshes := {}
var _mat: StandardMaterial3D

func _ready() -> void:
	_mat = StandardMaterial3D.new(); _mat.vertex_color_use_as_albedo = true; _mat.vertex_color_is_srgb = true; _mat.roughness = 0.85
	animals = Animals.new(); animals.en = self
	robots = Robots.new(); robots.en = self
	toys = ToyFoes.new(); toys.en = self
	folk = Folk.new(); folk.en = self

func _box_mesh(key: String, parts: Array) -> ArrayMesh:
	if not _meshes.has(key): _meshes[key] = Gfx.merge_boxes(parts)
	return _meshes[key]

func _part(parent: Node3D, at: Vector3, key: String, parts: Array) -> Node3D:
	var n := Node3D.new(); n.position = at; parent.add_child(n)
	var m := MeshInstance3D.new(); m.mesh = _box_mesh(key, parts); m.material_override = _mat; m.set_meta("body", true); n.add_child(m)
	return n

## an empty joint (a zombie's: ZombieArt reads how it is turned)
func _pivot(parent: Node3D, at: Vector3) -> Node3D:
	var n := Node3D.new(); n.position = at; parent.add_child(n)
	return n

## one person: legs, a torso with the head, two arms (the gun in the right hand)
const BOMB := {"o": Vector3(0, 1.34, 0.18), "r": 0.2, "mult": 1.0, "weak": false, "bomb": true}
func _build(e: Foe) -> void:
	var zombie := e.type == "zombie"
	var rag_i := randi() % (RAGS.size() if zombie else JACKETS.size()); var rot_i := randi() % (ROT.size() if zombie else SKIN.size())   # (the same two draws as ever, in the same order)
	var body: String = RAGS[rag_i] if zombie else JACKETS[rag_i]; var skin: String = ROT[rot_i] if zombie else SKIN[rot_i]; var pants := "2c2c2a" if zombie else "22252b"
	e.g = Node3D.new(); e.g.rotation_order = EULER_ORDER_YXZ; add_child(e.g)
	if zombie or e.look != "" or e.troop != "":   # stage 2 (1.84.0, the owner's pictures), stage 1's old man (1.100.0) and 1-2's light-saber men (1.102.0, theirs too): one sculpted body, skinned (ZombieArt, ElderArt, SaberArt); the old body's pivots kept, empty, for its moves
		e.leg_l = _pivot(e.g, Vector3(-0.11, 0.92, 0)); e.leg_r = _pivot(e.g, Vector3(0.11, 0.92, 0)); e.upper = _pivot(e.g, Vector3(0, 0.92, 0))
		e.arm_l = _pivot(e.upper, Vector3(-0.29, 0.6, 0)); e.arm_r = _pivot(e.upper, Vector3(0.29, 0.6, 0))
		if zombie: e.zb = ZombieArt.make(e, e.g, rag_i, rot_i); e.zb.shift = list.size()
		elif e.troop != "": e.el = Trooper.make(e, e.g, fx, e.troop); e.el.phone = phone   # (stage 8-1's guards and their master, (다음 버전))
		else: e.el = ElderArt.make(e, e.g, fx) if e.look == "elder" else SaberArt.make(e, e.g, fx); e.el.phone = phone
		e.no_far = true   # (its own three meshes by distance: no baked one)
		e.parts = [{"o": Vector3(0, 1.72, 0.01), "r": 0.15, "mult": 1.0, "weak": true, "bomb": false}, {"o": Vector3(0, 1.3, 0), "r": 0.3, "mult": 1.0, "weak": false, "bomb": false},
			{"o": Vector3(0, 0.95, 0), "r": 0.22, "mult": 0.9, "weak": false, "bomb": false}, {"o": Vector3(0, 0.48, 0), "r": 0.24, "mult": 0.7, "weak": false, "bomb": false}]
		if e.K.get("vest", false): e.parts.insert(1, BOMB.duplicate())
		add_bar(e, BAR_GREEN if zombie else BAR_RED)
		return
	var leg := [[0.15, 0.9, 0.17, 0, -0.45, 0, pants], [0.16, 0.09, 0.27, 0, -0.88, 0.05, "161616"]]
	e.leg_l = _part(e.g, Vector3(-0.11, 0.92, 0), "leg", leg); e.leg_r = _part(e.g, Vector3(0.11, 0.92, 0), "leg", leg)
	var K := e.K; var up := [[0.44, 0.62, 0.26, 0, 0.36, 0, body], [0.22, 0.25, 0.24, 0, 0.8, 0.01, skin]]
	if not zombie: up.push_back([0.24, 0.08, 0.26, 0, 0.94, 0, pants])   # hair (a zombie has none: its eyes are added below)
	if K.get("vest", false): up.append_array([[0.42, 0.28, 0.07, 0, 0.42, 0.15, "5b4a2c"], [0.07, 0.22, 0.05, -0.13, 0.42, 0.2, "8a3a24"], [0.07, 0.22, 0.05, 0, 0.42, 0.2, "8a3a24"], [0.07, 0.22, 0.05, 0.13, 0.42, 0.2, "8a3a24"], [0.36, 0.02, 0.02, 0, 0.53, 0.21, "d8c040"]])
	if K.get("tank", false): up.append_array([[0.13, 0.46, 0.13, -0.09, 0.42, -0.21, "8a2a1e"], [0.13, 0.46, 0.13, 0.09, 0.42, -0.21, "8a2a1e"], [0.03, 0.3, 0.03, 0.2, 0.3, -0.12, "2a2a2a"]])
	if K.get("belt", false):
		for i in 4: up.push_back([0.07, 0.08, 0.07, -0.15 + i * 0.1, 0.06, 0.15, "3d4430"])
	if zombie: up.append_array([[0.035, 0.025, 0.01, -0.05, 0.82, 0.13, "fff0a0"], [0.035, 0.025, 0.01, 0.05, 0.82, 0.13, "fff0a0"]])   # pale eyes
	e.upper = _part(e.g, Vector3(0, 0.92, 0), "up" + body + skin + e.kit, up)
	var arm := [[0.12, 0.62, 0.13, 0, -0.29, 0, body], [0.1, 0.1, 0.1, 0, -0.62, 0, skin]]
	e.arm_l = _part(e.upper, Vector3(-0.29, 0.6, 0), "arm" + body + skin, arm)
	var gold: bool = K.get("gold", false)
	e.arm_r = _part(e.upper, Vector3(0.29, 0.6, 0), "armg" + body + skin + e.kit, arm + ([] if zombie or gold else K.gun))
	if gold:   # the gold desert eagle: gold-plated metal that gleams, not a yellow tint (the browser game's goldGunMat)
		var gm := MeshInstance3D.new(); gm.mesh = _box_mesh("goldgun", K.gun); gm.material_override = _gold_gun_mat(); e.arm_r.add_child(gm)
	if K.get("vest", false):
		var vl := MeshInstance3D.new(); var vb := BoxMesh.new(); vb.size = Vector3(0.05, 0.05, 0.03); vl.mesh = vb; vl.material_override = Gfx.unlit(World.lin("ff2a1a"), false); vl.position = Vector3(0.11, 1.45, 0.215); e.g.add_child(vl); e.vest_light = vl
	e.parts = [{"o": Vector3(0, 1.72, 0.01), "r": 0.15, "mult": 1.0, "weak": true, "bomb": false}, {"o": Vector3(0, 1.3, 0), "r": 0.3, "mult": 1.0, "weak": false, "bomb": false},
		{"o": Vector3(0, 0.95, 0), "r": 0.22, "mult": 0.9, "weak": false, "bomb": false}, {"o": Vector3(0, 0.48, 0), "r": 0.24, "mult": 0.7, "weak": false, "bomb": false}]
	# the bomb strapped to a bomber's chest: one bullet in it and it goes off
	if K.get("vest", false): e.parts.insert(1, BOMB.duplicate())
	add_bar(e, BAR_GREEN if zombie else BAR_RED)

## the health bars' colours (HpBar): red, a zombie's green, an animal's amber (and a zombie's while it lies counting down)
const BAR_RED := Color("ff5260"); const BAR_GREEN := Color("9be88f"); const BAR_AMBER := Color("f2a33a")

## a health bar for it (HpBar), coloured `c`: hidden till it is hurt, then over its head, turned to face you
func add_bar(e: Foe, c: Color, parent: Node = null) -> void:
	e.bar = HpBar.new(c); (parent if parent != null else self).add_child(e.bar)

## the browser game's goldGunMat: e2b23c, roughness 0.22, metalness 0.9, a warm glow of 4a3300 at 0.55
var _gold_mat: StandardMaterial3D
func _gold_gun_mat() -> StandardMaterial3D:
	if _gold_mat == null:
		_gold_mat = Gfx.std(World.lin("e2b23c"), 0.22, 0.9); _gold_mat.emission_enabled = true; _gold_mat.emission = World.lin("4a3300"); _gold_mat.emission_energy_multiplier = 0.55
	return _gold_mat

func spawn(type: String, x: float, z: float, opts := {}) -> Foe:
	var beast: bool = Animals.ANIMALS.has(type)
	var bot: bool = Robots.ROBOTS.has(type); var tk: bool = ToyFoes.TOYS.has(type); var fk: bool = Folk.KINDS.has(type); var pk: bool = Skirmish.KINDS.has(type)
	var e := Foe.new(); e.type = type; e.opts = opts; e.T = Animals.ANIMALS[type] if beast else (Robots.ROBOTS[type] if bot else (ToyFoes.TOYS[type] if tk else (Folk.KINDS[type] if fk else (Skirmish.KINDS[type] if pk else ETYPES[type])))); e.kit = opts.get("kit", "pistol"); e.K = KITS.get(e.kit, KITS.pistol)
	if beast: animals.build(e, type, opts)
	elif bot: robots.build(e, type)
	elif tk: toys.build(e, type, opts)
	elif fk: folk.build(e, type, opts)
	elif pk: skirmish.build(e, type, opts)
	elif type == "giant": e.big = Colossus.new(); colossus = e.big; colossus.build(self, e)
	else: e.look = "" if type == "zombie" else str(opts.get("look", "saber" if e.K.get("blade", false) else "")); e.troop = opts.get("troop", ""); _build(e)   # (a light-saber is his alone)
	e.g.tree_exiting.connect(e.gone)
	if opts.get("helmet", false):   # a full-face motorcycle helmet: the first shot to the head knocks it off
		e.helmet = true
		if e.el != null: e.helmet_node = e.el.hat_on(WieldArt.mesh("helmet"), WieldArt.hat_mat())   # (on a sculpted head: ManRig)
		else: e.helmet_node = _helmet(); e.upper.add_child(e.helmet_node)
	if not tk:   # as the browser game builds them: the baked mesh for far away (helmet and all), the moon's shadow as its build sets it
		if not e.no_far: bake_far(e)
		cast_shadow(e, not phone); e.bar.set_meta("shadow", false)
	var sc: float = opts.get("scale", 1.0)
	# a person's outline from above, in his own frame (x right, z forward): arms out at the front
	e.foot = {"x0": -0.4 * sc, "x1": 0.4 * sc, "z0": -0.18 * sc, "z1": 0.52 * sc}
	e.foot_r = Vector2(0.4 * sc, 0.52 * sc).length()
	e.boss = opts.get("boss", false); e.mass = (1.3 if type == "zombie" else 1.0) * (2.0 if e.boss else 1.0) * (sc if sc > 1.05 else 1.0)
	if bot:
		var BF: Array = Robots.FEET[type]; e.foot = {"x0": BF[0] * sc, "x1": BF[1] * sc, "z0": BF[2] * sc, "z1": BF[3] * sc}
		e.foot_r = Vector2(maxf(-e.foot.x0, e.foot.x1), maxf(-e.foot.z0, e.foot.z1)).length(); e.mass = (2.0 if e.boss else 1.0) * (sc if sc > 1.05 else 1.0)
	if tk:
		var TF: Array = ToyFoes.FEET[type]; e.foot = {"x0": TF[0] * sc, "x1": TF[1] * sc, "z0": TF[2] * sc, "z1": TF[3] * sc}
		e.foot_r = Vector2(maxf(-e.foot.x0, e.foot.x1), maxf(-e.foot.z0, e.foot.z1)).length(); e.mass = 1.5 if type == "rc" else float(e.T.get("mass", 1.0))
	if beast:   # the outline measured from the browser game's model
		var F: Array = Animals.FEET[type]; e.foot = {"x0": F[0] * sc, "x1": F[1] * sc, "z0": F[2] * sc, "z1": F[3] * sc}
		e.foot_r = Vector2(maxf(-e.foot.x0, e.foot.x1), maxf(-e.foot.z0, e.foot.z1)).length()
		e.mass = 40.0 if (e.kong and e.boss) else Animals.MASS[type] * (2.0 if e.boss else 1.0) * (sc if sc > 1.05 else 1.0)
		e.sg_cd = randf_range(0.2, 1.0)
	e.name = opts.get("name", e.T.name); e.scale = sc; e.R = e.T.r * sc; e.H = e.T.h * sc
	e.hp = Animals.hp_of(type, opts.get("hp", e.T.hp)) if beast else roundf(opts.get("hp", e.T.hp)); e.max_hp = e.hp
	if crew != null: crew.tough(e)   # (협동: as many times the health as the owner says, by how many of us)
	e.diff = opts.get("diff", 0.0); e.dmg_mul = opts.get("dmgMul", 1.0)   # (an animal: two thirds, 1.43.3)
	e.speed = e.T.speed * randf_range(0.9, 1.1) * (0.9 if e.boss else 1.0)
	if type == "zombie": e.speed = BIG_ZOMBIE.walk if e.boss else randf_range(1.25, 2.0)
	e.pos = Vector3(x, opts.get("y", 0.0), z); e.yaw = opts.get("yaw", randf() * TAU)
	e.lod = randf() * 0.5; e.los_t = randf() * 0.3; e.fire_t = randf_range(0.8, 1.6); e.strafe = 1.0 if randf() < 0.5 else -1.0; e.strafe_t = randf_range(1, 2.5); e.walk = randf() * TAU
	if not bot and not tk and not beast and not fk and not pk: e.muzzle = Vector3(0.2, 1.42, e.K.end)   # robots, toys and stage 6's peoples carry their own
	if type != "zombie" and e.K.has("run"): e.speed = maxf(e.speed, e.K.run * 0.9)   # melee men close the distance quickly even before they see you
	e.g.position = e.pos; e.g.rotation = Vector3(0, e.yaw, 0); e.g.scale = Vector3.ONE * sc
	if type == "zombie": e.upper.rotation = Vector3(0.28, 0, 0)   # a zombie stoops from the start, asleep or not (as the browser game's spawn)
	if e.boss: e.bar.base = 1.6
	e.bar.boss = e.boss or bool(e.T.get("mid", false))   # (boss-class: a stage's boss, and the 4-2 queen, its middle boss)
	if beast: animals.init(e)
	list.push_back(e)
	if e.big != null: e.big.placed()
	if crew != null and crew.live: crew.born(e)
	return e

func part_centre(e: Foe, p: Dictionary) -> Vector3:
	var cy := cos(e.yaw); var sy := sin(e.yaw); var o: Vector3 = p.o
	return Vector3(e.pos.x + (o.x * cy + o.z * sy) * e.scale, e.pos.y + o.y * e.scale, e.pos.z + (-o.x * sy + o.z * cy) * e.scale)
## (1.90.0) a capsule part's other end ({"o", "o2", "r"}: a marionette's string, a jack-in-the-box's spring), as part_centre
func part_end(e: Foe, p: Dictionary) -> Vector3:
	var cy := cos(e.yaw); var sy := sin(e.yaw); var o: Vector3 = p.o2
	return Vector3(e.pos.x + (o.x * cy + o.z * sy) * e.scale, e.pos.y + o.y * e.scale, e.pos.z + (-o.x * sy + o.z * cy) * e.scale)

## (1.90.0, the owner's guide 6.1.2) where a ray (d a unit vector) first meets a capsule from a to b of radius r: -1 if it misses
static func ray_capsule(o: Vector3, d: Vector3, a: Vector3, b: Vector3, r: float) -> float:
	var ab := b - a; var w0 := o - a
	var bd := d.dot(ab); var cc := ab.dot(ab); var dd := d.dot(w0); var ee := ab.dot(w0)
	var den := cc - bd * bd
	var s := clampf((ee - bd * dd) / den, 0.0, 1.0) if den > 1e-8 else 0.0   # the closest point of the segment to the ray
	var oc := o - (a + ab * s)
	var bb := oc.dot(d); var disc := bb * bb - (oc.length_squared() - r * r)
	if disc < 0.0: return -1.0
	var t := -bb - sqrt(disc)
	return t if t >= 0.0 else -bb + sqrt(disc)

## the first enemy a ray meets before max_t: null, or {enemy, t, weak, mult, bomb, part}. A part may be a capsule (its "o2":
## 1.90.0) and may be off for now ("off": a closed jack-in-the-box's jester, a tumbler's base that does not show); the part
## met stays on the foe (hit_part) for damage() to read
func raycast(o: Vector3, d: Vector3, max_t: float):
	var best := max_t; var hit: Foe = null; var r_mult := 1.0; var r_weak := false; var r_bomb := false; var r_part := {}
	for e in list:
		if not e.alive or e.ridden: continue   # (your own mount: shots go past it, as the browser game's; its head was in the way of a shot 2.5-5 m ahead, 1.76.1, the bug notes' 3)
		if e.big != null:   # (stage 2-2's giant: the rods of his flesh, his heads, what is soft in him, 1.102.0)
			var m: Dictionary = e.big.ray(o, d, best)
			if not m.is_empty(): best = m.t; hit = e; r_mult = m.mult; r_weak = m.weak; r_bomb = false; r_part = m; e.head_x = m.head_x
			continue
		var reach: float = e.k.get("reach", 0.0) if e.toy else 0.0   # (a living-room toy whose parts reach far from it: a marionette's strings, a bubble it blew)
		var ex: float = e.pos.x - o.x; var ez: float = e.pos.z - o.z
		if ex * d.x + ez * d.z < -2.0 * e.scale - reach or (e.mob != null and absf(ex * d.z - ez * d.x) > 2.6): continue   # (stage 2-1's two hundred: not those far to the side of it, 1.102.0)
		for p in (e.down_parts if e.downed else e.parts):
			if p.get("off", false): continue
			var pr: float = p.r * e.scale; var t := 0.0
			if p.has("o2"):
				t = ray_capsule(o, d, part_centre(e, p), part_end(e, p), pr)
				if t < 0.0: continue
			else:
				var c := part_centre(e, p); var oc := o - c
				var b := oc.dot(d); var cc := oc.length_squared() - pr * pr; var disc := b * b - cc
				if disc < 0.0: continue
				t = -b - sqrt(disc)
				if t < 0.0: t = -b + sqrt(disc)
			if t > 0.0 and (t < best - 0.02 or (t < best + 0.02 and p.weak and hit == e and not r_weak)): best = t; hit = e; r_mult = p.mult; r_weak = p.weak; r_bomb = p.get("bomb", false); r_part = p
	if hit == null: return null
	hit.hit_part = r_part; hit.hit_at = Engine.get_process_frames()
	return {"enemy": hit, "t": best, "mult": r_mult, "weak": r_weak, "bomb": r_bomb, "part": r_part}

## how far along a ray the first living body is (max_t: none nearer): raycast's own answer, but nobody marked as hit by it, and
## those it goes by far to the side of, or finds behind one nearer, not looked at (3인칭, every frame: View3.look, 1.95.0)
func sight(o: Vector3, d: Vector3, max_t: float) -> float:
	var best := max_t; var dl := sqrt(d.x * d.x + d.z * d.z)
	for e in list:
		if not e.alive or e.ridden: continue
		if e.big != null:
			var m: Dictionary = e.big.ray(o, d, best)
			if not m.is_empty(): best = m.t
			continue
		var rc: float = float(e.k.get("reach", 0.0)) if e.toy else 0.0; var w: float = maxf(2.6 * e.scale, e.R + (3.0 if e.toy else 2.0)) + rc; var ex: float = e.pos.x - o.x; var ez: float = e.pos.z - o.z   # (w: farther out than any part of it, however it moves: the great mite's legs 5.9 m, a tumbler's swing 3.9)
		if ex * d.x + ez * d.z < -2.0 * e.scale - rc or absf(ex * d.z - ez * d.x) > w * dl or ex * ex + ez * ez > (best + w) * (best + w): continue
		for p in (e.down_parts if e.downed else e.parts):
			if p.get("off", false): continue
			var pr: float = p.r * e.scale; var t := 0.0
			if p.has("o2"): t = ray_capsule(o, d, part_centre(e, p), part_end(e, p), pr)
			else:
				var oc := o - part_centre(e, p); var b := oc.dot(d); var disc := b * b - oc.length_squared() + pr * pr
				if disc < 0.0: continue
				t = -b - sqrt(disc)
				if t < 0.0: t = -b + sqrt(disc)
			if t > 0.0 and t < best: best = t
	return best

## touch aim help: the direction to the body part closest to the line of fire (within max_ang), or null
func assist(o: Vector3, d: Vector3, max_ang: float, max_dist: float):
	var best_score := INF; var best = null
	for e in list:
		if not e.alive or not e.g.visible or e.ridden or (skip_calm and calm(e)): continue   # (never your own mount, 1.76.1)
		if e.mob != null and absf((e.pos.x - o.x) * d.z - (e.pos.z - o.z) * d.x) > 2.6 + (absf(e.pos.x - o.x) + absf(e.pos.z - o.z)) * max_ang * 1.2: continue   # (two hundred of them: only those near the line, 1.102.0)
		var md := max_dist * (0.5 if (e.toy and toys.camo(e)) else 1.0)   # a plastic soldier gone still: aim help reaches half as far
		for p in (e.down_parts if e.downed else e.parts):
			if p.get("off", false): continue   # (1.90.0: a part that is not there now: a jester shut in its box, a frog's throat at rest)
			var v := part_centre(e, p) - o; var dist := v.length()
			if dist < 0.5 or dist > md: continue
			var c := v.dot(d) / dist
			if c < 0.9: continue
			var score := (acos(minf(1.0, c)) if max_ang > 0.01 else atan2(v.cross(d).length(), v.dot(d))) - atan(p.r * e.scale / dist)   # (a hair's breadth, through the elf's scope: an arc cosine is too coarse for it)
			if score > max_ang or score >= best_score: continue
			if score <= 0.0: return null
			if Phys.line_of_sight(o, o + v) and not Throws.smoked(o, o + v): best_score = score; best = v / dist   # (nor through a chalk cloud)
	return best

## wake an enemy up: it starts hunting you
func alarm(e: Foe) -> void:
	if e.para: skirmish.alarm(e); return
	if e.alert or not e.alive or e.downed or e.sealed: return
	e.alert = true; e.state = "move"
	if crew != null: crew.woke(e)
	if e.type == "zombie":
		if e.dist < 30.0:
			Snd.play("moan", 1.0, e.pos)
			if e.zb != null: e.zb.say(1.5)   # (its jaw works as it moans)
	else: e.react = maxf(e.react, randf_range(0.4, 0.8))

const ZOMBIE_EAR := 1.5   # zombies hear gunfire and blasts half as far again as anyone (the owner's rule)
## gunfire carries: everyone within earshot comes for you
func noise(at: Vector3, r: float) -> void:
	if crew != null and crew.own != null and crew.tells(): crew.own.noise(at, r)   # (협동: heard on every copy)
	if skirmish != null: skirmish.noise(at, r); return
	for e in list:
		if not e.alive: continue
		var d := Vector2(e.pos.x - at.x, e.pos.z - at.z).length()
		if d > r * (ZOMBIE_EAR if e.type == "zombie" else 1.0): continue
		if e.animal: animals.hear(e, d)
		else: alarm(e)
	if unseen(): wind.heard(at)   # (a blast: a shot of yours makes no sound then, Guns)

## (1.107.0, the owner's, C-ㄷ-6: "자신의 반경 10M내에서 생명력 흡수함. 자신과 근접한 적에게는 100퍼센트. 10미터에서는 10퍼센트. … 상대가
## 받은데미지(자신이 가한데미지 아님. 드론체력이 100이면 생명력흡수 100%일때 로켓런처 쏴도 최대한 체력100만 흡수함.)") 피의 갈증, what stage 6
## finished as the orc leaves the 주인공 (Law.REWARD): of the health e has just lost to you (`took`: never more than it had) as much
## comes to you as he stood near (Law.steal: how far apart your bodies are, _gap). What you do yourself: your guns, your blade, your
## blasts and your fires, not what your turret or 응애 does. None in 2 and 2-1, where you have no health (2-2 has it), none in stage 6's battles
var drained := 0.0          # (for the checks and the bots: how much of it there has been)
var on_drain := Callable()  # (how much, from where): seen and heard (Main)
func drain(e: Foe, took: float) -> void:
	var you := body()
	if took <= 0.0 or you.no_hp or you.realm or you.hp <= 0.0 or you.out or not Law.steals(): return
	var got := minf(took * Law.steal(_gap(e, you)), you.max_hp - you.hp)
	if got <= 0.0: return
	you.hp += got; drained += got
	if on_drain.is_valid(): on_drain.call(got, e.big.near(you.pos + Vector3(0.0, 1.0, 0.0))[1] if e.big != null else Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.6), e.pos.z))
## from body to body (m), beside you or over or under you: 0 as they touch (what flies is where its middle is; 2-2's giant is all of his limbs)
static func _gap(e: Foe, you: Player) -> float:
	if e.big != null: return maxf(0.0, minf(float(e.big.near(you.pos + Vector3(0.0, 0.4, 0.0))[0]), float(e.big.near(you.pos + Vector3(0.0, Player.HEIGHT - 0.3, 0.0))[0])) - Player.R)
	var low := e.pos.y - (e.H * 0.5 if e.fly else 0.0)
	return Vector2(maxf(0.0, Vector2(e.pos.x - you.pos.x, e.pos.z - you.pos.z).length() - e.R - Player.R), maxf(0.0, maxf(low - you.pos.y - Player.HEIGHT, you.pos.y - low - e.H))).length()

## so much of the giant's health gone by your hand: to you (피의 갈증), and into your turret's gauge (as what you do to any other of them
## does; till 1.107.0 none of it did). What it took and not what was shot: what a burst head costs him is in it, half of it while he gets
## up is not, nor more than he had left
func _yours(e: Foe, took: float) -> void:
	if took <= 0.0: return
	drain(e, took)
	if turret != null: turret.dealt(took)

var sure := false   # (a round of 2-N's heavy guns: a zombie it fells does not get up again, 1.107.0)
func damage(e: Foe, dmg: float, _at: Vector3, dir: Vector3, weak: bool, quiet := false) -> bool:
	return _damage(e, dmg, _at, dir, weak, quiet) if crew == null or crew.applying else crew.hit(e, dmg, _at, dir, weak, quiet)   # (협동: and told)
func _damage(e: Foe, dmg: float, _at: Vector3, dir: Vector3, weak: bool, quiet: bool) -> bool:
	if not e.alive: return false
	if e.big != null:   # (stage 2-2's giant, 1.102.0; what he lost by it is yours as any other's, 1.107.0: a blast's is counted in _splash, with the heads it burst)
		var all: float = maxf(0.0, e.hp); var fell: bool = e.big.hurt(dmg, _at, dir, weak, quiet)
		if yours and not e.big._in_blast:
			_yours(e, all - maxf(0.0, e.hp))
			if unseen(): wind.felt(e)
		return fell
	if e.glassed and e.caged: Snd.play("metal", 1.0, _at); return false   # behind bulletproof glass nothing hurts it
	if e.boss_guard:   # 응애: its own rules for what gets through (Mite.guard)
		dmg = robots.guard(e, dmg)
		if dmg <= 0.0: Snd.play("metal", 1.0, _at); _fx_sparks(_at, 6, [0.6, 0.85, 1.0], 3.0); alarm(e); return false
	if weak and e.helmet: _knock_helmet(e, dir); return false   # a helmet takes the first shot to the head and flies off
	# a zombie lying on the ground: one more hit and the body is gone for good
	if e.downed and weak and e.zb != null:   # (1.102.0: to the head, and that bursts, the body left lying there)
		e.zb.hit(_at, dir, weak, dmg, fx); _behead(e, dir); return true
	if e.downed:
		if fx: fx.puff(_at, 6, 0.9 if e.zb == null else 0.32, 0.6); fx.sparks(_at, 10, [0.55, 0.85, 0.4] if e.zb == null else [0.85, 0.3, 0.12], 3.0)   # (1.84.0: a dark spray, red sparks)
		if e.zb != null: e.zb.burst(_at, dir, fx)   # (and it bursts: blood, bits of it and its rags)
		Snd.play("squelch", 1.0, e.pos); e.vanish = e.mob == null; kill(e, weak, dir); return true   # (one of the horde's stays, and they heap up: 1.102.0)
	var had: float = e.hp
	if e.toy and LivingFoes.owns(e.type):   # (1.90.0) the living room's toys: where it struck and when (LivingFoes.took: a cut string, a parry, a shell)
		dmg = LivingFoes.took(self, e, dmg, _at, dir, weak, e.hit_part if e.hit_at == Engine.get_process_frames() else {}); e.hit_part = {}
		if dmg < 0.0: return false   # (taken up whole, its own sound and sparks made: a sabre's parry, a string cut)
		if not e.alive:
			if yours: drain(e, had)   # (its last string cut: all the health it had)
			return true
	elif e.toy and KitchenFoes.owns(e.type):   # (1.101.0) the kitchen's toys: what struck it decides (KitchenFoes.took: a pan, a jelly bear's belly, fire, water)
		dmg = KitchenFoes.took(self, e, dmg, _at, dir, weak, e.hit_part if e.hit_at == Engine.get_process_frames() else {}); e.hit_part = {}
		if dmg < 0.0: return false
		if not e.alive:
			if yours: drain(e, had)
			return true
	if yours: drain(e, minf(dmg, e.hp))   # (what you take from them comes to you: 피의 갈증; a splash's and a fire's: _splash, _burns)
	e.hp -= dmg
	if quiet:   # bleeding: no flinch, no shove
		if e.hp <= 0.0 and (crew == null or not crew.lives): kill(e, false, dir); return true
		return false
	if yours:
		HpBar.mark(e.bar, e.max_hp); struck = e
		if turret != null: turret.dealt(minf(dmg, e.hp + dmg))   # (what you do to them fills your turret's gauge)
		if unseen(): wind.felt(e)
	e.flinch = 1.0
	if e.robot: Snd.play("metal", 1.0, _at)   # (as the browser game's damage: a robot rings of metal when it is hit)
	if not e.robot and not e.toy: e.flash_t = 0.08   # (a beast shows it only while you ride it, as there)
	var red := Blood.of(e)   # (1.99.0) an animal bleeds: no pale sparks and dust off it, but blood (Blood.hit)
	if fx:
		fx.sparks(_at, 8 if weak else 4, ([1.0, 0.68, 0.28] if e.zb != null else [0.6, 0.8, 0.45]) if e.type == "zombie" else ([1.0, 0.85, 0.45] if e.robot else [0.9, 0.8, 0.7]), 4.0 if e.robot else 2.5, not red)   # (1.84.0: a zombie's are the hit's orange star, as the owner's pictures)
		fx.puff(_at, 1, 0.25 if e.type == "zombie" else 0.4, 0.25, not red)
	if e.zb != null: e.zb.hit(_at, dir, weak, dmg, fx)   # (where it went in: the wound, its twitch, the blood, a grunt)
	var on := _at
	if e.art != null: on = e.art.hit(_at, dir, weak, dmg, fx)   # (a rhino or a zebra starts, 1.98.0; and where on its hide it was)
	if red and fx: fx.blood_ready(self).hit(e, on, dir, weak, dmg)
	if e.el != null: e.el.hit(_at, dir, weak, dmg, fx)   # (and so does the old man)
	var shove := 0.18 if e.type == "soldier" else 0.9   # one piece of plastic: blasts barely move it
	if e.toy and e.mass > 1.0: shove /= e.mass   # (1.90.0: the living room's heavy toys, its tumbler 4, its nutcrackers 2, the matryoshka 20)
	if not e.boss and not e.ridden: e.vel.x += dir.x * shove; e.vel.z += dir.z * shove
	if e.toy: toys.brk.struck(e, _at, dir, weak, dmg)   # (stage 5: what the hit leaves on the toy)
	if e.toy and e.hp > 0.0: toys.on_hurt(e)
	if e.folk and e.hp > 0.0: folk.on_hurt(e, dir)
	if e.para and e.hp > 0.0: skirmish.hurt(e, dir)
	if e.animal: animals.provoke(e)
	elif e.type == "zombie": alarm(e)
	else:
		alarm(e); e.los = true; e.react = minf(e.react, 0.3)
		for o in list:
			if Vector2(o.pos.x - e.pos.x, o.pos.z - e.pos.z).length() < float(NOTICE.hit): alarm(o)
	if e.hp <= 0.0:
		if weak and e.zb != null: _behead(e, dir); return true
		if e.type == "zombie" and not sure and not (horde != null and e.revived) and not (e.herd != null and e.herd.held()): _down(e, dir); return false   # (stage 2-1's get up again but once; one in the giant's hand does not: 1.102.0)
		if crew == null or not crew.lives: kill(e, weak, dir); return true
	if e.mob != null: horde.on_hit(e, dmg, dir)
	return false

## (1.102.0, the owner's: "좀비를 헤드샷해서 죽이면 머리가 터지는 연출을 추가해") a shot to the head that takes the last of a zombie's
## health: its head bursts (ZombieArt.Rig.pop, HeadPop) and it is dead at once, for good: with no head it does not get up
## again after 3 seconds, as one shot in the body does (_down). The body stands a moment, blood pumping out of its neck, and
## drops; one already lying on the ground stays as it lies
func _behead(e: Foe, dir: Vector3) -> void:
	var lies := -1.0; var way := e.fall_dir
	if e.downed:   # (how far down it is, as the dead fall: update_dying)
		var t := e.down_t; lies = 0.5 * (minf(1.0, t / 0.45) if t < REVIVE else 1.0 - clampf((t - REVIVE) / 0.7, 0.0, 1.0))
	e.beheaded = true; kill(e, true, dir)
	if lies >= 0.0: e.dead_t = lies; e.fall_dir = way
	else: e.stand = e.zb.rng.randf_range(0.2, 0.42); e.dead_t = -e.stand
	e.zb.pop(dir, fx, _cam_xf().origin)

## zombies do not stay dead: they drop, and unless shot again within 3 seconds they get back up at full health
func _down(e: Foe, dir) -> void:
	e.downed = true; e.down_t = 0.0; e.hp = 0.0; e.state = "down"; e.vel = Vector3.ZERO; e.flinch = 0.0; e.rising = false; downs.push_back(e)
	e.down_n += 1   # (each time it drops: its blood is a new pool each time, ZombieArt)
	e.fall_dir = 1.0
	if dir != null: e.fall_dir = 1.0 if sin(e.yaw) * dir.x + cos(e.yaw) * dir.z > 0.0 else -1.0
	e.down_parts = lying(e)
	e.bar.set_color(BAR_AMBER); e.bar.reset(); HpBar.forget(e.bar)
	Snd.play("thud", 1.0, e.pos); Snd.play("moan", 1.0, e.pos)
	if e.zb != null: e.zb.say(1.2)
	if e.mob != null: horde.on_down(e, dir)
	if e.herd != null: e.herd.of.felled(e.herd)
	if not down_hint and say.is_valid(): down_hint = true; say.call("쓰러진 좀비는 3초 뒤 다시 일어납니다 · 그 안에 한 번 더 쏘거나, 머리를 맞혀 잡으면 끝")

## where the body is once it lies flat, for bullets: along the fall direction, just off the ground
func lying(e: Foe) -> Array:
	return e.parts.map(func(p): return {"o": Vector3(p.o.x, maxf(0.16, p.o.y * 0.12 + 0.08), e.fall_dir * p.o.y * 0.99), "r": p.r * 1.05, "mult": 1.0, "weak": p.weak, "bomb": false})

func _update_downed(e: Foe, dt: float) -> void:
	e.down_t += dt; var t := e.down_t
	if t < REVIVE:
		var k := minf(1.0, t / 0.45); var ease := k * k * (3.0 - 2.0 * k)
		e.g.rotation = Vector3(e.fall_dir * ease * 1.45, e.yaw, sin(t * 38.0) * 0.06 if t > REVIVE - 1.0 else 0.0)   # twitches before it rises
		e.leg_l.rotation.x = 0.0; e.leg_r.rotation.x = 0.0; e.upper.rotation.x = 0.0
	elif t < REVIVE + 0.7:
		if not e.rising: e.rising = true; Snd.play("revive", 1.0, e.pos)
		var k2 := (t - REVIVE) / 0.7; var ease2 := k2 * k2 * (3.0 - 2.0 * k2)
		e.g.rotation = Vector3(e.fall_dir * (1.0 - ease2) * 1.45, e.yaw, 0)
	else:
		stand_up(e)
		if e.boss and banner.is_valid(): banner.call(e.name + " 부활", "쓰러지면 3초 안에 한 번 더 쏘세요", 2.2)
		return
	# the bar above the body counts down to the moment it gets back up
	e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + 0.7 * e.scale, e.pos.z)
	e.bar.reset(1.0 - t / REVIVE)   # (a countdown, not a wound: nothing left pale)

func stand_up(e: Foe) -> void:
	e.downed = false; e.rising = false; e.hp = e.max_hp; e.dash_used = false; e.revived = true   # too late for the bonus
	e.state = "move"; e.alert = true; e.charge_cd = BIG_ZOMBIE.up
	e.g.rotation = Vector3(0, e.yaw, 0); e.bar.set_color(BAR_GREEN); e.bar.reset(); e.bar.visible = false

## stage 2's boss (its page in the enemy book reads these, BossPages; 1.111.0, C-ㅂ-16): how fast it walks; from this much of its health
## down it rages: so many times faster, its first charge so soon after and then every so often, from so far off; how long it rears up
## before one, how fast it comes and for how long; how long after getting up again till the next
const BIG_ZOMBIE := {"walk": 1.7, "rage": 0.5, "fast": 1.9, "first": 1.6, "every": [5.0, 8.0], "from": [3.5, 26.0], "rear": 0.65, "charge": 13.0, "t": 1.4, "up": 3.0}
const BITE := {"lunge": 0.35, "every": 1.4}   # any zombie's bite: how long it reaches for you first, how often
## zombie skills. ordinary zombies dash once when down to 30% health, and that dash poisons;
## the boss enrages at half health (red, much faster) and every few seconds rears up and charges, which stuns you
func _zombie_skill(e: Foe, dt: float, dist: float, to: Vector2) -> bool:
	if e.boss and not e.rage and e.hp <= e.max_hp * float(BIG_ZOMBIE.rage):
		e.rage = true; e.speed *= float(BIG_ZOMBIE.fast); e.charge_cd = BIG_ZOMBIE.first
		if e.zb != null: e.zb.enrage()   # (its own shader turns it red, the glow pulsing on top: ZombieArt)
		else:
			var rm: StandardMaterial3D = _mat.duplicate(); rm.albedo_color = World.lin(Color(1, 0.4, 0.36))   # it turns red (the glow pulses on top)
			for n in body_of(e):
				if is_instance_valid(n): (n as MeshInstance3D).material_override = rm
		Snd.play("rage", 1.0, e.pos); player.shake = maxf(player.shake, 0.25)
		if banner.is_valid(): banner.call(e.name + " 폭주", "빨라지고 가끔 돌진합니다 · 맞으면 2초 기절", 2.4)
	if not e.boss and not e.dash_used and e.hp > 0.0 and e.hp <= e.max_hp * 0.3 and e.state != "lunge":
		e.dash_used = true; e.state = "dash"; e.state_t = 1.1; e.hit_done = false
		e.cx = to.x / dist; e.cz = to.y / dist; e.yaw = atan2(e.cx, e.cz)
		Snd.play("scream", 1.0, e.pos)
	if e.boss and e.rage and e.state == "move":
		e.charge_cd -= dt
		if e.charge_cd <= 0.0 and dist > float(BIG_ZOMBIE.from[0]) and dist < float(BIG_ZOMBIE.from[1]) and e.los: e.state = "windup"; e.state_t = BIG_ZOMBIE.rear; Snd.play("rage", 1.0, e.pos)
	if e.state == "windup":
		e.state_t -= dt; _turn_toward(e, atan2(to.x, to.y), 7.0, dt)
		e.upper.rotation.x = -0.32; e.arm_l.rotation.x = -2.6; e.arm_r.rotation.x = -2.6; e.leg_l.rotation.x = 0.35; e.leg_r.rotation.x = -0.35
		if e.state_t <= 0.0: e.state = "charge"; e.state_t = BIG_ZOMBIE.t; e.hit_done = false; e.cx = sin(e.yaw); e.cz = cos(e.yaw)
		return true
	if e.state == "dash" or e.state == "charge":
		var charge := e.state == "charge"; var sp: float = BIG_ZOMBIE.charge if charge else 8.5
		e.state_t -= dt
		var blocked := _ground_move(e, e.cx * sp, e.cz * sp, dt)
		_animate(e, sp, dt, false)
		e.arm_l.rotation.x = -1.6; e.arm_r.rotation.x = -1.65; e.upper.rotation.x = 0.5
		if not e.hit_done and dist < stop_dist(e) + 0.55 and absf(player.pos.y - e.pos.y) < 1.6 * e.scale:
			e.hit_done = true
			if charge:
				if on_stun.is_valid(): on_stun.call(e)
			elif on_poison.is_valid(): on_poison.call(e)
		if charge and fx and randf() < dt * 18.0: fx.puff(Vector3(e.pos.x, 0.25, e.pos.z), 1, 0.55, 0.35)
		if e.state_t <= 0.0 or blocked or e.hit_done: e.state = "move"; e.charge_cd = randf_range(BIG_ZOMBIE.every[0], BIG_ZOMBIE.every[1])
		return true
	return false

## a zombie that is after you: shamble straight for the player once close, otherwise follow the flow field; claw and bite at arm's length
func _zombie(e: Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var mvx: float; var mvz: float
	var fa := Vector2(e.pos.x, e.pos.z) if horde == null else Rampart.flow_at(e.pos); var fd := Phys.flow_dir(fa.x, fa.y); var near := dist < 9.0
	# (at the wall of 2-1 and 2-N, up on its step or down in its yard: straight for you only where it can (Rampart.straight), and by the grid's way for a while when something stands in its own, a gun or a crate, 1.107.0)
	if horde != null: e.way_t = maxf(0.0, e.way_t - dt); near = near and ((e.way_t <= 0.0 and Rampart.straight(e.pos, player.pos)) or fd == Vector2.ZERO)
	if near and e.los: mvx = to.x / dist; mvz = to.y / dist
	elif fd != Vector2.ZERO: mvx = fd.x; mvz = fd.y
	else: mvx = to.x / dist; mvz = to.y / dist
	var sp := e.speed; e.attack_cd -= dt; var sd := stop_dist(e); var level := absf(player.pos.y - e.pos.y) < 1.6 * e.scale
	if e.state == "lunge":
		e.state_t -= dt; sp *= 0.2
		if e.state_t <= 0.0:
			e.state = "move"
			if dist < maxf(1.75, sd + 0.6) and level and on_bite.is_valid(): on_bite.call(e)
	elif dist < maxf(1.35, sd + 0.25) and e.attack_cd <= 0.0 and level: e.state = "lunge"; e.state_t = BITE.lunge; e.attack_cd = BITE.every
	if dist < sd + 0.05 and e.state != "lunge": sp = 0.0   # pressed against you: stop pushing, just claw
	mvx *= sp; mvz *= sp
	_turn_toward(e, face_yaw if near or dist < 2.0 else atan2(mvx, mvz), 3.5, dt)
	e.vel *= exp(-dt * 5.0)
	if horde != null and e.side_t > 0.0: e.side_t -= dt; var q := mvx; mvx = -mvz * e.strafe; mvz = q * e.strafe
	var was := e.pos; _ground_move(e, mvx + e.vel.x, mvz + e.vel.z, dt)
	if horde != null and sp > 0.0 and Vector2(e.pos.x - was.x, e.pos.z - was.z).length() < sp * dt * 0.4:   # (stopped by something: by the grid's way from here; and on that already, caught on a corner: a step to one side)
		if near: e.way_t = horde.R.randf_range(1.2, 3.6)
		elif e.side_t <= 0.0: e.side_t = 0.4; e.strafe = 1.0 if horde.R.randf() < 0.5 else -1.0
	_animate(e, sp, dt, false)
	if e.state == "lunge": e.arm_l.rotation.x = -1.75; e.arm_r.rotation.x = -1.8; e.upper.rotation.x = 0.45
	e.moan_t -= dt
	if e.moan_t <= 0.0:
		e.moan_t = randf_range(3, 8)
		if dist < 28.0:
			Snd.play("moan", 1.0, e.pos)
			if e.zb != null: e.zb.say(1.5)

func kill(e: Foe, weak: bool, dir) -> void:
	if crew != null: crew.slain(e, weak, dir)
	var seen: bool = e.g.visible
	e.alive = false; e.dead_t = 0.0; e.bar.visible = false; e.g.visible = true
	_drop_laser(e)
	if e.K.get("vest", false):   # the vest goes off (at once if the bomb itself was hit, or he set it off)
		var now := e.self_det or e.vest_shot; proj.bomb(e.pos, 0.02 if now else 0.3)
		if now: e.vanish = true
	e.fall_dir = 1.0 if e.type == "zombie" else -1.0; e.downed = false
	if e.type == "rc": toys.rc_burst(e)   # its battery bursts in sparks
	if e.toy: toys.brk.fell(e, weak, dir, seen)   # (stage 5: each kind of toy falls its own way)
	if e.folk: folk.fell(e)   # (6-B: a demon goes up in embers and ash)
	if e.para: skirmish.fell(e)
	if fx and fx.blood != null and Blood.of(e): fx.blood.fell(e)   # (1.99.0: a pool under it)
	if e.type == "mine": robots.mine_blast(e.pos, 0.0 if e.self_det else 0.06)   # a spider mine goes off
	var poof: bool = e.k.get("poof", false)   # (응애 finished: gone in a puff of sparkles, Mite)
	var own: bool = (e.art is DroneArt.Rig or e.art is QueenArt.Rig or e.art is PatrolArt.Rig) and not poof and e.art.die(weak, dir)   # (stage 4's drone goes down its own way, 1.100.0: DroneArt.Rig.die, fall; and its queen bee hers, 1.102.0: QueenArt.Rig's; and the fighting patrol robot, 1.107.0: PatrolArt.Rig's)
	if e.robot and not own:
		e.vanish = true
		if fx and not poof: var cc := Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.5), e.pos.z); fx.explode(cc, e.boss, [0.6, 0.85, 1.0]); fx.chunks(cc, 18 if e.boss else 8, 0.16 * e.scale, "metal")
		if not poof: Snd.play("boom" if e.boss else "boom_small", 1.0, Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.5), e.pos.z))
	if dir != null: e.fall_dir = 1.0 if sin(e.yaw) * dir.x + cos(e.yaw) * dir.z > 0.0 else -1.0
	list.erase(e); dying.push_back(e)
	if e.mob != null: horde.on_kill(e, dir)
	if e.herd != null: e.herd.of.lost(e.herd, dir)
	if own:
		if Snd.volume > 0.0: randi()   # (its thud's take, drawn all the same: the numbers after it as they were)
	elif not poof:
		if not e.beheaded: Snd.play("thud", 1.0, e.pos)   # (a headless one's as it lands: update_dying)
		if e.boss: Snd.play("boom_small", 1.0, e.pos)
	if on_kill.is_valid(): on_kill.call(e, weak)

## gone without a kill: the boss's leftover mines and drones when it dies
func vanish(e: Foe) -> void:
	if not e.alive: return
	e.alive = false; e.vanish = true; e.dead_t = 0.0; e.bar.visible = false; list.erase(e); dying.push_back(e)
	_drop_laser(e)
	if fx: fx.puff(e.pos, 3, 0.3, 0.4)

## a sniper's laser goes with him (it hangs under this node, not his body: freed with the body later, a red line lit as he fell
## stayed in the air, and one that went without a kill was never freed at all)
func _drop_laser(e: Foe) -> void:
	if e.laser != null and is_instance_valid(e.laser): e.laser.queue_free()
	e.laser = null

## the meshes of an enemy's body (not the gun, a blade, the vest's light or a helmet), found once and kept
func body_of(e: Foe) -> Array:
	if not e.body_known:
		e.body_known = true; e.body_meshes.clear()
		for n in e.g.find_children("*", "MeshInstance3D", true, false):
			if n.has_meta("body"): e.body_meshes.push_back(n)
	return e.body_meshes

func _fx_sparks(p: Vector3, n: int, col: Array, speed: float) -> void:
	if fx: fx.sparks(p, n, col, speed)

## the glow over a hit enemy's body: drawn on top of its meshes (an overlay), not on the shared material
var _flash_mat: Material; var _rage_mat: Material   # (as Forward+ draws them: Gfx.see_through)
func _glow_mats() -> void:
	if _flash_mat != null: return
	# the browser game's emissive on the body's material: 0.6, 0.35, 0.2 for a hit; the raging boss's pulsing red
	var fm := Gfx.unlit(World.lin(Color(0.6, 0.35, 0.2)), false); fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; _flash_mat = Gfx.see_through(fm)
	var rm := Gfx.unlit(World.lin(Color(0.3, 0.02, 0.01)), false); rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; _rage_mat = Gfx.see_through(rm)
func _glow(e: Foe, kind: String) -> void:
	if e.glow == kind: return
	e.glow = kind
	if e.big != null: return   # (his own shader's: ColossusArt.Body.flash)
	if e.zb != null: e.zb.glow(kind); return   # (stage 2's zombie: the glow is its own shader's)
	if e.art != null: e.art.glow(kind); return   # (and the rhino's, 1.98.0)
	if e.el != null: e.el.glow(kind); return   # (and the old man's)
	_glow_mats()
	var mat: Material = _flash_mat if kind == "flash" else (_rage_mat if kind == "rage" else null)
	for n in body_of(e):   # the body only: not the gun, a blade, the vest's light or a helmet
		if is_instance_valid(n): (n as MeshInstance3D).material_overlay = mat

## bodies do not stand inside each other: each pair in the browser game's order, but only those whose squares touch and with
## someone awake in them (it passes over a pair more than 5 m apart either way, or with nobody awake), not all five thousand.
## The squares are 5 m (10 until 1.104: a quarter of the pairs to look at now), or 2.6 m wider than the two widest here reach.
## Where they stand is kept beside the list while the pairs are gone through, so a pair too far apart, as nearly all are,
## costs a subtraction or two. Whoever is shoved so far that it could meet someone outside its squares (out of a box it was
## put in, say) has the pairs still to come gathered again, so the outcome is the browser game's whatever happens (1.105.0)
## Before the wall of 2-1 and 2-N, where a hundred can press round you at once, the squares are of 2.4 m: a fifth of the pairs
func _separate() -> void:
	var count := list.size(); var sq_key := PackedInt32Array(); sq_key.resize(count)
	var xs := PackedFloat64Array(); xs.resize(count); var zs := PackedFloat64Array(); zs.resize(count); var rs := PackedFloat64Array(); rs.resize(count)
	var wide := 0.0; var up := PackedByteArray(); up.resize(count)
	for i in count:
		var a := list[i]
		if a.downed or a.fly or a.giant or a.mob != null or (a.herd != null and a.herd.held()): sq_key[i] = -1; continue
		var p := a.pos; xs[i] = p.x; zs[i] = p.z; rs[i] = a.R; up[i] = 1 if a.awake and (crew == null or not crew.others(a)) else 0   # (협동: a friend's own are his copy's to part)
		if a.R > wide: wide = a.R
	var side := maxf(5.0, 2.0 * wide + 2.7) if horde == null else maxf(2.4, 2.0 * wide + 1.1); var per := 1.0 / side; var free := (side - 2.0 * wide - 0.1) * 0.5
	var done := -1; var again := 0
	while again >= 0:
		if again > 3: side = 1e6; per = 1e-6; free = INF   # (thrown about over and over: all of them in one square, and through to the end)
		var turn := again; again = -1
		var squares := {}; var x0 := xs.duplicate(); var z0 := zs.duplicate()   # (as they stood when the pairs were gathered)
		for i in count:
			if sq_key[i] < 0: continue
			var k := (floori(xs[i] * per) + 512) * 1024 + floori(zs[i] * per) + 512; sq_key[i] = k
			if squares.has(k): squares[k].push_back(i)   # (no "as" here: that would add to a copy)
			else: squares[k] = PackedInt32Array([i])
		# a pair counts only with someone awake in it: gather them round the awake, then go through them in the old order
		var pairs := PackedInt32Array()
		for i in count:
			var ka := sq_key[i]
			if ka < 0 or up[i] == 0: continue
			for dk: int in NEAR9:
				var cell = squares.get(ka + dk)
				if cell == null: continue
				for j: int in cell:
					if j > i: pairs.push_back(i * count + j)
					elif j < i and up[j] == 0: pairs.push_back(j * count + i)   # (two awake: the first one's turn adds it)
		if pairs.is_empty(): return
		pairs.sort()
		var i := -1; var row := -1; var next := 0; var x := 0.0; var z := 0.0; var r := 0.0   # (the first of the pairs in hand, till its pairs are over)
		for pk in pairs:
			if pk <= done: continue
			if pk >= next: i = pk / count; row = i * count; next = row + count; x = xs[i]; z = zs[i]; r = rs[i] + 0.1
			var j := pk - row; var dx := xs[j] - x; var m := r + rs[j] + 1e-6
			if dx > m or dx < -m: continue
			var dz := zs[j] - z
			if dz > m or dz < -m: continue
			var a := list[i]; var b := list[j]; var d := sqrt(dx * dx + dz * dz); m = a.R + b.R + 0.1
			if d < m and d > 0.001 and absf(dx) <= 5.0 and absf(dz) <= 5.0:
				var push := (m - d) * 0.5
				_shove(a, -dx / d * push, -dz / d * push); _shove(b, dx / d * push, dz / d * push)
				x = a.pos.x; z = a.pos.z; xs[i] = x; zs[i] = z; xs[j] = b.pos.x; zs[j] = b.pos.z
				if absf(x - x0[i]) > free or absf(z - z0[i]) > free or absf(xs[j] - x0[j]) > free or absf(zs[j] - z0[j]) > free: done = pk; again = turn + 1; break

## shoved out of another's way (_separate), or out of yours (_keep_out)
func _shove(e: Foe, dx: float, dz: float) -> void:
	if crew != null and crew.others(e): return
	var was := e.pos; e.pos = Phys.move_xz(was, dx, dz, e.R, e.H, 0.0)[0]
	if e.robot or e.toy: LivingFoes.kept(e, was, dx, dz)   # (a pan egg over the worktop's edge, shoved by the next: put out at the room's far corner, till 1.113.0)

## the browser game's bakeFar: far away an enemy is drawn as one mesh in the pose it was built in, instead of five or more
## moving parts. As there, only the parts coloured by their vertices go in (not a gun's gold, a blade or the vest's light),
## all drawn with the body's material, so a hit's flash still shows. The same build makes the same mesh, so it is kept
func bake_far(e: Foe, only: Material = null) -> void:   # (only: just the meshes that wear this: a toy's body, not what a hit has left on it)
	if e.far != null: e.g.remove_child(e.far); e.far.queue_free(); e.far = null
	e.body_known = false   # (the body's meshes found again next time: the far mesh is one of them)
	var items := []; var key := ""; var mat: Material = null
	for n in e.g.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not (mi.mesh is ArrayMesh): continue   # (a box or ball made as such has no vertex colours, as three.js's own geometries)
		if only != null and mi.material_override != only: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != e.g: t = (a as Node3D).transform * t; a = a.get_parent()
		for s in mi.mesh.get_surface_count():
			if (mi.mesh as ArrayMesh).surface_get_format(s) & Mesh.ARRAY_FORMAT_COLOR == 0: continue
			if mat == null: mat = mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(s)
			items.push_back([mi.mesh, s, t]); key += "%d/%d/%s;" % [mi.mesh.get_instance_id(), s, t]
	if items.is_empty(): return
	if not _far_meshes.has(key):
		var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uvs := PackedVector2Array(); var uv2s := PackedVector2Array(); var idx := PackedInt32Array()
		var has_uv2 := false   # (the art paper's bodies keep their pattern and glow group in the second uv: kept far off too)
		for it in items:
			if (it[0] as ArrayMesh).surface_get_format(it[1]) & Mesh.ARRAY_FORMAT_TEX_UV2: has_uv2 = true
		for it in items:
			var arr: Array = (it[0] as Mesh).surface_get_arrays(it[1]); var t: Transform3D = it[2]; var nb := t.basis.inverse().transposed(); var off := vs.size()
			var v0: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for v in v0: vs.push_back(t * v)
			if arr[Mesh.ARRAY_NORMAL] != null:
				for nv: Vector3 in arr[Mesh.ARRAY_NORMAL]: ns.push_back((nb * nv).normalized())
			else:
				for i in v0.size(): ns.push_back(Vector3.UP)
			cs.append_array(arr[Mesh.ARRAY_COLOR])
			if arr[Mesh.ARRAY_TEX_UV] != null: uvs.append_array(arr[Mesh.ARRAY_TEX_UV])
			else: uvs.resize(vs.size())
			if has_uv2:
				if arr[Mesh.ARRAY_TEX_UV2] != null: uv2s.append_array(arr[Mesh.ARRAY_TEX_UV2])
				else: uv2s.resize(vs.size())
			if arr[Mesh.ARRAY_INDEX] != null:
				for i: int in arr[Mesh.ARRAY_INDEX]: idx.push_back(i + off)
			else:
				for i in v0.size(): idx.push_back(i + off)
		var out := []; out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX] = vs; out[Mesh.ARRAY_NORMAL] = ns; out[Mesh.ARRAY_COLOR] = cs; out[Mesh.ARRAY_TEX_UV] = uvs; out[Mesh.ARRAY_INDEX] = idx
		if has_uv2: out[Mesh.ARRAY_TEX_UV2] = uv2s
		var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out); _far_meshes[key] = am
	e.far = MeshInstance3D.new(); e.far.name = "Far"; e.far.mesh = _far_meshes[key]; e.far.material_override = mat; e.far.visible = false; e.far.set_meta("body", true)
	e.g.add_child(e.far); e.is_far = false
	if e.casts >= 0: MoonShadow.caster(e.far, e.casts == 1)

## how far away the baked mesh takes over (the browser game's AI: 28 m, a beast 45, anything in the lab 46 or 18 on a phone; a boss 1.5 times)
static func far_line(animal: bool, boss: bool, lab: bool, phone_: bool) -> float:
	return ((18.0 if phone_ else 46.0) if lab else (45.0 if animal else 28.0)) * (1.5 if boss else 1.0)

## the browser game's setFar: the baked mesh shows and everything else on the body hides, or the other way round
func set_far(e: Foe, far: bool) -> void:
	e.is_far = far
	for c in e.g.get_children():
		if c is Node3D: (c as Node3D).visible = far if c == e.far else not far

## whether an enemy casts the moon's shadow; what is added to it later follows (World reads the mark)
func cast_shadow(e: Foe, on: bool) -> void:
	if e.big != null: e.casts = 1 if on else 0; return   # (his stand-in is his own: ColossusArt.Body.sync)
	e.casts = 1 if on else 0; e.g.set_meta("shadow", on); MoonShadow.caster(e.g, on)
	if e.zb != null: e.zb.shade()   # (stage 2's zombie casts from a stand-in: ZombieArt.Rig.shade)
	if e.art != null: e.art.shade()   # (as does the rhino, 1.98.0)
	if e.el != null: e.el.shade()   # (and the old man)

func splash(c: Vector3, radius: float, dmg: float, skip = null) -> void:
	var was := blast; blast = true
	_splash(c, radius, dmg, skip)
	blast = was
func _splash(c: Vector3, radius: float, dmg: float, skip) -> void:
	var mine := yours; yours = false; var best: Foe = null; var bk := -1.0   # (yours: the number shows over the one nearest the blast)
	for e in list.duplicate():
		if e.big != null:   # (how near his flesh it was, and each head in its reach: 1.102.0)
			var all: float = maxf(0.0, e.hp); e.big.blast(c, radius, dmg, e == skip, mine)
			if mine or e == skip: _yours(e, all - maxf(0.0, e.hp))   # (skip: only your own rocket hands on whom it struck, Proj._rocket_hit; the heads its blast burst)
			continue
		if e == skip or e.ridden: continue   # (nor your own mount: your rocket 5 m ahead killed it, and paid you for it, 1.76.1, the bug notes' 3)
		var d := Vector3(e.pos.x - c.x, e.pos.y + 1.0 - c.y, e.pos.z - c.z).length()
		if d > radius + e.R: continue
		var mid := Vector3(e.pos.x, e.pos.y + e.H * 0.6, e.pos.z)
		if not Phys.line_of_sight(c, mid): continue
		var k := 1.0 - minf(1.0, d / (radius + e.R))
		if mine and turret != null: turret.dealt(minf(dmg * (0.35 + 0.65 * k), e.hp))
		var had: float = e.hp if e.alive and not e.downed else 0.0
		damage(e, dmg * (0.35 + 0.65 * k), mid, Vector3((e.pos.x - c.x) / maxf(d, 0.001), 0, (e.pos.z - c.z) / maxf(d, 0.001)), false)
		if mine: drain(e, had - maxf(0.0, e.hp))
		if mine and e.alive and k > bk: best = e; bk = k
	yours = mine
	if horde != null: horde.blast(c, radius)   # (stage 2-1: and those near it are thrown off the heap, 1.102.0)
	if best != null: HpBar.mark(best.bar, best.max_hp)

## a bullet in a bomber's chest bomb: it goes off there and then, and the kill is yours
func blow_vest(e: Foe, dir: Vector3) -> void:
	if not e.alive: return
	e.vest_shot = true; e.hp = 0.0
	if say.is_valid(): say.call("자폭 조끼 명중 · 폭탄이 터졌습니다")
	kill(e, false, dir)

## a bomber who reaches you: his own vest, no money for you, but he counts as gone
func detonate(e: Foe) -> void:
	if crew != null and not crew.keeps(e): return   # (협동: his own keeper's to say)
	if e.alive: e.self_det = true; kill(e, false, null)

## the browser game's MotoHelmet: a full-face shell, chin bar, tinted visor with its light catch, vents and pivots, all
## fourteen of its boxes, glossy (roughness 0.18, metalness 0.35)
func _helmet() -> Node3D:
	var n := Node3D.new(); var m := MeshInstance3D.new()
	var blk := "0d0e10"; var dk := "1b1d21"
	m.mesh = _box_mesh("helmet", [[0.34, 0.31, 0.36, 0, 0.83, -0.005, blk], [0.3, 0.07, 0.31, 0, 1.0, -0.015, blk], [0.26, 0.04, 0.26, 0, 1.04, -0.02, blk],
		[0.33, 0.12, 0.12, 0, 0.67, -0.12, blk], [0.3, 0.11, 0.11, 0, 0.7, 0.14, blk], [0.06, 0.04, 0.03, 0, 0.7, 0.2, dk],
		[0.28, 0.13, 0.03, 0, 0.825, 0.18, "3a4d60"], [0.26, 0.018, 0.034, 0, 0.885, 0.183, "c2d2e2"], [0.2, 0.012, 0.034, -0.02, 0.79, 0.183, "7f94a8"], [0.3, 0.03, 0.05, 0, 0.9, 0.17, blk],
		[0.02, 0.06, 0.06, -0.173, 0.83, 0.07, "3a3d42"], [0.02, 0.06, 0.06, 0.173, 0.83, 0.07, "3a3d42"], [0.09, 0.03, 0.07, 0, 1.06, 0.07, dk],
		[0.3, 0.05, 0.3, 0, 0.655, 0, "121316"]])
	if _helmet_mat == null: _helmet_mat = StandardMaterial3D.new(); _helmet_mat.vertex_color_use_as_albedo = true; _helmet_mat.vertex_color_is_srgb = true; _helmet_mat.roughness = 0.18; _helmet_mat.metallic = 0.35
	m.material_override = _helmet_mat; n.add_child(m)
	return n
var _helmet_mat: StandardMaterial3D

func _knock_helmet(e: Foe, dir: Vector3) -> void:
	e.helmet = false
	var n := e.helmet_node; e.helmet_node = null; var at := n.global_position; var sat := n.global_transform; n.get_parent().remove_child(n); add_child(n)
	if e.el != null: n.global_transform = sat; e.el.hat_off()   # (as it sat on his head)
	else: n.global_position = at; n.rotation.y = e.yaw; n.scale = Vector3.ONE * e.scale
	n.set_meta("shadow", not phone); MoonShadow.caster(n, not phone)   # (the tumbling helmet casts the moon's shadow, as there, but not on a phone)
	if e.far != null: bake_far(e); set_far(e, e.is_far)   # the far mesh baked again without it (as there: drawn whole until the next look)
	flying.push_back([n, Vector3(dir.x * 3.0 + randf_range(-1, 1), randf_range(3, 4.5), dir.z * 3.0 + randf_range(-1, 1)), 0.0])
	if e.el != null: flying[-1].push_back(Vector3(dir.z, 0.0, -dir.x) * 11.0 + Vector3(e.el.rng.randf_range(-3, 3), e.el.rng.randf_range(-6, 6), e.el.rng.randf_range(-3, 3)))   # (how it turns over: _tumble)
	Snd.play("ping", 1.0, e.pos); e.flinch = 1.0; e.flash_t = 0.05; _fx_sparks(at, 10, [1.0, 0.9, 0.6], 3.5)
	if hitmark.is_valid(): hitmark.call(false, false)
	if not helmet_hint and say.is_valid(): helmet_hint = true; say.call("헬멧이 벗겨졌습니다 · 한 번 더 머리를 쏘세요")
	alarm(e)

## a sculpted man's helmet on its way (f: [it, its velocity, its age, how it turns]): it bounces, rolls on as far as it still
## goes, lies there on the side it has down, and sinks away at the last
const HAT_BOX := Vector3(0.136, 0.144, 0.162)   # (half its width, height, length)
func _tumble(f: Array, dt: float) -> void:
	var n: Node3D = f[0]; var v: Vector3 = f[1]; var w: Vector3 = f[3]; var s := n.basis.get_scale().x
	if f[2] > 3.6: n.position.y -= 0.9 * s * dt; return
	n.position += v * dt; var B := n.basis.orthonormalized(); var sp := w.length()
	if sp > 0.01: B = Basis(w / sp, sp * dt) * B
	var r := ((B.transposed() * Vector3.UP) * HAT_BOX).length() * s; var low := Phys.ground_at(n.position.x, n.position.y + 0.3, n.position.z, 0.05) + r   # (how far its middle is over its lowest side, as it is turned)
	if n.position.y <= low:
		n.position.y = low; var hit := v.y < -1.0; var k := 0.6 if hit else exp(-dt * 2.6); v = Vector3(v.x * k, -v.y * 0.28 if hit else 0.0, v.z * k)
		w = w.lerp(Vector3(v.z, 0.0, -v.x) / r, 0.5 if hit else 1.0 - exp(-dt * 9.0))   # (rolling as it goes)
	n.basis = B.scaled(Vector3.ONE * s); f[1] = v; f[3] = w
## a sniper's red line (each a material of its own)
static func _laser_mat() -> Material:
	var lm := Gfx.unlit(Color(1, 0.16, 0.16, 0.75), false); lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; lm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; return Gfx.see_through(lm)
## what comes with what they do and not before, for Rehearsal (1.105.0): [a mesh, how it looks, (many at once: Rehearsal.many_of)]
func first() -> Array:
	_glow_mats(); var box := BoxMesh.new(); var l: Array = [[box, _flash_mat]]
	if list.any(func(e: Foe) -> bool: return e.type == "sniper"): l.push_back([box, _laser_mat()])
	if colossus != null or list.any(func(e: Foe) -> bool: return e.zb != null): var pm := ShaderMaterial.new(); pm.shader = ZombieArt.pool_shader(); l.push_back([ZombieArt.pool_mesh(), pm])   # (the blood under one that lies; 2-2's come off the giant later)
	if robots != null: l.append_array(robots.first(list))
	if list.any(func(e: Foe) -> bool: return Folk.KINDS.has(e.type)): l.append_array(folk.first())
	if toys.world != null and toys.world.toy != null: l.append_array(toys.brk.first())
	if turret != null: UltArt.plain = gfx <= 0; l.append_array(TurretArt.first("us") + UltArt.first(["dwarf"]))   # (your own giant one, not up yet)
	var kinds := {}
	for e: Foe in list:
		if kinds.has(e.type): continue
		kinds[e.type] = true
		if e.k.get("lv", false): l.append_array(e.k.ks.looks().map(func(m: Material) -> Array: return [box, m]))
		if Gfx.fplus and e.zb == null and e.art == null and e.el == null:   # (the glow of a hit, over its own body: _glow)
			for n: MeshInstance3D in e.g.find_children("*", "MeshInstance3D", true, false):
				if n.has_meta("body") and n.mesh != null: l.push_back([n.mesh, _flash_mat])
	return l

func clear() -> void:
	for e in list + dying:
		e.g.queue_free(); e.bar.queue_free()
		if e.laser: e.laser.queue_free()
	for f in flying: f[0].queue_free()
	list.clear(); dying.clear(); flying.clear(); downs.clear()
	if pal != null and is_instance_valid(pal): pal.queue_free()
	if turret != null and is_instance_valid(turret): turret.leave(); turret.queue_free()
	if wings != null and is_instance_valid(wings): wings.leave(); wings.queue_free()
	if whisper != null and is_instance_valid(whisper): whisper.leave(); whisper.queue_free()
	if wind != null and is_instance_valid(wind): wind.leave(); wind.queue_free()
	if cry != null and is_instance_valid(cry): cry.leave(); cry.queue_free()
	pal = null; tower = null; turret = null; wind = null; cry = null; wings = null; whisper = null; horde = null
	if colossus != null: colossus.clear(); colossus = null
	duel = null
	if skirmish != null: skirmish.clear(); skirmish = null
	struck = null
	if animals.player != null: animals.reset()
	robots.clear(); toys.clear(); folk.clear()

# ---------------- the people's AI ----------------
func stop_dist(e: Foe) -> float:
	return e.foot.z1 + Player.R + KEEP_PAD

func _turn_toward(e: Foe, yaw: float, rate: float, dt: float) -> void:
	var d := yaw - e.yaw; d = atan2(sin(d), cos(d)); e.yaw += clampf(d, -rate * dt, rate * dt)

func muzzle_of(e: Foe) -> Vector3:
	var cy := cos(e.yaw); var sy := sin(e.yaw); var m := e.muzzle
	return Vector3(e.pos.x + (m.x * cy + m.z * sy) * e.scale, e.pos.y + m.y * e.scale, e.pos.z + (-m.x * sy + m.z * cy) * e.scale)

func _ground_move(e: Foe, vx: float, vz: float, dt: float) -> bool:
	var sl := Throws.slow_at(e.pos); vx *= sl; vz *= sl   # (stage 5: wading through a soda can's syrup, 1.61.0)
	if turret != null and turret.up(): var w := turret.way(e, vx, vz); vx = w.x; vz = w.y   # (slower in your turret's steam, and round its foot, 1.102.0)
	var was := e.pos; var res := Phys.move_xz(was, vx * dt, vz * dt, e.R, e.H, 0.45); e.pos = res[0]
	var gy := Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R)
	if Phys.land != null and e.vy <= 0.0 and e.pos.y - gy < 0.35: e.pos.y = gy; e.vy = 0.0   # (down a slope: his feet stay on it, 1.110.0)
	elif e.pos.y > gy:
		e.vy -= 18.0 * dt; var y := maxf(gy, e.pos.y + e.vy * dt)
		if e.folk and e.vy > 0.0:   # (stage 6's leap: their heads stop at what is over them. A blade dancer leaping under the ravine's bridge went up into its deck, and the next step put it out past the deck's far end, behind the wood's walls: 1.101.0)
			var top := Phys.ceil_at(e.pos.x, e.pos.y, e.pos.z, e.R, e.H)
			if y + e.H > top: y = maxf(gy, top - e.H - 0.001); e.vy = 0.0
		e.pos.y = y
	else: e.pos.y = gy; e.vy = 0.0
	e.pos.x = clampf(e.pos.x, -Phys.HALF + e.R, Phys.HALF - e.R); e.pos.z = clampf(e.pos.z, -Phys.HALF + e.R, Phys.HALF - e.R)
	if e.robot or e.toy: LivingFoes.kept(e, was, vx * dt, vz * dt)   # (5-3's: never thrown across the room, 1.110.0; nor any toy, nor a robot down a corridor, 1.113.0)
	return res[1]

## a coin used where you fell (Game.revive, 1.80.0, the owner's: "코인을 쓰면 이펙트와 함께 주위 적들에게 약간의 넉백, 중간보스나
## 보스에겐 약간의 경직(0.5초정도)를 줘"): every enemy within r m of `at` that the burst reaches (no wall between) is thrown back
## from it, the nearer the harder (COIN_V: the 1 to 2 m it slides), and reels `reel` s, its mind off; a boss, the middle boss
## (the 4-2 queen) or 응애's giants are held still where they stand for `stun` s instead (Ui marks it). Those down, ridden,
## tamed, caged or in the air, and those that never move (the cameras), are left as they are. [thrown, held]
const COIN_V := Vector2(11.0, 6.0)   # the push's speed (m/s) at the middle and at r, slowing by COIN_DRAG
const COIN_DRAG := 5.0
const COIN_BIG := 16.0
func coin_push(at: Vector3, r: float, reel: float, stun: float) -> Array:
	if crew != null and crew.tells(): crew.post([Crew.PUSH, at, r, reel, stun])
	var thrown := 0; var held := 0; var eye := at + Vector3(0, 1.0, 0)
	for e in list:
		if not e.alive or e.downed or e.ridden or e.tamed or e.caged or e.airborne or e.tossed: continue
		var d := Vector2(e.pos.x - at.x, e.pos.z - at.z); var l := d.length()
		if e.big != null and l < r + COIN_BIG: e.hold_t = maxf(e.hold_t, stun); e.hold0 = e.hold_t; e.held_big = true; held += 1; continue   # (2-2's giant, who reaches you from farther off than the burst does, 1.102.0)
		if l > r + e.R or absf(e.pos.y - at.y) > 6.0: continue
		if e.herd != null and e.herd.held(): continue
		if e.mob != null: horde.shove(e, at); thrown += 1; continue   # (stage 2-1: off the wall with it, 1.102.0)
		if not Phys.line_of_sight(eye, Vector3(e.pos.x, e.pos.y + minf(e.H, 2.0) * 0.6, e.pos.z)): continue
		if e.boss or bool(e.T.get("mid", false)) or e.giant:
			e.hold_t = maxf(e.hold_t, stun); e.hold0 = e.hold_t; e.held_big = true; e.vel = Vector3.ZERO; e.flinch = 1.0; held += 1; continue
		if e.speed <= 0.0 or (e.toy and bool(e.k.get("air", false))): continue
		var dir := d / l if l > 0.05 else Vector2(-sin(e.yaw), -cos(e.yaw))
		var v := lerpf(COIN_V.x, COIN_V.y, clampf(l / r, 0.0, 1.0))
		e.vel = Vector3(dir.x * v, 0.0, dir.y * v); e.hold_t = maxf(e.hold_t, reel); e.hold0 = e.hold_t; e.held_big = false; e.flinch = 1.0
		if not e.robot and not e.toy and not e.animal: e.flash_t = 0.12
		if e.type == "patrol": robots.leave_off(e)   # (whatever blow it was at)
		thrown += 1
	return [thrown, held]

## one thrown back by a coin's burst, sliding to a stop (a flier along its height), a little hop as it goes; a boss held still
## shakes where it stands (Enemies.coin_push). Its mind and its own movement wait till it is done
func _held(e: Foe, dt: float) -> void:
	e.hold_t = maxf(0.0, e.hold_t - dt)
	if e.vel.length_squared() > 1e-4:
		if e.fly: e.pos = Phys.move_xz(e.pos, e.vel.x * dt, e.vel.z * dt, e.R, e.H, 0.0)[0]
		else: _ground_move(e, e.vel.x, e.vel.z, dt)
		e.vel *= exp(-dt * COIN_DRAG)
	var k := 1.0 - e.hold_t / maxf(e.hold0, 0.001); var off := Vector3.ZERO; var a := (1.0 - k) * 0.06
	if e.held_big: off = Vector3(sin(e.hold_t * 61.0) * a, 0.0, cos(e.hold_t * 53.0) * a)   # (a boss: a shudder, dying away)
	elif not e.fly: off.y = 0.22 * sin(PI * k)   # (thrown: off its feet a little, and down again)
	e.g.position = e.pos + off; e.g.rotation.y = e.yaw + (e.yaw_off if e.animal else 0.0)
	if e.hold_t <= 0.0: e.held_big = false; e.g.position = e.pos
	if e.bar.visible: e.bar.position = Vector3(e.pos.x, e.pos.y + (e.bar_y * e.scale if (e.robot and e.bar_y > -90.0) else e.H + 0.4 * e.scale), e.pos.z)

## (named for the bosses' pages in the enemy book, BossPages, 1.111.0, C-ㅂ-16) when one notices you: in sight and so near (a zombie nearer),
## in sight or not so near, a boss from so far through anything; how far from him his mates are who come too, and those of one hit; how
## long out of sight and how far past his gun's range lets you go
const NOTICE := {"sees": 30.0, "near": 7.0, "zombie_sees": 16.0, "zombie_near": 5.0, "boss": 24.0, "mates": 15.0, "hit": 18.0, "lost": 1.6, "past": 6.0}
## how a boss with a gun is worse than his men: from so many times as far, the next burst so much sooner; and with a pistol always so many rounds, so much closer together
const BOSS_GUN := {"far": 1.2, "again": 0.7, "shots": 4, "close": 0.62}
## a light-saber's cut: what it costs, how long the blade is up first, how often (and with two), how near he begins one and how near it lands (past where he stops), and how much higher or lower than him it still reaches
const SABER := {"dmg": 300.0, "tell": 0.28, "every": 1.25, "twice": 0.62, "from": 0.9, "reach": 1.3, "high": 1.8}
## how each kit fights once it has you in sight. returns true while it is busy (and moves slower)
func _fight(e: Foe, dt: float, dist: float) -> bool:
	var kit := e.kit; var m := e.dmg_mul; e.fire_t -= dt; var sd := stop_dist(e); var dy := absf(player.pos.y - e.pos.y)
	match kit:
		"saber", "saber2":   # runs you down and swings; one cut is 300. with a blade in each hand the cuts come twice as often
			var dual := kit == "saber2"; e.swing_cd -= dt
			if e.swing_t > 0.0:
				e.swing_t -= dt; var arm := e.arm_l if e.swing_l else e.arm_r
				arm.rotation = Vector3(-2.6 + (float(SABER.tell) - e.swing_t) * 9.0, 0, 0.4 * (1.0 if e.swing_l else -1.0))
				if e.swing_t <= 0.0 and dist < sd + float(SABER.reach) and dy < float(SABER.high) and not player.slip(e.pos): player.hurt(float(SABER.dmg) * m, e.pos, "head", true); Snd.play("saber_hit", 1.0, e.pos)   # an overhead chop
				return true
			if dist < sd + float(SABER.from) and e.swing_cd <= 0.0: e.swing_t = SABER.tell; e.swing_cd = SABER.twice if dual else SABER.every; e.swing_l = dual and not e.swing_l; Snd.play("saber_swing", 1.0, e.pos)
			if e.fire_t <= 0.0:
				e.fire_t = randf_range(1.2, 2.0)
				if dist < 25.0: Snd.play("saber_hum", 1.0, e.pos)
			return false
		"dagger":   # a knife: arm back, then a quick thrust; 70 a stab, nearly two a second once he is on you
			e.swing_cd -= dt
			if e.swing_t > 0.0:
				e.swing_t -= dt; var u := 1.0 - e.swing_t / 0.32
				e.arm_r.rotation = Vector3(-0.7 + u * 1.2 if u < 0.45 else -0.16 - (u - 0.45) / 0.55 * 1.5, 0, -0.12)
				if not e.stabbed and u >= 0.6:
					e.stabbed = true; Snd.play("swoosh", 1.0, e.pos)
					if dist < sd + 1.0 and dy < 1.7 and not player.slip(e.pos): player.hurt(70.0 * m, e.pos, "body", true); Snd.play("squelch", 1.0, e.pos)
				return true
			if dist < sd + 0.8 and e.swing_cd <= 0.0: e.swing_t = 0.32; e.swing_cd = 0.55; e.stabbed = false
			return false
		"bat":   # the bat goes up over the shoulder, then comes round flat: 150 and a shove
			e.swing_cd -= dt
			if e.swing_t > 0.0:
				e.swing_t -= dt; var u := 1.0 - e.swing_t / 0.55
				if u < 0.55: var w := u / 0.55; e.arm_r.rotation = Vector3(-1.2 - w * 1.5, 0, -0.2 - w * 0.6)
				else: var w2 := (u - 0.55) / 0.45; e.arm_r.rotation = Vector3(-2.7 + w2 * 1.4, 0, -0.8 + w2 * 1.6)
				if not e.bat_hit and u >= 0.75:
					e.bat_hit = true; Snd.play("swoosh", 1.0, e.pos)
					if dist < sd + 1.25 and dy < 1.8 and not player.slip(e.pos):
						player.hurt(150.0 * m, e.pos, "head", true); Snd.play("bat_hit", 1.0, e.pos)   # swung at head height
						player.vel.x += (player.pos.x - e.pos.x) / maxf(dist, 0.001) * 6.0; player.vel.z += (player.pos.z - e.pos.z) / maxf(dist, 0.001) * 6.0
				return true
			if dist < sd + 0.9 and e.swing_cd <= 0.0: e.swing_t = 0.55; e.swing_cd = 1.4; e.bat_hit = false
			return false
		"bomber":   # close enough: arms up, the vest beeps fast, and after a moment it all goes
			if e.fuse > 0.0:
				e.fuse -= dt; e.arm_l.rotation = Vector3(-2.9, 0, 0.35); e.arm_r.rotation = Vector3(-2.9, 0, -0.35)
				if not e.beep2 and e.fuse < 0.3: e.beep2 = true; Snd.play("beep", 1.0, e.pos)
				if e.fuse <= 0.0: detonate(e)
				return true
			if dist < sd + 1.4 and dy < 2.0: e.fuse = 0.6; e.beep2 = false; Snd.play("beep", 1.0, e.pos); Snd.play("scream", 1.0, e.pos)
			return false
		"flame":
			if e.flame_on > 0.0:
				e.flame_on -= dt; var mz := muzzle_of(e); var fx_ := sin(e.yaw); var fz := cos(e.yaw); var from: Vector3 = e.el.muzzle() if e.el != null else mz
				if fx:
					for k in 3: fx.glow(from, Vector3(fx_ * randf_range(8, 11) + randf_range(-1, 1), randf_range(-0.3, 0.8), fz * randf_range(8, 11) + randf_range(-1, 1)), randf_range(0.45, 0.7), 0.15, randf_range(0.9, 1.4), FLAME_COLS[int(randf() * FLAME_COLS.size()) % FLAME_COLS.size()], -2.0, 2.2)
				# you are in the cone: inside 9.5 m and within about 20 degrees of where the nozzle points
				var c := ((player.pos.x - e.pos.x) * fx_ + (player.pos.z - e.pos.z) * fz) / maxf(dist, 0.001)
				if dist < 9.5 and c > 0.94 and dy < 2.2:
					e.flame_acc += 75.0 * m * dt
					if e.flame_acc >= 15.0:
						e.flame_acc -= 15.0
						if not player.slip(e.pos): player.hurt(15.0, e.pos, "fire")   # (his flamethrower is an attack; burning is not)
				e.flame_snd -= dt
				if e.flame_snd <= 0.0: e.flame_snd = 0.18; Snd.play("flame", 1.0, mz)
				return true
			if dist < 9.0 and e.fire_t <= 0.0: e.flame_on = randf_range(1.6, 2.4); e.fire_t = e.flame_on + randf_range(0.9, 1.5)
			return false
		"sniper":   # a red laser shows where he is aiming for a moment before the shot
			if e.laser == null:
				e.laser = MeshInstance3D.new(); var lb := BoxMesh.new(); lb.size = Vector3(0.018, 0.018, 1.0); e.laser.mesh = lb
				e.laser.material_override = _laser_mat(); e.laser.visible = false; add_child(e.laser)
			if e.aim_t > 0.0:
				e.aim_t -= dt; var mz := muzzle_of(e); var aim := Vector3(player.pos.x + player.vel.x * dist / 400.0, player.pos.y + 1.58, player.pos.z + player.vel.z * dist / 400.0)   # snipers go for the head
				var L := mz.distance_to(aim); var shown := tower.ray(mz, (aim - mz) / L, L) if tower != null and L > 0.5 else -1.0   # (it ends at your giant turret, as his round will)
				var from: Vector3 = e.el.muzzle() if e.el != null else mz; var to_ := aim if shown < 0.0 else mz + (aim - mz) / L * maxf(0.6, shown)   # (from: where it is seen to begin)
				if L > 0.5: e.laser.look_at_from_position((from + to_) * 0.5, to_, Vector3.UP); e.laser.scale = Vector3(1, 1, from.distance_to(to_)); e.laser.visible = true
				if e.aim_t <= 0.0:
					e.laser.visible = false; proj.bullet(mz, aim, 160.0, 140.0 * m, 0.05 + player.speed_xz * 0.12, "them", "", from if e.el != null else null); Snd.play("far_sniper", 1.2, mz); e.fire_t = randf_range(2.4, 3.4)
					if e.el != null: e.el.shot()
				return true
			if e.fire_t <= 0.0: e.aim_t = 1.3
			return false
		"gl", "nade":
			if e.fire_t <= 0.0:
				var mz := muzzle_of(e); var lead := 60.0 if kit == "gl" else 45.0
				var aim := Vector3(player.pos.x + player.vel.x * dist / lead, player.pos.y + 0.3, player.pos.z + player.vel.z * dist / lead)
				if kit == "nade": e.arm_r.rotation = Vector3(-2.8, 0, 0); mz.y += 0.4
				proj.egrenade(mz, aim, kit, e.el.muzzle() if e.el != null else null); e.fire_t = randf_range(2.6, 3.6) if kit == "gl" else randf_range(2.4, 3.6)
				if e.el != null: e.el.shot()   # (out of his hand)
			return false
	# guns that fire bullets
	var G: Array = BURST.get(kit, BURST.pistol)
	if kit == "shotgun" and dist > 18.0: return false
	if e.burst > 0:
		e.burst_t -= dt
		if e.burst_t <= 0.0:
			e.burst -= 1; e.burst_t = G[2] * (float(BOSS_GUN.close) if (e.boss and kit == "pistol") else 1.0)
			var mz := muzzle_of(e); var lead := 120.0 if kit == "shotgun" else 150.0
			var aim := Vector3(player.pos.x + player.vel.x * dist / lead, player.pos.y + 1.25, player.pos.z + player.vel.z * dist / lead)
			if e.at_pal and pal != null and pal.up: aim = pal.pos   # (at 응애 by you, this burst: MitePal.lure)
			if kit == "shotgun":
				for k in 7: proj.bullet(mz, aim, 70.0, G[3] * m, 0.9 + dist * 0.05)
			else: proj.bullet(mz, aim, 95.0 if kit == "deagle" else 80.0, G[3] * m, (0.2 if kit == "deagle" else (0.55 if kit == "smg" else 0.35)) + dist * 0.028 + player.speed_xz * 0.08 - (0.15 if e.boss else 0.0), "them", "", e.el.muzzle() if e.el != null else null)
			Snd.play(FAR_SHOT.get(kit, "shot_far"), 1.0, mz)   # each gun its own voice at a distance (the browser game's farShot)
			if e.el != null: e.el.shot()   # (what his pistol does as it goes off: only seen)
		return true
	if e.fire_t <= 0.0:
		e.burst = BOSS_GUN.shots if (e.boss and kit == "pistol") else randi_range(G[0], G[1]); e.burst_t = 0.0; e.fire_t = randf_range(G[4], G[5]) * (float(BOSS_GUN.again) if e.boss else 1.0)
		e.at_pal = pal != null and pal.lure(e)   # (now and then at 응애, when it is the nearer and he sees it, 1.77.0)
	return false

func _animate(e: Foe, sp: float, dt: float, aim: bool) -> void:
	if e.type == "zombie":   # a shamble: arms out in front, the body rocking from side to side
		e.walk += dt * sp * 3.2; var zs := sin(e.walk) * minf(1.0, sp / 2.0) * 0.45
		e.leg_l.rotation.x = zs; e.leg_r.rotation.x = -zs
		var sway := sin(e.walk * 0.5) * 0.12
		e.arm_l.rotation = Vector3(-1.35 + sway, 0, 0.08); e.arm_r.rotation = Vector3(-1.4 - sway, 0, -0.08); e.upper.rotation.z = sin(e.walk * 0.5) * 0.06
		e.flinch = maxf(0.0, e.flinch - dt * 5.0); e.upper.rotation.x = 0.28 - e.flinch * 0.25
		return
	e.walk += dt * sp * 2.6; var s := sin(e.walk) * clampf(sp / 3.0, 0.0, 1.0)
	e.leg_l.rotation.x = s * 0.7; e.leg_r.rotation.x = -s * 0.7
	match e.kit:   # how each carries what he has
		"saber":
			if e.swing_t <= 0.0: e.arm_r.rotation = Vector3(-1.15 if aim else -0.5 - s * 0.3, 0, -0.3)
			e.arm_l.rotation = Vector3(s * 0.8, 0, 0.1)
		"saber2":
			if not (e.swing_t > 0.0 and not e.swing_l): e.arm_r.rotation = Vector3(-1.15 if aim else -0.5 - s * 0.3, 0, -0.3)
			if not (e.swing_t > 0.0 and e.swing_l): e.arm_l.rotation = Vector3(-1.15 if aim else -0.5 + s * 0.3, 0, 0.3)
		"dagger":
			if e.swing_t <= 0.0: e.arm_r.rotation = Vector3(-0.9 if aim else -0.55 - s * 0.3, 0, -0.12)
			e.arm_l.rotation = Vector3(s * 0.9, 0, 0.12)
		"bat":
			if e.swing_t <= 0.0: e.arm_r.rotation = Vector3(-2.3 if aim else -2.0 - s * 0.15, 0, -0.35)
			e.arm_l.rotation = Vector3(s * 0.8, 0, 0.1)
		"bomber":
			if e.fuse <= 0.0: e.arm_r.rotation = Vector3(-s * 1.1, 0, -0.15); e.arm_l.rotation = Vector3(s * 1.1, 0, 0.15)
		_:
			if aim: e.arm_r.rotation = Vector3(-PI / 2 + 0.05, 0, 0); e.arm_l.rotation = Vector3(-1.25, 0, 0.5)
			else: e.arm_r.rotation = Vector3(-s * 0.8, 0, 0); e.arm_l.rotation = Vector3(s * 0.8, 0, 0)
	e.flinch = maxf(0.0, e.flinch - dt * 5.0); e.upper.rotation.x = -e.flinch * 0.25

## nobody walks into you: your body, and the camera with it, stays outside every enemy's footprint
func _keep_out(e: Foe) -> void:
	if crew != null and player.out: return   # (협동: fallen, or looking on)
	var p := player.pos
	if p.y > e.pos.y + e.H * 0.92 or e.pos.y > p.y + Player.HEIGHT: return
	var dx := p.x - e.pos.x; var dz := p.z - e.pos.z; var rr := e.foot_r + Player.R + KEEP_PAD
	if dx * dx + dz * dz > rr * rr: return
	var c := cos(e.yaw); var s := sin(e.yaw); var r := Player.R + KEEP_PAD; var F := e.foot
	var lx := dx * c - dz * s; var lz := dx * s + dz * c   # you, in the enemy's frame
	var pl: float = lx - (F.x0 - r); var pr: float = F.x1 + r - lx; var pb: float = lz - (F.z0 - r); var pf: float = F.z1 + r - lz
	if pl <= 0.0 or pr <= 0.0 or pb <= 0.0 or pf <= 0.0: return
	var m := minf(minf(pl, pr), minf(pb, pf)); var ox := 0.0; var oz := 0.0
	if m == pf: oz = pf
	elif m == pb: oz = -pb
	elif m == pl: ox = -pl
	else: ox = pr
	var wx := ox * c + oz * s; var wz := -ox * s + oz * c   # the way out for you, in world space
	var k := e.mass / (e.mass + 1.0); var before := p
	player.pos = Phys.move_xz(p, wx * k, wz * k, Player.R, Player.HEIGHT, 0.0)[0]
	var moved := player.pos - before
	# whatever you could not give (a wall behind you), the enemy gives
	_shove(e, moved.x - wx, moved.z - wz)

## how far off an enemy is drawn at all (a phone's screen three quarters as far; a boss half as far again, see update)
func sight_r() -> float:
	return (vis_r if vis_r > 0.0 else VIS_R.get(Store.map_of(stage), 90.0)) * (0.75 if DisplayServer.is_touchscreen_available() else 1.0)

## what a guided rocket may lock on to: as there, not the beast you ride, nor one in a cage (glass or bars), nor one too far
## off to be drawn, nor a spider mine lying buried (or not yet woken); and in stage 5 not a toy soldier gone in its blink, nor
## one hiding in its camouflage farther off than its health bar shows (half the drawing distance)
func lockable(e: Foe) -> bool:
	if not e.alive or e.ridden or e.caged or not e.g.visible: return false
	if e.T.get("mode", "") == "mine" and (e.bs == "hidden" or e.bs == ""): return false
	if e.toy and toys != null and (toys.gone(e) or (toys.camo(e) and e.dist >= sight_r() * 0.5)): return false
	return true

## the elf's scope looked through (1.101.0, FarScope): by how much it magnifies (1: it is not), from where, which way, and
## half the height of what is seen, a metre off. Whoever is in it is drawn as if they stood that much nearer
var glass := 1.0; var glass_o := Vector3.ZERO; var glass_f := Vector3.FORWARD; var glass_half := 0.0
func lensed(e: Foe) -> float:
	if glass <= 1.0: return 1.0
	var v := Vector3(e.pos.x, e.pos.y + e.H * 0.5, e.pos.z) - glass_o; var l := v.dot(glass_f)
	return 1.0 / glass if l > 0.0 and v.cross(glass_f).length() < glass_half * l * 1.1 + e.H + e.R + 1.0 else 1.0

## after a jump (pictures from a free camera): who is in sight of where you now stand, at once rather than within half a second
func sight_all() -> void:
	var vis := sight_r()
	for e in list:
		e.dist = Vector2(player.pos.x - e.pos.x, player.pos.z - e.pos.z).length(); e.g.visible = e.dist < vis * (1.6 if e.boss else 1.0)
		if not e.g.visible: e.bar.visible = false

## the toy flamethrower's fire sets what it hits alight: it burns for BURN_T after the last hit (each hit starts it
## over, it does not stack), BURN_DMG every BURN_EVERY s, small flames rising off it; a toy it burns down is your kill
const BURN_T := 3.0
const BURN_EVERY := 0.5
const BURN_DMG := 12.0
const BURN_COLS := [Color(1.0, 0.62, 0.14, 0.85), Color(1.0, 0.38, 0.08, 0.85)]   # (two set colours: each is worked out once)
## 1-2's flamethrower man's fire: six set oranges across what the browser game picks at random (green 0.35-0.6), so its specks'
## screen colours are worked out six times in all rather than three times a frame
const FLAME_COLS := [Color(1, 0.35, 0.1, 0.8), Color(1, 0.4, 0.1, 0.8), Color(1, 0.45, 0.1, 0.8), Color(1, 0.5, 0.1, 0.8), Color(1, 0.55, 0.1, 0.8), Color(1, 0.6, 0.1, 0.8)]
func ignite(e: Foe) -> void:
	if not e.alive: return
	if e.burn_t <= 0.0: e.burn_tick = BURN_EVERY
	e.burn_t = BURN_T
func _burns(dt: float) -> void:
	for e in list.duplicate():   # (a burn can kill: the list changes)
		if e.burn_t <= 0.0: continue
		if not e.alive: e.burn_t = 0.0; continue
		e.burn_t = maxf(0.0, e.burn_t - dt); e.burn_tick -= dt
		if e.toy: toys.brk.burning(e, dt)   # (stage 5: the plastic scorches, and smokes)
		if fx and e.g.visible and randf() < 0.7:
			fx.glow(Vector3(e.pos.x + randf_range(-e.R, e.R), e.pos.y + randf() * e.H, e.pos.z + randf_range(-e.R, e.R)), Vector3(randf_range(-0.2, 0.2), randf_range(0.9, 1.7), randf_range(-0.2, 0.2)),
				randf_range(0.25, 0.45), 0.2, 0.05, BURN_COLS[randi() % 2], -1.0, 1.5)
		if e.burn_tick <= 1e-4:   # (every half second, the last as the burn ends: six in all)
			e.burn_tick += BURN_EVERY
			var away := Vector3(e.pos.x - player.pos.x, 0.0, e.pos.z - player.pos.z)
			var had: float = e.hp
			damage(e, BURN_DMG, Vector3(e.pos.x, e.pos.y + e.H * 0.5, e.pos.z), away.normalized() if away.length_squared() > 1e-6 else Vector3(0, 0, 1), false, true)
			drain(e, had - maxf(0.0, e.hp))

## a body put where the fight has it. One standing still is not put again to where it is: everything on it would be placed
## anew (stage 5's toys first; everyone since 1.105.0)
func _place(e: Foe, yaw: float) -> void:
	if crew != null and e.whom != crew.me: yaw = crew.pull(e, yaw)   # (협동: drawn over to where the copy that keeps it has it)
	var g := e.g
	if g.position != e.pos: g.position = e.pos
	if absf(g.rotation.y - yaw) > 0.00001: g.rotation.y = yaw

func update(dt: float, _time: float) -> void:
	_burns(dt)
	if whisper != null: whisper.sweep(dt)
	var steady := [player.vel, player.grounded, player.launched, player.zero_g] if player.firm else []   # (전쟁의 포효: no shove of theirs moves you, below)
	var eye_cam := cam.global_position if cam else Vector3(player.pos.x, player.pos.y + Player.EYE, player.pos.z)
	var vis := sight_r()
	var lab: bool = World.STAGE_STYLE.get(stage, {}).get("lab", false)
	if _rage_mat != null: Gfx.tint(_rage_mat, World.lin(Color(0.3 + sin(_time * 9.0) * 0.14, 0.02, 0.01)))
	var tw := turret if turret != null and turret.up() else null; var lured := false; var ww := wind if unseen() else null
	for e in list:
		if lured: turret.back(); lured = false   # (the one before went for your turret: you are yourself again to the rest, HeroTower.lure)
		if ww != null: ww.back()   # (nor did he see you: WindWalk.lose)
		if crew != null: crew.back()   # (협동: nor for a friend)
		if not e.alive: continue
		if not e.animal and not e.robot and not e.toy:   # a hit's flash; the raging zombie boss's red
			if e.flash_t > 0.0: e.flash_t -= dt; _glow(e, "flash")
			else: _glow(e, "rage" if e.rage else "")
		e.lod -= dt
		if e.lod <= 0.0 or glass > 1.0:   # (looking through the elf's scope: every step, as it sweeps over them)
			if e.lod <= 0.0: e.lod = 0.3 + randf() * 0.2
			e.dist = Vector2(player.pos.x - e.pos.x, player.pos.z - e.pos.z).length(); e.lens = lensed(e)
			e.g.visible = e.dist * e.lens < vis * (1.6 if e.boss else 1.0); e.awake = e.alert or e.angry or (e.dist if crew == null else minf(e.dist, crew.nearest(e.pos))) < ACT_R.get(Store.map_of(stage), 60.0)
			if not e.g.visible: e.bar.visible = false
			if not e.toy:   # as there: past 28 m (a beast 45, in the lab 46, or 18 on a phone; a boss half as far again) the baked mesh; the shadow only near
				var far := e.dist * e.lens * Gfx.seem_far > far_line(e.animal, e.boss, lab, phone)
				if e.far != null and e.is_far != far: set_far(e, far)
				var sh := not phone and (e.dist * e.lens < esh or (e.big != null and esh > 0.0))
				if e.casts != (1 if sh else 0): cast_shadow(e, sh)
			else: toys.lod(e, phone, esh)   # (a toy: one mesh far off and the sun's shadow only near, as they)
		if e.mob != null or e.big != null or e.duel != null: continue   # (the horde's: Horde.tick, below; and the giant: Colossus.tick; and 1-3's boss: Duel.tick)
		if e.downed: _update_downed(e, dt); e.g.position = e.pos; continue
		if e.ridden:   # you are on it: you steer it; just the hit flash here, as the browser game's
			if e.flash_t > 0.0: e.flash_t -= dt; _glow(e, "flash")
			else: _glow(e, "")
			e.bar.visible = false; continue
		if e.animal and e.glow != "": _glow(e, "")   # (got off mid-flash: the glow goes with the ride)
		if e.hold_t > 0.0: _held(e, dt); continue   # (a coin's burst: thrown back, or a boss held still, its mind off meanwhile, 1.80.0)
		if e.para:   # (최종장2's paratroopers: what each is about is the skirmish's, asleep or not, 1.110.0)
			skirmish.step(e, dt)
			if not e.alive: continue
			_place(e, e.yaw)
			if e.hp < e.max_hp:
				e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + e.H + 0.4 * e.scale, e.pos.z)
				e.bar.set_frac(e.hp / e.max_hp)
			continue
		if e.troop != "" and e.k.has("yield"): e.g.position = e.pos; e.bar.visible = false; continue   # (his hands up: the palace has fallen, (다음 버전))
		if e.herd != null and e.herd.wild: continue   # (one of the dead round the giant: Colossus._flock, 1.102.0)
		if not e.awake: continue
		if crew != null and crew.puppet(e, dt): continue   # (협동: far off, and a friend's to keep)
		if proj != null: proj.by = e   # (what is launched in his turn is his: Whisper)
		if e.toy and toys.tm != null and e.k.has("team"):   # stage 5's team modes: the match moves its toys
			toys.tm.unit(e, dt)
			if e.alive: toys.tm.place(e)
			continue
		var eye := Vector3(e.pos.x, e.pos.y + e.eye_h * e.scale, e.pos.z); var at_eye := eye_cam
		if crew != null and crew.turn(e): at_eye = crew.eye   # (협동: it goes for a friend: for its turn he is you, Friend.Stand)
		elif tw != null and tw.lure(e, eye, eye_cam, dt): lured = true; at_eye = tower.aim_at(eye)   # (it goes for your giant turret: for its turn that is where you are)
		elif ww != null and ww.lose(e, dt): at_eye = player.pos + Vector3(0, Player.EYE, 0)   # (it does not see you: for its turn you are where it takes you to be)
		var to := Vector2(player.pos.x - e.pos.x, player.pos.z - e.pos.z); var dist := maxf(to.length(), 0.001)
		e.los_t -= dt
		if e.los_t <= 0.0: e.los_t = 0.2 + randf() * 0.1; e.los = dist < 70.0 and Phys.line_of_sight(eye, at_eye) and not Throws.smoked(eye, at_eye)   # (stage 5: nobody sees through a chalk cloud, 1.61.0)
		e.no_los = 0.0 if e.los else e.no_los + dt
		var face_yaw := atan2(to.x, to.y); var mvx := 0.0; var mvz := 0.0
		var from := e.pos
		if e.toy:
			toys.update(e, dt, dist, to, face_yaw)
			if not e.alive: continue
			if tw != null and e.fly: tw.drag(e, from)
			_place(e, e.yaw)
			if e.hp < e.max_hp:   # a soldier gone still shows its bar from half as far
				e.bar.visible = e.g.visible and not toys.barless(e) and (not toys.camo(e) or e.dist < vis * 0.5); e.bar.position = Vector3(e.pos.x, e.pos.y + e.H + 0.4 * e.scale, e.pos.z)
				e.bar.set_frac(e.hp / e.max_hp)
			else:
				e.bar.visible = false
				if e.bar.frac < 1.0: e.bar.reset()   # (mended while out of sight: whole again)
			continue
		if e.folk:
			folk.update(e, dt, dist, to, face_yaw)
			if not e.alive: continue
			_place(e, e.yaw)
			if e.hp < e.max_hp:
				e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + e.H + 0.4 * e.scale, e.pos.z)
				e.bar.set_frac(e.hp / e.max_hp)
			elif e.bar.visible: e.bar.visible = false; e.bar.reset()   # (mended whole: the briars)
			continue
		if e.robot:
			robots.update(e, dt, dist, to, face_yaw)
			if not e.alive: continue
			if tw != null and e.fly: tw.drag(e, from)
			_place(e, e.yaw)
			if e.hp < e.max_hp:
				e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + (e.bar_y * e.scale if e.bar_y > -90.0 else e.H + 0.4 * e.scale), e.pos.z)
				e.bar.set_frac(e.hp / e.max_hp)
			continue
		if e.animal:
			animals.update(e, dt, _time, dist, face_yaw)
			if not e.alive: continue
			_place(e, e.yaw + e.yaw_off)
			if e.hp < e.max_hp and not e.ridden:
				e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + e.H + 0.4 * e.scale, e.pos.z)
				e.bar.set_frac(e.hp / e.max_hp)
			continue
		var zombie := e.type == "zombie"
		if not e.alert:
			if (e.los and dist < (NOTICE.zombie_sees if zombie else NOTICE.sees)) or dist < (NOTICE.zombie_near if zombie else NOTICE.near) or (e.boss and dist < float(NOTICE.boss)):
				alarm(e)
				for o in list:
					if not zombie and not o.alert and Vector2(o.pos.x - e.pos.x, o.pos.z - e.pos.z).length() < float(NOTICE.mates): alarm(o)
			else:
				if e.idle_t <= 0.0 and not e.has_idle_yaw: e.idle_t = randf_range(2, 6)
				e.idle_t -= dt
				if e.idle_t <= 0.0: e.idle_t = randf_range(3, 7); e.idle_yaw = e.yaw + randf_range(-1.3, 1.3); e.has_idle_yaw = true
				var isp := 0.0
				if zombie and e.idle_t > 3.0: isp = 0.5; _ground_move(e, sin(e.yaw) * isp, cos(e.yaw) * isp, dt)   # milling about
				_turn_toward(e, e.idle_yaw if e.has_idle_yaw else e.yaw, 1.2, dt); _animate(e, isp, dt, false)
				_place(e, e.yaw)
				continue
		if zombie:
			if not _zombie_skill(e, dt, dist, to): _zombie(e, dt, dist, to, face_yaw)
			_place(e, e.yaw)
			if e.hp < e.max_hp:
				e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + e.H + 0.4 * e.scale, e.pos.z)
				e.bar.set_frac(e.hp / e.max_hp)
			continue
		if e.state == "move":
			var fd := Phys.flow_dir(e.pos.x, e.pos.z)
			if fd != Vector2.ZERO: mvx = fd.x * e.speed; mvz = fd.y * e.speed
			else: mvx = to.x / dist * e.speed; mvz = to.y / dist * e.speed
			_turn_toward(e, face_yaw if (e.los and dist < 34.0) else atan2(mvx, mvz), 6.0, dt)
			if e.los and dist < e.K.range * (float(BOSS_GUN.far) if e.boss else 1.0):
				e.state = "engage"; e.react = (0.15 if e.K.get("melee", false) else randf_range(0.45, 0.9)) * (1.0 - e.diff * 0.35)
				e.seen_t = e.react; e.seen0 = e.react   # (its "!" for as long as it really waits: Hud._noticed)
				if first_met.is_valid() and (crew == null or crew.keeps(e)): first_met.call(e)   # (his kind's first meeting taught once: Main._first_met)
		else:
			e.strafe_t -= dt
			if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = randf_range(0.9, 2.4)
			var fx := to.x / dist; var fz := to.y / dist
			var melee: bool = e.K.get("melee", false)
			if melee: var sp: float = e.K.get("run", 4.3) * (1.0 if dist > stop_dist(e) + 0.2 else 0.0); mvx = fx * sp; mvz = fz * sp
			elif e.K.get("still", false): mvx = 0.0; mvz = 0.0
			else:
				var fwd := 1.0 if dist > e.K.far else (-0.8 if dist < e.K.near else 0.0)
				mvx = (fx * fwd - fz * e.strafe * 0.6) * e.speed * 0.55; mvz = (fz * fwd + fx * e.strafe * 0.6) * e.speed * 0.55
			_turn_toward(e, face_yaw, 9.0 if melee else 7.0, dt)
			e.react -= dt; e.seen_t = maxf(0.0, e.seen_t - dt)
			if (e.no_los > float(NOTICE.lost) or dist > e.K.range + float(NOTICE.past)) and e.fuse <= 0.0:   # (a bomber's lit fuse burns on to its end whether he sees you or not: it stood still where it was, and he walked on with his arms up and his vest flashing to go off far from you whenever he saw you again, 1.76.1, the review's D-10)
				e.state = "move"; e.flame_on = 0.0; e.seen_t = 0.0; e.aim_t = 0.0   # (a sniper's aim let go with you: seen again he aims afresh, his laser the whole 1.3 s before the shot; it went on from what was left, 0.3 to 0.5 s, 1.76.1, D-10)
				if e.laser: e.laser.visible = false
			if e.react <= 0.0 and (e.los or melee) and e.alive and _fight(e, dt, dist): mvx *= 0.4; mvz *= 0.4
			if not e.alive: continue   # a bomber who has just gone off
		if e.vest_light: e.vest_light.visible = fmod(_time * (14.0 if e.fuse > 0.0 else 3.0) + e.walk, 1.0) < 0.45
		e.vel *= exp(-dt * 6.0)
		var blocked := _ground_move(e, mvx + e.vel.x, mvz + e.vel.z, dt)
		if blocked and e.state == "engage": e.strafe *= -1.0
		_animate(e, sqrt(mvx * mvx + mvz * mvz), dt, e.state == "engage")
		_place(e, e.yaw)
		if e.hp < e.max_hp:
			e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + e.H + 0.4 * e.scale, e.pos.z)
			e.bar.set_frac(e.hp / e.max_hp)
	if proj != null: proj.by = null
	if lured: turret.back()
	if ww != null: ww.back()
	if crew != null: crew.back()
	if horde != null: horde.tick(dt)
	if colossus != null: colossus.tick(dt)
	if duel != null: duel.tick(dt)
	_separate()
	for e in list:
		if e.alive and e.mob == null and e.awake and not e.downed and animals.m == null and e.ghost_t <= 0.0 and not e.giant and not (e.herd != null and e.herd.held()): _keep_out(e)   # riding, the animal under you does the shoving
	if animals.m != null and animals.m.alive: animals.seat()
	if robots.world != null: robots.tick(dt)
	if toys.world != null: toys.tick(dt)
	if folk.world != null: folk.tick(dt)
	var cxf := _cam_xf(); var pic := _picture(); ManRig.tally()
	for e in list:   # stage 2's zombies: their bones to the pose just set (ZombieArt: near every frame, further off less often)
		if ww != null: e.gaze = ww.looks(e)   # (바람걸음: no head turns after you)
		if e.zb != null and e.g.visible: e.zb.sync(dt, cxf)
		if e.art != null and e.g.visible: e.art.phone = phone; e.art.sync(dt, cxf)   # (and the rhinos' to where they go and what they are at, 1.98.0)
		if e.animal: e.go = (e.pos - e.was) / dt if dt > 0.0 and e.was.distance_squared_to(e.pos) < 1.0 else Vector3.ZERO; e.was = e.pos
		if e.el != null and e.g.visible: e.el.phone = phone; e.el.sync(dt, cxf, in_picture(e, pic))   # (and the yard's sculpted men's: only of those who can be seen)
	if not steady.is_empty() and player.firm and player.zero_g == steady[3]: player.vel = steady[0]; player.grounded = steady[1]; player.launched = steady[2]
	update_dying(dt)

## the camera the picture is drawn from: your eye, or in 3인칭 the one behind you (View3.pick, 1.95.0)
var vcam: Camera3D = null
func seer() -> Camera3D: return vcam if vcam != null and is_instance_valid(vcam) else cam

## what the picture takes in: [the world as its camera sees it, the sine and the cosine of the way to its right edge and to its top one]
func _picture() -> Array:
	var c := seer()
	if c == null or not c.is_inside_tree() or c.projection != Camera3D.PROJECTION_PERSPECTIVE: return []
	var z := c.get_viewport().get_visible_rect().size; var t := tan(deg_to_rad(c.fov) * 0.5); var wide := z.x / maxf(z.y, 1.0)
	var v := Vector2(t * wide, t) if c.keep_aspect == Camera3D.KEEP_HEIGHT else Vector2(t, t / maxf(wide, 0.01)); var a := atan(v.x); var b := atan(v.y)
	return [c.global_transform.affine_inverse(), sin(a), cos(a), sin(b), cos(b)]
## whether any of him can be in the picture, or of the shadow he throws (which lies a few metres off)
static func in_picture(e: Foe, pic: Array) -> bool:
	if pic.is_empty(): return true
	var p: Vector3 = (pic[0] as Transform3D) * Vector3(e.pos.x, e.pos.y + e.H * 0.5, e.pos.z); var r: float = e.H * 0.8 + (2.6 if e.casts == 1 else 0.3)
	return p.z < r and absf(p.x) * float(pic[2]) + p.z * float(pic[1]) < r and absf(p.y) * float(pic[4]) + p.z * float(pic[3]) < r

## where you look from: a zombie turns its head to it, and its bones wait while it is behind you
func _cam_xf() -> Transform3D:
	return cam.global_transform if cam else Transform3D(Basis.IDENTITY, Vector3(player.pos.x, player.pos.y + Player.EYE, player.pos.z))

## helmets tumbling away, and the fallen tipping over, lying a while, then sinking away (as the browser game's updateDying:
## this goes on once you have fallen too, while the fight itself stands still)
func update_dying(dt: float) -> void:
	for i in range(flying.size() - 1, -1, -1):   # helmets tumbling away
		var f: Array = flying[i]; f[2] += dt; f[1].y -= 12.0 * dt; var n: Node3D = f[0]
		if f.size() > 3: _tumble(f, dt)
		else:
			n.position += (f[1] as Vector3) * dt; n.rotation.x += 10.0 * dt
			if n.position.y <= 0.2: n.position.y = 0.2; f[1] = Vector3(f[1].x * 0.6, absf(f[1].y) * 0.25, f[1].z * 0.6)
		if f[2] > 4.0: n.queue_free(); flying.remove_at(i)
	for i in range(dying.size() - 1, -1, -1):
		var e := dying[i]; e.dead_t += dt
		if e.para and skirmish != null and skirmish.sinks(e, dt): e.el.sync(dt, _cam_xf()); continue   # (최종장2: shot under his parachute, he comes down in it first, 1.110.0)
		if e.big != null: e.big.fall(dt); continue   # (stage 2-2's giant stays where he falls: 1.102.0)
		if e.herd != null and e.herd.held():   # (and one of the dead shot in his hand hangs there till he drops it)
			if e.zb != null: e.zb.sync(dt, _cam_xf())
			continue
		if e.mob != null and not e.vanish:   # stage 2-1: down the heap, to lie where it comes to rest, and stay (1.102.0, Horde.gone)
			var done: bool = horde == null or horde.gone(e, dt)
			if e.zb != null and e.g.visible and not done: e.zb.sync(dt, _cam_xf())
			if done: e.g.queue_free(); e.bar.queue_free(); dying.remove_at(i)
			continue
		if e.toy and e.k.has("dead"):   # stage 5: a toy falls its own way (ToyBreak), and what is left of it is a piece lying about
			if toys.brk.dying(e, dt):
				if not bool(e.k.get("g_taken", false)): e.g.queue_free()
				e.bar.queue_free(); dying.remove_at(i)
				if e.laser: e.laser.queue_free()
			continue
		var t := clampf(e.dead_t / 0.5, 0.0, 1.0); var ease := t * t * (3.0 - 2.0 * t)
		if e.beheaded and e.dead_t >= 0.42 and e.dead_t - dt < 0.42: Snd.play("thud", 1.0, e.pos, true)   # (it stood a moment, Foe.stand; now it lands)
		if e.art != null and not e.vanish:   # a rhino goes down on its side, its own way (RhinoArt.Rig.fall, 1.98.0), and sinks deeper: it is a big one
			if e.dead_t > 3.2: e.pos.y -= dt * 0.95
			e.art.fall(dt, _cam_xf())
			if e.dead_t > 4.8: e.g.queue_free(); e.bar.queue_free(); dying.remove_at(i)
			continue
		if e.vanish: e.g.scale = Vector3.ONE * maxf(0.001, 1.0 - e.dead_t / 0.45) * e.scale; e.dead_t = 99.0 if e.dead_t > 0.45 else e.dead_t
		elif e.el != null: e.el.fall(dt)   # (stage 1's old man goes down his own way, in the others' time: ElderArt.Rig.fall)
		else: e.g.rotation = Vector3(e.fall_dir * ease * 1.45, e.yaw, 0)
		if e.dead_t > 2.6: e.pos.y -= dt * 0.6; e.g.position = e.pos
		if e.zb != null and e.g.visible and e.dead_t <= 3.4: e.zb.sync(dt, _cam_xf())   # (stage 2: limp as it falls)
		if e.dead_t > 3.4:
			e.g.queue_free(); e.bar.queue_free(); dying.remove_at(i)
			if e.laser: e.laser.queue_free()
