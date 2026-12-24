class_name ColossusRig
extends ColossusBones
## How stage 2-2's giant stands, walks and strikes (1.102.0): ColossusArt's meshes on 43 bones posed here each frame. His feet
## stay where he puts them and take turns (the ground jolts under each: `stepped`), the rest of him sways over them; what he does
## with his arms is one of ACTS, a few held poses each with the time he reaches it, one flowing into the next; springs carry the
## jar of a step or of a rocket through him. All in his own metres (12.5 m tall, +z his front, +x his left), turned and set down by
## `pos`, `yaw` and `size`; the fight (Colossus) moves those and asks for acts, and reads back where his fists, his mouth, his
## heads and his limbs are.

# ---- what a pose says: [where it starts, how many numbers] ----
## hip: the hips moved; hr, sp, hd: the hips, the back and the head turned (degrees: bent forward, to his left, over to his right);
## jaw: how far open (0 shut, 1 as he is made); look: how much his head follows you; roar: how far all of them are roaring; cl, cr:
## the shoulders up and forward; lh.. the left hand: its wrist's place, the way its knuckles lie, its palm, the elbow's way out, how
## far it is shut, and whether all that goes by the ground (1: and then as far off as `reach` says) or with his chest (0); rh.. the right;
## fl, fr: a foot's shift and heel up; lm, rm: how much that hand is at his mouth, wherever his head has it
const CH := {"hip": [0, 3], "hr": [3, 3], "sp": [6, 3], "hd": [9, 3], "jaw": [12, 1], "look": [13, 1], "roar": [14, 1], "cl": [15, 2], "cr": [17, 2],
	"lh": [19, 3], "lf": [22, 3], "lp": [25, 3], "le": [28, 3], "lc": [31, 1], "lg": [32, 1], "rh": [33, 3], "rf": [36, 3], "rp": [39, 3], "re": [42, 3], "rc": [45, 1], "rg": [46, 1], "fl": [47, 4], "fr": [51, 4], "lm": [55, 1], "rm": [56, 1]}
const NC := 57
## b?: both sides alike (bh: lh as it is, rh its mirror); in a mirrored act left and right change places
const IDLE := {"hip": [0, -0.22, 0.0], "hr": [5, 0, 0], "sp": [11, 0, 0], "hd": [-8, 0, 0], "jaw": 0.8, "look": 1.0, "roar": 0.0, "bl": [0, 0],
	"bh": [4.72, 5.62, 1.45], "bf": [0.40, -0.80, 0.46], "bp": [-0.82, -0.52, -0.16], "be": [0.42, -0.22, -0.88], "bc": 0.12, "bg": 0.0, "fl": [0, 0, 0, 0], "fr": [0, 0, 0, 0], "lm": 0.0, "rm": 0.0}
