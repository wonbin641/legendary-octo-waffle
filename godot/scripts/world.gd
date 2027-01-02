class_name World
extends Node3D
## The yard for each stage. Ported from src/04a_world.js and src/04c_stage.js: the same seeded random numbers in the same
## order, so every container, crate and lamp stands where it does in the browser game (tests/run.gd checks this).

const CONT_COLORS := ["8c3a2b", "2c4f7c", "356b45", "c4682a", "7b8288", "2f7a7a", "6a2a35", "b8ab8a"]
const OWNERS := ["YRD", "KJT", "HWS", "SLV", "PRC", "DGN", "TRV", "BNK"]
const STAGE_STYLE := {
	# 6-B, the obsidian altar of the abyss: a caldera of lava under the ribs of a dead lord, the air red with its glow
	16: {"altar": true, "fog": [0.085, 0.028, 0.02], "density": 0.0072, "zenith": [0.035, 0.008, 0.006], "glow": [0.26, 0.06, 0.016], "hemi": ["d08a6a", "3a140a", 0.76], "moon": ["ffa070", 0.62], "lamp": ["ff8a3a", 0.85],
		"seed": 116, "sunOff": [38, 62, -30], "exposure": 1.08},
	# 6-A, the road to the fallen tower: dusk in a dark wood, then the red of the lava caldera under black smoke
	13: {"road": true, "fog": [0.075, 0.03, 0.022], "density": 0.0085, "zenith": [0.03, 0.008, 0.006], "glow": [0.22, 0.05, 0.015], "hemi": ["c9846a", "3a160c", 0.74], "moon": ["ffb27a", 0.6], "lamp": ["ff8a3a", 0.8],
		"seed": 113, "sunOff": [42, 58, 24], "exposure": 1.1},
	# 6-2, the plain of the four banners: a clear afternoon over open grass, a high sun, haze on the hills
	11: {"plain": true, "day": true, "fog": [0.46, 0.55, 0.64], "density": 0.0042, "zenith": [0.15, 0.31, 0.6], "glow": [0.32, 0.24, 0.12], "hemi": ["cfe0f4", "6a7a46", 0.74], "moon": ["fff0d8", 1.05],
		"lamp": ["ffffff", 0.0], "seed": 97, "sunOff": [-52, 66, 38], "exposure": 0.92},
	# 6-1, the elves' Silverwood: dusk under great pale trees, the air blue-green, lanterns and crystals for light
	10: {"wood": true, "fog": [0.026, 0.07, 0.078], "density": 0.011, "zenith": [0.005, 0.016, 0.03], "glow": [0.03, 0.1, 0.1], "hemi": ["86a8b0", "20302a", 0.72], "moon": ["c4e6ff", 0.62], "lamp": ["8ff7ea", 0.62],
		"seed": 91, "sunOff": [-36, 62, -28], "exposure": 1.12},
	# stage 5, the toy room: a sunny bedroom, bright and warm. (1.34.1, the owner's: "the white is too dazzling". Its sky light 0.35
	# and its sun 0.217 where they were 0.5 and 0.62: on the web and the phone the shadowed sun is drawn in a pass of its own and added
	# on the screen, and with those two together every pale thing in the sun came out pure white, walls, floor, the mattresses and the
	# wardrobe, a sixth to two thirds of the screen. Now 1% at most, about a sixth darker, its colours in the sun again)
	# (1.81.0, B-66, the owner's "스테이지5를 2단계인 그래픽100% 달성해", after the owner's video of the room: a golden afternoon. The
	# sun's shadow over the whole room (shadowFar: the east wall keeps the sun out but at the window, its light a warm patch on the
	# floor), warmer light from all round (kept off under things by RoomLight), a soft light from the window's side with no shadow
	# (fill, fillOff: where it comes from) and the colours a little fuller (grade3d: saturation, contrast). The walls a warm beige
	# and the gingham's white a little grey (RoomArt.WALL, RoomTex), as the video's are: with this light they came out near white,
	# 8 to 18% of the glare check's pictures; now 0.4, 0.2 and 1.0%, their mean 0.51, 0.52 and 0.71 as before (aim.tscn)
	9: {"toy": true, "fog": [0.55, 0.62, 0.68], "density": 0.004, "zenith": [0.55, 0.62, 0.68], "glow": [0.0, 0.0, 0.0], "hemi": ["e6d0b4", "e6d0b4", 0.42], "moon": ["ffd6a6", 0.3255], "lamp": ["ffffff", 0.0], "seed": 77, "crates": 24, "sunOff": [30, 60, 34], "exposure": 0.95,
		"fill": ["fff0dc", 0.14], "fillOff": [1.0, 0.45, 0.25], "shadowFar": 220.0, "grade3d": [1.14, 1.06]},
	# 5-1, the kitchen (1.87.0): the toy room's way of lighting a room at toy size (its own sun, here from the east over the sink,
	# and the light from all round), cooler and brighter as a kitchen's white walls and tiles make it. By the glare rule (aim.tscn's
	# measure, from seven places in it: under 3% of the screen near white) its whites are a matte paint's (KitchenArt.WHITE_CAP)
	# and its sun 0.15 where it was 0.3255 as the room's: on the compatibility renderer its pale tiles, marble and the fridge's top
	# in the sun came out near white, a tenth to a half of the screen (now 0.6% at most). Forward+ adds no pass of its own for the
	# sun, so there its sun is fplusSun times that, 0.81 (the room's TOY_FPLUS_SUN made it 0.45 and the kitchen a dimmer one than
	# the web's; with this the two pictures' mean brightness within 0.02 of each other, 0.7% near white at most)
	17: {"toy": true, "fog": [0.6, 0.66, 0.7], "density": 0.004, "zenith": [0.6, 0.66, 0.7], "glow": [0.0, 0.0, 0.0], "hemi": ["ece4d6", "ece4d6", 0.44], "moon": ["fff0da", 0.15], "fplusSun": 5.4, "lamp": ["ffffff", 0.0], "seed": 171, "crates": 24, "sunOff": [44, 60, 16], "exposure": 0.9,
		"fill": ["e6eeff", 0.15], "fillOff": [-1.0, 0.5, 0.3], "shadowFar": 220.0, "grade3d": [1.1, 1.05]},
	# 5-2, the bathroom (1.89.0; 5-3 till 1.92.0): the toys' world indoors, by day, lit as the kitchen is: the sun from the east through the
	# frosted window over the bath (its glass casts no shadow: the sun's patch on the bath and the floor by it), the room's light
	# from all round (kept off under the vanity, in the shower and behind the toilet's wall: RoomLight), a soft cool fill. By the
	# glare rule (aim.tscn: under 3% of the screen near white) its white things, the porcelain, the enamel, the tiles and the
	# towels, are a matte paint's at most (BathArt.WHITE_CAP)
	19: {"toy": true, "fog": [0.6, 0.66, 0.7], "density": 0.004, "zenith": [0.6, 0.66, 0.7], "glow": [0.0, 0.0, 0.0], "hemi": ["e8e6de", "e8e6de", 0.44], "moon": ["fff0da", 0.15], "fplusSun": 5.4, "lamp": ["ffffff", 0.0], "seed": 191, "crates": 24, "sunOff": [44, 60, -2], "exposure": 0.9,
		"fill": ["e6eeff", 0.15], "fillOff": [-1.0, 0.5, 0.3], "shadowFar": 220.0, "grade3d": [1.1, 1.05]},
	# 5-3, the living room (1.90.0, the owner's guide): the toys' world at dusk, the only one not by day: the sun low in the west
	# (12.6 degrees up) through the two west windows, its patches lying long across the floor to the hearth; a warm haze, an
	# apricot sky light over a violet one, a cool bounce from the TV's side. Its fire, its TV and its arc lamp are lights of their
	# own (LivingFx, none casting shadows), and the ceiling casts the sun's shadow (RoomArt.ceil_shadow: a sun this low came in
	# over the walls through it). The guide's sky light 0.40 and exposure 0.92 left the glare test's views at a mean of 0.16 to
	# 0.31 against its floor of 0.30 (the room's walnut, velvet and green panelling are dark): 1.2 and 1.08, its darkest view
	# (on the mantel) 0.32, 1% of a view near white at most. More exposure than that and the sun's patches and the lamps'
	# shades went white first (2.6% at 1.25) (1.90.0)
	20: {"toy": true, "fog": [0.56, 0.47, 0.44], "density": 0.0045, "zenith": [0.36, 0.33, 0.45], "glow": [0.09, 0.05, 0.01], "hemi": ["f3c79b", "8a7c8e", 1.2], "moon": ["ffab5e", 0.42], "fplusSun": 3.4, "lamp": ["ffffff", 0.0], "seed": 201, "crates": 24, "sunOff": [-84, 19.4, 21], "exposure": 1.08,
		"fill": ["b9c6ff", 0.12], "fillOff": [1.0, 0.4, -0.2], "shadowFar": 240.0, "grade3d": [1.12, 1.04]},
	# 1-2 and 1-1 (1.85.0, B-73, the owner's "1-1,1-2는 푸른새벽,비온뒤 밤에서 '일반'으로 바꿔"): their own yards as before
	# (seeds 11 and 19, laid out as the browser game's), drawn as the owner's file draws the docks in its plain mood, "원본 밤"
	# (the original night, "Moods (original night + …)" in the file): a dark, clear night with no weather of its own, the
	# moon dimmer (0.42) and the lamps (ffa548, 1.85) the docks' light, the wet asphalt (rough 0.93: hardly a shine), the
	# lamplight's cones and pools between the other moods' (0.10, 0.75), the stars out (0.82), mist motes in the air. The rest
	# of their numbers as stage 1's (the city's light, the finishing pass, the occlusion: the file's whatever its mood).
	# 1.83.0 to 1.84.0 (B-70): 1-2 in the file's "비 온 뒤 밤" and 1-1 in its "푸른 새벽"; until 1.83.0 the browser
	# game's (BROWSER_DOCKS)
	5: {"ultra": true, "mood": "night", "fog": [0.026, 0.033, 0.052], "density": 0.016, "zenith": [0.006, 0.008, 0.017], "horizon": [0.026, 0.033, 0.052], "glow": [0.06, 0.036, 0.022],
		"cloud": [0.06, 0.08, 0.13], "hemi": ["5d6f96", "2b2420", 0.62], "moon": ["a8bcff", 0.42], "lamp": ["ffa548", 1.85], "exposure": 1.15,
		"seed": 11, "crates": 40, "singles": 14, "empty": 0.12, "fill": ["ffb578", 0.14], "fillOff": [45, 22, 55],
		"water": [[0.012, 0.028, 0.052], [0.75, 0.58, 0.35]], "cone": 0.10, "pool": 0.75, "rough": 0.93, "stars": 0.82,
		"post": {"threshold": 0.68, "knee": 0.18, "strength": 0.62, "vig": 0.52, "sat": 1.12, "split": 1.0, "curve": 0.18}, "ao": [0.92, 1.4, 48.0, 50.0, 0.85]},
	24: {"ultra": true, "mood": "night", "fog": [0.026, 0.033, 0.052], "density": 0.014, "zenith": [0.006, 0.008, 0.017], "horizon": [0.026, 0.033, 0.052], "glow": [0.06, 0.036, 0.022],   # (1-3, 1.107.0: the same night, DuelRing)
		"cloud": [0.06, 0.08, 0.13], "hemi": ["5d6f96", "2b2420", 0.62], "moon": ["a8bcff", 0.42], "lamp": ["ffa548", 1.85], "exposure": 1.15,
		"seed": 24, "crates": 24, "singles": 8, "empty": 0.12, "fill": ["ffb578", 0.14], "fillOff": [45, 22, 55],
		"water": [[0.012, 0.028, 0.052], [0.75, 0.58, 0.35]], "cone": 0.10, "pool": 0.75, "rough": 0.93, "stars": 0.82,
		"post": {"threshold": 0.68, "knee": 0.18, "strength": 0.62, "vig": 0.52, "sat": 1.12, "split": 1.0, "curve": 0.18}, "ao": [0.92, 1.4, 48.0, 50.0, 0.85]},
	6: {"ultra": true, "mood": "night", "fog": [0.026, 0.033, 0.052], "density": 0.016, "zenith": [0.006, 0.008, 0.017], "horizon": [0.026, 0.033, 0.052], "glow": [0.06, 0.036, 0.022],
		"cloud": [0.06, 0.08, 0.13], "hemi": ["5d6f96", "2b2420", 0.62], "moon": ["a8bcff", 0.42], "lamp": ["ffa548", 1.85], "exposure": 1.15,
		"seed": 19, "crates": 40, "singles": 12, "empty": 0.1, "fill": ["ffb578", 0.14], "fillOff": [45, 22, 55],
		"water": [[0.012, 0.028, 0.052], [0.75, 0.58, 0.35]], "cone": 0.10, "pool": 0.75, "rough": 0.93, "stars": 0.82,
		"post": {"threshold": 0.68, "knee": 0.18, "strength": 0.62, "vig": 0.52, "sat": 1.12, "split": 1.0, "curve": 0.18}, "ao": [0.92, 1.4, 48.0, 50.0, 0.85]},
	# stage 8 (1.117.0, the owner's: the map of Korea, Korea): noon of a clear day, a thin blue haze far out over the sea
	27: {"day": true, "korea": true, "fog": [0.56, 0.70, 0.80], "density": 0.0036, "zenith": [0.10, 0.27, 0.60], "glow": [0.0, 0.0, 0.0], "hemi": ["d2e2f2", "8a8a68", 0.85], "moon": ["fff1da", 1.05], "exposure": 0.9,
		"lamp": ["ffffff", 0.0], "seed": 815, "sunOff": [-36, 58, 26], "crates": 40, "shadowFar": 260.0, "meet": true},
	# stage 8-1 (1.117.0, the owner's: the 주석궁, Palace): late in a clear afternoon, the sun low in the south-west on its front, the air gold
	28: {"day": true, "palace": true, "fog": [0.80, 0.70, 0.58], "density": 0.00095, "zenith": [0.16, 0.30, 0.55], "glow": [0.16, 0.08, 0.02], "hemi": ["cfd8e6", "8f7a62", 0.72], "moon": ["ffd9a2", 1.35], "exposure": 0.95,
		"lamp": ["ffdcaa", 1.5], "seed": 826, "sunOff": [-42, 40, 52], "crates": 0, "shadowFar": 220.0},
	# stage 8-2 (1.117.0, the owner's: the 내무반, Barracks): morning through the windows, the strip lights on
	29: {"day": true, "barracks": true, "fog": [0.72, 0.80, 0.86], "density": 0.003, "zenith": [0.16, 0.36, 0.68], "glow": [0.0, 0.0, 0.0], "hemi": ["f2efe6", "a89a80", 0.95], "moon": ["fff0d2", 0.9], "exposure": 0.95,
		"lamp": ["fff4de", 0.8], "seed": 827, "sunOff": [-30, 42, 34], "crates": 0, "ao": [0.35, 0.8, 30.0, 40.0, 0.6]},
	# the village: deep blue night, a big moon, fires flickering orange
	2: {"fog": [0.018, 0.024, 0.04], "density": 0.019, "zenith": [0.004, 0.007, 0.02], "glow": [0.07, 0.03, 0.008], "hemi": ["4c5c86", "1a1914", 0.42], "moon": ["c4d6ff", 0.62], "lamp": ["ff7a30", 2.6],
		"seed": 23, "crates": 46, "fire": true, "sunOff": [-40, 49, -49]},
	# 2-1, the wall (1.102.0, the owner's video of it): an overcast day, its haze over the field; the sun behind the thin cloud
	# at your back, so that the wall's outer face and what heaps up at it stand in shade and the open ground lies pale before you
	21: {"day": true, "rampart": true, "fog": [0.54, 0.56, 0.55], "density": 0.0064, "horizon": [0.60, 0.62, 0.60], "zenith": [0.33, 0.37, 0.41], "glow": [0.30, 0.27, 0.20], "hemi": ["d3dce2", "8b7c62", 0.9], "moon": ["fff0d6", 0.72], "exposure": 0.9,
		"lamp": ["ffffff", 0.0], "seed": 211, "sunOff": [22, 52, 40]},
	# 2-N, the wall again as the sun goes down (1.107.0): it is low in the west, along the field, and lies copper on whatever comes
	23: {"day": true, "rampart": true, "endless": true, "fog": [0.40, 0.27, 0.20], "density": 0.0058, "horizon": [0.72, 0.42, 0.24], "zenith": [0.13, 0.15, 0.26], "glow": [0.62, 0.30, 0.10], "hemi": ["a9a6c4", "7a5a40", 0.62], "moon": ["ffb878", 1.0], "exposure": 0.92,
		"lamp": ["ffd9a0", 1.6], "seed": 211, "sunOff": [-62, 24, -30]},
	# 2-2, the ruined city (1.102.0, the owner's picture of him over it and the video of him in its street): a storm at dusk, its
	# one bright hole in the north-west behind him (RuinsArt.PATCH: the light comes from there, so what faces you is lit by the
	# grey sky and the fires), the towers gone in the haze, rain, lightning
	22: {"day": true, "ruins": true, "fire": true, "fog": [0.225, 0.268, 0.282], "density": 0.0102, "horizon": [0.225, 0.268, 0.282], "zenith": [0.03, 0.04, 0.05], "glow": [0.1, 0.1, 0.08], "hemi": ["93a5b2", "37342f", 0.85], "moon": ["c3d6de", 0.8], "exposure": 1.1,
		"lamp": ["ff8a3c", 1.9], "seed": 227, "sunOff": [-34, 42, -60]},
	# 최종장1, the air base by the sea (1.110.0, the owner's): early morning, the sun low over the water at your right, a thin
	# haze that takes what is a kilometre off by half; seen as far as three (far)
	25: {"day": true, "airbase": true, "fog": [0.705, 0.760, 0.812], "density": 0.00080, "horizon": [0.60, 0.68, 0.74], "zenith": [0.13, 0.25, 0.46], "glow": [0.10, 0.08, 0.05], "hemi": ["bcd3ee", "6d6852", 0.92], "moon": ["ffe2bb", 2.05], "exposure": 0.95,
		"lamp": ["ffffff", 0.0], "seed": 231, "sunOff": [80.66, 40.67, -42.89], "shadowFar": 46.0, "near": 0.12, "far": 3000.0},
	# (Store.ST_FIELD, 1.110.0) the same morning, the same base, on foot in it (Field); its live shadow reaches further
	26: {"day": true, "airbase": true, "field": true, "fog": [0.705, 0.760, 0.812], "density": 0.00080, "horizon": [0.60, 0.68, 0.74], "zenith": [0.13, 0.25, 0.46], "glow": [0.10, 0.08, 0.05], "hemi": ["bcd3ee", "6d6852", 0.92], "moon": ["ffe2bb", 2.05], "exposure": 0.95,
		"lamp": ["ffffff", 0.0], "seed": 241, "sunOff": [80.66, 40.67, -42.89], "shadowFar": 72.0, "near": 0.06, "far": 3000.0, "ao": [0.55, 0.9, 34.0, 40.0, 0.45]},   # (ao weaker than elsewhere: what stands still has its shade baked)
	# 최종장2, the bluff over the night sea (1.121.0, the owner's: "발칸 야간사격"): snow clouds, no moon; what lights it is what burns
	# there (NightSky, through lit_by and haze_to: hemi, moon and fog here are only what it begins from). stand: the shadows fall on a hilltop
	30: {"airbase": true, "coast": true, "fog": [0.020, 0.026, 0.036], "density": 0.00062, "horizon": [0.030, 0.038, 0.050], "zenith": [0.012, 0.016, 0.024], "glow": [0.0, 0.0, 0.0], "hemi": ["2a3442", "14130f", 0.35], "moon": ["ffd9a0", 0.0], "exposure": 1.0,
		"lamp": ["ff3b22", 0.0], "seed": 251, "sunOff": [-30.0, 60.0, -90.0], "stand": 15.0, "shadowFar": 60.0, "near": 0.06, "far": 3000.0, "ao": [0.55, 0.9, 34.0, 40.0, 0.45]},
	# inside the spaceship: gold and brass in warm lamplight (1.107.0, the owner's corridor; until then dark plating in a cold blue-white
	# light). These light what moves there and the crates; the ship itself is lit by its own maps (ShipArt), softer since 1.121.0, the
	# owner's: "지금 우주선 화면이 너무 눈부셔. 그래서 적이 잘 안보여. 개선해줘". From then on who moves there is lit whiter and stronger than
	# the ship, from below too, so that they stand out of its gold; only what is truly bright gets a haze (post), a gun's flash is weaker (flash)
	4: {"indoor": true, "ship": true, "fog": [0.030, 0.017, 0.007], "density": 0.0075, "zenith": [0.004, 0.006, 0.012], "glow": [0.02, 0.03, 0.05], "hemi": ["e8ebf0", "a89f96", 1.40], "moon": ["fffaf0", 1.0], "lamp": ["ffead0", 0.75],
		"seed": 61, "crates": 24, "sunOff": [-18, 70, 22], "exposure": 1.12, "flash": 0.6, "post": {"threshold": 0.86, "knee": 0.08, "strength": 0.34, "vig": 0.5, "sat": 1.05}},
	# the sealed lab: cold fluorescent light from above, a pale tiled floor
	3: {"indoor": true, "lab": true, "ride": true, "fog": [0.02, 0.026, 0.032], "density": 0.008, "zenith": [0.004, 0.006, 0.01], "glow": [0.02, 0.03, 0.04], "hemi": ["dfe8f0", "5a6066", 0.95], "moon": ["f4f8ff", 0.95], "lamp": ["e6f2ff", 2.2],
		"seed": 41, "crates": 40, "sunOff": [-12, 70, 18], "exposure": 1.08},
	# 3-2: the same lab on the night shift: a little cooler and dimmer, another layout of crates
	8: {"indoor": true, "lab": true, "ride": true, "seq": true, "fog": [0.016, 0.022, 0.03], "density": 0.009, "zenith": [0.004, 0.006, 0.01], "glow": [0.02, 0.03, 0.04], "hemi": ["d4e0f0", "4e5660", 0.85], "moon": ["e8f0ff", 0.85], "lamp": ["d8e8ff", 2.0],
		"seed": 43, "crates": 40, "sunOff": [-12, 70, 18], "exposure": 1.02},
	# 3-1: the old safari at golden hour, a low sun, warm haze over the grass
	7: {"day": true, "savanna": true, "ride": true, "fog": [0.30, 0.25, 0.17], "density": 0.0058, "zenith": [0.10, 0.20, 0.42], "glow": [0.55, 0.28, 0.08], "hemi": ["b0c4e0", "6b5a3a", 0.62], "moon": ["ffd7a8", 1.0], "exposure": 0.82,
		"lamp": ["ffffff", 0.0], "seed": 41, "sunOff": [-70, 38, 25], "crates": 46},
	# stage 1 (1.82.0, B-69, the owner's "스테이지1맵 이 첨부파일대로 해. 최고화질로 해." with the file Stage1_Map_Ultra.md): the
	# same yard drawn as that file draws it, in its first mood, a snowy night (YardUltra): its sky's horizon, clouds and their
	# tint; ten lamp lights (YardUltra.LIGHTS) and a faint warm light from the city (fill, from fillOff, no shadow); its sea
	# (deep colour, glints of the lamps), the cones and pools of lamplight, and its own finishing pass (post) and occlusion (ao:
	# radius, intensity, reach, reach on the screen, strength). (1.83.0) Its mood named ("snow": YardUltra.snowy), with the
	# ground's roughness (rough, the file's asphaltRough) and how bright its stars show (stars), as 1-1's and 1-2's moods
	1: {"ultra": true, "mood": "snow", "rough": 0.90, "stars": 0.42, "fog": [0.055, 0.068, 0.098], "density": 0.0152, "zenith": [0.014, 0.022, 0.044], "horizon": [0.062, 0.076, 0.112], "glow": [0.16, 0.10, 0.065],
		"cloud": [0.20, 0.24, 0.34], "hemi": ["a6bcdf", "454e5e", 0.92], "moon": ["d8e6ff", 0.62], "lamp": ["ffad54", 2.35], "exposure": 1.18,
		"seed": 7, "crates": 40, "singles": 12, "empty": 0.1, "fill": ["ffb578", 0.14], "fillOff": [45, 22, 55],
		"water": [[0.018, 0.036, 0.068], [0.95, 0.72, 0.45]], "cone": 0.16, "pool": 0.82,
		"post": {"threshold": 0.68, "knee": 0.18, "strength": 0.62, "vig": 0.52, "sat": 1.12, "split": 1.0, "curve": 0.18}, "ao": [0.92, 1.4, 48.0, 50.0, 0.85]},
}

