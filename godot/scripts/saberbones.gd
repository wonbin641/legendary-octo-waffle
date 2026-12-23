class_name SaberBones
extends RefCounted
## The bones of stage 1-2's light-saber men (SaberArt), made by tools/saber/lods.py: not to be changed by hand. Each is where REST
## has it in the pose the model is made in (metres, +z his front, +x his left), its own axes the world's there, each after its parent.
const B_HIPS := 0
const B_SPINE := 1
const B_CHEST := 2
const B_NECK := 3
const B_HEAD := 4
const B_JAW := 5
const B_EYEL := 6
const B_EYER := 7
const B_LIDS := 8
const B_BROW := 9
const B_CLAVL := 10
const B_SHOL := 11
const B_UAL := 12
const B_UATL := 13
const B_FAL := 14
const B_FATL := 15
const B_HANDL := 16
const B_F1L := 17
const B_F2L := 18
const B_THBL := 19
const B_UAHL := 20
const B_SLVL := 21
const B_CUFL := 22
const B_PITL := 23
const B_CLAVR := 24
const B_SHOR := 25
const B_UAR := 26
const B_UATR := 27
const B_FAR := 28
const B_FATR := 29
const B_HANDR := 30
const B_F1R := 31
const B_F2R := 32
const B_THBR := 33
const B_UAHR := 34
const B_SLVR := 35
const B_CUFR := 36
const B_PITR := 37
const B_HIPL := 38
const B_THL := 39
const B_KNEEL := 40
const B_SHL := 41
const B_FTL := 42
const B_TOEL := 43
const B_HIPR := 44
const B_THR := 45
const B_KNEER := 46
const B_SHR := 47
const B_FTR := 48
const B_TOER := 49
const B_SKFL := 50
const B_SKFR := 51
const B_SKSL := 52
const B_SKSR := 53
const B_SKBL := 54
const B_SKBR := 55
const B_BOWO := 56
const B_BOWI := 57
const B_ENDO := 58
const B_ENDI := 59
const NB := 60
const PARENT := [-1, 0, 1, 2, 3, 4, 4, 4, 4, 4, 2, 10, 10, 12, 12, 14, 14, 16, 17, 16, 12, 14, 14, 2, 2, 24, 24, 26, 26, 28, 28, 30, 31, 30, 26, 28, 28, 2, 0, 0, 39, 39, 41, 42, 0, 0, 45, 45, 47, 48, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
const REST := [Vector3(0.00000, 0.93000, -0.01200), Vector3(0.00000, 1.02000, -0.02500), Vector3(0.00000, 1.20000, -0.04500), Vector3(0.00000, 1.49910, -0.05000), Vector3(-0.00000, 1.62815, 0.01890), Vector3(0.00000, 1.62950, 0.02000), Vector3(0.03501, 1.67745, 0.10770), Vector3(-0.03501, 1.67745, 0.10770), Vector3(-0.00000, 1.67745, 0.10770), Vector3(0.00000, 1.70150, 0.12000), Vector3(0.02800, 1.44000, 0.00500), Vector3(0.18700, 1.43000, -0.03500), Vector3(0.18700, 1.43000, -0.03500), Vector3(0.27766, 1.36859, 0.05273), Vector3(0.36832, 1.30717, 0.14047), Vector3(0.35529, 1.29414, 0.27077), Vector3(0.34226, 1.28111, 0.40107), Vector3(0.32862, 1.25947, 0.51876), Vector3(0.29509, 1.25591, 0.51879), Vector3(0.29650, 1.31677, 0.46175), Vector3(0.25953, 1.38087, 0.03519), Vector3(0.36832, 1.30717, 0.14047), Vector3(0.35659, 1.29545, 0.25774), Vector3(0.17500, 1.26500, -0.02000), Vector3(-0.02800, 1.44000, 0.00500), Vector3(-0.18700, 1.43000, -0.03500), Vector3(-0.18700, 1.43000, -0.03500), Vector3(-0.27766, 1.36859, 0.05273), Vector3(-0.36832, 1.30717, 0.14047), Vector3(-0.35529, 1.29414, 0.27077), Vector3(-0.34226, 1.28111, 0.40107), Vector3(-0.32862, 1.25947, 0.51876), Vector3(-0.29509, 1.25591, 0.51879), Vector3(-0.29650, 1.31677, 0.46175), Vector3(-0.25953, 1.38087, 0.03519), Vector3(-0.36832, 1.30717, 0.14047), Vector3(-0.35659, 1.29545, 0.25774), Vector3(-0.17500, 1.26500, -0.02000), Vector3(0.10000, 0.88500, -0.00800), Vector3(0.10000, 0.88500, -0.00800), Vector3(0.13300, 0.47800, -0.00400), Vector3(0.13300, 0.47800, -0.00400), Vector3(0.15200, 0.09000, -0.03700), Vector3(0.18591, 0.02200, 0.07602), Vector3(-0.10000, 0.88500, -0.00800), Vector3(-0.10000, 0.88500, -0.00800), Vector3(-0.13300, 0.47800, -0.00400), Vector3(-0.13300, 0.47800, -0.00400), Vector3(-0.15200, 0.09000, -0.03700), Vector3(-0.18591, 0.02200, 0.07602), Vector3(0.10000, 0.98500, 0.10000), Vector3(-0.10000, 0.98500, 0.10000), Vector3(0.19000, 0.98500, 0.00000), Vector3(-0.19000, 0.98500, 0.00000), Vector3(0.10000, 0.98500, -0.11000), Vector3(-0.10000, 0.98500, -0.11000), Vector3(0.09200, 0.98000, 0.16500), Vector3(0.06400, 0.98000, 0.17000), Vector3(0.09000, 0.96800, 0.16800), Vector3(0.06600, 0.96800, 0.17000)]
## each hand there: the way its knuckles lie from the wrist, the way its palm faces, the middle of the hilt in it, the way of the blade
const HAND_L := [Vector3(-0.09901, -0.09901, 0.99015), Vector3(-0.99047, -0.08590, -0.10764), Vector3(0.31427, 1.26286, 0.49933), Vector3(-0.23175, 0.92849, 0.29019)]
const HAND_R := [Vector3(0.09901, -0.09901, 0.99015), Vector3(0.99047, -0.08590, -0.10764), Vector3(-0.31427, 1.26286, 0.49933), Vector3(0.23175, 0.92849, 0.29019)]
## his sleeves hang from here in that pose: the way the upper arm and the forearm go, and what is then their front
const ARM_L := [Vector3(0.64611, -0.43769, 0.62527), Vector3(-0.09901, -0.09901, 0.99015), Vector3(-0.40379, 0.55978, 0.72361), Vector3(-0.12500, 0.88880, 0.44092)]
## a foot: from its ankle to the ball it rolls over (forward), how high the ankle stands, and the way it points (out from straight ahead, radians)
const BALL := 0.1180
const ANKLE := 0.0900
const TOE_OUT := 0.2730