## each act: its poses in turn, [when he is in it (s), how he gets there (s: smoothly, i: faster and faster, o: slower and slower, l: evenly), what is
## not as in the pose before]. HITS: the moments that matter (Colossus): a blow landing, something leaving his hand, the roar's start and end
const ACTS := {
	# both fists over his head and down
	"slam": [[0.0, "s", {}], [0.62, "o", {"hip": [0, -0.55, -0.35], "sp": [-8, 0, 0], "hd": [-8, 0, 0], "bh": [3.3, 11.2, 1.9], "bf": [-0.1, 0.95, 0.25], "bp": [-0.55, 0.1, 0.8], "be": [0.9, 0.0, -0.3], "bc": 0.9, "bl": [24, 4], "jaw": 1.2}],
		[1.05, "o", {"hip": [0, 0.12, -0.55], "sp": [-24, 0, 0], "hd": [-10, 0, 0], "bh": [1.35, 13.0, -0.9], "bf": [-0.25, 0.55, -0.8], "bp": [-0.8, 0.3, 0.4], "be": [0.9, 0.2, 0.3], "bc": 1.0, "bl": [40, -8], "jaw": 1.6}],
		[1.30, "i", {"hip": [0, -1.95, 0.75], "hr": [24, 0, 0], "sp": [50, 0, 0], "hd": [-34, 0, 0], "bh": [1.25, 1.02, 5.7], "bf": [-0.15, -0.78, 0.60], "bp": [-0.95, -0.1, -0.2], "be": [0.8, 0.55, -0.2], "bg": 1.0, "bl": [4, 22], "jaw": 1.4}],
		[1.46, "o", {"hip": [0, -1.72, 0.68], "sp": [45, 0, 0], "bh": [1.35, 1.22, 5.55]}], [1.95, "s", {"hip": [0, -1.80, 0.62], "sp": [47, 0, 0], "bh": [1.35, 1.10, 5.5]}],
		[2.55, "s", {"hip": [0, -0.95, 0.2], "hr": [12, 0, 0], "sp": [26, 0, 0], "hd": [-14, 0, 0], "bh": [3.6, 4.6, 3.4], "bf": [0.2, -0.8, 0.56], "bp": [-0.85, -0.45, -0.2], "be": [0.5, -0.1, -0.85], "bg": 0.0, "bc": 0.4, "bl": [0, 0], "jaw": 1.0}], [3.05, "s", IDLE]],
	# one fist round and down (the left; mirrored, the right)
	"punch": [[0.0, "s", {}], [0.50, "o", {"hip": [-0.25, -0.35, -0.3], "hr": [2, 18, 0], "sp": [-6, 30, -5], "hd": [0, -22, 0], "lh": [4.6, 10.9, -1.7], "lf": [0.15, 0.75, -0.65], "lp": [-0.7, 0.3, 0.6], "le": [0.9, -0.1, -0.35], "lc": 1.0, "cl": [30, -12], "rh": [-3.6, 6.2, 3.2], "jaw": 1.35}],
		[0.66, "s", {"sp": [-8, 33, -6]}],
		[0.86, "i", {"hip": [0.35, -1.75, 0.85], "hr": [20, -14, 0], "sp": [44, -24, 6], "hd": [-28, 14, 0], "lh": [1.0, 1.0, 6.1], "lf": [-0.1, -0.75, 0.66], "lp": [-0.96, -0.1, -0.2], "le": [0.85, 0.5, -0.15], "lg": 1.0, "cl": [4, 24], "rh": [-5.0, 6.4, -0.8], "jaw": 1.4}],
		[1.02, "o", {"hip": [0.3, -1.55, 0.78], "sp": [40, -22, 5], "lh": [1.05, 1.2, 5.95]}], [1.35, "s", {"hip": [0.3, -1.6, 0.7], "lh": [1.1, 1.1, 5.9]}],
		[1.85, "s", {"hip": [0.1, -0.8, 0.2], "hr": [10, 0, 0], "sp": [22, -6, 0], "hd": [-12, 0, 0], "lh": [3.8, 4.7, 3.3], "lf": [0.25, -0.8, 0.55], "lp": [-0.85, -0.45, -0.2], "le": [0.5, -0.1, -0.85], "lg": 0.0, "lc": 0.4, "cl": [0, 0], "rh": [-4.72, 5.62, 1.45], "jaw": 1.0}], [2.2, "s", IDLE]],
	# the right arm round along the ground from behind him to his left (mirrored: the left)
	"sweep": [[0.0, "s", {}], [0.80, "o", {"hip": [-0.3, -1.30, -0.1], "hr": [14, -26, 0], "sp": [26, -40, 6], "hd": [-22, 48, 0], "rh": [-6.4, 2.9, -0.6], "rf": [-0.70, -0.45, -0.1], "rp": [0.35, -0.45, 0.82], "re": [-0.3, 0.75, -0.6], "rc": -0.15, "rg": 1.0, "cr": [0, -14], "lh": [4.4, 6.6, 2.6], "jaw": 1.1}],
		[0.98, "s", {"sp": [30, -44, 7]}],
		[1.16, "i", {"hip": [0.0, -1.95, 0.45], "hr": [24, -4, 0], "sp": [44, -4, 0], "hd": [-34, 6, 0], "rh": [-2.4, 1.95, 6.2], "rf": [-0.05, -0.42, 0.9], "rp": [0.94, -0.3, -0.1], "re": [-0.5, 0.8, -0.2], "cr": [0, 20], "jaw": 1.5}],
		[1.36, "l", {"hip": [0.4, -1.70, 0.35], "hr": [18, 24, 0], "sp": [36, 34, -6], "hd": [-26, -34, 0], "rh": [3.3, 2.5, 5.8], "rf": [0.62, -0.32, 0.7], "rp": [0.62, -0.28, -0.72], "re": [-0.6, 0.7, 0.3], "cr": [6, 30], "lh": [5.4, 6.8, -0.6]}],
		[1.75, "o", {"hip": [0.4, -1.1, 0.2], "hr": [12, 28, 0], "sp": [24, 42, -6], "hd": [-14, -40, 0], "rh": [4.0, 4.4, 4.6], "rf": [0.7, -0.1, 0.6]}], [2.25, "s", {"hip": [0.1, -0.6, 0.0], "hr": [8, 6, 0], "sp": [16, 8, 0], "hd": [-10, -8, 0], "rh": [-3.0, 5.0, 3.4], "rf": [-0.2, -0.8, 0.55], "rp": [0.85, -0.5, -0.1], "re": [-0.5, -0.1, -0.85], "rg": 0.0, "rc": 0.2, "cr": [0, 0], "lh": [4.72, 5.62, 1.45], "jaw": 1.0}], [2.65, "s", IDLE]],
	# a foot up and down (the right; mirrored, the left)
	"stomp": [[0.0, "s", {}], [0.55, "o", {"hip": [0.75, 0.05, -0.2], "hr": [-4, 0, -6], "sp": [4, -6, 8], "hd": [16, 0, 0], "bh": [5.3, 7.2, 1.0], "bf": [0.62, -0.5, 0.6], "bc": 0.3, "fr": [0.1, 2.5, 1.5, 0.1], "jaw": 1.2}],
		[0.76, "s", {"hip": [0.8, 0.1, -0.25], "fr": [0.1, 2.75, 1.7, 0.0]}],
		[0.94, "i", {"hip": [0.1, -0.85, 0.45], "hr": [8, 0, 2], "sp": [22, 0, -4], "hd": [4, 0, 0], "bh": [4.9, 5.4, 0.6], "fr": [0.0, 0.0, 1.9, 0.0], "jaw": 1.5}], [1.15, "o", {"hip": [0.1, -0.6, 0.4], "sp": [18, 0, -2]}], [1.45, "s", {}],
		[1.70, "s", {"hip": [0.45, -0.3, 0.1], "fr": [0.0, 0.7, 0.8, 0.4], "bh": [4.8, 5.6, 1.2]}], [1.95, "s", IDLE]],
	# something off the ground, up and behind his head, and at you (the right hand; mirrored, the left)
	"throw": [[0.0, "s", {}], [0.75, "s", {"hip": [-0.3, -2.0, 0.55], "hr": [22, -10, 0], "sp": [46, -14, 6], "hd": [-24, 16, 0], "rh": [-2.9, 1.35, 4.9], "rf": [-0.1, -0.88, 0.46], "rp": [0.45, -0.42, -0.78], "re": [-0.8, 0.5, -0.2], "rc": -0.2, "rg": 1.0, "cr": [0, 20], "lh": [4.6, 6.0, 0.4], "jaw": 0.9}],
		[1.02, "s", {"rh": [-2.9, 1.15, 4.9], "rc": 0.62}],
		[1.62, "s", {"hip": [-0.35, -0.2, -0.5], "hr": [-2, -20, 0], "sp": [-16, -34, 6], "hd": [6, 44, 0], "rh": [-3.6, 11.9, -2.2], "rf": [-0.1, 0.85, -0.5], "rp": [0.2, 0.5, 0.84], "re": [-0.85, 0.1, 0.4], "rg": 0.0, "cr": [34, -14], "lh": [3.6, 7.9, 4.0], "lf": [0.1, 0.1, 1.0], "lp": [-0.3, -0.95, 0.0], "lc": 0.0, "jaw": 1.4}],
		[1.86, "s", {"sp": [-18, -37, 6]}],
		[2.06, "i", {"hip": [0.3, -0.65, 0.65], "hr": [12, 16, 0], "sp": [26, 28, -4], "hd": [-20, -20, 0], "rh": [-1.4, 10.9, 4.6], "rf": [0.0, 0.25, 0.97], "rp": [0.1, -0.95, 0.25], "re": [-0.9, 0.3, 0.0], "rc": -0.1, "cr": [22, 26], "lh": [4.9, 6.2, -0.4], "lf": [0.4, -0.8, 0.45], "lp": [-0.82, -0.52, -0.16], "jaw": 1.6}],
		[2.36, "o", {"hip": [0.35, -1.15, 0.7], "hr": [18, 24, 0], "sp": [40, 36, -6], "hd": [-26, -30, 0], "rh": [1.4, 6.0, 5.0], "rf": [0.25, -0.75, 0.6], "rp": [0.5, -0.6, -0.6], "cr": [0, 20]}], [2.95, "s", IDLE]],
	# a handful of the dead torn out of his own shoulder, and thrown (the right hand)
	"tear": [[0.0, "s", {}], [0.55, "s", {"hip": [0, -0.35, 0.1], "sp": [14, 14, 0], "hd": [4, 22, 0], "rh": [0.9, 9.6, 2.55], "rf": [0.72, 0.42, -0.1], "rp": [0.1, -0.35, -0.93], "re": [-0.6, -0.6, 0.45], "rc": -0.15, "cr": [6, 24], "lh": [5.0, 6.6, 0.4], "cl": [6, -8], "jaw": 0.9}],
		[0.80, "s", {"rh": [0.95, 9.5, 2.1], "rc": 0.8, "jaw": 1.2}],
		[1.12, "i", {"hip": [0, 0.0, -0.45], "sp": [-20, -18, 4], "hd": [-18, -8, 0], "rh": [-3.0, 10.2, 3.3], "rf": [-0.2, 0.75, 0.6], "rp": [0.4, -0.5, -0.75], "re": [-0.85, -0.1, -0.4], "cr": [18, 4], "lh": [5.8, 7.4, 0.4], "jaw": 1.9, "roar": 0.75}],
		[1.55, "s", {"hip": [-0.3, -0.15, -0.5], "hr": [-2, -20, 0], "sp": [-16, -36, 6], "hd": [6, 44, 0], "rh": [-3.6, 11.9, -2.2], "rf": [-0.1, 0.85, -0.5], "rp": [0.2, 0.5, 0.84], "re": [-0.85, 0.1, 0.4], "cr": [34, -14], "lh": [3.6, 7.9, 4.0], "lf": [0.1, 0.1, 1.0], "lp": [-0.3, -0.95, 0.0], "lc": 0.0, "cl": [0, 8], "roar": 0.15}],
		[1.76, "s", {}], [1.98, "i", {"hip": [0.3, -0.65, 0.65], "hr": [12, 16, 0], "sp": [26, 28, -4], "hd": [-20, -20, 0], "rh": [-1.4, 10.9, 4.6], "rf": [0.0, 0.25, 0.97], "rp": [0.1, -0.95, 0.25], "re": [-0.9, 0.3, 0.0], "rc": -0.1, "cr": [22, 26], "lh": [4.9, 6.2, -0.4], "lf": [0.4, -0.8, 0.45], "lp": [-0.82, -0.52, -0.16], "roar": 0.3}],
		[2.28, "o", {"hip": [0.35, -1.15, 0.7], "hr": [18, 24, 0], "sp": [40, 36, -6], "hd": [-26, -30, 0], "rh": [1.4, 6.0, 5.0], "rf": [0.25, -0.75, 0.6], "rp": [0.5, -0.6, -0.6], "cr": [0, 20], "roar": 0.0}], [2.9, "s", IDLE]],
	# as in the owner's film: he stoops, shuts a hand on the dead round his feet, lifts them kicking to his face, stuffs them in, chews
	# and throws his head back to get them down (the right hand; mirrored, the left)
	"eat": [[0.0, "s", {}], [0.72, "s", {"hip": [-0.3, -1.7, 0.45], "hr": [20, -8, 0], "sp": [42, -12, 5], "hd": [-12, 14, 0], "rh": [-2.7, 2.9, 4.6], "rf": [-0.05, -0.86, 0.5], "rp": [0.5, -0.35, -0.78], "re": [-0.8, 0.5, -0.2], "rc": -0.35, "rg": 1.0, "cr": [0, 18], "lh": [4.7, 6.0, 0.6], "jaw": 1.1, "look": 0.3}],
		[1.0, "i", {"hip": [-0.3, -2.1, 0.6], "sp": [48, -14, 6], "rh": [-2.6, 1.3, 5.0]}], [1.24, "s", {"rh": [-2.5, 1.2, 4.9], "rc": 0.62, "jaw": 1.3}],
		[1.95, "s", {"hip": [-0.2, -0.7, 0.1], "hr": [8, -6, 0], "sp": [16, -10, 3], "hd": [12, 12, 0], "rh": [-2.3, 7.5, 4.3], "rf": [0.55, 0.35, 0.75], "rp": [0.55, 0.25, -0.8], "re": [-0.85, -0.45, -0.1], "rg": 0.0, "cr": [6, 14], "jaw": 1.2}],
		[2.55, "s", {"hip": [0, -0.35, -0.1], "hr": [4, 0, 0], "sp": [6, -2, 0], "hd": [6, 0, 0], "rh": [-1.5, 9.6, 4.9], "rf": [0.92, 0.2, 0.3], "rp": [0.2, 0.1, -0.97], "re": [-0.8, -0.55, 0.2], "rm": 0.4, "jaw": 2.0}],
		[2.95, "i", {"sp": [11, 0, 0], "hd": [-6, -3, 0], "rm": 1.0, "rc": 0.5}], [3.08, "i", {"jaw": 0.55}], [3.42, "s", {"hd": [2, 7, 5], "rh": [-2.6, 8.0, 4.9], "rc": -0.1, "rm": 0.0, "jaw": 1.35}],
		[3.60, "i", {"hd": [-4, 9, 7], "jaw": 0.4}], [3.86, "s", {"hd": [3, -5, -5], "rh": [-4.2, 6.4, 2.8], "rf": [-0.40, -0.80, 0.46], "rp": [0.82, -0.52, -0.16], "re": [-0.42, -0.22, -0.88], "jaw": 1.25}], [4.04, "i", {"hd": [-3, -8, -7], "jaw": 0.35}], [4.28, "s", {"hd": [2, 2, 2], "jaw": 1.1}], [4.44, "i", {"jaw": 0.3}],
		[4.86, "s", {"hip": [0, -0.1, -0.2], "sp": [-8, 0, 0], "hd": [-30, 0, 0], "cr": [0, 0], "jaw": 0.15, "look": 0.1}], [5.5, "s", IDLE]],
	# the roar of all of them: he gathers himself in, rises, and opens (roar 1: every mouth on him, every arm)
	"roar": [[0.0, "s", {}], [0.95, "s", {"hip": [0, -1.15, -0.1], "hr": [10, 0, 0], "sp": [36, 0, 0], "hd": [24, 0, 0], "bh": [2.7, 6.3, 3.4], "bf": [-0.45, -0.55, 0.7], "bp": [-0.6, -0.5, -0.62], "be": [0.9, -0.2, -0.4], "bc": 0.9, "bl": [-4, 26], "jaw": 0.25, "look": 0.2}],
		[1.35, "s", {"hip": [0, -1.25, -0.05], "sp": [39, 0, 0]}],
		[1.80, "i", {"hip": [0, 0.10, -0.30], "hr": [-3, 0, 0], "sp": [-17, 0, 0], "hd": [-8, 0, 0], "bh": [5.6, 9.9, 1.2], "bf": [0.62, 0.62, 0.48], "bp": [-0.35, -0.25, 0.9], "be": [0.5, -0.8, -0.3], "bc": -0.2, "bl": [24, -14], "jaw": 1.9, "roar": 1.0, "look": 0.55}],
		[2.05, "o", {"hip": [0, 0.02, -0.42], "sp": [-24, 0, 0], "hd": [-14, 0, 0], "bh": [5.9, 10.3, 0.7]}],
		[3.2, "s", {"sp": [-17, 13, 3], "hd": [-8, 10, 0], "bh": [5.8, 9.9, 1.3]}], [4.3, "s", {"sp": [-18, -13, -3], "hd": [-9, -10, 0]}], [5.2, "s", {"sp": [-14, 0, 0], "hd": [-4, 0, 0], "bh": [5.7, 9.4, 1.6]}],
		[5.9, "s", {"hip": [0, -0.7, 0.1], "hr": [8, 0, 0], "sp": [24, 0, 0], "hd": [6, 0, 0], "bh": [4.3, 5.5, 2.3], "bf": [0.25, -0.85, 0.46], "bp": [-0.82, -0.52, -0.16], "be": [0.42, -0.22, -0.88], "bc": 0.2, "bl": [0, 6], "jaw": 1.15, "roar": 0.0, "look": 0.8}], [6.7, "s", IDLE]],
	# head down at a run, arms back: held till he is told to do something else
	"charge": [[0.0, "s", {}], [0.55, "o", {"hip": [0, -0.8, -0.3], "hr": [10, 0, 0], "sp": [22, 0, 0], "hd": [-24, 0, 0], "bh": [4.6, 7.0, 0.2], "bc": 0.8, "jaw": 1.6}], [0.95, "s", {"hip": [0, -0.75, 0.35], "hr": [16, 0, 0], "sp": [36, 0, 0], "hd": [-40, 0, 0], "bh": [4.5, 6.2, -1.3], "bf": [0.4, -0.85, -0.25], "bp": [-0.8, -0.5, 0.2], "be": [0.7, 0.1, -0.7], "bl": [0, -16], "jaw": 1.55}], [99.0, "s", {}]],
	# hurt enough: he reels, and goes down on one knee and a hand, his mouth hanging open
	"stagger": [[0.0, "s", {}], [0.42, "o", {"hip": [0, -0.2, -0.75], "hr": [-6, 0, 4], "sp": [-20, 10, 5], "hd": [-24, 10, 0], "lh": [5.7, 9.4, -0.2], "lf": [0.7, 0.55, 0.3], "rh": [-5.2, 8.0, 0.6], "rf": [-0.7, 0.3, 0.5], "bc": 0.0, "cl": [18, -8], "jaw": 1.8, "roar": 0.8, "look": 0.2}],
		[1.10, "i", {"hip": [0, -2.45, -0.15], "hr": [12, 0, 0], "sp": [36, -6, 0], "hd": [4, 0, 0], "lh": [2.9, 0.75, 4.3], "lf": [0.12, -0.55, 0.83], "lp": [-0.15, -0.85, -0.5], "le": [0.85, 0.3, -0.4], "lg": 1.0, "cl": [2, 12], "rh": [-2.9, 6.3, 2.9], "rf": [0.35, -0.75, 0.5], "rp": [0.7, -0.5, -0.4], "fl": [0.1, 0, 0.7, 0], "fr": [0, 0, -2.7, 1.1], "jaw": 1.5, "roar": 0.0}],
		[1.30, "o", {"hip": [0, -2.25, -0.15], "sp": [32, -5, 0]}], [1.7, "s", {"hip": [0, -2.42, -0.15], "sp": [36, -6, 0]}], [2.9, "s", {"hip": [0, -2.36, -0.12], "sp": [31, -4, 0], "hd": [-6, 4, 0]}], [4.1, "s", {"hip": [0, -2.42, -0.15], "sp": [36, -6, 0], "hd": [4, -2, 0]}],
		[5.3, "s", IDLE]],
	# out of a heap of the dead he gets up (the opening)
	"rise": [[0.0, "s", {"hip": [0, -3.05, -0.4], "hr": [26, 0, 0], "sp": [66, 0, 0], "hd": [34, 0, 0], "bh": [2.7, 0.75, 3.7], "bf": [0.0, -0.4, 0.9], "bp": [-0.3, -0.9, -0.2], "be": [0.9, 0.35, -0.3], "bg": 1.0, "fl": [0.2, 0, -1.2, 0.95], "fr": [-0.2, 0, -1.2, 0.95], "jaw": 0.35, "look": 0.0}], [0.9, "s", {"hip": [0, -2.95, -0.35], "sp": [62, 0, 0]}],
		[1.7, "s", {"hip": [0.1, -2.2, 0.1], "hr": [26, 0, 0], "sp": [48, 8, 0], "hd": [0, 0, 0], "bh": [2.6, 0.75, 4.0], "fl": [0.1, 0, 0.9, 0.0], "jaw": 0.8}], [2.7, "s", {"hip": [0, -1.2, 0.3], "hr": [18, 0, 0], "sp": [36, 0, 0], "hd": [-18, 0, 0], "bh": [3.4, 3.4, 3.6], "bf": [0.1, -0.8, 0.6], "bp": [-0.8, -0.5, -0.2], "be": [0.5, 0.0, -0.8], "fr": [0, 0, 0.3, 0.0], "jaw": 1.0, "look": 0.6}],
		[3.6, "s", {"hip": [0, -0.1, -0.1], "hr": [2, 0, 0], "sp": [4, 0, 0], "hd": [-6, 0, 0], "bh": [4.9, 6.0, 1.1], "bf": [0.42, -0.8, 0.42], "bp": [-0.82, -0.52, -0.16], "be": [0.42, -0.22, -0.88], "bg": 0.0, "fl": [0, 0, 0, 0], "fr": [0, 0, 0, 0], "jaw": 1.1}], [4.6, "s", IDLE]],
	# the end of him: he reels, his knees go, he hangs there, and falls on his face
	"die": [[0.0, "s", {}], [0.5, "o", {"hip": [0, 0.0, -0.8], "hr": [-6, 0, -4], "sp": [-24, -12, -6], "hd": [-30, -10, 0], "lh": [5.5, 9.0, 0.4], "lf": [0.65, 0.6, 0.3], "rh": [-5.8, 9.6, 0.0], "rf": [-0.7, 0.6, 0.2], "bc": -0.1, "bl": [20, -10], "jaw": 2.0, "roar": 1.0, "look": 0.0}],
		[1.5, "s", {"hip": [0.2, -0.3, -0.2], "sp": [-4, 14, 6], "hd": [-18, 16, 6], "bh": [4.9, 6.4, 1.6], "bf": [0.4, -0.7, 0.55], "bl": [0, 0], "jaw": 1.7, "roar": 0.8}],
		[2.25, "i", {"hip": [0, -3.0, 0.1], "hr": [2, 0, 0], "sp": [20, 4, 0], "hd": [8, 4, 4], "bh": [4.3, 5.0, 1.4], "bf": [0.2, -0.95, 0.2], "fl": [0.1, 0.1, -2.1, 1.25], "fr": [-0.1, 0.1, -2.1, 1.25], "jaw": 1.5, "roar": 0.45}], [2.42, "o", {"hip": [0, -2.8, 0.1], "sp": [14, 2, 0]}],
		[3.3, "s", {"hip": [0, -3.0, 0.2], "sp": [26, -4, 3], "hd": [24, -6, 6], "bh": [3.9, 4.9, 2.0], "jaw": 1.3, "roar": 0.25}],
		[4.25, "i", {"hip": [0, -4.12, 1.2], "hr": [84, 0, 0], "sp": [2, 0, 4], "hd": [-24, 34, 10], "bh": [3.5, 0.70, 8.3], "bf": [0.1, -0.15, 1.0], "bp": [0.0, -1.0, -0.15], "be": [0.9, 0.5, 0.0], "bg": 1.0, "bc": 0.1, "fl": [0.1, 0.15, -3.5, 1.5], "fr": [-0.1, 0.15, -3.5, 1.5], "jaw": 1.1, "roar": 0.1}],
		[4.42, "o", {"hip": [0, -3.95, 1.2], "hr": [82, 0, 0]}], [4.65, "i", {"hip": [0, -4.15, 1.2], "hr": [85, 0, 0], "roar": 0.0}], [99.0, "s", {}]],
}
const HITS := {"slam": [1.30], "punch": [0.86], "sweep": [1.02, 1.40], "stomp": [0.94], "throw": [0.92, 2.02], "tear": [0.98, 1.94], "eat": [1.12, 3.05, 3.58, 4.02, 4.80], "roar": [1.70, 5.45], "stagger": [1.10], "die": [2.25, 4.25], "rise": [2.7]}
const LONG := {"slam": 3.05, "punch": 2.2, "sweep": 2.65, "stomp": 1.95, "throw": 2.95, "tear": 2.9, "eat": 5.5, "roar": 6.7, "charge": 99.0, "stagger": 5.3, "rise": 4.6, "die": 99.0}