## 1-1 and 1-2 as the browser game drew them, and this port until 1.83.0 (the owner's file's moods since: STAGE_STYLE; its
## plain "원본 밤" since 1.85.0, the file's own take on this night). No
## stage is drawn so now; the checks of the browser game's picture (tests/run.gd, "E: the browser game's picture") build
## 1-2 so (browser_docks) and hold that yard to what the browser game's three.js drew
const BROWSER_DOCKS := {
	# 1-2: the same docks later that night, a little colder, laid out differently
	5: {"fog": [0.024, 0.031, 0.052], "density": 0.016, "zenith": [0.005, 0.008, 0.019], "glow": [0.05, 0.03, 0.03], "hemi": ["5a6c98", "2a2422", 0.6], "moon": ["a8bcff", 0.44], "lamp": ["ffb060", 1.8], "seed": 11, "crates": 40, "singles": 14, "empty": 0.12},
	# 1-1: the docks again, another night, another layout, mist over the water
	6: {"fog": [0.03, 0.034, 0.05], "density": 0.018, "zenith": [0.007, 0.008, 0.016], "glow": [0.07, 0.04, 0.024], "hemi": ["5f6f92", "2b2420", 0.6], "moon": ["b0c0ff", 0.42], "lamp": ["ffa040", 1.85], "seed": 19, "crates": 40, "singles": 12, "empty": 0.1},
}
## (tests) build 1-1 and 1-2 as the browser game drew them (BROWSER_DOCKS), not as they are played
static var browser_docks := false

