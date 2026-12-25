class_name WifeBones
extends RefCounted
## The measures of the giant's wife (WifeArt), made by tools/wife/game.py: not to be changed by hand. The giant's own 57 bones (GiantBones), hers
## where REST has them as the model stands, in his size (drawn a twenty-fifth-and-a-half of it: K).
const K := 25.50
const TALL := 42.605
const REST := [Vector3(0.00000, 22.41394, -1.53570), Vector3(0.00000, 22.39034, 0.69164), Vector3(0.00000, 25.96320, 0.02497), Vector3(0.00000, 35.86954, 0.34386), Vector3(-0.00000, 38.07055, 1.03275), Vector3(0.00000, 38.81772, 1.39580), Vector3(0.59260, 34.05337, 0.80770), Vector3(3.97806, 33.36075, 0.87400), Vector3(5.55808, 27.60153, 0.51217), Vector3(5.97381, 24.95472, 1.21891), Vector3(6.38954, 22.30792, 1.92564), Vector3(6.70513, 21.74414, 2.76297), Vector3(6.49989, 21.70827, 3.46930), Vector3(6.40613, 21.36273, 4.25176), Vector3(6.95971, 20.32155, 3.39875), Vector3(6.94340, 19.82856, 3.76629), Vector3(6.81001, 19.41860, 4.10468), Vector3(6.79094, 20.08623, 2.83549), Vector3(6.62670, 19.36266, 3.15544), Vector3(6.44949, 18.80964, 3.47453), Vector3(6.57891, 20.02051, 2.41311), Vector3(6.40283, 19.35297, 2.57704), Vector3(6.20699, 18.83450, 2.78404), Vector3(6.24977, 20.05143, 2.02921), Vector3(6.06589, 19.58272, 2.10649), Vector3(5.88666, 19.27114, 2.20724), Vector3(2.48438, 22.07109, 0.48999), Vector3(2.26392, 12.37447, 1.25036), Vector3(2.09156, 2.43047, 0.72568), Vector3(1.98154, 1.16501, 3.80354), Vector3(-0.59260, 34.05337, 0.80770), Vector3(-3.97806, 33.36075, 0.87400), Vector3(-5.55808, 27.60153, 0.51217), Vector3(-5.97381, 24.95472, 1.21891), Vector3(-6.38954, 22.30792, 1.92564), Vector3(-6.70513, 21.74414, 2.76297), Vector3(-6.49989, 21.70827, 3.46930), Vector3(-6.40613, 21.36273, 4.25176), Vector3(-6.95971, 20.32155, 3.39875), Vector3(-6.94340, 19.82856, 3.76629), Vector3(-6.81001, 19.41860, 4.10468), Vector3(-6.79094, 20.08623, 2.83549), Vector3(-6.62670, 19.36266, 3.15544), Vector3(-6.44949, 18.80964, 3.47453), Vector3(-6.57891, 20.02051, 2.41311), Vector3(-6.40283, 19.35297, 2.57704), Vector3(-6.20699, 18.83450, 2.78404), Vector3(-6.24977, 20.05143, 2.02921), Vector3(-6.06589, 19.58272, 2.10649), Vector3(-5.88666, 19.27114, 2.20724), Vector3(-2.48438, 22.07109, 0.48999), Vector3(-2.26392, 12.37447, 1.25036), Vector3(-2.09156, 2.43047, 0.72568), Vector3(-1.98154, 1.16501, 3.80354), Vector3(0.00000, 38.81772, 1.39580), Vector3(0.69841, 39.74498, 3.27673), Vector3(-0.69841, 39.74498, 3.27673)]
const HAND_L := [Vector3(0.16491, -0.91274, 0.37379), Vector3(-0.88426, 0.03106, 0.46596)]
const CURL_L := [Vector3(0.95614, -0.10778, 0.27236), Vector3(-0.40795, -0.53700, -0.73839), Vector3(-0.45614, -0.27124, -0.84756), Vector3(-0.46672, -0.09288, -0.87952), Vector3(-0.46487, 0.03651, -0.88463)]
const HAND_R := [Vector3(-0.16491, -0.91274, 0.37379), Vector3(0.88426, 0.03106, 0.46596)]
const CURL_R := [Vector3(0.95614, 0.10778, -0.27236), Vector3(-0.40795, 0.53700, 0.73839), Vector3(-0.45614, 0.27124, 0.84756), Vector3(-0.46672, 0.09288, 0.87952), Vector3(-0.46487, -0.03651, 0.88463)]
## a left foot: the ball it rolls over, the heel; hip to ankle with a leg nearly straight
const BALL := Vector3(1.98154, 0.35000, 3.50354)
const HEEL := Vector3(2.09156, 0.20000, -0.27432)
const REACH := 19.638
## how much of each bone her waist has: all that is tied about it goes with these
const WAIST := {1: 0.173, 2: 0.827}
## where the shifts of each of the three begin in their table, how many each point of it has, which is the first (GiantArt has the like)
const SHIFTS := [[0, 6, 0], [123540, 5, 6], [308100, 3, 11]]