# ---- what a shot meets: a round-ended rod between two spots of two bones (their places as he is made), how thick, how hard it is hit, what it is ----
const BODY := [
	[B_HIPS, Vector3(-0.55, 5.35, 0.05), B_HIPS, Vector3(0.55, 5.35, 0.05), 1.05, 1.0, "hips"], [B_BELLY, Vector3(0, 6.35, 0.10), B_BELLY, Vector3(0, 7.0, 0.10), 1.35, 1.0, "belly"],
	[B_CHEST, Vector3(-0.85, 8.1, 0.10), B_CHEST, Vector3(0.85, 8.1, 0.10), 1.30, 1.0, "chest"], [B_HUMP, Vector3(-0.9, 9.0, 0.10), B_HUMP, Vector3(0.9, 9.0, 0.10), 1.05, 1.0, "hump"],
	[B_NECK, Vector3(0, 9.6, 0.65), B_HEAD, Vector3(0, 10.4, 1.05), 0.85, 1.0, "neck"], [B_HEAD, Vector3(0, 11.15, 1.35), B_HEAD, Vector3(0, 11.45, 1.30), 1.10, 1.25, "head"],
	[B_UARML, Vector3(2.15, 8.85, 0.10), B_FARML, Vector3(3.74, 7.27, 0.32), 0.80, 0.8, "arm"], [B_FARML, Vector3(3.74, 7.27, 0.32), B_HANDL, Vector3(5.05, 5.80, 1.08), 0.68, 0.8, "arm"], [B_HANDL, Vector3(5.25, 5.45, 1.25), B_HANDL, Vector3(5.70, 4.75, 1.50), 0.60, 0.8, "hand"],
	[B_UARMR, Vector3(-2.15, 8.85, 0.10), B_FARMR, Vector3(-3.74, 7.27, 0.32), 0.80, 0.8, "arm"], [B_FARMR, Vector3(-3.74, 7.27, 0.32), B_HANDR, Vector3(-5.05, 5.80, 1.08), 0.68, 0.8, "arm"], [B_HANDR, Vector3(-5.25, 5.45, 1.25), B_HANDR, Vector3(-5.70, 4.75, 1.50), 0.60, 0.8, "hand"],
	[B_THIGHL, Vector3(0.95, 4.9, 0.0), B_SHINL, Vector3(1.32, 3.0, 0.20), 0.82, 0.8, "leg"], [B_SHINL, Vector3(1.32, 3.0, 0.20), B_FOOTL, Vector3(1.5, 0.95, -0.15), 0.62, 0.8, "leg"], [B_FOOTL, Vector3(1.55, 0.35, -0.2), B_TOESL, Vector3(2.0, 0.25, 1.2), 0.42, 0.7, "foot"],
	[B_THIGHR, Vector3(-0.95, 4.9, 0.0), B_SHINR, Vector3(-1.32, 3.0, 0.20), 0.82, 0.8, "leg"], [B_SHINR, Vector3(-1.32, 3.0, 0.20), B_FOOTR, Vector3(-1.5, 0.95, -0.15), 0.62, 0.8, "leg"], [B_FOOTR, Vector3(-1.55, 0.35, -0.2), B_TOESR, Vector3(-2.0, 0.25, 1.2), 0.42, 0.7, "foot"]]