## the browser game's seeded generator (mulberry32), bit for bit
class Rng:
	var s: int
	func _init(seed_: int) -> void: s = seed_ & 0xFFFFFFFF
	func next() -> float:
		s = (s + 0x6D2B79F5) & 0xFFFFFFFF
		var t := ((s ^ (s >> 15)) * (1 | s)) & 0xFFFFFFFF
		t = ((t + (((t ^ (t >> 7)) * (61 | t)) & 0xFFFFFFFF)) & 0xFFFFFFFF) ^ t
		return float((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0
	func rng(a: float, b: float) -> float: return a + next() * (b - a)

var style: Dictionary = STAGE_STYLE[1]
var group: Node3D = null
var crates: Array = []      # {idx, hp, x, z, y, dead, b}
var crate_mm: MultiMesh = null
var crate_mmi: MultiMeshInstance3D = null; var crate_xf: Array = []   # the crates' node and where each one stands
var _crate_dirty := false   # a crate broke this frame: the crates are drawn again at its end
var lamps: Array = []       # {x, y, z}
var blink: Array = []
var lights: Array[OmniLight3D] = []
var moon: DirectionalLight3D
var env: Environment
var sky_mat: ShaderMaterial
var fog_mat: ShaderMaterial
var grade: Grade = null   # the computer's finishing pass, tuned per stage
var picture: Picture = null   # the 3D picture of its own (main makes it)
var plot: Lawn.Plot = null    # what the stage said of its ground, for the short grass of 최고 (Lawn, 1.106.0), and the grass itself
var lawn: Lawn = null
var moon_shadow: MoonShadow          # the moon's shadow picture (see MoonShadow)
var shadow_mat: ShaderMaterial       # and the layer that lays it over the frame
var tame: TameLine                   # (1.104.0) the green line round the animals you have tamed: 3, 3-1, 3-2
var shadow_fur: ShaderMaterial       # (1.103.0) its second pass, over the lion and the rhino (MoonShadow.FUR), where there are any, and the docks' broken cranes (1.121.0)
var shadow_layer: MeshInstance3D
var ao: AoView                       # the computer's ambient occlusion (see AoView), and its layer
var ao_mat: ShaderMaterial
var ao_layer: MeshInstance3D
var use_ao := true                   # phones go without, as the browser game's
var phone := false                   # a phone or a tablet (main): it has no quality ladder, so what is lighter at 낮음 asks this too (1.107.0)
var hand_root: Node = null           # the gun in hand: its drawn things go on their own render layer
static var shadow_map_size := 2048   # as the browser game's computer setting; phones use 1024 there and here
var caster_roots: Array = []         # drawn things added under these cast the moon's shadow (people, animals, robots, loot)
var fog_layer: MeshInstance3D
var hemi_up: DirectionalLight3D
var hemi_dn: DirectionalLight3D
var fill: DirectionalLight3D   # (1.81.0: stage 5's light from the window's side)
var _shadow_off: Array = [-30, 50, -20]
var lamp_scale := 1.0   # 0 puts the lamp lights out (pictures that compare light by light)
var _fresh: Array = []   # drawn things added since the last frame, to be given three.js's material rules (Gfx.three_like)
const LAMP_K := 2.944        # Godot energy per unit of three.js intensity, with this range and falloff
const LAMP_RANGE := 26.75
const LAMP_ATTEN := 0.82
var start := {"x": 0.0, "z": 6.0, "yaw": 0.0}
var spawns: Array = []
var _lamp_t := 0.0
var on_crate: Callable = Callable()   # called with the crate when one breaks
var fx: Fx = null
var toy = null   # stage 5's place: ToyRoom (the room, 9), ToyKitchen (the kitchen, 5-1, 1.87.0), ToyBathroom (the bathroom, 5-2, 1.89.0) or ToyLiving (the living room, 5-3, 1.90.0); each has the same build, update, train and gimmicks
var toy_tm = null   # stage 5's team mode (ToyMatch) to build into the room, or null for the sweep
var wood: ElfWood = null   # stage 6-1: the elves' Silverwood and the Archmage's tower
var plain: BannerPlain = null   # stage 6-2: the plain of the four banners
var road: DemonRoad = null      # stage 6-A: the road to the fallen tower
var altar: Caldera = null       # stage 6-B: the obsidian altar of the abyss
const TOY_FPLUS_SUN := 3.0   # (the toy room's sun on Forward+: see build_stage)
var village: Village = null
var rampart: Rampart = null   # stage 2-1's wall (1.102.0)
var korea: Korea = null   # stage 8's map of Korea (1.117.0)
var palace: Palace = null     # stage 8-1's palace (1.117.0)
var barracks: Barracks = null   # stage 8-2's barracks (1.117.0)
var ruins: Ruins = null       # stage 2-2's ruined city (1.102.0)
var airbase: Airbase = null   # 최종장1's air base (1.110.0)
var field: Field = null       # the same base, on foot (Store.ST_FIELD, 1.110.0)
var lab: Lab = null
var ship: Ship = null
var safari: Safari = null
var steady := false   # pictures beside the browser game's: lamps and fires at their mean brightness, no flicker
var built := 0        # the stage last built (build_stage)
var hooks: Array = []   # the gantry cranes' trolleys' undersides, where their ropes hang from (the 초기화면's crane: title_hook)
var title_buzz := false   # behind the 초기화면 (main, 1.75.0): the lamps hum, and one of them now and then catches twice
var fire_mats: Array = []   # the village's flames, embers and smoke (their time is set each frame)
var _backdrop_blink: Array = []
var _tex := {}
var dome: MeshInstance3D   # the sky dome (sky_mat, or the docks' YardUltra.sky)
var ultra: YardUltra = null   # (1.82.0) the docks' night round the yard as the owner's file draws it (stage 1, and 1-1 and 1-2 since 1.83.0), built the first time one of them is
var _ultra_on := false
var wrecks: Array[CraneWreck] = []   # (1.121.0) the docks' broken cranes, one for each that stands there
var prints: BootPrints = null   # (1.85.0) your boot prints in stage 1's snow, made the first time it is built
var _ao_strength := 0.9   # the AO layer's strength (AoView.tune)
var _ao_mul := 0.0        # what the see-through things were last told of it (the global yard_ao_mul)
var _air: Array = []   # what drifts in the docks' air: stage 1's two layers of falling snow, or 1-1's and 1-2's mist motes (1.83.0)
var _lamp_n := 6   # how many of the lamp lights the stage uses (stage 1: YardUltra.LIGHTS), and their falloff (Godot's energy per
var _lamp_fit: Array = [LAMP_K, LAMP_RANGE, LAMP_ATTEN]   # unit of three.js intensity, the range, the attenuation)

func _ready() -> void:
	# the picture as three.js r128 drew it (see Gfx): tone mapped inside each material, fog laid over the finished colours
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color("0b0f1a")   # the browser game's clear colour: only past the far plane
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = Gfx.TONE_WHITE; env.tonemap_exposure = Gfx.exposure(1.15)
	# Godot's own fog, for see-through things only: the browser game's FogExp2 is 1 - exp(-(d z)^2), which smoothstep(0, sqrt(3)/d)
	# follows within 0.05
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 0.0; env.fog_depth_curve = 1.0; env.fog_density = 1.0; env.fog_sky_affect = 0.0
	env.glow_enabled = false   # glow moves tone mapping into a pass after the fog layer has blended; the browser game's bloom is Grade's
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	# the sky dome, drawn after the fog layer (it takes none). The browser game's is a sphere 380 m round the middle of the map;
	# here it goes with the eye (_process) and is a little bigger (SKY_K): from the edge of a wide map its far side was out of
	# sight, and a black hole stood over the hills there (3-1's, found in 1.98.0). Its shaders draw it behind everything whatever
	# its size (Gfx.SKY_BACK, 1.99.1)
	sky_mat = ShaderMaterial.new(); sky_mat.shader = Gfx.sky_shader(); sky_mat.render_priority = Gfx.PRIO_SKY
	var sm := SphereMesh.new(); sm.radius = 380.0; sm.height = 760.0; sm.radial_segments = 32; sm.rings = 16
	dome = MeshInstance3D.new(); dome.name = "Sky"; dome.mesh = sm; dome.material_override = sky_mat; dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dome.custom_aabb = AABB(Vector3(-400, -400, -400), Vector3(800, 800, 800)); dome.scale = Vector3.ONE * SKY_K; add_child(dome)
	# the fog layer over everything solid
	fog_mat = ShaderMaterial.new(); fog_mat.shader = Gfx.fog_shader(); fog_mat.render_priority = Gfx.PRIO_FOG
	var fq := QuadMesh.new(); fq.size = Vector2(2, 2)
	fog_layer = MeshInstance3D.new(); fog_layer.name = "FogLayer"; fog_layer.mesh = fq; fog_layer.material_override = fog_mat
	fog_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fog_layer.extra_cull_margin = 16384.0; add_child(fog_layer)
	# three.js's hemisphere light, sky colour from above and ground colour from below, mixed by the surface's slope:
	# the middle of the two as ambient light, and half their difference as a light straight down and a negative one straight up
	hemi_up = DirectionalLight3D.new(); hemi_up.rotation = Vector3(-PI / 2, 0, 0); hemi_up.light_specular = 0.0; hemi_up.shadow_enabled = false; add_child(hemi_up)
	hemi_dn = DirectionalLight3D.new(); hemi_dn.rotation = Vector3(PI / 2, 0, 0); hemi_dn.light_specular = 0.0; hemi_dn.shadow_enabled = false; hemi_dn.light_negative = true; add_child(hemi_dn)
	# the moon lights in the main pass; its shadow comes from MoonShadow (only stage 5, this port's own room, keeps Godot's)
	moon = DirectionalLight3D.new(); moon.shadow_enabled = false; moon.light_specular = 1.0; moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 80.0; moon.shadow_bias = 0.06; moon.shadow_normal_bias = 1.5; add_child(moon)
	# (1.81.0) stage 5's soft light from the window's side: no shadow, no shine (its style's "fill"); off elsewhere
	# (1.82.0) and stage 1's faint warm light from the city, as the owner's file has it
	fill = DirectionalLight3D.new(); fill.light_specular = 0.0; fill.shadow_enabled = false; fill.visible = false; add_child(fill)
	moon_shadow = MoonShadow.new(); add_child(moon_shadow); moon_shadow.setup(shadow_map_size)
	shadow_mat = ShaderMaterial.new(); var ssh := Shader.new(); ssh.code = MoonShadow.LAYER_SHADER % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL]; shadow_mat.shader = ssh; shadow_mat.render_priority = Gfx.PRIO_SHADOW
	shadow_fur = ShaderMaterial.new(); var fsh := Shader.new(); fsh.code = ssh.code.replace("compare_greater, 2;", "compare_equal, %d;" % MoonShadow.FUR); shadow_fur.shader = fsh; shadow_fur.render_priority = Gfx.PRIO_SHADOW
	_shade_set("shadow_map", moon_shadow.get_texture()); _shade_set("map_size", float(shadow_map_size)); _shade_set("flip", 1.0)
	_shade_set("lamp_range", LAMP_RANGE); _shade_set("lamp_atten", LAMP_ATTEN)
	var sq := QuadMesh.new(); sq.size = Vector2(2, 2)
	shadow_layer = MeshInstance3D.new(); shadow_layer.name = "ShadowLayer"; shadow_layer.mesh = sq; shadow_layer.material_override = shadow_mat
	shadow_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; shadow_layer.extra_cull_margin = 16384.0; add_child(shadow_layer)
	ao = AoView.new(); add_child(ao); ao.setup(); ao.make_blur(self)
	ao_mat = ShaderMaterial.new(); var ash := Shader.new(); ash.code = AoView.APPLY_SHADER % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL, Gfx.SHOWN_GLSL]; ao_mat.shader = ash; ao_mat.render_priority = Gfx.PRIO_AO
	ao_mat.set_shader_parameter("ao_tex", ao.blur_v.get_texture())
	RenderingServer.global_shader_parameter_set("yard_ao_tex", ao.blur_v.get_texture())   # (1.82.0: stage 1's own see-through things read it too, Gfx.SHOWN_GLSL)
	var aq := QuadMesh.new(); aq.size = Vector2(2, 2)
	ao_layer = MeshInstance3D.new(); ao_layer.name = "AoLayer"; ao_layer.mesh = aq; ao_layer.material_override = ao_mat
	ao_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ao_layer.extra_cull_margin = 16384.0; add_child(ao_layer)
	tame = TameLine.new(); add_child(tame); tame.setup(self)   # (1.104.0: the green line round the animals you have tamed)
	# the full-screen layers and the sky are for the main camera only (the shadow and occlusion cameras would run them too)
	for n: VisualInstance3D in [shadow_layer, fog_layer, ao_layer, dome]: n.layers = 1 << (Gfx.MAIN_ONLY - 1)
	# (1.107.0) none of these is for the ship's insides, whose light was traced beforehand (ShipArt); on Forward+ the moon is, for the
	# shade of what moves under it
	for l: DirectionalLight3D in [hemi_up, hemi_dn, fill] + ([] if Gfx.fplus else [moon]): l.light_cull_mask = 0xFFFFF ^ (1 << (Gfx.BAKED - 1))
	# the lamps: three.js point lights reaching 30 m with (1 - d/30)^2; Godot's falloff fitted to it from 6 to 30 m (within 0.035, 0.012 past 8 m).
	# Six of them go to the six lamps nearest you; stage 1 as the owner's file draws it has ten (1.82.0: YardUltra.LAMP)
	for i in YardUltra.LIGHTS:
		var l := OmniLight3D.new(); l.omni_range = LAMP_RANGE; l.omni_attenuation = LAMP_ATTEN; l.light_energy = 0.0; l.shadow_enabled = false; l.light_specular = 0.5; l.light_cull_mask = 0xFFFFF ^ (1 << (Gfx.LAMPLESS - 1)) ^ (1 << (Gfx.BAKED - 1)); add_child(l); lights.push_back(l)   # (gloss 0.5 is the physical amount for a point light, doubled inside; 1.0 for the moon)
	get_tree().node_added.connect(_on_node_added)
	_tex.asphalt = Gfx.asphalt_tex(); _tex.concrete = Gfx.concrete_tex(); _tex.crate = Gfx.crate_tex()
	_tex.pool = Gfx.glow_tex(Color(1, 0.784, 0.549, 0.5), Color(1, 0.627, 0.314, 0.16))
	_build_backdrop()

## (1.105.0) the shadow layer and its picture as 낮음 has them on a computer drawn with OpenGL (MoonShadow's calm and
## LIGHT_SHADER), or as everywhere else
var _shade_code: Array = []   # [the whole one's two shaders, the light one's two]
var shade_light := false
func set_shade_light(on: bool) -> void:
	moon_shadow.be_calm(on)
	if on == shade_light: return
	shade_light = on
	if _shade_code.is_empty():
		var a := Shader.new(); a.code = MoonShadow.light_code(); var b := Shader.new(); b.code = a.code.replace("compare_greater, 2;", "compare_equal, %d;" % MoonShadow.FUR)
		_shade_code = [shadow_mat.shader, shadow_fur.shader, a, b]
	shadow_mat.shader = _shade_code[2 if on else 0]; shadow_fur.shader = _shade_code[3 if on else 1]

## a number of the shadow layer's, for both its passes
func _shade_set(k: String, v: Variant) -> void:
	shadow_mat.set_shader_parameter(k, v); shadow_fur.set_shader_parameter(k, v)

## stage 8 is looked down on from as high as 740 m, and the layer finds the ground from the depth picture, which is too coarse from
## up there (0.4 m at 600 m): the ground came out in its own shadow, stripes from 360 m and a dark square in the middle of "전도".
## So over stage 8 the layer thins out between these two heights and is gone above them, where the shadows are too small to be
## seen anyway; back down, it is back. Forward+ has its own shadows and no such layer (1.117.0)
const SHADE_HIGH := [200.0, 250.0]
var _shade_k := 1.0
func shade_from(y: float) -> void:
	var k := 1.0 - smoothstep(SHADE_HIGH[0], SHADE_HIGH[1], y) if korea != null and not Gfx.fplus else 1.0
	if k == _shade_k: return
	_shade_k = k; _shade_set("strength", k); shadow_layer.visible = k > 0.0 and not Gfx.fplus

const SKY_K := 1.18   # the sky dome's size, of the browser game's 380 m
## how far the camera sees: the browser game's 460 m until 1.99.1, when 3-1's hills (their tops 366 m from its middle at most,
## and one can stand 250 m out the other way) were cut off by it, or hidden by the sky, from the far side of the savanna
const FAR := 640.0
static var far_now := FAR   # ...and on the stage that is built (the palace is 700 m high, and all of Korea is seen from 500 m up: further, 1.117.0)
func _process(_dt: float) -> void:
	var eye := get_viewport().get_camera_3d()
	if eye: dome.position = Vector3(eye.global_position.x, clampf(eye.global_position.y - 60.0, 0.0, 2000.0) if palace != null or korea != null else 0.0, eye.global_position.z)
	if eye and korea != null: shade_from(eye.global_position.y)
	if sun_spr.visible:
		var sc := get_viewport().get_camera_3d(); var so: Array = style.get("sunOff", [-30, 50, -20])
		if sc: sun_spr.global_position = sc.global_position + Vector3(so[0], so[1], so[2]).normalized() * 330.0
	if ao_layer.visible:
		var c := get_viewport().get_camera_3d()
		if c: ao.follow(c, _ao_base())   # (half the picture's own size, as there)
	# (1.82.0) stage 1's own see-through things write for the AO layer's multiply of what shows while it is on (Gfx.SHOWN_GLSL)
	var am: float = _ao_strength if ao_layer.visible and _ultra_on else 0.0
	if am != _ao_mul: _ao_mul = am; RenderingServer.global_shader_parameter_set("yard_ao_mul", am)
	if not shadow_layer.visible: return
	_shade_set("shadow_clip", moon_shadow.world_to_clip())
	var lp := PackedVector4Array()
	for l: OmniLight3D in lights: lp.push_back(Vector4(l.position.x, l.position.y, l.position.z, l.light_energy if l.visible else 0.0))
	while lp.size() < YardUltra.LIGHTS: lp.push_back(Vector4.ZERO)   # the shader's ten, always all sent: none left over from a stage with more lamps
	_shade_set("lamp_pos", lp)

