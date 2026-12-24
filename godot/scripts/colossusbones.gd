class_name ColossusBones
extends RefCounted
## The bones of stage 2-2's giant (ColossusArt), made by tools/colossus/pack.py: not to be changed by hand. Each is where REST has
## it in the pose he is made in (metres, +z his front, +x his left), its own axes the world's there, each after its parent.
const B_HIPS := 0
const B_BELLY := 1
const B_CHEST := 2
const B_HUMP := 3
const B_NECK := 4
const B_HEAD := 5
const B_JAW := 6
const B_CLAVL := 7
const B_UARML := 8
const B_FARML := 9
const B_HANDL := 10
const B_TH1L := 11
const B_TH2L := 12
const B_F2AL := 13
const B_F2BL := 14
const B_F3AL := 15
const B_F3BL := 16
const B_F4AL := 17
const B_F4BL := 18
const B_F5AL := 19
const B_F5BL := 20
const B_THIGHL := 21
const B_SHINL := 22
const B_FOOTL := 23
const B_TOESL := 24
const B_CLAVR := 25
const B_UARMR := 26
const B_FARMR := 27
const B_HANDR := 28
const B_TH1R := 29
const B_TH2R := 30
const B_F2AR := 31
const B_F2BR := 32
const B_F3AR := 33
const B_F3BR := 34
const B_F4AR := 35
const B_F4BR := 36
const B_F5AR := 37
const B_F5BR := 38
const B_THIGHR := 39
const B_SHINR := 40
const B_FOOTR := 41
const B_TOESR := 42
const NB := 43
const PARENT := [-1, 0, 1, 2, 3, 4, 5, 3, 7, 8, 9, 10, 11, 10, 13, 10, 15, 10, 17, 10, 19, 0, 21, 22, 23, 3, 25, 26, 27, 28, 29, 28, 31, 28, 33, 28, 35, 28, 37, 0, 39, 40, 41]
const REST := [Vector3(0.0000, 5.2500, -0.0800), Vector3(0.0000, 6.1500, 0.0200), Vector3(-0.0000, 7.4500, 0.0200), Vector3(0.0000, 8.2000, 0.1000), Vector3(0.0000, 9.4500, 0.5500), Vector3(0.0000, 10.3500, 1.0500), Vector3(0.0000, 10.5000, 1.3600), Vector3(0.2800, 9.0500, 0.5500), Vector3(2.0700, 8.9000, 0.0800), Vector3(3.7429, 7.2749, 0.3190), Vector3(5.0503, 5.7988, 1.0781), Vector3(5.1808, 5.4577, 1.5773), Vector3(4.9186, 5.2198, 1.8155), Vector3(5.6181, 4.7626, 1.9349), Vector3(5.6142, 4.4309, 2.0651), Vector3(5.7841, 4.7264, 1.6144), Vector3(5.7408, 4.2600, 1.6610), Vector3(5.8321, 4.7320, 1.3398), Vector3(5.7866, 4.3221, 1.3228), Vector3(5.7872, 4.7261, 1.0470), Vector3(5.7437, 4.4415, 1.0092), Vector3(0.8800, 5.1000, -0.0200), Vector3(1.3200, 3.0000, 0.2200), Vector3(1.5000, 0.9692, -0.2200), Vector3(2.0854, 0.2200, 1.0256), Vector3(-0.2800, 9.0500, 0.5500), Vector3(-2.0700, 8.9000, 0.0800), Vector3(-3.7429, 7.2749, 0.3190), Vector3(-5.0503, 5.7988, 1.0781), Vector3(-5.1808, 5.4577, 1.5773), Vector3(-4.9186, 5.2198, 1.8155), Vector3(-5.6181, 4.7626, 1.9349), Vector3(-5.6142, 4.4309, 2.0651), Vector3(-5.7841, 4.7264, 1.6144), Vector3(-5.7408, 4.2600, 1.6610), Vector3(-5.8321, 4.7320, 1.3398), Vector3(-5.7866, 4.3221, 1.3228), Vector3(-5.7872, 4.7261, 1.0470), Vector3(-5.7437, 4.4415, 1.0092), Vector3(-0.8800, 5.1000, -0.0200), Vector3(-1.3200, 3.0000, 0.2200), Vector3(-1.5000, 0.9692, -0.2200), Vector3(-2.0854, 0.2200, 1.0256)]
## his head: the middle of its dome, the hinge of its jaw, how far the mouth hangs open as he is made (degrees)
const HEAD_AT := Vector3(0.0000, 11.1000, 1.4200)
const GAPE := 35.0
## where the red shines out of him: its name, its middle on his skin, the way out, how wide
const SORES := [["arm", Vector3(3.1322, 8.3379, 0.7824), Vector3(0.3482, 0.3586, 0.8661), 0.46], ["belly", Vector3(0.1654, 6.6200, 1.6889), Vector3(-0.0492, 0.0515, 0.9975), 0.44], ["breast", Vector3(1.4088, 8.8600, 1.1388), Vector3(0.3931, 0.6033, 0.6939), 0.42], ["shoulder", Vector3(-1.3444, 9.0000, 1.0614), Vector3(-0.3540, 0.5338, 0.7679), 0.30], ["elbow", Vector3(-3.8830, 7.3926, 1.0121), Vector3(-0.0408, 0.2934, 0.9551), 0.30], ["knee", Vector3(-0.8030, 3.8596, 0.9204), Vector3(0.5068, 0.0068, 0.8620), 0.28], ["hip", Vector3(0.6885, 4.6718, 0.8569), Vector3(-0.3193, -0.1093, 0.9413), 0.26], ["nape", Vector3(2.2553, 9.6200, 0.7042), Vector3(0.2712, 0.5382, 0.7980), 0.34], ["back", Vector3(0.1496, 7.9000, -1.3510), Vector3(0.0528, -0.2441, -0.9683), 0.40], ["flank", Vector3(-1.5837, 7.2000, 0.6804), Vector3(-0.8944, -0.2720, 0.3550), 0.30]]