const MOUTH := Vector3(0, 10.05, 1.95)   # (the middle of his open mouth, with the head)

const ARM := [[B_UARML, B_FARML, B_HANDL, B_CLAVL], [B_UARMR, B_FARMR, B_HANDR, B_CLAVR]]; const LEG := [[B_THIGHL, B_SHINL, B_FOOTL, B_TOESL], [B_THIGHR, B_SHINR, B_FOOTR, B_TOESR]]
const FING := [[B_TH1L, B_TH2L, B_F2AL, B_F2BL, B_F3AL, B_F3BL, B_F4AL, B_F4BL, B_F5AL, B_F5BL], [B_TH1R, B_TH2R, B_F2AR, B_F2BR, B_F3AR, B_F3BR, B_F4AR, B_F4BR, B_F5AR, B_F5BR]]
const HDIR := Vector3(0.5220, -0.7629, 0.3815); const HPALM := Vector3(-0.7884, -0.6022, -0.1254)   # (the left hand as he is made: the way its knuckles lie, its palm)
const GRIP := HDIR * 0.90 + HPALM * 0.75   # (from the wrist to what the hand holds)
const ANKLE := 0.97; const BALL := 1.30; const HEEL := 0.55
# ---- springs: the back's bend, its turn, its roll; the head's nod and turn; how far a step drops him; the arms' swing fore and aft, across; the jaw ----
const SK := [46.0, 40.0, 40.0, 70.0, 60.0, 60.0, 26.0, 24.0, 110.0]; const SD := [6.0, 5.6, 5.6, 7.5, 7.0, 8.0, 3.6, 3.6, 7.0]
const S_BACK := 0; const S_TURN := 1; const S_ROLL := 2; const S_NOD := 3; const S_HTURN := 4; const S_DROP := 5; const S_ARMZ := 6; const S_ARMX := 7; const S_JAW := 8