## the browser game's quality ladder on a computer (src/03b_gfx.js Gfx): its five levels (낮음, 보통, 높음, 매우 높음, 최고).
## Each sets the picture's pixel ratio (to the screen's at most), whether the finishing pass (bloom, grading) runs, the moon's
## shadow picture, the occlusion, and how far away enemies still cast the moon's shadow ("filter": how finely Forward+ softens
## the moon's own shadow). 1.71.1 (the owner's): the browser game's step from 높음 to 매우 높음 turns four things on at once,
## too big a step for a computer between them, so here it is four steps, cheapest first: enemies' shadows to 45 m, the shadow
## picture at 4096, the occlusion, then the pixel ratio (높음 +1 to +3 between). On "자동" the ladder starts at the top (or
## where it last settled), steps down one at a time while most frames of two seconds come slower than 50 a second, climbs
## again after three spells above 57, and keeps below a step that did not hold (the ceiling, below). "프레임 우선" is the same
## ladder gone up and down by the monitor's own rate in place of 60 (1.110.0, the owner's: gfx_pace; on the web, which cannot
## tell that rate, by 60 and no higher than 보통, as it was); a fixed level keeps its own (최고 the browser game's "최고
## 화질"). A computer drawing without its graphics card keeps 낮음 unless told a level. Phones keep their own settings, as there
const GFX_LEVELS := [
	{"name": "낮음", "pr": 0.85, "post": false, "shadow": 1024, "esh": 0.0, "ao": false, "filter": 0},
	{"name": "보통", "pr": 1.0, "post": false, "shadow": 2048, "esh": 28.0, "ao": false, "filter": 0},
	{"name": "높음", "pr": 1.0, "post": true, "shadow": 2048, "esh": 28.0, "ao": false, "filter": 1},
	{"name": "높음 +1", "pr": 1.0, "post": true, "shadow": 2048, "esh": 45.0, "ao": false, "filter": 1},
	{"name": "높음 +2", "pr": 1.0, "post": true, "shadow": 4096, "esh": 45.0, "ao": false, "filter": 2},
	{"name": "높음 +3", "pr": 1.0, "post": true, "shadow": 4096, "esh": 45.0, "ao": true, "filter": 2},
	{"name": "매우 높음", "pr": 1.5, "post": true, "shadow": 4096, "esh": 45.0, "ao": true, "filter": 2},
	{"name": "최고", "pr": 2.0, "post": true, "shadow": 4096, "esh": 45.0, "ao": true, "filter": 3},
]
const TOP := 7   # (the ladder's last step)
## (1.105.0, the owner's: "낮은 그래픽은 최적화에 신경을 많이써. 렉이 안걸리고 낮은 사양에서도 원활하게 돌아가도록") what each step asks
## besides of the computer's own game (the installer; the web keeps to the table above). aa: how the edges are smoothed, 4 or
## 2 samples a pixel, or 0, none of that (half of what 낮음 cost) but a quick filter over the finished picture. px: the most
## pixels the picture has, in millions (0: as many as the step's ratio asks): on a 4K screen 낮음 drew six million
const GFX_PC := [
	{"aa": 0, "px": 1.5}, {"aa": 2, "px": 3.7}, {"aa": 4, "px": 0.0}, {"aa": 4, "px": 0.0}, {"aa": 4, "px": 0.0}, {"aa": 4, "px": 0.0}, {"aa": 4, "px": 0.0}, {"aa": 4, "px": 0.0},
]
## ...and how far off things look to what chooses their meshes (Gfx.seem, seem_far); 1 at the levels not named
const SEEM := {0: [1.6, 1.3], 1: [1.2, 1.0], 6: [0.75, 1.0], 7: [0.5, 0.75]}
## the 그래픽 setting's fixed levels (1.71.1, the owner's), each by the word the setting keeps: 낮음, 보통, 높음, 매우 높음,
## and 최고 as "high" (the browser game's 최고 화질 always was)
const GFX_FIXED := {"low": 0, "medium": 1, "good": 2, "great": 6, "high": TOP}
var gfx_mode := "auto"   # the setting: "auto", "fast" or a fixed level's word
var gfx_soft := false    # drawn by the CPU, not a graphics card
var gfx_level := TOP
var on_level: Callable = Callable()   # main: what a level asks of the picture itself (pixel ratio, finishing pass)
## below the ladder's lowest, on 자동 or 프레임 우선: a frame rate level 0 still cannot carry draws the picture smaller (one
## step: three quarters of level 0's size, two: three fifths), without the 4x smoothing, and gets it back, a step per three
## good spells, before the ladder climbs. Not the browser game's (its ladder ends at level 0): Godot draws the same scene in
## more passes, and a computer that cannot carry them is better off with a softer picture than a juddering one. On the web
## alone until 1.105.0; the computer's own game goes below 낮음 too since then, one step further, on 낮음 fixed as well
const UNDER_SHARE := [1.0, 0.75, 0.6]
const UNDER_PC := [1.0, 0.75, 0.6, 0.5]
func unders() -> Array: return UNDER_SHARE if web else UNDER_PC
var gfx_under := 0
var on_under: Callable = Callable()   # main: the picture's size and smoothing again
## the web build is the taster: 자동 starts at level 0 there and climbs as the frame rate allows. The computer's game (the
## installer) has the browser game's whole ladder, from the top, or from where its graphics card is likely to hold (gfx_from)
var web := OS.has_feature("web")
func gfx_set_under(u: int) -> void:
	gfx_under = clampi(u, 0, unders().size() - 1); _sure = false
	if not web: Store.save_under(gfx_under)   # (the next game begins with a picture of this size: World.gfx_init)
	if on_under.is_valid(): on_under.call(gfx_under)
var _gv := {"acc": 0.0, "n": 0, "good": 0, "t": 0.0, "up_at": -1e9}   # (the spell: its time, frames, good spells in a row; the ladder's clock, its last step up)
## each frame of the spell being judged, at most 0.05 s (as the browser game counts a frame: BUGS.md 21, 1.71.1)
var _ft := PackedFloat32Array()
## the ceiling (1.71.1, the owner's): a step up that does not hold (the frame rate sags within ten seconds of it) is not tried
## again a minute on, as it was (on a computer just short of it, a judder every minute or so): the ladder climbs no higher than
## the step below it, and tries that step again after five minutes of play, then ten, twenty and forty if it keeps failing;
## once it holds, the whole ladder is open again. Kept on the computer for the next game (its wait from the game's start)
const RETRY := 300.0
var gfx_cap := TOP
var _fails := 0           # how many times in a row the step above the ceiling has not held
var _retry_at := INF      # the ladder's clock (_gv.t) when that step may be tried again
var _trying := -1         # that step, its wait over, until it holds or fails again
## (1.105.0) where 자동 starts on a computer that has not played yet: the top, or what its card can be expected to hold (main:
## card_step), from where the ladder finds its own way up or down. Starting at the top, a laptop with no graphics card of its
## own went down a step every two seconds, juddering all the way
var gfx_from := TOP
static func card_step(kind: int, soft: bool) -> int:
	if soft or kind == RenderingDevice.DEVICE_TYPE_CPU: return 0
	return 0 if kind == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU else TOP - 1   # (built into the processor: 낮음, and up from there; a card of its own: 매우 높음)
## the frames a second the ladder goes by (Main.pace): 자동 by 60, 프레임 우선 by as many as the monitor shows (1.110.0, the
## owner's, C-33: "프레임 우선을 모니터 주사율에 맞추게 바꿔. 그리고 자동은60hz에 맞추고"), or by fewer where the player's limit or the
## screen has no more to give: a frame is slow and a spell good measured by it, or a limit of 30 would send it to the bottom
var gfx_pace := 60.0
## another pace from now on. The spell being judged begins anew; and where fewer frames are asked than before, what did not
## hold at more of them may well hold now: no ceiling, no wait below 낮음
func gfx_aim(p: float) -> void:
	if is_equal_approx(p, gfx_pace): return
	var eased := p < gfx_pace; gfx_pace = p; _gv.acc = 0.0; _gv.n = 0; _gv.good = 0; _sure = false; _shy = 0
	if not eased: return
	_u = {"at": -1e9, "keep": 0, "till": -1e9, "fails": 0}
	if gfx_cap < TOP: gfx_cap = TOP; _fails = 0; _trying = -1; _retry_at = INF; Store.save_cap(TOP, 0)
## the step back up from below 낮음 that did not hold is not tried again at once either (the ladder's ceiling, for those steps):
## the lowest step tried, until when, and how many times in a row
var _u := {"at": -1e9, "keep": 0, "till": -1e9, "fails": 0}
## the level a fixed setting keeps; -1 on 자동 and 프레임 우선
func gfx_fixed() -> int:
	return int(GFX_FIXED.get(gfx_mode, -1))
func gfx_max() -> int:
	var f := gfx_fixed()
	return f if f >= 0 else (0 if gfx_soft else mini(1 if gfx_mode == "fast" and web else TOP, gfx_cap))
## the moon's own shadow filter last asked of Forward+ (a level's "filter"; -1: none yet), and how many times it was asked.
## Asked only when it changes (1.71.1): each ask rebuilds every pipeline of the scene, even when it asks the same (measured
## on a CPU-drawn Vulkan: the next frame took 6 to 16 s where it took 0.17), and every step of the ladder asked it. Now
## the steps that keep the filter (낮음 and 보통, 높음 and +1, +2 to 매우 높음) and a step applied again ask nothing
var filter_q := -1
var filter_asks := 0
func gfx_apply(l: int) -> void:
	var f := gfx_fixed()
	gfx_level = f if f >= 0 else clampi(l, 0, gfx_max()); var L: Dictionary = GFX_LEVELS[gfx_level]; gfx_under = 0; _sure = false
	set_shadow_size(int(L.shadow)); use_ao = L.ao; set_ao(use_ao and _ao_fits())
	set_shade_light(gfx_level == 0 and not web and not Gfx.fplus)
	var sm: Array = SEEM.get(gfx_level, [1.0, 1.0]) if not web and (gfx_level < 6 or Gfx.fplus) else [1.0, 1.0]
	Gfx.seem = sm[0]; Gfx.seem_far = sm[1]
	ArmArt.set_fine(get_tree() if is_inside_tree() else null, gfx_level >= 1 and not web)   # (your own arms: 1.106.0)
	Gfx.light_pics = gfx_level == 0; Gfx.step = gfx_level   # (1.107.0: the pictures half as wide, of whatever is made from now on)
	RenderingServer.global_shader_parameter_set("yard_plain", 1.0 if gfx_level == 0 and not web else 0.0)   # (the ruins', the wall's, the ship's and stage 6's patterns, and the far zombies': read once in place of three times)
	if int(L.filter) != filter_q:
		filter_q = int(L.filter); filter_asks += 1
		if Gfx.fplus:   # (Forward+: the moon's own shadow, filtered more finely up the ladder)
			var q: int = [RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH, RenderingServer.SHADOW_QUALITY_SOFT_ULTRA][filter_q]
			RenderingServer.directional_soft_shadow_filter_set_quality(q)
	for q in wrecks: q.grade(gfx_level)   # (the docks' cranes, 1.121.0)
	if on_level.is_valid(): on_level.call(L)
	Finest.dress(self)   # (what 최고, chosen by hand, has besides: 1.106.0)
	for b: Airbase in [airbase, field]: if b != null: b.regrade()   # (최종장's base: its grass, and how far off its small things are drawn, 1.110.0)
	Store.save_level(gfx_level)
## at start: a fixed level's own, 낮음 without a graphics card or on the web, else where the ladder last settled (the top at
## first), no higher than the ceiling kept ([the ceiling, its failures in a row]; [-1, 0]: none)
func gfx_init(saved: int, cap: Array = [-1, 0]) -> void:
	gfx_cap = clampi(int(cap[0]), 0, TOP) if int(cap[0]) >= 0 else TOP; _fails = clampi(int(cap[1]), 0, 4); _trying = -1
	_retry_at = float(_gv.t) + RETRY * pow(2.0, maxi(_fails, 1) - 1) if gfx_cap < TOP else INF
	gfx_apply(0 if (gfx_soft or web) else (saved if saved >= 0 else gfx_from))
	if not web and gfx_level == 0 and Store.under_saved() > 0:   # (it was below 낮음 when last played: begin there, 1.105.0)
		gfx_under = mini(Store.under_saved(), unders().size() - 1)
		if on_under.is_valid(): on_under.call(gfx_under)
## the setting changed: start the count again, 자동 from the top (낮음 on the web, and where its card can be expected to hold on
## a computer; no higher than the ceiling), 프레임 우선 from 보통 at most, and up only as the frames hold, a fixed level at its own
func gfx_set_mode(m: String) -> void:
	gfx_mode = m; _gv.good = 0; _gv.acc = 0.0; _gv.n = 0; _gv.up_at = -1e9; _u = {"at": -1e9, "keep": 0, "till": -1e9, "fails": 0}; _shy = 0
	if not web: Store.save_under(0)
	gfx_apply(mini(gfx_level, 1) if m == "fast" else (0 if web else gfx_from))
## every frame while you play (main: the frame's own time). A spell of two seconds is judged by its middle frame: a few long
## ones (a shader made the first time it is needed, a save point's retry) move nothing. Down one step while most frames come
## slower than 50 a second; a good spell has most frames, and the spell as a whole, faster than 57
## (1.105.0) gpu: how long the graphics card itself was at work on a frame (seconds; 0: not known). A frame slow because the
## card is counts in full, not 0.05 s of it: at three frames a second a step down took thirteen seconds, now two. And the
## ladder does not climb where the next step would clearly not hold (it climbs all the same after a while: a card with
## little to do runs slower than it can, and what it says of itself is then too much). A step that has not gone well for a
## spell yet, and that the card needs more than twice its time for, is judged after 0.7 s (five frames at least): a card far
## too weak for where it starts is at its own step in a few seconds. One that has gone well keeps its two seconds (a big
## explosion before your eyes is over by then)
## (1.110.0) gone by a fast monitor (프레임 우선 at 144), it may be the processor that cannot keep up, and no plainer picture
## makes up for that: a crowded fight took all of 낮음's looks away and gave no frame back. So frames that still come 50 a
## second or more, and that the card had done in time (SPARE of what it has for one: main's gpu_time leaves out the words and
## bars over the picture), leave the level as it is; nor is the picture made smaller then for a card that says nothing of
## itself. Right after a step up they do not: it was the step
const DEARER := [1.8, 1.3, 1.1, 1.1, 1.15, 2.0, 1.8]   # what each step costs the card, times the one before
const SPARE := 0.75
var _shy := 0        # good spells let pass so
var _sure := false   # a spell at this step has gone well
func govern(delta: float, gpu := 0.0) -> void:
	var fx := gfx_fixed()
	if fx > 0 or (fx == 0 and web): return   # (낮음 fixed, on a computer: the steps below it only, 1.105.0)
	var G := _gv; var d := minf(delta, maxf(0.05, minf(gpu, 0.5))); var slow := 1.2 / gfx_pace; var fast := 60.0 / 57.0 / gfx_pace; var least: int = unders().size() - 1
	if int(G.n) == 0: _ft.clear()
	G.t += d; G.acc += d; G.n += 1; _ft.push_back(d)
	if G.acc < (0.7 if not _sure and gpu * gfx_pace > 2.0 and int(G.n) >= 5 else 2.0): return
	var mean: float = G.acc / G.n; _ft.sort(); var mid: float = _ft[_ft.size() >> 1]; G.acc = 0.0; G.n = 0
	if mid <= slow: _sure = true
	if gfx_cap < TOP and G.t >= _retry_at: gfx_cap += 1; _trying = gfx_cap; _retry_at = INF   # its wait over: the step above, once more
	if _trying >= 0 and gfx_level >= _trying and G.t - G.up_at >= 10.0:   # it held: the whole ladder open again
		_trying = -1; _fails = 0; gfx_cap = TOP; Store.save_cap(TOP, 0)
	if mid > slow and mid <= 1.2 / 60.0 and gpu < SPARE / gfx_pace and (gpu > 0.0 or gfx_level == 0) and G.t - G.up_at >= 10.0 and G.t - _u.at >= 10.0: G.good = 0; return   # (the processor's doing)
	if mid > slow and gfx_level > 0:
		if G.t - G.up_at < 10.0:   # the last step up did not hold: the ceiling below it, for a while (longer if it failed before)
			_fails = mini(_fails + 1, 4) if gfx_level == _trying else 1
			gfx_cap = gfx_level - 1; _trying = -1; _retry_at = G.t + RETRY * pow(2.0, _fails - 1); Store.save_cap(gfx_cap, _fails)
		gfx_apply(gfx_level - 1); G.good = 0
	elif mid > slow and gfx_under < least:   # (at 낮음 already: below it)
		if G.t - _u.at < 10.0:   # (the last step back up did not hold: keep to the one below it, for a while)
			_u.fails = mini(_u.fails + 1, 4); _u.keep = gfx_under + 1; _u.till = G.t + RETRY * pow(2.0, _u.fails - 1); _u.at = -1e9
		gfx_set_under(gfx_under + 1); G.good = 0
	elif mid < fast and mean < fast and (gfx_under > 0 or gfx_level < gfx_max()):
		G.good += 1
		if G.good >= 3:
			G.good = 0
			if gfx_under > 0:
				if G.t < _u.till and gfx_under <= _u.keep: return
				gfx_set_under(gfx_under - 1); _u.at = G.t
			elif gpu > 0.0 and gpu * float(DEARER[gfx_level]) > 0.9 / gfx_pace and _shy < 4: _shy += 1   # (clearly too dear yet)
			else: _shy = 0; gfx_apply(gfx_level + 1); G.up_at = G.t
	else: G.good = 0

