class_name ElderBones
extends RefCounted
## The bones of stage 1's old man (ElderArt), made by tools/elder/lods.py: not to be changed by hand. Each is where REST has
## it in the pose the model is made in (metres, +z his front, +x his left), its own axes the world's there, each after its parent.
const B_HIPS := 0
const B_SPINE := 1
const B_CHEST := 2
const B_NECK := 3
const B_HEAD := 4
const B_CLAVL := 5
const B_SHOL := 6
const B_UAL := 7
const B_FAL := 8
const B_FATL := 9
const B_SLVL := 10
const B_HANDL := 11
const B_CLAVR := 12
const B_SHOR := 13
const B_UAR := 14
const B_FAR := 15
const B_FATR := 16
const B_SLVR := 17
const B_HANDR := 18
const B_F1L := 19
const B_F2L := 20
const B_THUMB := 21
const B_TRIG := 22
const B_GUN := 23
const B_SLIDE := 24
const B_HIPL := 25
const B_THL := 26
const B_KNEEL := 27
const B_SHL := 28
const B_FTL := 29
const B_TOEL := 30
const B_HIPR := 31
const B_THR := 32
const B_KNEER := 33
const B_SHR := 34
const B_FTR := 35
const B_TOER := 36
const B_SKFL := 37
const B_SKFR := 38
const B_SKBL := 39
const B_SKBR := 40
const B_BOW := 41
const B_KNOT := 42
const NB := 43
const PARENT := [-1, 0, 1, 2, 3, 2, 5, 5, 7, 8, 8, 8, 2, 12, 12, 14, 15, 15, 15, 11, 19, 11, 18, 18, 23, 0, 0, 26, 26, 28, 29, 0, 0, 32, 32, 34, 35, 0, 0, 0, 0, 1, 4]
const REST := [Vector3(0.00000, 0.95500, -0.01500), Vector3(0.00000, 1.04000, -0.03000), Vector3(0.00000, 1.21500, -0.04500), Vector3(0.00000, 1.53800, -0.04500), Vector3(0.00000, 1.66663, -0.01369), Vector3(0.03000, 1.45500, 0.00000), Vector3(0.19000, 1.46200, -0.03000), Vector3(0.19000, 1.46200, -0.03000), Vector3(0.31789, 1.25854, 0.13277), Vector3(0.35555, 1.19437, 0.25064), Vector3(0.31789, 1.25854, 0.13277), Vector3(0.39321, 1.13021, 0.36850), Vector3(-0.03000, 1.45500, 0.00000), Vector3(-0.19000, 1.46200, -0.03000), Vector3(-0.19000, 1.46200, -0.03000), Vector3(-0.31789, 1.25854, 0.13277), Vector3(-0.35555, 1.19437, 0.25064), Vector3(-0.31789, 1.25854, 0.13277), Vector3(-0.39321, 1.13021, 0.36850), Vector3(0.42713, 1.07151, 0.45842), Vector3(0.42153, 1.04489, 0.47365), Vector3(0.35581, 1.11591, 0.43817), Vector3(-0.40272, 1.08929, 0.48397), Vector3(-0.39321, 1.13021, 0.36850), Vector3(-0.39321, 1.13021, 0.36850), Vector3(0.10200, 0.90500, -0.00500), Vector3(0.10200, 0.90500, -0.00500), Vector3(0.13650, 0.49000, 0.00800), Vector3(0.13650, 0.49000, 0.00800), Vector3(0.15850, 0.09200, -0.02800), Vector3(0.19644, 0.02200, 0.07738), Vector3(-0.10200, 0.90500, -0.00500), Vector3(-0.10200, 0.90500, -0.00500), Vector3(-0.13650, 0.49000, 0.00800), Vector3(-0.13650, 0.49000, 0.00800), Vector3(-0.15850, 0.09200, -0.02800), Vector3(-0.19644, 0.02200, 0.07738), Vector3(0.10000, 1.00000, 0.10000), Vector3(-0.10000, 1.00000, 0.10000), Vector3(0.10000, 1.00000, -0.11000), Vector3(-0.10000, 1.00000, -0.11000), Vector3(-0.07700, 0.98600, 0.16000), Vector3(0.00000, 1.72350, -0.10750)]
## the pistol in his right hand, in that pose: the end of its barrel, the way it points, its top, where the spent shell comes out, the middle of its grip
const MUZZLE := Vector3(-0.39685, 1.03592, 0.65101)
const BORE := Vector3(-0.17386, -0.42909, 0.88637)
const GUN_UP := Vector3(0.64285, 0.63239, 0.43223)
const PORT := Vector3(-0.38354, 1.10427, 0.54162)
const GRIP := Vector3(-0.40707, 1.07893, 0.43787)
## each hand there: the way its knuckles lie from the wrist, and the way its palm faces
const HAND_L := [Vector3(0.27020, -0.46034, 0.84562), Vector3(-0.73459, -0.66632, -0.12801)]
const HAND_R := [Vector3(-0.27020, -0.46034, 0.84562), Vector3(0.73459, -0.66632, -0.12801)]
## a foot: from its ankle to the ball it rolls over (forward), how high the ankle stands, and the way it points (out from straight ahead, radians)
const BALL := 0.1120
const ANKLE := 0.0920
const TOE_OUT := 0.3456