static var _acts := {}; static var _idle := PackedFloat32Array(); static var _off := PackedVector3Array(); static var _len := PackedFloat32Array(); static var _fr: Array[Basis] = []

## the acts written out: each pose all its numbers (what a pose leaves out is as in the one before)
static func ready_made() -> void:
	if not _idle.is_empty(): return
	_idle.resize(NC); _lay(_idle, IDLE)
	for n: String in ACTS:
		var l := []; var v := _idle.duplicate()
		for q: Array in ACTS[n]: v = v.duplicate(); _lay(v, q[2]); l.push_back([float(q[0]), str(q[1]), v])
		_acts[n] = l
	for b in NB: _off.push_back((REST[b] as Vector3) - ((REST[PARENT[b]] as Vector3) if PARENT[b] >= 0 else Vector3.ZERO))
	for i in 4:
		var L: Array = ARM[i] if i < 2 else LEG[i - 2]; var a: Vector3 = REST[L[0]]; var b: Vector3 = REST[L[1]]; var c: Vector3 = REST[L[2]]; _len.push_back(a.distance_to(b)); _len.push_back(b.distance_to(c))
		var u := (c - a).normalized(); var pole := (b - a) - u * (b - a).dot(u); _fr.push_back(frame(b - a, pole).transposed()); _fr.push_back(frame(c - b, pole).transposed())
static func _lay(v: PackedFloat32Array, d: Dictionary) -> void:
	for k: String in d:
		var x: Array = d[k] if d[k] is Array else [d[k]]
		if CH.has(k):
			var o: int = CH[k][0]
			for j in x.size(): v[o + j] = float(x[j])
			continue
		for s in 2:   # (both sides: the right one the left's mirror)
			var kk := ("cl" if s == 0 else "cr") if k == "bl" else ("l" if s == 0 else "r") + k.substr(1); var o2: int = CH[kk][0]
			for j in x.size(): v[o2 + j] = float(x[j]) * (-1.0 if s == 1 and j == 0 and x.size() == 3 else 1.0)
## the same pose with left and right changed over
static func mirror(v: PackedFloat32Array) -> PackedFloat32Array:
	var o := v.duplicate(); o[0] = -v[0]
	for k: int in [3, 6, 9]: o[k + 1] = -v[k + 1]; o[k + 2] = -v[k + 2]
	for j in 2: o[15 + j] = v[17 + j]; o[17 + j] = v[15 + j]
	for j in 14: var m := -1.0 if j in [0, 3, 6, 9] else 1.0; o[19 + j] = v[33 + j] * m; o[33 + j] = v[19 + j] * m
	for j in 4: var m := -1.0 if j == 0 else 1.0; o[47 + j] = v[51 + j] * m; o[51 + j] = v[47 + j] * m
	o[55] = v[56]; o[56] = v[55]; return o
## three axes: along d, out toward p, and across
static func frame(d: Vector3, p: Vector3) -> Basis:
	var x := d.normalized(); var y := p - x * p.dot(x); y = y.normalized() if y.length_squared() > 1e-9 else x.cross(Vector3.UP if absf(x.y) < 0.9 else Vector3.RIGHT).normalized(); return Basis(x, y, x.cross(y))
static func _ease(how: String, t: float) -> float:
	match how:
		"i": return t * t * (1.0 + 0.35 * t) / 1.35 if t < 1.0 else 1.0
		"o": var u := 1.0 - t; return 1.0 - u * u * u
		"l": return t
	return t * t * (3.0 - 2.0 * t)

# ---- him ----
var pos := Vector3.ZERO; var yaw := 0.0; var size := 1.0; var alive := true; var phone := false
var stepped: Callable = Callable()      # (which foot, where, how hard: 0 to 1): a foot has come down
var rng := RandomNumberGenerator.new()   # his own: how he looks never draws on the fights' numbers
var P := PackedVector3Array(); var G: Array[Basis] = []; var rows := PackedVector4Array()
var sx := PackedFloat32Array(); var sv := PackedFloat32Array(); var clock := 0.0
# what he is at
var act := ""; var act_t := 0.0; var act_k := 1.0; var flip := false; var V := PackedFloat32Array(); var _from := PackedFloat32Array(); var _mix := 1.0; var _mix_t := 0.3; var haste := 1.0
# how he goes
var last := Vector3.ZERO; var vel := Vector3.ZERO; var moving := false; var ph := 0.0; var go := 0.0; var hip_y := 0.0; var stood := 0.0; var put := false; var drop := 0.0; var back := false
var at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var turned := PackedFloat32Array([0, 0]); var tilt := PackedFloat32Array([0, 0]); var lift := PackedFloat32Array([0, 0]); var on := [true, true]; var own := PackedFloat32Array([1, 1])
var from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var fturn := PackedFloat32Array([0, 0]); var ftilt := PackedFloat32Array([0, 0])
var look := 0.0; var nod := 0.0; var you := Vector3(0, 1.7, 30); var roar := 0.0; var roar_k := 1.0   # (roar_k: how much of the pack is left to roar)
var reach := Vector3.ZERO   # how far from where the act has it a hand that goes by the ground comes down (his own metres)