## the moon's shadow picture at this many texels a side (the browser game's shadowSize)
func set_shadow_size(n: int) -> void:
	if Gfx.fplus: RenderingServer.directional_shadow_atlas_set_size(n, true)   # (Forward+: the moon's own shadow map)
	elif toy != null: RenderingServer.directional_shadow_atlas_set_size(mini(n, shadow_map_size), true)   # (stage 5's sun on the web and the phone app: the ladder's size, no bigger than the device's own)
	if moon_shadow.size.x == n: return
	moon_shadow.size = Vector2i(n, n); _shade_set("map_size", float(n)); moon_shadow._calm_at = Vector2(INF, INF)

## the size the occlusion is worked out at half of: the picture's own, as the browser game's. Stage 1 (1.82.0) keeps to the
## owner's file: its picture is at most the screen's own pixels (pixel ratio 2 at most, the screen's at most), so its
## occlusion is half the window's size even at 최고, where the computer draws its picture at twice the window's. (That file
## reads its depth at the nearest pixel but works out each point from where it looked, so a surface seen slantwise darkens
## itself a little further off, in stripes; so did this game's until 1.105.0: AoView.vpos)
func _ao_base() -> Vector2i:
	var rs: Vector2i = picture.render_size() if picture else Vector2i(Vector2(get_viewport().size) * get_viewport().scaling_3d_scale)
	if not _ultra_on: return rs
	var win: Vector2i = get_viewport().size
	return Vector2i(mini(rs.x, win.x), mini(rs.y, win.y))

## the computer's ambient occlusion on or off (phones, stage 5's own room, stage 4's ship, or a frame rate that cannot carry it)
func set_ao(on: bool) -> void:
	ao_layer.visible = on; ao.blur_on(on)
## stage 5's rooms and (since 1.107.0) stage 4's ship go without: their light was worked out beforehand with every nook's own dark in it (put over that, it left soot round each rib,
## screen and lamp)
func _ao_fits() -> bool: return toy == null and not style.get("ship", false)

func _on_node_added(n: Node) -> void:
	if n is GeometryInstance3D:
		if not RenderingServer.frame_pre_draw.is_connected(_flush_fresh): RenderingServer.frame_pre_draw.connect(_flush_fresh, CONNECT_ONE_SHOT)
		if _fresh.is_empty(): _flush_fresh.call_deferred()
		_fresh.push_back(n)
## everything added gets three.js's material rules before it is drawn: once what added it is done with it (its materials are set
## by then) and before the engine makes ready the shaders of the frame's new materials; what comes later still, right before the
## frame is drawn. (Until 1.105.0 always the latter, a frame late: a new material was drawn once with a shader of the engine's own
## rules, which had to be made for that one frame: the game stopped a moment)
func _flush_fresh() -> void:
	for n in _fresh:
		if not is_instance_valid(n): continue
		Gfx.three_like(n)
		var a: Node = n.get_parent(); var sh = null   # (a body marked "shadow" says whether what is on it casts: see Enemies.cast_shadow)
		while a != null:
			if sh == null and a.has_meta("shadow"): sh = a.get_meta("shadow")
			if a in caster_roots:
				MoonShadow.caster(n, sh != false); MoonShadow.no_receive(n)
				if toy != null and sh == false: (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # (stage 5's sun: what is put on a toy that casts no shadow casts none)
				break
			if a == hand_root: (n as VisualInstance3D).layers = 1 << (Gfx.IN_HAND - 1); _after_ao(n); break
			a = a.get_parent()
	_fresh.clear()

## the gun in hand is drawn after the occlusion in the browser game: its see-through parts go after the occlusion layer
static func _after_ao(n: Node) -> void:
	var mats: Array = []
	if n is GeometryInstance3D and (n as GeometryInstance3D).material_override: mats.push_back((n as GeometryInstance3D).material_override)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.get_surface_override_material_count(): mats.push_back(mi.get_surface_override_material(i))
		if mi.mesh:
			for i in mi.mesh.get_surface_count(): mats.push_back(mi.mesh.surface_get_material(i))
	for m in mats:
		if m is BaseMaterial3D and (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: (m as BaseMaterial3D).render_priority = Gfx.PRIO_HAND
		elif m is ShaderMaterial: (m as ShaderMaterial).render_priority = Gfx.PRIO_HAND

static func lin(c) -> Color:  # a colour as three.js r128 used it (linear numbers), for Godot's sRGB colour properties
	return (c if c is Color else Color(c)).linear_to_srgb()
static func rgb(a: Array) -> Color:
	return Color(a[0], a[1], a[2])

# ---- sky, skyline, the ship at the quay: built once ----
var _port: Array[Node3D] = []   # the harbour backdrop: skyline, its windows, water, the ship (only at the docks)
var moon_spr: MeshInstance3D
var sun_spr: MeshInstance3D   # the low sun of 3-1: a glow 70 across, kept 330 m off along the sunlight from wherever you look

static func is_yard(n: int) -> bool: return n == 1 or n == 5 or n == 6 or n == Store.ST_DUEL   # (1-3: the same docks, DuelRing, 1.107.0)

func _build_backdrop() -> void:
	var sunq := QuadMesh.new(); sunq.size = Vector2(70, 70); var sunm := StandardMaterial3D.new(); sunm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sunm.albedo_texture = Gfx.glow_tex(Color(1, 244 / 255.0, 214 / 255.0, 1), Color(1, 190 / 255.0, 110 / 255.0, 0.35)); sunm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sunm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; sunm.disable_fog = true; sunm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sun_spr = MeshInstance3D.new(); sun_spr.mesh = sunq; sun_spr.material_override = Gfx.see_through(sunm); sun_spr.visible = false; sun_spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sun_spr)
	var night := Node3D.new(); night.name = "Night"; add_child(night)
	# the skyline, its lit windows, the stars and the moon take no fog in the browser game: drawn after the fog layer
	var sil_a := Gfx.backdrop(Gfx.unlit(lin(Color(0.007, 0.009, 0.017)), false)); var sil_b := Gfx.backdrop(Gfx.unlit(lin(Color(0.011, 0.014, 0.026)), false))
	var st_a := SurfaceTool.new(); st_a.begin(Mesh.PRIMITIVE_TRIANGLES); var st_b := SurfaceTool.new(); st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win := PackedVector3Array()
	for i in 52:
		var a := (i / 52.0) * TAU; var r := randf_range(200, 235); var h := randf_range(10, 50); var w := randf_range(10, 24)
		if cos(a) > 0.55: continue  # the sea side stays open
		var pos := Vector3(cos(a) * r, h / 2 - 2, sin(a) * r)
		var bm := BoxMesh.new(); bm.size = Vector3(w, h, randf_range(10, 20))
		var xf := Transform3D(Basis.IDENTITY, pos).looking_at(Vector3(0, h / 2, 0), Vector3.UP)
		(st_b if i % 3 else st_a).append_from(bm, 0, xf)
		for k in int(h / 4):
			if randf() < 0.3: win.push_back(Vector3(pos.x + randf_range(-w / 2, w / 2) * 0.8, randf_range(1, h - 2), pos.z + randf_range(-3, 3)))
	for pair in [[st_a, sil_a], [st_b, sil_b]]:
		var mi := MeshInstance3D.new(); mi.mesh = pair[0].commit(); mi.material_override = pair[1]; night.add_child(mi); _port.push_back(mi)
	var wins := Gfx.points(win, lin("ffc27a"), 2.0); night.add_child(wins); _port.push_back(wins)
	var stars := PackedVector3Array()
	for i in 600:
		var a := randf() * TAU; var e := randf_range(0.12, 1.4)
		stars.push_back(Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e)) * 300.0)
	night.add_child(Gfx.points(stars, lin("8090b8"), 1.3, 0.7))
	var mq := QuadMesh.new(); mq.size = Vector2(62, 62)
	var mm := StandardMaterial3D.new(); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.albedo_texture = Gfx.moon_tex(); mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mm.disable_fog = true; mm.no_depth_test = false
	var ms := MeshInstance3D.new(); ms.mesh = mq; ms.material_override = Gfx.see_through(mm); ms.position = Vector3(-130, 160, -160); night.add_child(ms); moon_spr = ms
	# water and a container ship moored beyond the quay (east side)
	var wp := PlaneMesh.new(); wp.size = Vector2(260, 420)
	var water := MeshInstance3D.new(); water.mesh = wp; water.material_override = Gfx.std(lin("0a1626"), 0.25, 0.2); water.position = Vector3(197, -2.4, 0); night.add_child(water); _port.push_back(water)
	var hull := MeshInstance3D.new(); hull.mesh = Gfx.merge_boxes([[32, 15, 230, 0, 5, 0], [26, 4, 20, 0, 4, 118], [24, 26, 18, 0, 25, 88], [18, 8, 12, 0, 42, 88]])
	hull.material_override = Gfx.std(lin("2a1f22"), 0.8, 0.3); hull.position = Vector3(96, 0, 0); night.add_child(hull); _port.push_back(hull)
	var xf := []; var cols := []
	var z := -100.0
	while z < 75 and xf.size() < 360:
		var x := -13.0
		while x <= 13 and xf.size() < 360:
			for k in 2 + randi() % 4:
				if xf.size() >= 360: break
				xf.push_back(Transform3D(Basis.IDENTITY, Vector3(96 + x, 13.8 + k * 2.6, z)))
				var c := Color(CONT_COLORS[randi() % 8]); cols.push_back(lin(Color(c.r * 0.7, c.g * 0.7, c.b * 0.7)))   # (an instance colour is read as a screen colour)
			x += 2.5
		z += 12.6
	var bm2 := BoxMesh.new(); bm2.size = Vector3(2.44, 2.59, 12.19)
	var deck := Gfx.multimesh(bm2, xf, cols); var dm := Gfx.std(lin("5a3a34"), 0.7); dm.vertex_color_use_as_albedo = true; dm.vertex_color_is_srgb = true; deck.material_override = dm; night.add_child(deck); _port.push_back(deck)
	var bw := PackedVector3Array()
	for i in 80: bw.push_back(Vector3(96 + randf_range(-12, 12), randf_range(14, 36), 79 - randf_range(0, 0.5)))
	var bwp := Gfx.points(bw, lin("fff0c8"), 2.2, 1.0, true); night.add_child(bwp); _port.push_back(bwp)   # the ship's windows do take fog
	var mast := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.7; sm.height = 1.4; sm.radial_segments = 8; sm.rings = 6
	mast.mesh = sm; mast.material_override = Gfx.backdrop(Gfx.unlit(lin("ff3a3a"), false)); mast.position = Vector3(96, 47, 88); night.add_child(mast); _backdrop_blink.push_back(mast); _port.push_back(mast)

## which kind of place a stage is built as (each kind keeps the textures it paints, to be built again quickly)
static func stage_kind(stage: int) -> String:
	var S: Dictionary = STAGE_STYLE[Store.map_of(stage)]
	if S.get("ship", false): return "ship"
	if S.get("lab", false): return "lab"
	if S.get("savanna", false): return "safari"
	if S.get("toy", false): return "toy"
	if S.get("wood", false): return "wood"
	if S.get("plain", false): return "plain"
	if S.get("road", false): return "road"
	if S.get("altar", false): return "altar"
	if S.get("rampart", false): return "rampart"
	if S.get("ruins", false): return "ruins"
	if S.get("airbase", false): return "airbase"
	if S.get("korea", false): return "korea"
	if S.get("palace", false): return "palace"
	if S.get("barracks", false): return "barracks"
	return "village" if stage == 2 else "docks"

## the painted textures the other kinds keep are let go once a stage of another kind is built (the one played again, as after
## a death, keeps its own): only the place being played holds its textures
static func forget_textures(keep: String) -> void:
	if keep != "village": Gfx.forget_cached(["dirt"])
	if keep != "docks": Gfx.forget_cached(["side:", "door:"]); YardUltra.forget()   # (the yard's ground, walls and crates are every stage's: kept)
	if keep != "lab": Lab._tx.clear()
	if keep != "safari": Safari._tx.clear()
	if keep != "ship": Ship._tx.clear(); ShipArt.forget()
	if keep != "korea": KoreaArt.forget()
	if keep != "airbase": CoastArt.forget()
	if keep != "palace": PalaceArt.forget()

func dispose() -> void:
	if group: group.queue_free(); group = null
	lawn = null; plot = null; wrecks.clear()   # (they went with the stage)
	if field != null: field.gone(); field = null
	if airbase != null: airbase.gone()   # (the base, the seat and the raid know one another: let go of here, 1.110.0)
	tame.clear()
	if rampart != null: rampart.horde = null; rampart.gates = null; rampart.posts = null   # (the wall and the horde before it held each other in memory for good: 1.103.0; its gates and its guns likewise, 1.107.0)
	if palace != null: palace.close(); palace = null
	if barracks != null: barracks.close(); barracks = null
	if korea != null and korea.war != null: korea.war.close()   # (stage 8's units and aeroplanes hold one another, 1.117.0)
	Phys.clear(); crates.clear(); lamps.clear(); _air.clear(); blink = _backdrop_blink.duplicate(); crate_mm = null; crate_mmi = null; crate_xf = []; _crate_dirty = false; toy = null; LivingFx.cur = null; wood = null; plain = null; road = null; altar = null; village = null; rampart = null; ruins = null; airbase = null; korea = null; lab = null; safari = null; ship = null; fire_mats.clear()

## the stage's fog, its colour as shown (`fogc`) and its density: the fog layer over everything solid, Godot's own for what is
## see-through, and the globals Forward+'s see-through layers read
func _set_fog(fogc: Vector3, density: float) -> void:
	_fog_to(fogc, Gfx.scene_for(fogc, style.get("exposure", 1.15)), density)   # (three.js mixed the fog colour into the finished picture; this scene colour tone maps to it)
## the same from the scene's side: 최종장2's haze, which takes the colour of what burns in it, some ten times a second (NightSky, 1.121.0)
func haze_to(fog_scene: Vector3, density: float) -> void: _fog_to(Gfx.display(fog_scene, style.get("exposure", 1.15)), fog_scene, density)
func _fog_to(fogc: Vector3, fog_scene: Vector3, density: float) -> void:
	var e: float = style.get("exposure", 1.15)
	fog_mat.set_shader_parameter("col", Gfx.albedo_of(fog_scene)); fog_mat.set_shader_parameter("density", 0.0 if Gfx.fplus and style.get("airbase", false) else density)   # (the final chapter's things mix it in themselves there: AirbaseArt.HAZE_GLSL)
	fog_mat.set_shader_parameter("disp", fogc); fog_mat.set_shader_parameter("exposure", Gfx.exposure(e))   # (Forward+: mixed as shown)
	env.fog_light_color = Color(fog_scene.x, fog_scene.y, fog_scene.z).linear_to_srgb(); env.fog_depth_end = sqrt(3.0) / density
	Gfx.set_view_globals(Gfx.exposure(e), Gfx.TONE_WHITE, density, fogc, fog_scene, env.fog_depth_end)   # (Forward+'s see-through layers)

