class_name PackList
extends RefCounted
## The packs of their own that the web build has beside its own (1.117.0; the final chapter's alone since 1.110.0): GitHub takes no file
## over 100 MiB, and index.pck was at the edge of it. Each is fetched the first time a stage that needs it is begun (StagePack). In every
## other build all of it is in the game like the rest.
## This table alone says what is in which: tools/stage_packs.gd makes them by it, and the web's exclude_filter (export_presets.cfg) names
## the very same lines, in this order (the tests compare them). It names no other script: the tool reads it before the game's are there.
##   st     the stages that need it (their inner numbers)
##   own    what is in it: folders, or the beginnings of names
##   probe  a file of it, to tell whether it is there (a light one: the web has no whole ones)
##   name   what its window calls it, alone and as what is being fetched
## in the repository for a later stage, in no pack and in none of the four builds (export_presets.cfg): the base to be walked and the
## paratroopers of the fight on foot that 최종장2 was from 1.110.0 to 1.119.0 (Store.ST_FIELD)
const KEPT := ["art/field/*", "art/troops/para*"]
const ALL := {
	# 최종장1 and 최종장2: some sixty-one megabytes of models, pictures, sounds and songs
	"final": {"st": [25, 30], "own": ["art/vulcan/*", "art/an2/*", "art/saetbyol/*", "art/singung/*", "art/biho/*", "art/airbase/*", "art/coast/*", "art/troops/airman*", "sounds/s4_*", "sounds/s9_*", "sounds/a2_*", "sounds/f1_*", "sounds/f3_*", "music/f1_*", "music/f3_*"],
		"probe": "art/vulcan/vulcan_low.res", "name": ["최종장", "최종장을"]},
	# 8 and 8-1 (C-39): the man on the throne and his two statues, the war's sounds and songs. 8-2 has nothing of it, and the two hundred's stories
	# (data/) stay with the game, for the roster opens from the main menu
	"korea": {"st": [27, 28], "own": ["art/leader/*", "sounds/w_*", "music/w_*"], "probe": "art/leader/leader_2.res", "name": ["스테이지 8", "스테이지 8을"]},
	# 2-2: its giant, the biggest single file there is (11 MB)
	"giant": {"st": [22], "own": ["art/colossus/*"], "probe": "art/colossus/colossus.res", "name": ["스테이지 2-2", "스테이지 2-2를"]},
}
## which of them a stage needs ("": none)
static func of(stage: int) -> String:
	for k: String in ALL: if (ALL[k].st as Array).has(stage): return k
	return ""
## all that the game's own pack on the web goes without
static func own() -> Array:
	var out := []; for k: String in ALL: out.append_array(ALL[k].own)
	return out