func _init() -> void:
	ready_made(); P.resize(NB); rows.resize(NB * 3); sx.resize(SK.size()); sv.resize(SK.size()); V = _idle.duplicate(); _from = V.duplicate(); rng.seed = 90210; clock = 3.0
	for b in NB: G.push_back(Basis.IDENTITY); P[b] = REST[b]

func place(p: Vector3, y: float) -> void: pos = p; yaw = y; last = p; stood = y; put = false

## begins an act (mirrored: left and right changed over); fast: how much quicker than it is written
func play(n: String, mirrored := false, fast := 1.0, blend := 0.28) -> void:
	_from = V.duplicate(); _mix = 0.0; _mix_t = blend; act = n; act_t = 0.0; flip = mirrored; haste = fast
func stop(blend := 0.5) -> void: play("", false, 1.0, blend)
## how far into it he is by the act's own clock, and whether it is over
func busy() -> bool: return act != ""

func own_of(p: Vector3) -> Vector3:
	var c := cos(yaw); var s := sin(yaw); var d := (p - pos) / size; return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c)
func world_of(p: Vector3) -> Vector3:
	var c := cos(yaw); var s := sin(yaw); return pos + Vector3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c) * size
## a spot of his as he is made, carried by a bone: where it is now in his own space; and in the world
func spot(b: int, p: Vector3) -> Vector3: return P[b] + G[b] * (p - (REST[b] as Vector3))
func spot_w(b: int, p: Vector3) -> Vector3: return world_of(spot(b, p))
func fist(i: int) -> Vector3: var h: int = ARM[i][2]; return world_of(P[h] + G[h] * ((HDIR if i == 0 else HDIR * Vector3(-1, 1, 1)) * 0.95))
func palm(i: int) -> Vector3: var h: int = ARM[i][2]; return world_of(P[h] + G[h] * (GRIP * (Vector3(1, 1, 1) if i == 0 else Vector3(-1, 1, 1))))
## how a hand is turned in the world (x the way its knuckles lie, y out of its palm)
func hand(i: int) -> Basis: var h: int = ARM[i][2]; var m := Vector3(1, 1, 1) if i == 0 else Vector3(-1, 1, 1); return Basis(Vector3.UP, yaw) * frame(G[h] * (HDIR * m), G[h] * (HPALM * m))
func mouth() -> Vector3: return spot_w(B_HEAD, MOUTH)
func mouth_way() -> Vector3: return (Basis(Vector3.UP, yaw) * (G[B_HEAD] * Vector3(0, -0.22, 1.0))).normalized()

# ---- each frame ----
## moves him on by dt (eye: where you are): his act, his feet, his springs, every bone
func step(dt: float, eye: Vector3) -> void:
	clock += dt; you = own_of(eye)
	if act != "":
		act_t += dt * haste
		if act_t >= float(LONG[act]): play("", false, 1.0, 0.01)
	_feet(dt); _springs(dt)
	var T := _wants(); _mix = minf(1.0, _mix + dt / maxf(_mix_t, 0.001)); var k := _mix * _mix * (3.0 - 2.0 * _mix)
	for j in NC: V[j] = lerpf(_from[j], T[j], k)
	roar = clampf(V[14], 0.0, 1.0); _pose(dt)

## the pose asked for now: the act's, or how he stands and walks
func _wants() -> PackedFloat32Array:
	if act == "": return _gait()
	var K: Array = _acts[act]; var i := 0
	while i + 1 < K.size() and act_t >= float(K[i + 1][0]): i += 1
	var a: PackedFloat32Array = K[i][2] if i > 0 or act in ["rise"] else _gait(); var o: PackedFloat32Array
	if i + 1 >= K.size(): o = a.duplicate()
	else:
		var t0: float = K[i][0]; var t1: float = K[i + 1][0]; var k := _ease(K[i + 1][1], clampf((act_t - t0) / maxf(t1 - t0, 0.001), 0.0, 1.0)); var b: PackedFloat32Array = K[i + 1][2]
		if i + 2 == K.size() and act != "die" and act != "charge": b = _gait() if not flip else mirror(_gait())
		if i == 0 and flip and not act in ["rise"]: a = mirror(a)
		o = PackedFloat32Array(); o.resize(NC)
		for j in NC: o[j] = lerpf(a[j], b[j], k)
	return mirror(o) if flip else o

## standing and walking: his weight from foot to foot, his arms swinging, his breath
func _gait() -> PackedFloat32Array:
	var v := _idle.duplicate(); var br := sin(clock * 1.55); var sw := sin(TAU * (ph + 0.12)) * go; var run := smoothstep(4.0, 7.5, vel.length() / size)
	v[1] += -0.05 * br * (1.0 - go) - 0.25 * run; v[6] += 1.6 * br + 5.0 * go + 12.0 * run; v[9] += -1.2 * br - 3.0 * go - 9.0 * run; v[12] += 0.10 * br + 0.25 * run + 0.10 * sin(clock * 0.61)
	v[0] += 0.10 * sin(clock * 0.47) * (1.0 - go); v[8] += 1.5 * sin(clock * 0.47) * (1.0 - go)
	for s in 2:   # (each arm goes with the other side's leg)
		var o := 19 if s == 0 else 33; var m := 1.0 if s == 0 else -1.0; var w := sw * m
		v[o] += m * (0.05 * br - 0.12 * absf(w)); v[o + 1] += 0.10 * br + 0.32 * maxf(w, 0.0) + 0.9 * run; v[o + 2] += 1.15 * w + 0.12 * sin(clock * 0.53 + s * 2.0) * (1.0 - go); v[o + 5] += 0.30 * w; v[o + 12] += 0.12 * sin(clock * 0.8 + s * 1.7) + 0.35 * run
	return v

static func stride(s: float) -> float: return clampf(3.7 + 1.30 * s, 4.6, 12.0)
static func duty(s: float) -> float: return lerpf(0.68, 0.42, smoothstep(1.5, 8.0, s))
func _stance(i: int) -> Vector3: return Vector3(1.62, 0.0, 0.30) if i == 0 else Vector3(-1.62, 0.0, -0.30)
func _afresh() -> void:
	stood = yaw; moving = false; vel = Vector3.ZERO
	for i in 2: at[i] = world_of(_stance(i)); turned[i] = yaw; tilt[i] = 0.0; lift[i] = 0.0; on[i] = true; own[i] = 1.0
func _down(i: int, hard: float) -> void:
	sv[S_DROP] -= 1.7 * hard; sv[S_BACK] += 0.42 * hard; sv[S_NOD] += 0.55 * hard; sv[S_ROLL] += (0.24 if i == 0 else -0.24) * hard; sv[S_JAW] += 1.1 * hard; sv[S_ARMX] += (0.5 if i == 0 else -0.5) * hard
	if stepped.is_valid(): stepped.call(i, at[i], hard)