## the air thickened round you (6-1's moonwell mist, 1.33.0): the stage's fog drawn toward `col` (as shown) and `density` by
## `k`, 0 the stage's own and 1 the mist's, so that a few metres off everything has gone into it
var _air_k := 0.0
func thicken_air(k: float, col: Vector3, density: float) -> void:
	k = clampf(k, 0.0, 1.0)
	if absf(k - _air_k) < 0.002 and not (k == 0.0 and _air_k != 0.0): return
	if style.is_empty() or style.get("toy", false): return
	_air_k = k
	_set_fog(Vector3(style.fog[0], style.fog[1], style.fog[2]).lerp(col, k), lerpf(float(style.density), density, k))
func air_k() -> float: return _air_k

## the haze as the elf's scope shows it (1.101.0, FarScope): the stage's own, `k` as dense (1 again to the bare eye); and on
## Forward+ the moon's shadow drawn as far out as what is looked at (`far`, metres; on the web its picture goes there: update_world)
var _thin := 1.0
func thin_air(k: float, far := 0.0) -> void:
	if style.is_empty() or style.get("toy", false): return
	if Gfx.fplus: moon.directional_shadow_max_distance = maxf(Finest.moon_far(self), minf(far + 40.0, 400.0) if k < 1.0 else 0.0)
	if absf(k - _thin) < 0.01 * _thin and k != 1.0 or k == _thin: return
	_thin = k; _set_fog(Vector3(style.fog[0], style.fog[1], style.fog[2]), float(style.density) * k)
	if _ultra_on and ultra: ultra.water.set_shader_parameter("fog_density", float(style.density) * k)   # (the docks' sea has its own)

## the stage's light and air (a stage built, or lit again: relight)
func _light(S: Dictionary, U: bool) -> void:
	_thin = 1.0
	# light and air, as the browser game sets them for the stage
	var e: float = S.get("exposure", 1.15); var fogc := Vector3(S.fog[0], S.fog[1], S.fog[2])
	env.tonemap_exposure = Gfx.exposure(e); env.tonemap_white = Gfx.TONE_WHITE; Fx.exposure = e
	sky_mat.set_shader_parameter("horizon", Gfx.scene_for(fogc, e) if S.get("meet", false) else fogc)   # (stage 8: the sky low down as the haze over the far sea is shown, no seam between them, 1.117.0)
	sky_mat.set_shader_parameter("zenith", Vector3(S.zenith[0], S.zenith[1], S.zenith[2]))
	sky_mat.set_shader_parameter("glow", Vector3(S.glow[0], S.glow[1], S.glow[2]))
	dome.material_override = ultra.sky if U else sky_mat
	if U: ultra.tune(S)
	_air_k = 0.0; _thin = 1.0; _set_fog(fogc, float(S.density))
	var hs := Color(S.hemi[0]); var hg := Color(S.hemi[1]); var hi: float = S.hemi[2]
	var room: bool = S.get("toy", false)
	moon.directional_shadow_max_distance = float(S.get("shadowFar", 80.0)); hemi_up.visible = not room; hemi_dn.visible = not room
	fill.visible = S.has("fill"); env.adjustment_enabled = S.has("grade3d")
	env.ambient_light_color = lin(Color((hs.r + hg.r) / 2, (hs.g + hg.g) / 2, (hs.b + hg.b) / 2)); env.ambient_light_energy = hi
	var half := lin(Color((hs.r - hg.r) / 2, (hs.g - hg.g) / 2, (hs.b - hg.b) / 2))
	hemi_up.light_color = half; hemi_dn.light_color = half; hemi_up.light_energy = hi; hemi_dn.light_energy = hi
	moon.light_color = lin(S.moon[0]); moon.light_energy = S.moon[1]; moon.visible = true; moon.shadow_opacity = 1.0; moon.light_cull_mask = 0xFFFFFFFF ^ (1 << (NightLook.FLYER - 1)) if S.get("coast", false) else 0xFFFFFFFF
	for l: DirectionalLight3D in [hemi_up, hemi_dn]: l.light_cull_mask = 0xFFFFF ^ (1 << (Gfx.BAKED - 1)) ^ (1 << (NightLook.FLYER - 1) if S.get("coast", false) else 0)
	var off: Array = S.get("sunOff", [-30, 50, -20])
	moon.look_at_from_position(Vector3(off[0], off[1], off[2]), Vector3.ZERO, Vector3.UP)
	# the shadow layer works the light out as the browser game does: colour numbers as linear, times the intensity
	var mc := Color(S.moon[0]); _shade_set("moon_col", Vector3(mc.r, mc.g, mc.b) * float(S.moon[1]))
	_shade_set("moon_dir", Vector3(off[0], off[1], off[2]).normalized())
	_shade_set("hemi_sky", Vector3(hs.r, hs.g, hs.b) * hi); _shade_set("hemi_ground", Vector3(hg.r, hg.g, hg.b) * hi)
	var lamp_c := Color(S.lamp[0]); _shade_set("lamp_col", Vector3(lamp_c.r, lamp_c.g, lamp_c.b)); _shade_set("exposure", Gfx.exposure(e))
	_shade_set("grey", MoonShadow.GREYS.get(built, MoonShadow.GREY))   # (the light one's: MoonShadow.LIGHT_SHADER)
	if U:   # (stage 1's faint warm light from the city: in the shadow layer's reckoning too, as light the moon's shadow leaves be)
		var fo: Array = S.fillOff; var fc := Color(S.fill[0])
		fill.light_color = lin(fc); fill.light_energy = S.fill[1]; fill.light_specular = 1.0; fill.look_at_from_position(Vector3(fo[0], fo[1], fo[2]), Vector3.ZERO, Vector3.UP)
		_shade_set("fill_col", Vector3(fc.r, fc.g, fc.b) * float(S.fill[1])); _shade_set("fill_dir", Vector3(fo[0], fo[1], fo[2]).normalized())
	else: _shade_set("fill_col", Vector3.ZERO)

## the stage's lamps as the night's lights have them just now (최종장2, NightSky, each step; 1.121.0): the first of them, `off` away and `key`
## bright (raw linear numbers: lin() makes the colour whose decoded value they are), its shadows `shade` dark; what comes from above and from below
var _shadow_way := Vector3.ZERO
func lit_by(off: Vector3, key: Vector3, shade: float, up: Vector3, down: Vector3) -> void:
	var k := maxf(key.x, maxf(key.y, key.z)); moon.visible = k > 1e-4; var d := off.normalized()
	if absf(d.y) > 0.99: d = Vector3(0.1, 0.99, 0.0).normalized()
	if d.angle_to(_shadow_way) > (0.02 if moon_shadow.calm else 0.002): _shadow_way = d; _shadow_off = [d.x * 100.0, d.y * 100.0, d.z * 100.0]      # (in steps where its picture is drawn only when something has changed: MoonShadow.calm)
	if moon.visible: moon.light_color = lin(Color(key.x / k, key.y / k, key.z / k)); moon.light_energy = k; moon.look_at_from_position(d * 100.0, Vector3.ZERO, Vector3.UP); moon.shadow_opacity = shade
	var a := (up + down) * 0.5; var h := ((up - down) * 0.5).max(Vector3.ZERO); env.ambient_light_color = lin(Color(a.x, a.y, a.z)); env.ambient_light_energy = 1.0
	for l: DirectionalLight3D in [hemi_up, hemi_dn]: l.light_color = lin(Color(h.x, h.y, h.z)); l.light_energy = 1.0
	if Gfx.fplus: return
	_shade_set("moon_col", key); _shade_set("moon_dir", d); _shade_set("hemi_sky", up); _shade_set("hemi_ground", down); _shade_set("strength", shade)

## the stage lit otherwise as it stands (stage 8's evening and night, 1.117.0): what `over` has instead of the stage's own
func relight(over: Dictionary) -> void:
	var S: Dictionary = STAGE_STYLE[Store.map_of(built)].duplicate(); S.merge(over, true); style = S; _light(S, false); _shadow_off = S.get("sunOff", [-30, 50, -20]); sun_spr.visible = S.get("day", false)

func build_stage(stage: int) -> void:
	Finest.mirrors = false; _build_stage(stage); Finest.dress(self)