func _feet(dt: float) -> void:
	var d := pos - last; last = pos
	if not put or d.length_squared() > 16.0: put = true; _afresh(); return
	vel = vel.lerp(Vector3(d.x, 0.0, d.z) / maxf(dt, 0.0005), 1.0 - exp(-dt * 6.0)); var s := vel.length() / size
	moving = s > (0.35 if moving else 0.7); go = lerpf(go, clampf(s / 1.6, 0.0, 1.0) if moving else 0.0, 1.0 - exp(-dt * 3.5))
	if moving:
		var wd := vel.normalized(); var w := wrapf(atan2(wd.x, wd.z) - yaw, -PI, PI); back = absf(w) > (1.5 if back else 1.9); var t := wrapf(w + PI, -PI, PI) if back else w
		hip_y = lerpf(hip_y, clampf(t * 0.6, -0.6, 0.6), 1.0 - exp(-dt * 4.0)); stood = yaw; var fw := 0.0 if back else clampf(cos(t), 0.0, 1.0)
		var st := stride(s); var du := duty(s); var c := du * st; var hy := yaw + hip_y; var left := Basis(Vector3.UP, hy).x; ph = fposmod(ph + s * dt / st, 1.0); var a0 := -0.52 * c; var a1 := 0.48 * c; var away := (1.0 - du) * st; var wide := lerpf(1.35, 0.95, smoothstep(2.0, 7.0, s))
		for i in 2:
			var q := fposmod(ph + 0.5 * i, 1.0); var sd := left * ((wide if i == 0 else -wide) * size); own[i] = 1.0
			if q < du:
				var g := q / du
				if not on[i]: on[i] = true; at[i] = pos + wd * ((a1 - q * st) * size) + sd; at[i].y = pos.y; turned[i] = hy; _down(i, clampf(0.45 + s * 0.09, 0.45, 1.0))
				lift[i] = 0.0; at[i].y = pos.y; tilt[i] = lerpf(tilt[i], (0.55 * smoothstep(0.62, 1.0, g) - 0.12 * (1.0 - smoothstep(0.0, 0.16, g))) * fw, 1.0 - exp(-dt * 16.0))
			else:
				var u := (q - du) / (1.0 - du)
				if on[i]: on[i] = false; from[i] = at[i] - (pos + wd * (a0 * size) + sd); ftilt[i] = tilt[i]; fturn[i] = turned[i]
				var u2 := u * u; var u3 := u2 * u; var along := lerpf(a0, a1, 3.0 * u2 - 2.0 * u3) - away * ((u3 - 2.0 * u2 + u) * 0.45 + (u3 - u2) * 0.5)
				at[i] = pos + wd * (along * size) + sd + from[i] * (1.0 - smoothstep(0.0, 0.7, u)); at[i].y = pos.y; lift[i] = (0.55 + 0.10 * s) * pow(sin(PI * pow(u, 0.85)), 1.2); turned[i] = lerp_angle(fturn[i], hy, smoothstep(0.0, 0.7, u))
				tilt[i] = lerpf(lerpf(ftilt[i], (0.42 + 0.05 * s) * fw, smoothstep(0.0, 0.3, u)), -0.12 * fw, smoothstep(0.35, 0.95, u))
		return
	# standing: his feet stay as he turns, and step round one after the other when he has turned too far for them
	if absf(wrapf(yaw - stood, -PI, PI)) > 0.42: stood = yaw
	hip_y = lerpf(hip_y, clampf(wrapf(stood - yaw, -PI, PI), -0.5, 0.5), 1.0 - exp(-dt * 3.0)); var c2 := cos(stood); var s2 := sin(stood); var worst := -1; var most := 1.0
	for i in 2:
		var q := _stance(i); var to := pos + Vector3(q.x * c2 + q.z * s2, 0.0, -q.x * s2 + q.z * c2) * size
		if own[i] < 1.0:
			own[i] = minf(1.0, own[i] + dt / 0.72); var k := smoothstep(0.0, 1.0, own[i]); at[i] = from[i].lerp(to, k); turned[i] = lerp_angle(fturn[i], stood, k); lift[i] = 0.62 * sin(PI * own[i]) + (1.0 - k) * lift[i] * 0.5; tilt[i] = ftilt[i] * (1.0 - k) + 0.22 * sin(PI * own[i])
			if own[i] >= 1.0: on[i] = true; lift[i] = 0.0; _down(i, 0.45)
		else:
			tilt[i] = lerpf(tilt[i], 0.0, 1.0 - exp(-dt * 7.0)); lift[i] = lerpf(lift[i], 0.0, 1.0 - exp(-dt * 7.0)); at[i].y = pos.y
			var far := Vector2(at[i].x - to.x, at[i].z - to.z).length() / (0.55 * size) + absf(wrapf(turned[i] - stood, -PI, PI)) / 0.4 + (2.0 if not on[i] else 0.0)
			if far > most: most = far; worst = i
	if worst >= 0 and own[1 - worst] >= 1.0 and not act in ["stomp", "stagger", "die", "rise"]: own[worst] = 0.0; from[worst] = at[worst]; fturn[worst] = turned[worst]; ftilt[worst] = tilt[worst]; on[worst] = false

func _springs(dt: float) -> void:
	var n := int(ceil(dt / 0.02)); var h := dt / maxf(1.0, n)
	for k in n:
		for i in sx.size(): sv[i] += (-SK[i] * sx[i] - SD[i] * sv[i]) * h; sx[i] += sv[i] * h

func _on(b: int, turn: Basis) -> void: var a: int = PARENT[b]; P[b] = P[a] + G[a] * _off[b]; G[b] = G[a] * turn
## a limb (0, 1 the arms, 2, 3 the legs) from where its top joint is to w, its middle joint out toward pole
func _limb(i: int, w: Vector3, pole: Vector3) -> void:
	var L: Array = ARM[i] if i < 2 else LEG[i - 2]; var s := P[L[0]]; var l1 := _len[i * 2]; var l2 := _len[i * 2 + 1]; var to := w - s; var d := clampf(to.length(), absf(l1 - l2) + 0.3, (l1 + l2) * 0.9985); var u := to.normalized()
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d); var h := sqrt(maxf(0.0, l1 * l1 - a * a)); var pp := pole - u * pole.dot(u); pp = pp.normalized() if pp.length_squared() > 1e-8 else Vector3.BACK
	var m := s + u * a + pp * h; P[L[1]] = m; P[L[2]] = s + u * d; G[L[0]] = frame(m - s, pp) * _fr[i * 2]; G[L[1]] = frame(P[L[2]] - m, pp) * _fr[i * 2 + 1]

func _v3(o: int) -> Vector3: return Vector3(V[o], V[o + 1], V[o + 2])
func _deg(o: int) -> Vector3: return Vector3(deg_to_rad(V[o]), deg_to_rad(V[o + 1]), deg_to_rad(V[o + 2]))

func _pose(dt: float) -> void:
	var s := vel.length() / size; var sw := cos(TAU * ph) * go; var run := smoothstep(4.0, 7.5, s)
	# where he looks: his head follows you, his back a little of the way
	var lk := V[13]; var flat := Vector2(you.x, you.z - 1.4).length(); var wy := clampf(atan2(you.x, you.z - 1.4), -1.0, 1.0) * lk if you.z > -4.0 else 0.0; var wp := clampf(atan2(10.9 + V[1] - you.y, maxf(flat, 1.0)), -0.35, 0.95) * lk
	look = lerpf(look, wy, 1.0 - exp(-dt * 3.2)); nod = lerpf(nod, wp, 1.0 - exp(-dt * 3.2))
	# the hips: over his feet, up and down with each step, down as far as a planted leg asks
	var hp: Vector3 = (REST[B_HIPS] as Vector3) + _v3(0); hp.y += -(0.10 + 0.09 * run) * cos(2.0 * TAU * (ph - 0.14)) * go + sx[S_DROP] - 0.12 * go; hp.x += 0.30 * go * sin(TAU * (ph + 0.07)) * (1.0 - 0.6 * run)
	var hr := _deg(3); var hb := Basis.from_euler(Vector3(hr.x, hr.y + hip_y + 0.13 * sw, hr.z + 0.045 * go * sin(TAU * (ph + 0.05))))
	var ank: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var need := 0.0
	for i in 2:
		var o := 47 + 4 * i; var fy := wrapf(turned[i] - yaw, -PI, PI); var q := own_of(at[i]) + Basis(Vector3.UP, fy) * Vector3(V[o], 0.0, V[o + 2]); var a := tilt[i] + V[o + 3]; var up := lift[i] + V[o + 1]; var fd := Basis(Vector3.UP, fy + (0.46 if i == 0 else -0.46)).z; var ca := cos(a); var sa := sin(a)
		var ahead := BALL - BALL * ca + ANKLE * sa if a > 0.0 else -HEEL + HEEL * ca + ANKLE * sa; var high := ANKLE * ca + (BALL * sa if a > 0.0 else -HEEL * sa)
		ank[i] = Vector3(q.x, maxf(q.y, 0.0) + up + high, q.z) + fd * ahead - Basis(Vector3.UP, fy) * Vector3(0, 0, 0.0); var ax := Vector3.UP.cross(fd).normalized()
		G[LEG[i][2]] = Basis(ax, a) * Basis(Vector3.UP, fy); G[LEG[i][3]] = Basis(ax, (minf(a, 0.0) if a < 0.9 else a - 0.9) if up < 0.05 else a) * Basis(Vector3.UP, fy)
		var j := hp + hb * _off[LEG[i][0]]; var r2 := pow((_len[4 + 2 * i] + _len[5 + 2 * i]) * 0.995, 2.0) - Vector2(j.x - ank[i].x, j.z - ank[i].z).length_squared()
		if on[i] and up < 0.05: need = maxf(need, j.y - ank[i].y - sqrt(maxf(r2, 0.6)))
	drop = maxf(need, lerpf(drop, need, 1.0 - exp(-dt * 7.0))); hp.y -= minf(drop, 2.4); P[B_HIPS] = hp; G[B_HIPS] = hb
	# the back: three joints share its bend; it turns against the hips as he walks
	var sp := _deg(6) + Vector3(sx[S_BACK] * 0.6, look * 0.34 - hip_y * 0.8 - 0.26 * sw + sx[S_TURN], sx[S_ROLL] - 0.05 * go * sin(TAU * (ph + 0.05))); var hd := _deg(9); var bl := nod * 0.22 * clampf(1.0 - V[6] / 40.0, 0.0, 1.0)
	_on(B_BELLY, Basis.from_euler(Vector3(sp.x * 0.38, sp.y * 0.36, sp.z * 0.4))); _on(B_CHEST, Basis.from_euler(Vector3(sp.x * 0.42 + bl * 0.6, sp.y * 0.42, sp.z * 0.4))); _on(B_HUMP, Basis.from_euler(Vector3(sp.x * 0.20 + bl * 0.4, sp.y * 0.22, sp.z * 0.2)))
	# the head: down at you however he is bent, as far as his neck lets it
	var bent := deg_to_rad(V[3] + V[6] * 0.82) * 0.55 * lk + bl; var hx := hd.x + (nod - bl - bent * 0.8) * 0.72 - (0.10 if lk > 0.0 else 0.0); var hy2 := hd.y + look * 0.62
	_on(B_NECK, Basis.from_euler(Vector3(clampf(hx * 0.42, -0.6, 0.55) + sx[S_NOD] * 0.4, hy2 * 0.42, hd.z * 0.4))); _on(B_HEAD, Basis.from_euler(Vector3(clampf(hx * 0.58, -0.7, 0.7) + sx[S_NOD] * 0.6 + roar * 0.025 * sin(clock * 41.0), hy2 * 0.58 + sx[S_HTURN] + roar * 0.02 * sin(clock * 33.0), hd.z * 0.6)))
	_on(B_JAW, Basis(Vector3.RIGHT, deg_to_rad(GAPE) * (clampf(V[12] + sx[S_JAW] * 0.4 + roar * 0.06 * sin(clock * 37.0), 0.0, 2.05) - 1.0)))
	# the arms
	var CB := G[B_CHEST]; var CP := P[B_CHEST]; var CR: Vector3 = REST[B_CHEST]
	for i in 2:
		var o := 19 + 14 * i; var m := 1.0 if i == 0 else -1.0; var c := 15 + 2 * i; var L: Array = ARM[i]; var g := clampf(V[o + 13], 0.0, 1.0)
		_on(L[3], Basis.from_euler(Vector3(0.0, -m * deg_to_rad(V[c + 1]), m * deg_to_rad(V[c])))); _on(L[0], Basis.IDENTITY)
		var h := _v3(o) + reach * g; var f := _v3(o + 3); var p := _v3(o + 6); var e := _v3(o + 9); var hang := (1.0 - g) * clampf((9.5 - h.y) / 3.0, 0.0, 1.0)
		var w := (CP + CB * (h - CR)).lerp(h, g) + Vector3(sx[S_ARMX], 0.35 * absf(sx[S_ARMZ]), sx[S_ARMZ]) * hang; var q := G[B_CHEST].get_rotation_quaternion().slerp(Quaternion.IDENTITY, maxf(g, hang * 0.65)); f = q * f; p = q * p; e = q * e
		var F0 := frame(HDIR * Vector3(m, 1, 1), HPALM * Vector3(m, 1, 1)); var H := frame(f, p) * F0.transposed(); var mo := V[55 + i]
		if mo > 0.0: w = w.lerp(spot(B_HEAD, MOUTH + Vector3(0, -0.12, 0.75)) - H * (GRIP * Vector3(m, 1, 1)), mo)
		_limb(i, w, e); G[L[2]] = H
		var ax := (HDIR * Vector3(m, 1, 1)).cross(HPALM * Vector3(m, 1, 1)).normalized(); var cu := V[o + 12] if V[o + 12] < 0.12 else 0.12 + (V[o + 12] - 0.12) * 0.52; var ct := minf(cu, 0.17); var F: Array = FING[i]
		for j in range(2, 10): var k := cu * (1.0 + 0.06 * (j / 2)) + 0.05 * sin(clock * 1.1 + j) * (1.0 - absf(cu)); _on(F[j], Basis(ax, k * (1.05 if j % 2 == 0 else 1.45)))
		var tx := (HPALM * Vector3(m, 1, 1)).cross(Vector3(0.13 * m, -0.34, 0.5).normalized()).normalized(); _on(F[0], Basis(tx, -0.55 * maxf(cu, 0.0)) * Basis(ax, 0.35 * ct)); _on(F[1], Basis(ax, 0.8 * maxf(ct, -0.2) + 0.9 * (cu - ct)))
	# the legs
	for i in 2:
		var L: Array = LEG[i]; var tf := G[L[2]]; var tt := G[L[3]]; P[L[0]] = hp + hb * _off[L[0]]; var m := 1.0 if i == 0 else -1.0
		_limb(i + 2, ank[i], hb.z + tf.z * 0.8 + hb.x * (0.35 * m)); G[L[2]] = tf; G[L[3]] = tt; P[L[3]] = P[L[2]] + tf * _off[L[3]]
	for b in NB:
		var B := G[b]; var o := P[b] - B * (REST[b] as Vector3); var k := b * 3; rows[k] = Vector4(B.x.x, B.y.x, B.z.x, o.x); rows[k + 1] = Vector4(B.x.y, B.y.y, B.z.y, o.y); rows[k + 2] = Vector4(B.x.z, B.y.z, B.z.z, o.z)

## struck (dir the shot's way, k how hard, 0 to 1): it goes through him
func jolt(dir: Vector3, k: float, high := 0.0) -> void:
	var c := cos(yaw); var s := sin(yaw); var dl := dir.x * c - dir.z * s; var df := dir.x * s + dir.z * c
	sv[S_BACK] -= df * 0.9 * k; sv[S_ROLL] -= dl * 0.7 * k; sv[S_TURN] += dl * 0.5 * k; sv[S_NOD] += df * high * -1.6 * k; sv[S_HTURN] += dl * high * 1.2 * k; sv[S_JAW] += 1.5 * k * high