func _build_stage(stage: int) -> void:
	dispose(); built = stage; hooks.clear()
	var key := Store.map_of(stage)
	var S: Dictionary = BROWSER_DOCKS[key] if browser_docks and BROWSER_DOCKS.has(key) else STAGE_STYLE[key]; style = S   # (4-2 and 4-3: 4-1's ship)
	forget_textures(stage_kind(stage)); far_now = float(S.get("far", 1700.0 if S.get("palace", false) else (2300.0 if S.get("korea", false) else FAR)))      # (the last chapter says its own, 3 km: since 1.117.0 it had been drawn to 640 m only)
	var U: bool = S.get("ultra", false); _ultra_on = U   # (1.82.0: stage 1 as the owner's file draws it, YardUltra; 1-1 and 1-2 too since 1.83.0)
	var snow := YardUltra.snowy(S)   # (its mood: stage 1's snowy night, or 1-1's and 1-2's plain night, 1.85.0)
	if snow and U and prints == null: prints = BootPrints.new(); add_child(prints)
	if prints != null: prints.reset(snow and U)   # (1.85.0) stage 1's boot prints: none left from before, and none off its snow
	RenderingServer.global_shader_parameter_set("yard_fog_shown", 1.0 if U else 0.0)   # see-through things fogged as three.js does (Gfx.sh_show_fog)
	if U and ultra == null: ultra = YardUltra.new(self)
	if ultra: ultra.root.visible = U
	if grade: grade.tune(S)
	var R := Rng.new(S.seed)
	var G := Node3D.new(); G.name = "Stage"; add_child(G); group = G
	_light(S, U)
	var e: float = S.get("exposure", 1.15); var fogc := Vector3(S.fog[0], S.fog[1], S.fog[2]); var fog_scene := Gfx.scene_for(fogc, e); var off: Array = S.get("sunOff", [-30, 50, -20])
	_shadow_off = off; moon_shadow.place(start.x, start.z, off); _shade_k = 1.0; _shade_set("strength", 1.0)
	if Gfx.fplus:   # Forward+ lights a shadowed moon in the main pass, as three.js does: its own shadow, cast only by what casts there
		moon.shadow_enabled = true; moon.shadow_caster_mask = 1 << (MoonShadow.CASTER - 1); shadow_layer.visible = false; moon_shadow.render_target_update_mode = SubViewport.UPDATE_DISABLED
	else: moon.shadow_enabled = false; shadow_layer.visible = true; moon_shadow.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	shadow_mat.next_pass = shadow_fur if S.get("ride", false) or U else null   # (the stages with animals: 3, 3-1, 3-2; and the docks', for their broken cranes, 1.121.0)
	tame.stage(S.get("ride", false), Gfx.exposure(e))
	_ao_strength = ao.tune(S); ao_mat.set_shader_parameter("strength", _ao_strength); ao_mat.set_shader_parameter("exposure", Gfx.exposure(e)); set_ao(use_ao and _ao_fits())
	ao_mat.set_shader_parameter("shown_mul", 1.0 if U else 0.0)   # (stage 1: multiplied into what shows, as the owner's file does)
	_lamp_n = YardUltra.LIGHTS if U else 6; _lamp_fit = YardUltra.LAMP if U else [LAMP_K, LAMP_RANGE, LAMP_ATTEN]
	for i in lights.size():   # (stage 5 has no lamps: its lights are not there to be looked up for every thing drawn; nor the four stage 1 alone uses)
		var l := lights[i]; l.light_color = lin(S.lamp[0]); l.light_energy = 0.0; l.set_meta("on", false); l.visible = not S.get("toy", false) and i < _lamp_n
		l.omni_range = _lamp_fit[1]; l.omni_attenuation = _lamp_fit[2]
	_shade_set("lamp_range", _lamp_fit[1]); _shade_set("lamp_atten", _lamp_fit[2])
	_lamp_t = 0.0
	(get_node("Night") as Node3D).visible = not S.get("toy", false)
	sun_spr.visible = S.get("day", false)
	if S.get("toy", false):
		# stage 5 is this port's own room, not the browser game's: it keeps the light it was made with
		env.tonemap_white = 1.0; env.tonemap_exposure = e; fog_mat.set_shader_parameter("density", 0.0)
		env.ambient_light_color = Color(S.hemi[0]).lerp(Color(S.hemi[1]), 0.35); env.ambient_light_energy = S.hemi[2]; env.fog_depth_end = 400.0; moon.light_color = Color(S.moon[0])
		Gfx.set_view_globals(e, 1.0, 0.0, fogc, fog_scene, env.fog_depth_end)
		# the room was made on the compatibility renderer, which draws the shadowed sun in a pass of its own and adds it on the
		# screen: what it lights comes out near white. Forward+ lights in one pass, so its sun is TOY_FPLUS_SUN times as strong
		# for the same room (measured against the compatibility picture from five places in it: within 2.8% a pixel, 0.1% in
		# brightness; 2.5 for the brighter light before 1.34.1)
		if Gfx.fplus: moon.light_energy = float(S.moon[1]) * float(S.get("fplusSun", TOY_FPLUS_SUN))   # (5-1's its own, 1.87.0: see its light above)
		hemi_up.light_energy = 0.0; hemi_dn.light_energy = 0.0
		var fo: Array = S.fillOff
		fill.light_color = Color(S.fill[0]); fill.light_energy = S.fill[1]; fill.light_specular = 0.0; fill.look_at_from_position(Vector3(fo[0], fo[1], fo[2]), Vector3.ZERO, Vector3.UP)
		env.adjustment_saturation = S.grade3d[0]; env.adjustment_contrast = S.grade3d[1]; env.adjustment_brightness = 1.0
		moon.shadow_enabled = true; moon.shadow_caster_mask = 0xFFFFFFFF; shadow_layer.visible = false; moon_shadow.render_target_update_mode = SubViewport.UPDATE_DISABLED; set_ao(false)
		match Store.toy_map(stage):   # (5-1: the kitchen, 1.87.0; 5-2: the bathroom, 1.89.0; 5-3: the living room, 1.90.0; the yard, under its own sky, 1.88.0 till 1.92.0)
			"kitchen": toy = ToyKitchen.new()
			"bathroom": toy = ToyBathroom.new()
			"living": toy = ToyLiving.new()
			_: toy = ToyRoom.new()
		toy.tm = toy_tm; toy.build(self, G); Finest.room(Store.toy_map(stage))
		if not Gfx.fplus: RenderingServer.directional_shadow_atlas_set_size(mini(int(GFX_LEVELS[gfx_level].shadow), shadow_map_size), true)   # (as set_shadow_size, for the room just made)
		return
	(get_node("Night") as Node3D).visible = not S.get("day", false) and not S.get("indoor", false) and not U   # (stage 1: its own, YardUltra's)
	# the harbour skyline and ship only belong to the docks; the village gets the stars and a bigger moon
	for p in _port: p.visible = is_yard(stage)
	(moon_spr.mesh as QuadMesh).size = Vector2.ONE * (92.0 if stage == 2 else 62.0)   # (a billboard keeps no node scale)
	if not is_yard(stage): blink.clear()
	if U: blink = [ultra.mast]   # (its ship's red light, then the cranes' as they are built)
	if S.get("wood", false): wood = ElfWood.new(); wood.build(self, G); return   # (stage 6-1: no crates there, as in all of stage 6)
	if S.get("plain", false): plain = BannerPlain.new(); plain.build(self, G, Realm.picked_race()); return   # (6-2: you start at your own people's landmark)
	if S.get("road", false): road = DemonRoad.new(); road.build(self, G); return   # (6-A: a party of four from the camp in the wood)
	if S.get("altar", false):   # (6-B: alone with your guns, from the west foundry; the summon battle: the landmarks in their niches, you at yours)
		altar = Caldera.new(); altar.build(self, G, Realm.picked_race() if Realm.picked_altar() == "plain" else ""); plain = altar.plain; return
	if S.get("ship", false): Phys.set_world_size(200.0); Phys.set_nav(404, 1.0); ship = Ship.new(); ship.part = Store.ship(stage); ship.build(self, G, S, R); return   # (the one ship, airlock to main hall: z 30 to -194)
	if S.get("lab", false): Phys.set_world_size(Lab.HALF + 1); Phys.set_nav(int(2 * Lab.HALF + 8), 1.0); lab = Lab.new(); lab.build(self, G, S, R); return
	if S.get("savanna", false): Phys.set_world_size(178.0); Phys.set_nav(180, 2.0); safari = Safari.new(); safari.build(self, G, S, R); return
	if S.get("rampart", false):   # (2-1: its own sky of cloud, and no sun to be seen in it)
		dome.material_override = RampartArt.sky(S); sun_spr.visible = false; rampart = Rampart.new(); rampart.build(self, G, S); return
	if S.get("ruins", false):   # (2-2: the storm over the city, no sun in it either)
		dome.material_override = RuinsArt.sky(S); sun_spr.visible = false; ruins = Ruins.new(); ruins.build(self, G, S); return
	if S.get("airbase", false):   # (최종장1: the painted morning, the sun in it)
		var dark: bool = S.get("coast", false); dome.material_override = CoastArt.sky() if dark else AirbaseArt.sky(S); sun_spr.visible = false
		if dark: (get_node("Night") as Node3D).visible = false; airbase = Coast.new(); airbase.build(self, G, S); return   # (최종장2: the bluff over the night sea, 1.121.0)
		if S.get("field", false): field = Field.new(); field.build(self, G, S); return   # (on foot in it)
		airbase = Airbase.new(); airbase.build(self, G, S); return
	if S.get("palace", false): palace = Palace.new(); palace.build(self, G, S); return   # (8-1: 700 m each way, 1.117.0)
	if S.get("barracks", false): barracks = Barracks.new(); barracks.build(self, G, S); return   # (8-2)
	if S.get("korea", false): korea = Korea.new(); korea.build(self, G, S); return   # (8: the relief map of Korea, its sea to wade in)
	Phys.set_world_size(66.0); Phys.set_nav(140, 1.0)
	if stage == 2: village = Village.new(); village.build(self, G, S, R); return

	var gm := PlaneMesh.new(); gm.size = Vector2(240, 240)
	var gmat := YardUltra.ground(S) if U else Gfx.std(Color.WHITE, 0.93, 0.0, _tex.asphalt)   # (the owner's file's: snow on stage 1, wet asphalt on 1-1 and 1-2)
	if not U: gmat.uv1_scale = Vector3(22, 22, 1)
	elif not YardUltra.snowy(S): Finest.polish(gmat, 0.25, 0.0, 0.6)   # (1.106.0: truly wet at 최고, the lamps and the ships in it)
	var ground := MeshInstance3D.new(); ground.mesh = gm; ground.material_override = gmat; G.add_child(ground)

	# perimeter: concrete walls on three sides, the quay edge to the east
	var E := 67.0
	var wall_mat := YardUltra.wall(snow) if U else Gfx.std(Color.WHITE, 0.95, 0.0, _tex.concrete)
	if not U: wall_mat.uv1_scale = Vector3(34, 1, 1)
	for w: Array in [[0.0, -E - 0.6, 2 * E + 2, 1.2], [0.0, E + 0.6, 2 * E + 2, 1.2], [-E - 0.6, 0.0, 1.2, 2 * E + 2]]:
		var wx: float = w[0]; var wz: float = w[1]; var wsx: float = w[2]; var wsz: float = w[3]
		var m := MeshInstance3D.new(); m.mesh = YardUltra.box(Vector3(wsx, 4.2, wsz)) if U else Gfx.box(Vector3(wsx, 4.2, wsz)); m.material_override = wall_mat; m.position = Vector3(wx, 2.1, wz); G.add_child(m)
		if U: MoonShadow.caster(m)   # (the owner's file: the walls cast the moon's shadow)
		Phys.add_collider(wx - wsx / 2, 0, wz - wsz / 2, wx + wsx / 2, 10, wz + wsz / 2, "concrete")
	var curb := MeshInstance3D.new(); curb.mesh = YardUltra.box(Vector3(1, 0.45, 2 * E + 2)) if U else Gfx.box(Vector3(1, 0.45, 2 * E + 2))
	curb.material_override = YardUltra.curb() if U else Gfx.std(lin("c9c6bd"), 0.95, 0.0, _tex.concrete); curb.position = Vector3(E + 0.2, 0.22, 0); G.add_child(curb)
	Phys.add_collider(E - 0.3, 0, -E - 1, E + 1.5, 10, E + 1, "concrete")
	var bol := CylinderMesh.new(); bol.top_radius = 0.22; bol.bottom_radius = 0.28; bol.height = 0.7; bol.radial_segments = 16 if U else 10
	var bx := []
	for i in 12: bx.push_back(Transform3D(Basis.IDENTITY, Vector3(E - 0.1, 0.8, -60 + i * 11)))
	var bolm := Gfx.multimesh(bol, bx); bolm.material_override = YardUltra.bollard() if U else Gfx.std(lin("23262b"), 0.6, 0.5); G.add_child(bolm)
	if U: MoonShadow.caster(bolm)

	# blocks of container stacks with lanes between them
	var place := []; var duel := stage == Store.ST_DUEL   # (1-3: a square in the middle shut in with them, and nothing in it: DuelRing, 1.107.0)
	var stack := func(x: float, z: float, long: bool, axis: String, h: int) -> void:
		var L := 12.19 if long else 6.06
		var hx := L / 2 if axis == "x" else 1.22; var hz := 1.22 if axis == "x" else L / 2
		if h == 0:
			var q := R.next(); h = 1 if q < 0.28 else (2 if q < 0.74 else 3)
		for lv in h: place.push_back({"x": x, "z": z, "long": long, "lv": lv, "ci": int(floor(R.next() * 8)), "axis": axis})
		Phys.add_collider(x - hx, 0, z - hz, x + hx, h * 2.59, z + hz, "metal")
	for bx_: float in [-48.0, -24.0, 0.0, 24.0, 48.0]:
		for bz: float in [-44.0, -22.0, 0.0, 22.0, 44.0]:
			if (bx_ == 0.0 and bz == 0.0) or (duel and DuelRing.gone(bx_, bz)) or R.next() < S.empty: continue
			for k in 4:
				var z := bz - 3.66 + k * 2.44; var p := R.next()
				if p < 0.12: continue
				if p < 0.34:
					if R.next() > 0.15: stack.call(bx_ - 3.05, z, false, "x", 0)
					if R.next() > 0.15: stack.call(bx_ + 3.05, z, false, "x", 0)
				else: stack.call(bx_, z, true, "x", 0)

	if duel:
		for f: Array in DuelRing.FENCE: stack.call(f[0], f[1], true, f[2], f[3])

	# rubber-tyred gantry cranes straddling some blocks (as the owner's file draws the docks they are about to come down: CraneWreck, 1.121.0)
	var crane_mat: Material = null if U else Gfx.std(lin("c9a227"), 0.6, 0.3); var blink_mat := Gfx.backdrop(Gfx.unlit(lin("ff3b3b" if U else "ff3a3a"), false))
	for c: Array in ([[-24.0, -22.0], [24.0, 22.0], [-48.0, 22.0], [48.0, -22.0]] if stage == 1 else [[24.0, 22.0], [-24.0, -22.0], [48.0, 22.0]]):
		var cx: float = c[0]; var cz: float = c[1]; var parts := []; var wr: CraneWreck = CraneWreck.new(cx, cz) if U else null
		for sx: int in [-1, 1]:
			for sz: int in [-1, 1]:
				parts.push_back([0.9, 21, 0.9, sx * 8.5, 10.5, sz * 6.6])
				Phys.add_collider(cx + sx * 8.5 - 0.45, 0, cz + sz * 6.6 - 0.45, cx + sx * 8.5 + 0.45, CraneWreck.FOOT if U else 21.0, cz + sz * 6.6 + 0.45, "metal").fine = wr
		parts.append_array([[18.8, 1.3, 1.3, 0, 21, -6.6], [18.8, 1.3, 1.3, 0, 21, 6.6], [1.3, 1.3, 14.5, -8.5, 21, 0], [1.3, 1.3, 14.5, 8.5, 21, 0]])
		var tx := R.rng(-5, 5)   # (where the trolley is along the beam: drawn from the stage's numbers as it always was)
		parts.append_array([[4, 2, 4, tx, 22.6, 0], [2.2, 2.2, 2.2, 8.5, 17.5, -4.8], [1.6, 0.6, 3.6, -8.5, 0.6, 0], [1.6, 0.6, 3.6, 8.5, 0.6, 0]])
		hooks.push_back(wr.hook() if U else Vector3(cx + tx, 21.6, cz - 2.0))   # (its underside's near edge: what a camera before it and below sees)
		if U: G.add_child(wr.node); wrecks.push_back(wr); wr.grade(gfx_level)
		else: var m := MeshInstance3D.new(); m.mesh = Gfx.merge_boxes(parts); m.material_override = crane_mat; m.position = Vector3(cx, 0, cz); G.add_child(m); MoonShadow.caster(m)
		var bl := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.42 if U else 0.4; sm.height = sm.radius * 2.0; sm.radial_segments = 12 if U else 8; sm.rings = 8 if U else 6
		bl.mesh = sm; bl.material_override = blink_mat; bl.position = wr.beacon() if U else Vector3(cx, 22.3, cz - 6.6); G.add_child(bl); blink.push_back(bl)
		if U: YardUltra.halo(bl, 5.5)   # (a red glow round it, on and off with it)

	# lamp towers: many posts, the six nearest the player get real lights
	var lamp_spots := []
	for x: float in [-36.0, -12.0, 12.0, 36.0]:
		for z: float in [-33.0, -11.0, 11.0, 33.0]:
			if not Phys.occupied(x - 0.3, z - 0.3, x + 0.3, z + 0.3, 0.5): lamp_spots.push_back([x, z])
	if duel: lamp_spots.append_array(DuelRing.LAMPS)
	var pole_x := []; var head_x := []; var cone_x := []; var pool_x := []; var glow_at := []
	for s: Array in lamp_spots:
		var lx: float = s[0]; var lz: float = s[1]; var out: float = s[2] if s.size() > 2 else 0.6
		pole_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx, 8, lz))); Phys.add_collider(lx - 0.25, 0, lz - 0.25, lx + 0.25, 16, lz + 0.25, "metal")
		head_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx + out, 15.9, lz)))
		cone_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx + out, 8.2, lz)))
		pool_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx + out, 0.03, lz))); glow_at.push_back(Vector3(lx + out, 15.5, lz))
		lamps.push_back({"x": lx + out, "y": 15.2, "z": lz})
	var pm := CylinderMesh.new(); pm.top_radius = 0.16; pm.bottom_radius = 0.23 if U else 0.22; pm.height = 16; pm.radial_segments = 12 if U else 8
	var poles := Gfx.multimesh(pm, pole_x); poles.material_override = YardUltra.pole() if U else Gfx.std(lin("3a3f48"), 0.6, 0.6); G.add_child(poles); MoonShadow.caster(poles)
	var hm := BoxMesh.new(); hm.size = Vector3(1.5, 0.34, 0.78) if U else Vector3(1.4, 0.3, 0.7)
	var heads := Gfx.multimesh(hm, head_x); heads.material_override = Gfx.unlit(lin("ffe4ad" if U else "ffd08a")); G.add_child(heads)
	if U:   # stage 1 as the owner's file draws it: its cones of light, its pools on the snow, a glow round every bulb
		var cones_u := Gfx.multimesh(YardUltra.cone_mesh(), cone_x); cones_u.name = "UltraCones"; cones_u.material_override = YardUltra.cone(Color(S.lamp[0]), float(S.cone) * 1.45, e)
		cones_u.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(cones_u)
		var plu := PlaneMesh.new(); plu.size = Vector2(22, 22)
		var pools_u := Gfx.multimesh(plu, pool_x); pools_u.name = "UltraPools"; pools_u.material_override = YardUltra.pool(Color(S.lamp[0]), float(S.pool)); pools_u.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(pools_u)
		if prints != null and prints.on: prints.lamps(pools_u.material_override, pool_x, plu.size.x)   # (1.85.0: the boot prints over them)
		var gl: Array = YardUltra.glow("glow_bulb.webp", 9.5, 0.85)
		for at: Vector3 in glow_at:
			var g := MeshInstance3D.new(); g.mesh = gl[0]; g.material_override = gl[1]; g.position = at; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(g)
	if not U:   # the browser game's cones and pools of light
		var cm := CylinderMesh.new(); cm.top_radius = 0.0; cm.bottom_radius = 6.5; cm.height = 15; cm.radial_segments = 24; cm.cap_top = false; cm.cap_bottom = false
		var csh := Shader.new()
		csh.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled; uniform vec3 col; uniform float op; varying float h;\n#define SHOWN_ADD\n" + Gfx.ALBEDO_GLSL + Gfx.SHOWN_GLSL \
			+ "void vertex(){ h = (VERTEX.y + 7.5) / 15.0; }\nvoid fragment(){ float t = 1.0 - h; float s = t < 0.5 ? mix(1.0, 0.33333, t * 2.0) : mix(0.33333, 0.0, t * 2.0 - 1.0);\n" \
			+ "\tfloat g = s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4);\n#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\n\tALBEDO = albedo_of(col * g); ALPHA = op;\n" \
			+ "#else\n\tALBEDO = shown(sh_show(col * g), op, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX).rgb; ALPHA = 1.0;   // (added as shown: Gfx.SHOWN_GLSL)\n#endif\n}"
		var cmat := ShaderMaterial.new(); cmat.shader = csh; var lc := Color(S.lamp[0]); cmat.set_shader_parameter("col", Vector3(lc.r, lc.g, lc.b)); cmat.set_shader_parameter("op", 0.1)
		var cones := Gfx.multimesh(cm, cone_x); cones.material_override = cmat; cones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(cones)
		var plm := PlaneMesh.new(); plm.size = Vector2(18, 18)
		var pmat := StandardMaterial3D.new(); pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pmat.albedo_texture = _tex.pool; pmat.albedo_color = lin(S.lamp[0])
		pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; pmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; pmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		var pools := Gfx.multimesh(plm, pool_x); pools.material_override = Gfx.see_through(pmat); pools.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(pools)

	# single containers dropped across lanes
	var i := 0; var tries := 0
	while i < S.singles and tries < 300:
		tries += 1
		var x := R.rng(-58, 58); var z := R.rng(-58, 58); var axis := "z" if R.next() < 0.5 else "x"
		var hx := 3.05 if axis == "x" else 1.22; var hz := 1.22 if axis == "x" else 3.05
		if Vector2(x, z - 6).length() < 14 or (duel and DuelRing.inside(x, z, 3.5)) or Phys.occupied(x - hx, z - hz, x + hx, z + hz, 3): continue
		stack.call(x, z, false, axis, 1 if R.next() < 0.6 else 2); i += 1
	# jersey barriers: a ring around the plaza plus some in the lanes
	var bar := [[-6.0, -3.0, "x"], [6.0, -3.0, "x"], [-9.0, 6.0, "z"], [9.0, 6.0, "z"], [0.0, 13.0, "x"], [-3.0, -12.0, "x"], [4.0, -14.0, "z"]] if not duel else []
	i = 0; tries = 0
	while i < 16 and tries < 300:
		tries += 1
		var x := R.rng(-60, 60); var z := R.rng(-60, 60); var a := "x" if R.next() < 0.5 else "z"
		if Phys.occupied(x - 1.6, z - 1.6, x + 1.6, z + 1.6, 1.2) or (duel and DuelRing.inside(x, z, 1.5)): continue
		bar.push_back([x, z, a]); i += 1
	var bar_x := []
	for b: Array in bar:
		var bx0: float = b[0]; var bz0: float = b[1]
		bar_x.push_back(Transform3D(Basis(Vector3.UP, PI / 2 if b[2] == "x" else 0.0), Vector3(bx0, 0, bz0)))
		if b[2] == "x": Phys.add_collider(bx0 - 1.5, 0, bz0 - 0.3, bx0 + 1.5, 0.82, bz0 + 0.3, "concrete")
		else: Phys.add_collider(bx0 - 0.3, 0, bz0 - 1.5, bx0 + 0.3, 0.82, bz0 + 1.5, "concrete")
	var bars := Gfx.multimesh(YardUltra.jersey_mesh() if U else _jersey_mesh(), bar_x)
	if U: bars.material_override = YardUltra.jersey(snow)   # (the owner's file: three.js's bevelled extrusion, one-sided, snow on it on stage 1)
	else: var jm := Gfx.std(lin("d8d6cf"), 0.95, 0.0, _tex.concrete); jm.cull_mode = BaseMaterial3D.CULL_DISABLED; bars.material_override = jm
	G.add_child(bars); MoonShadow.caster(bars)

	# wooden crates all over the yard
	_place_crates(G, S.crates, func() -> Array: return [R.rng(-62, 62), R.rng(-62, 62)],
		func(x: float, z: float) -> bool: return Vector2(x, z - 6).length() >= 5 and not (duel and DuelRing.inside(x, z, 0.8)) and not Phys.occupied(x - 0.6, z - 0.6, x + 0.6, z + 0.6, 0.35),
		false, YardUltra.box(Vector3(1.2, 1.2, 1.2)) if U else null, YardUltra.crate(snow) if U else null)

	# lane paint (stage 1: worn, 1.121.0)
	var line_mat: ShaderMaterial = YardUltra.line(gmat, snow) if U else null; var num_mat: ShaderMaterial = YardUltra.line(gmat, snow, true) if U else null
	if U and not snow: Finest.polish(line_mat, 0.25, 0.0, 0.6); Finest.polish(num_mat, 0.25, 0.0, 0.6)   # (as wet at 최고 as the ground they are on)
	var dash_x := []; var dash_y := 0.0 if U else 0.012   # (stage 1: on the ground itself, YardUltra.LINE_SHADER draws it before the ground)
	for z: float in [-33.0, -11.0, 11.0, 33.0]:
		for t in range(-64, 65, 4):
			if not Phys.occupied(t - 0.1, z - 0.1, t + 0.1, z + 0.1, 0): dash_x.push_back(Transform3D(Basis.IDENTITY, Vector3(t, dash_y, z)))
	for x: float in [-36.0, -12.0, 12.0, 36.0]:
		for t in range(-64, 65, 4):
			if not Phys.occupied(x - 0.1, t - 0.1, x + 0.1, t + 0.1, 0): dash_x.push_back(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(x, dash_y, t)))
	var dmesh := PlaneMesh.new(); dmesh.size = Vector2(2.2, 0.17) if U else Vector2(2.2, 0.16)
	var dashes := Gfx.multimesh(dmesh, dash_x); dashes.material_override = line_mat if U else Gfx.std(lin("c9962c"), 0.85); dashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(dashes)
	if U: dashes.name = "Lines"; dashes.layers = 1 << (Gfx.MAIN_ONLY - 1)   # (paint is flat: the occlusion's camera need not see it)
	if duel: DuelRing.paint(G)
	# the yard number painted on the ground: the browser game's canvas "07", lit like the asphalt it lies on
	# (stage 1: where and as large as the owner's file has it, but a 01 and worn, 1.121.0)
	var lm: Material = num_mat
	if not U:
		var img := Image.create(256, 128, false, Image.FORMAT_RGBA8); img.fill(Color(0, 0, 0, 0))
		Gfx.text(img, "07", load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"), 96, 128, 68, "center", "middle", Color8(201, 150, 44, 230))
		var lmat := Gfx.std(Color(1, 1, 1, 0.6 if stage == 2 else 1.0), 0.85, 0.0, Gfx.tex(img)); lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; lmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; lm = lmat
	var lp := PlaneMesh.new(); lp.size = Vector2(10, 5)
	var lbl := MeshInstance3D.new(); lbl.mesh = lp; lbl.material_override = lm; lbl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lbl.position = Vector3(0, 0.0 if U else 0.014, 1); G.add_child(lbl)
	if U: lbl.name = "Number"; lbl.layers = 1 << (Gfx.MAIN_ONLY - 1)

	# containers, one batch per colour and length
	var groups := {}
	for p: Dictionary in place:
		var k: String = "%d_%d" % [p.ci, 1 if p.long else 0]
		if not groups.has(k): groups[k] = []
		groups[k].push_back(p)
	var door_m := {}; var top_m := {}
	var serial := 418203 + stage * 1111
	for k: String in groups:
		var list: Array = groups[k]; var ci: int = list[0].ci; var long: bool = list[0].long; var color := Color(CONT_COLORS[ci])
		serial = (serial * 7 + 1301) % 1000000
		var owner: String = OWNERS[(ci * 3 + (1 if long else 0)) % OWNERS.size()]
		var mesh := Gfx.box3(12.19 if long else 6.06, 2.59, 2.44)
		if U:   # (stage 1: the owner's file's pictures, each batch's sides with its own code, with their bump and roughness)
			var um: Array = YardUltra.container(ci, long, snow)
			for si in 3: mesh.surface_set_material(si, um[si])
		else:
			if not door_m.has(ci): door_m[ci] = Gfx.std(Color.WHITE, 0.62, 0.3, Gfx.door_tex(color)); top_m[ci] = Gfx.std(lin(Gfx.shade(color, 0.75)), 0.75, 0.25)
			mesh.surface_set_material(0, door_m[ci]); mesh.surface_set_material(1, top_m[ci]); mesh.surface_set_material(2, Gfx.std(Color.WHITE, 0.62, 0.3, Gfx.side_tex(color, Store.iso_code(owner, serial), owner, long)))
		var xs := []
		for p: Dictionary in list: xs.push_back(Transform3D(Basis(Vector3.UP, PI / 2 if p.axis == "z" else 0.0), Vector3(p.x, 1.295 + p.lv * 2.59, p.z)))
		var cmm := Gfx.multimesh(mesh, xs); G.add_child(cmm); MoonShadow.caster(cmm)

	if U and snow:   # (stage 1: the owner's file's snow, big soft flakes and fine ones behind them; cosmetic, the stage's numbers untouched)
		for L: Array in [[1100, 0.36, 1.5, 2.8, 0.95, 0.92, 72.0, 34.0], [1500, 0.18, 0.9, 1.9, 0.55, 0.70, 82.0, 40.0]]:
			var sn := YardUltra.snow(L[0], L[1], L[2], L[3], L[4], L[5], L[6], L[7]); G.add_child(sn); _air.push_back(sn)
	elif U:   # (1-1 and 1-2, 1.83.0: the file's mist motes drifting over the yard, its moods without snow; cosmetic as well)
		var mo := YardUltra.motes(); G.add_child(mo); _air.push_back(mo)

	for w in wrecks: w.stand()   # (what stops you over a broken crane's feet: last, as nothing on the ground makes way for it)
	Phys.index_colliders(); Phys.build_nav()
	spawns.clear()
	for x: float in [-61.0, -36.0, -12.0, 12.0, 36.0, 61.0]:
		for z: float in [-61.0, -33.0, -11.0, 11.0, 33.0, 61.0]:
			if Phys.nav_blocked[Phys.nav_i(z) * Phys.nav_n + Phys.nav_i(x)] == 0 and Vector2(x, z).length() > 14: spawns.push_back({"x": x, "z": z})
	start = {"x": 0.0, "z": 6.0, "yaw": 0.0}

func _jersey_mesh() -> ArrayMesh:
	var prof := PackedVector2Array([Vector2(-0.32, 0), Vector2(0.32, 0), Vector2(0.3, 0.08), Vector2(0.12, 0.3), Vector2(0.1, 0.82), Vector2(-0.1, 0.82), Vector2(-0.12, 0.3), Vector2(-0.3, 0.08)])
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := prof.size()
	for i in n:
		var a := prof[i]; var b := prof[(i + 1) % n]; var u0 := float(i) / n; var u1 := float(i + 1) / n
		var v := [Vector3(a.x, a.y, -1.5), Vector3(b.x, b.y, -1.5), Vector3(b.x, b.y, 1.5), Vector3(a.x, a.y, 1.5)]; var uv := [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 3), Vector2(u0, 3)]
		for t: int in [0, 1, 2, 0, 2, 3]: st.set_uv(uv[t]); st.add_vertex(v[t])
	var tri := Geometry2D.triangulate_polygon(prof)
	for zc: float in [-1.5, 1.5]:
		for t in tri: st.set_uv(prof[t]); st.add_vertex(Vector3(prof[t].x, prof[t].y, zc))
	st.generate_normals()
	return st.commit()

func _place_crates(G: Node3D, count: int, cand: Callable, fits: Callable, with_y := false, mesh: Mesh = null, mat: Material = null) -> void:
	var xs := []; var i := 0; var tries := 0
	while i < count and tries < count * 40:
		tries += 1
		var c: Array = cand.call(); var x: float = c[0]; var z: float = c[1]
		var y: float = c[2] if with_y else 0.0
		if not (fits.call(x, z, y) if with_y else fits.call(x, z)): continue
		var cr := {"idx": xs.size(), "hp": 45.0, "x": x, "z": z, "y": y, "dead": false}
		xs.push_back(Transform3D(Basis(Vector3.UP, randf_range(-0.2, 0.2)), Vector3(x, y + 0.6, z)))
		cr.b = Phys.add_collider(x - 0.6, y, z - 0.6, x + 0.6, y + 1.2, z + 0.6, "wood", cr); crates.push_back(cr); i += 1
	var mmi := Gfx.multimesh(mesh if mesh else Gfx.box(Vector3(1.2, 1.2, 1.2)), xs); mmi.material_override = mat if mat else Gfx.std(Color.WHITE, 0.9, 0.0, _tex.crate); G.add_child(mmi); MoonShadow.caster(mmi); crate_mm = mmi.multimesh; crate_mmi = mmi; crate_xf = xs.duplicate()

## a broken crate gone from the picture: the crates are drawn again from a new MultiMesh (one changed in place does not
## always reach the screen on the web renderer, and the broken crate stayed in view). However many break in one frame (a blast,
## a save loaded), the new MultiMesh is made once, at the end of that frame, before it is drawn
func hide_crate(c: Dictionary) -> void:
	if crate_mm == null or c.idx >= crate_xf.size(): return
	crate_xf[c.idx] = Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(c.x, -5, c.z))
	if not _crate_dirty: _crate_dirty = true; _redraw_crates.call_deferred()

func _redraw_crates() -> void:
	if not _crate_dirty: return
	_crate_dirty = false
	if crate_mm == null: return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = crate_mm.mesh; mm.instance_count = crate_xf.size()
	for i in crate_xf.size(): mm.set_instance_transform(i, crate_xf[i])
	crate_mm = mm
	if is_instance_valid(crate_mmi): crate_mmi.multimesh = mm

func damage_crate(c: Dictionary, dmg: float, _at: Vector3) -> void:
	if c.dead: return
	c.hp -= dmg
	if fx: fx.sparks(_at, 4, [0.85, 0.65, 0.4], 2.5)
	if c.hp > 0.0: return
	c.dead = true
	if c.has("node"):   # a brick wall: its own node
		if is_instance_valid(c.node): (c.node as Node3D).queue_free()
	else: hide_crate(c)
	Phys.remove_collider(c.b); Phys.nav_patch(c.b.minx, c.b.minz, c.b.maxx, c.b.maxz)  # just round it, not the whole grid
	var at := Vector3(c.x, c.y + 0.6, c.z)
	if not c.get("puff", false):   # (a puffball is no crate: it bursts its own way, see ElfWood.puffed)
		if fx: fx.chunks(at, 9, 0.28, "oldwood" if _ultra_on else "wood"); fx.puff(at, 4, 0.35, 0.6)
		Snd.play("crack", 1.0, at)
	if on_crate.is_valid(): on_crate.call(c)

func update_world(dt: float, t: float, px: float, pz: float) -> void:
	moon_shadow.place(px, pz, _shadow_off, float(style.get("stand", 0.0)))   # the shadow box goes with the player, as the browser game's
	_lamp_t -= dt
	if _lamp_t <= 0.0:   # the six lights go to the six nearest lamps (stage 1: ten, every 0.32 s, as the owner's file)
		_lamp_t = 0.32 if _ultra_on else 0.35
		var near := lamps.duplicate()
		near.sort_custom(func(a, b): return (a.x - px) * (a.x - px) + (a.z - pz) * (a.z - pz) < (b.x - px) * (b.x - px) + (b.z - pz) * (b.z - pz))
		for i in lights.size():
			var on := i < near.size() and i < _lamp_n; lights[i].set_meta("on", on)
			lights[i].visible = on   # (2-1, 3-1 and 6-2 have no lamps: six unlit lights stood at their middle, reckoned with for every point drawn within 30 m. 1.105.0)
			if i < near.size(): lights[i].position = Vector3(near[i].x, near[i].y, near[i].z)
		if Finest.on: Finest.fade(self, near, px, pz)
	for i in lights.size():
		var k: float = style.lamp[1] if lights[i].get_meta("on", false) else 0.0
		if style.get("flicker", false) and k > 0.0: k *= 0.85 if steady else (0.2 if sin(t * 17.0 + i * 5.3) > 0.94 else 1.0) * (0.85 + 0.15 * sin(t * 2.7 + i))
		if style.get("fire", false) and k > 0.0: k *= 0.72 if steady else 0.72 + 0.18 * sin(t * 13.0 + i * 2.1) + 0.1 * sin(t * 29.0 + i * 5.7)
		if title_buzz and not steady and k > 0.0: k *= buzz(t, i)
		lights[i].light_energy = k * float(_lamp_fit[0]) * lamp_scale
	for m in fire_mats: (m as ShaderMaterial).set_shader_parameter("ft", t)   # the fires burn on
	for i in blink.size(): blink[i].visible = fmod(t + i * 0.3, 1.8) < (0.28 if _ultra_on else 0.25)
	if _ultra_on and ultra: ultra.update(t, _air)   # (the docks' clouds, sea and snow or mist, on the same clock)
## the 초기화면's crane (1.75.0): the trolley's underside of the gantry crane at (24, 22), which every yard has (INF: none here)
func title_hook() -> Vector3:
	for h: Vector3 in hooks:
		if absf(h.x - 24.0) < 6.0 and absf(h.z - 20.0) < 1.0: return h
	return Vector3.INF
## the sodium lamps' hum behind the 초기화면 (1.75.0): a few percent up and down, and every 7.3 s the second nearest catching twice
static func buzz(t: float, i: int) -> float:
	var k := 1.0 + 0.03 * sin(t * 5.6 + i * 1.9)
	if i == 1:
		var c := fmod(t, 7.3)
		if c < 0.06 or (c > 0.16 and c < 0.21): k *= 0.55
	return k
