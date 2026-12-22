#!/usr/bin/env python3
"""스테이지 3(동물 연구소, 사파리)의 배경 음악 「사바나의 난감한 조련사」(godot/music/s_*.ogg)를 만듭니다. 필요한 것: python3, numpy, ffmpeg(libvorbis).

이 판의 주인이 준 설계서(C-4, "야르07 (YAR07) — Stage 3: 사바나 맵 BGM 설계 및 코드")를 따릅니다: F장조와 D단조, 122 BPM, 4/4(16분음표 스윙),
24마디(47.213초) 고리, 젬베·셰이커·칼림바·합창/브라스·플루트/휘파람·스타카토 베이스.
  1~4마디    사바나의 여명      F  Bb F  C                 젬베와 칼림바
  5~12마디   웅장함과 애정      F  Bb F  C  (두 번)        맥동하는 합창 위로 플루트
  13~20마디  난감한 교전        Dm Bb Gm7 C7 / Dm Bb C7sus4 C7   쪼개지는 베이스와 타악기
  21~24마디  길들이기의 휘파람  Bb F/A Gm7 C7              타악기가 물러나고 칼림바와 휘파람이 주고받음
화음(CHORDS), 플루트 선율(MELODY), 젬베·셰이커·베이스·칼림바의 자리와 세기는 설계서의 Python 코드 그대로이고, 소리는 사인파 대신 악기마다의
울림으로 새로 만들었습니다. 합창은 뜻 없는 소리("호", "야", "헤")로 젬베와 같은 자리(1박, 2박 반, 3박, 4박)에서 부릅니다. 참고곡(The Lion
Sleeps Tonight)의 선율과 "위모웨" 후렴은 쓰지 않습니다.
게임이 상황에 맞게 섞도록 네 층으로 나눕니다(모두 24마디, 길이가 한 샘플까지 같음):
  s_band    젬베, 셰이커, 칼림바, 베이스
  s_choir   합창과 호른
  s_flute   플루트, 다리에서는 휘파람
  s_war     동물이 덤빌 때만: 둔둔, 두 번째 젬베, 손뼉, 낮은 현, 호른의 짧은 소리, 외침
  s_call    길들였을 때 한 번: 다리로 올라가는 칼림바와 휘파람 한 박
게임은 마디(교전은 반 마디) 경계에서 같은 네 층의 다른 마디로 건너뜁니다(scripts/music.gd의 S_PARTS). 그래서 층마다 한 파일이면 됩니다.
48 kHz 24비트로 만들고 OGG Vorbis Q6으로 담습니다. 난수는 층마다 씨앗이 정해져 있어 몇 번을 돌려도 같은 소리입니다. 울림은 고리의 끝에서 처음으로
돌아옵니다. 만든 뒤에는 tools/check_savanna_music.py로 검사합니다.
  python3 tools/make_savanna_music.py                  (모두 만들기, 1분쯤)
  python3 tools/make_savanna_music.py --out DIR        (다른 곳에)
  python3 tools/make_savanna_music.py --preview a.mp3  (들어 보기: 여명, 합창, 교전, 길들이기를 게임이 잇는 차례와 크기로)
"""
import multiprocessing as mp, os, subprocess, sys
import numpy as np
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_village_music as V    # (the little tools of stage 2's: filters, a loop's buffer, loudness, the file writing)
from make_village_music import SR, midi, hz, t_of, unit, pan, Loop, lp_m, hp_m, bump, filt, conv, smooth, tv, drift, lufs, true_peak

OUT = V.OUT; TMP = V.TMP
BPM = 122.0; BARS = 24; BEATS = 4 * BARS
N = int(round(BEATS * 60.0 / BPM * SR))              # 2,266,230 samples: 47.213 s
SPB = N / float(BEATS)                               # samples a beat
BEAT = SPB / SR
SWING = 0.028                                        # the off sixteenths come this much of a beat late (14 ms: a light swing)
LUFS = -16.0; PEAK_DB = -1.5                         # all the stems together (as stage 2's)
# what each file is made of: part (how loud it is heard among the others, dB of loudness where it plays; how much of it goes out into
# the open air), then the air's own (seed, seconds). The same numbers are what a mixing desk would show
STEMS = {
    'band': ({'djembe': (0.0, .10), 'shaker': (-7.5, .08), 'kalimba': (-4.0, .28), 'bass': (-3.5, .03)}, (3351, 1.4)),
    'choir': ({'soft': (-7.0, .30), 'low': (-11.5, .20), 'men': (-1.5, .30), 'women': (-1.5, .32), 'horns': (-6.5, .34)}, (3353, 1.7)),
    'flute': ({'flute': (0.0, .30), 'second': (-7.0, .36), 'whistle': (-3.5, .42)}, (3354, 2.1)),
    'war': ({'dundun': (0.0, .12), 'hands': (-6.0, .12), 'claps': (-7.0, .22), 'strings': (-4.0, .14), 'blows': (-4.5, .30), 'cries': (-9.0, .34)}, (3355, 1.4))}
LEVEL = {'band': -2.7, 'choir': -6.0, 'flute': -4.0, 'war': -5.0}   # the files among each other, the same way

# ---------------- the guide's music, note for note ----------------
CHORDS = [  # (bass, pad) a bar
    ('F2', 'F3 A3 C4 F4'), ('Bb2', 'F3 Bb3 D4 F4'), ('F2', 'F3 A3 C4 F4'), ('C2', 'E3 G3 C4 E4'),
    ('F2', 'F3 A3 C4 F4'), ('Bb2', 'F3 Bb3 D4 F4'), ('F2', 'F3 A3 C4 F4'), ('C2', 'E3 G3 C4 G4'),
    ('F2', 'F3 A3 C4 A4'), ('Bb2', 'F3 Bb3 D4 Bb4'), ('F2', 'F3 A3 C4 A4'), ('C2', 'E3 G3 Bb3 G4'),
    ('D2', 'D3 F3 A3 D4'), ('Bb2', 'D3 F3 Bb3 D4'), ('G2', 'D3 F3 G3 Bb3'), ('C2', 'E3 G3 Bb3 C4'),
    ('D2', 'D3 F3 A3 F4'), ('Bb2', 'D3 F3 Bb3 F4'), ('C2', 'F3 G3 C4 F4'), ('C2', 'E3 G3 Bb3 E4'),
    ('Bb2', 'F3 Bb3 D4 F4'), ('A2', 'F3 A3 C4 F4'), ('G2', 'D3 F3 Bb3 D4'), ('C2', 'E3 G3 Bb3 C4')]
CHORDS = [(b, p.split()) for b, p in CHORDS]
MELODY = [  # (beat, beats long, note, how hard)
    (16, 1.5, 'C5', .85), (17.5, .5, 'D5', .78), (18, 1, 'F5', .92), (19, 1, 'G5', .85), (20, 1.5, 'F5', .88), (21.5, .5, 'D5', .78), (22, 2, 'D5', .82),
    (24, 1, 'C5', .85), (25, .5, 'A4', .78), (25.5, .5, 'C5', .82), (26, 2, 'F5', .90), (28, 1.5, 'G5', .88), (29.5, .5, 'F5', .80), (30, 2, 'E5', .84),
    (32, 1, 'F5', .90), (33, .5, 'G5', .86), (33.5, .5, 'A5', .95), (34, 2, 'A5', .95), (36, 1, 'Bb5', .96), (37, .5, 'A5', .88), (37.5, .5, 'G5', .85), (38, 2, 'F5', .90),
    (40, 1, 'A5', .92), (41, 1, 'G5', .86), (42, 1, 'F5', .88), (43, 1, 'D5', .82), (44, 2.5, 'E5', .88), (46.5, .5, 'F5', .80), (47, 1, 'G5', .84),
    (48, .5, 'A5', .92), (48.5, .5, 'F5', .82), (49, .5, 'D5', .80), (49.5, .5, 'F5', .85), (50, 1, 'A5', .92), (51, 1, 'G5', .86),
    (52, .5, 'F5', .88), (52.5, .5, 'D5', .80), (53, 1, 'Bb4', .84), (54, 2, 'D5', .86), (56, .5, 'G5', .90), (56.5, .5, 'F5', .84), (57, .5, 'D5', .82), (57.5, .5, 'F5', .84),
    (58, 2, 'G5', .92), (60, 1, 'E5', .88), (61, .5, 'G5', .86), (61.5, .5, 'Bb5', .92), (62, 2, 'A5', .90),
    (64, .75, 'A5', .95), (64.75, .25, 'G5', .85), (65, 1, 'F5', .90), (66, 1, 'D5', .85), (67, 1, 'F5', .88), (68, .75, 'Bb5', .96), (68.75, .25, 'A5', .88), (69, 1, 'G5', .90),
    (70, 2, 'F5', .92), (72, 1.5, 'G5', .94), (73.5, .5, 'F5', .88), (74, 2, 'G5', .94), (76, 1, 'G5', .92), (77, 1, 'E5', .88), (78, 2, 'C5', .84),
    (80, 1.5, 'D5', .82), (81.5, .5, 'F5', .80), (82, 2, 'Bb5', .88), (84, 1.5, 'A5', .85), (85.5, .5, 'G5', .80), (86, 2, 'F5', .84),
    (88, 1.5, 'D5', .80), (89.5, .5, 'F5', .78), (90, 2, 'G5', .84), (92, 2, 'E5', .80), (94, 1, 'G5', .78), (95, 1, 'A5', .82)]
ARP = [0, 1, 2, 3, 2, 1, 3, 2]                       # the kalimba's eighths through the bar's chord
INTRO = range(0, 4); LOVE = range(4, 12); FIGHT = range(12, 20); BRIDGE = range(20, 24)

def at(beat, late=0.0):
    """the sample a beat falls on: an off sixteenth a little late (the swing), and `late` seconds more (a hand's own time)"""
    q = beat * 4.0; off = abs(q - round(q)) < 1e-6 and int(round(q)) % 2 == 1
    return int(round((beat + (SWING if off else 0.0)) * SPB + late * SR))

# ---------------- the open country ----------------
def savanna_ir(rng, rt=1.7, dark=3400.0):
    """under an open sky: no walls, a wide soft tail, and the guide's four taps (0.11 and 0.24 s left, 0.14 and 0.29 s right)
    as the hills' answers, each duller than the voice that woke it; stereo"""
    n = int(rt * 1.15 * SR); t = t_of(n); out = np.zeros((n, 2))
    for c in range(2):
        x = rng.standard_normal(n)
        for lo, hi, r in [(110, 420, .85), (420, 1300, 1.0), (1300, dark, .72), (dark, 9000, .38)]:
            b = filt(x, lambda f: hp_m(f, lo, 2) * lp_m(f, hi, 2), False)
            out[:, c] += b / np.std(b) * np.sqrt(np.log2(hi / lo)) * np.exp(-6.9 * t / (rt * r)) * (1.0 if hi <= dark else .45)
        out[:, c] *= np.minimum(1.0, t / .022)
    out /= np.sqrt(np.sum(out ** 2) / 2)
    for d, g, c in [(.11, .22, 0), (.24, .14, 0), (.14, .22, 1), (.29, .13, 1)]:
        w = int(.0045 * SR); m = int(d * SR); z = rng.standard_normal(w) * np.hanning(w); z = filt(np.pad(z, (0, 512)), lambda f: lp_m(f, 2600, 1) * hp_m(f, 160, 1), False)
        out[m:m + len(z), c] += 1.6 * g * z / np.sqrt(np.sum(z ** 2))
    return out / np.sqrt(np.sum(out ** 2) / 2)

# ---------------- the drums ----------------
def skin(parts, noise, dur, vel, rng, glide=0.05, tg=0.02):
    """a hand drum's stroke: parts (hz, level, seconds) of its skin and its shell, no two strokes quite alike, a little sharp as
    the skin is struck; noise (low hz, high hz, level, seconds): the hand"""
    n = int(dur * SR); t = t_of(n); y = np.zeros(n); up = 1.0 + glide * vel * np.exp(-t / tg); ph = 2 * np.pi * np.cumsum(up) / SR
    for f, a, d in parts: y += a * rng.uniform(.88, 1.12) * np.sin(f * rng.uniform(.994, 1.006) * ph + rng.uniform(-.4, .4)) * np.exp(-t / (d * rng.uniform(.92, 1.08)))
    for lo, hi, a, d in noise:
        x = filt(rng.standard_normal(n), lambda q: hp_m(q, lo, 2) * lp_m(q, hi, 2), False); y += a * x / np.std(x[:int(.03 * SR)] + 1e-9) * .34 * np.exp(-t / d)
    return vel * y * np.minimum(1.0, t / .0007) * np.clip((dur - t) / (.2 * dur), 0, 1)
def djembe(kind, vel, rng):
    """'b' the bass (the palm in the middle: the goblet's air), 't' the tone, 's' the slap, both at the edge"""
    if kind == 'b': return 1.0 * skin([(71, 1.0, .125), (146, .55, .075), (208, .34, .05), (338, .14, .035)], [(60, 900, .60, .011)], .52, vel, rng, .62, .017)
    if kind == 't': return .66 * skin([(214, .42, .08), (338, 1.0, .125), (452, .52, .09), (492, .36, .07), (566, .34, .06), (676, .26, .05), (782, .17, .04), (930, .11, .03)], [(240, 4200, .55, .007)], .42, vel, rng, .05)
    return .54 * skin([(338, .42, .05), (566, .42, .05), (782, .62, .05), (930, .72, .046), (1150, .78, .043), (1410, .70, .038), (1740, .60, .032), (2120, .46, .026), (2650, .32, .022), (3300, .20, .017)],
                      [(900, 9000, 1.15, .010)], .30, vel, rng, .035)
def shaker(vel, back, rng):
    """a gourd of seeds: thrown forward (sharp) or drawn back (softer, darker)"""
    up, down = (.021, .020) if back else (.010, .026); n = int(.10 * SR); t = t_of(n)
    x = filt(rng.standard_normal(n), lambda f: bump(f, 4700 if back else 5600, 1.5, 1.0) + bump(f, 8700, 2.0, .55 if back else .85), False)
    e = np.where(t < up, np.sin(.5 * np.pi * np.minimum(1.0, t / up)) ** 2, np.exp(-(t - up) / down))
    grains = .72 + .28 * np.interp(t, np.linspace(0, .10, 40), rng.random(40))
    return vel * x / np.std(x) * e * grains, up
# the guide's strokes: the bass on one and three, the high hand on the and of two and on four; in the fight three more; in the
# bridge two, like a heart. Between them the player's own light touches (a tenth to a quarter as loud)
def djembes():
    rng = np.random.default_rng(3301); D = Loop(N)
    def hit(k, b, v, p, sd=.0026): D.put(djembe(k, v * rng.uniform(.95, 1.04), rng), at(b, rng.normal(0, sd)), p)
    for b in range(BARS):
        o = 4.0 * b
        if b in BRIDGE:
            hit('b', o, .68, -.12); hit('t', o + 2.5, .52, .18)
            for q, v in [(1.5, .13), (3.25, .10), (3.5, .16)]: hit('t', o + q, v, .10)
            continue
        soft = .78 if b in INTRO else 1.0
        hit('b', o, 1.0 * soft, -.12, .0016); hit('t', o + 1.5, .78 * soft, .18); hit('b', o + 2, .92 * soft, -.12, .0016); hit('s', o + 3, .85 * soft, .18, .002)
        ghosts = [(.5, .15), (1.0, .20), (1.25, .12), (2.5, .24), (3.25, .13), (3.75, .20)] if b >= 2 else [(1.0, .14), (2.5, .18)]
        if b in FIGHT:
            hit('s', o + .75, .65, .22); hit('s', o + 2.75, .72, .22); hit('b', o + 3.5, .85, -.12)
            ghosts = [(.25, .22), (.5, .34), (1.0, .36), (1.25, .24), (2.25, .24), (2.5, .36), (3.25, .28), (3.75, .34)]
        for q, v in ghosts: hit('t', o + q, v * soft, .14 if q % .5 else .06, .004)
        if b in (3, 11, 15, 19):   # (the last beat turns the corner: into the song, the fight, its second half, the bridge)
            for q, k, v in ([(3.0, 's', .5), (3.25, 't', .52), (3.5, 't', .66), (3.75, 's', .74)] if b != 19 else [(2.5, 't', .5), (2.75, 't', .42), (3.0, 't', .34)]): hit(k, o + q, v * soft, rng.uniform(-.2, .3))
    return D.y
def shakers():
    """eighths, the off ones louder, a quarter harder in the fight; light sixteenths between. None in the bridge"""
    rng = np.random.default_rng(3302); S = Loop(N)
    for b in range(BARS):
        if b in BRIDGE: continue
        k = (1.25 if b in FIGHT else 1.0) * (.72 if b in INTRO else 1.0)
        for s in range(16):
            v = (.95 if s % 4 == 2 else .55 if s % 4 == 0 else (.26 if b in FIGHT else .17)) * k * rng.uniform(.9, 1.08); z, up = shaker(v, s % 2 == 1, rng)
            S.put(z, at(4.0 * b + s * .25, rng.normal(0, .003) - up), .35)
    return S.y

# ---------------- the kalimba and the bass ----------------
_tine = {}
def kalimba(m, vel, rng):
    """a tine over a gourd: its first note, the high ones of a bar held at one end (5.8 and 15 times it, gone at once), the thumb,
    the box, and the shells on it that buzz along with the note (as a mbira's do)"""
    f = hz(m)
    if m not in _tine: q = np.random.default_rng(midi(m) * 7); _tine[m] = (q.uniform(5.55, 6.1), q.uniform(13.5, 15.5), 2 ** (q.normal(0, 3.0) / 1200.0))
    a, b, c = _tine[m]; n = int(1.5 * SR); t = t_of(n); d = .62 * (440.0 / f) ** .5; f = f * c; w = 2 * np.pi * f * t
    y = np.sin(w) * (.80 * np.exp(-t / d) + .20 * np.exp(-t / (.25 * d))) + .13 * np.sin(2 * w + 1.0) * np.exp(-t / (.45 * d)) + .06 * np.sin(3 * w) * np.exp(-t / (.3 * d))
    y += (.38 * vel + .08) * np.sin(a * w + rng.random() * 6.28) * np.exp(-t / .085) + .17 * vel * np.sin(b * w + rng.random() * 6.28) * np.exp(-t / .028)
    th = filt(rng.standard_normal(n), lambda q: hp_m(q, 900, 1) * lp_m(q, 7500, 2), False) * np.exp(-t / .0024); box = np.sin(2 * np.pi * 212 * t) * np.exp(-t / .028) + .5 * np.sin(2 * np.pi * 388 * t) * np.exp(-t / .02)
    bz = filt(rng.standard_normal(n), lambda q: hp_m(q, 2200, 2) * lp_m(q, 7800, 2), False) * np.abs(np.sin(.5 * w)) ** 10 * np.exp(-t / .11) * np.minimum(1.0, t / .008)
    return vel * (y * np.minimum(1.0, t / .0012) + .17 * unit(th) + .13 * vel * box + .11 * vel * unit(bz)) * np.clip((1.5 - t) / .25, 0, 1)
def upright(m, dur, vel, short, rng):
    """a string bass plucked with the finger: `short` the hand on it at once"""
    f = hz(m); n = int((dur + (.05 if short else .16)) * SR); t = t_of(n); y = np.zeros(n); ph = 2 * np.pi * np.cumsum(f * (1.0 + .010 * np.exp(-t / .03))) / SR
    for h in range(1, 27):
        if h * f > 2600: break
        body = .55 + bump(h * f, 98, 3.0, .9) + bump(h * f, 205, 3.5, .7) + bump(h * f, 430, 2.0, .35)
        y += np.sin(h * ph * np.sqrt(1 + .00012 * h * h) + .3 * h) * np.sin(np.pi * h * .19) / h ** .82 * body * np.exp(-t * (1.5 if not short else 4.2) * (1.0 + .33 * h))
    fing = filt(rng.standard_normal(n), lambda q: hp_m(q, 120, 1) * lp_m(q, 1500, 2), False) * np.exp(-t / .006)
    y = np.tanh(1.5 * (unit(y) + .10 * unit(fing))) / np.tanh(1.5)
    return vel * y * np.minimum(1.0, t / .0022) * np.clip((n / SR - t) / (.045 if short else .13), 0, 1)
# what the kalimba says back while the whistle holds its long notes (the guide's bridge: the two answer each other): (beat, note)
ANSWER = [(82.5, 'F5'), (83, 'D5'), (83.5, 'Bb4'), (86.5, 'A4'), (87, 'C5'), (87.5, 'F5'), (90.5, 'Bb4'), (91, 'D5'), (91.5, 'F5'), (92.5, 'G4'), (93, 'Bb4'), (93.5, 'C5')]
def kalimbas():
    """the guide's eighths, an octave over the choir (as its second code has them), left and right hand in turn; and the answers"""
    rng = np.random.default_rng(3303); K = Loop(N)
    for b, (_, pad) in enumerate(CHORDS):
        for s, i in enumerate(ARP):
            v = (.62 if b in FIGHT else .75) * (1.0 if s % 2 == 0 else .84) * (.62 if b in BRIDGE else 1.0) * rng.uniform(.93, 1.05)
            K.put(kalimba(name(midi(pad[i]) + 12), v, rng), at(4.0 * b + .5 * s, rng.normal(0, .0028)), -.32 if s % 2 == 0 else .32)
        if b in INTRO or b in LOVE: K.put(.5 * kalimba(pad[0], .6, rng), at(4.0 * b, .004), -.1)
    for q, m in ANSWER: K.put(kalimba(m, 1.0, rng), at(q, rng.normal(0, .003)), .24); K.put(.34 * kalimba(name(midi(m) - 12), .7, rng), at(q, .011), -.2)
    return filt(K.y, lambda f: hp_m(f, 170, 1))
def basses():
    """a long note in the opening, the guide's bounce (1.5, 0.5, 2 beats), eighths cut short in the fight"""
    rng = np.random.default_rng(3304); B = Loop(N)
    for b, (root, _) in enumerate(CHORDS):
        o = 4.0 * b
        if b in FIGHT:
            for s in range(8): B.put(upright(root, .5 * BEAT * .58, (.92 if s % 2 == 0 else .62) * rng.uniform(.96, 1.03), True, rng), at(o + .5 * s, rng.normal(0, .0018)))
        elif b in INTRO: B.put(upright(root, 3.5 * BEAT * .92, .62, False, rng), at(o))
        else:
            for q, d, v in [(0, 1.5, .88), (1.5, .5, .65), (2, 2.0, .82)]: B.put(upright(root, d * BEAT * .92, v * (.8 if b in BRIDGE else 1.0), False, rng), at(o + q, rng.normal(0, .002)))
    return B.y
def name(m): return ['C', 'C#', 'D', 'Eb', 'E', 'F', 'F#', 'G', 'Ab', 'A', 'Bb', 'B'][m % 12] + str(m // 12 - 1)

# ---------------- the voices ----------------
# each vowel as a throat of that size rings: (hz, width, dB)
VOWEL = {
    'men': {'a': [(620, 90, 0), (1050, 110, -5), (2350, 150, -9), (2800, 170, -9)], 'e': [(420, 70, 0), (1620, 110, -9), (2400, 150, -10), (2800, 170, -11)],
            'o': [(420, 70, 0), (770, 100, -7), (2400, 150, -16), (2700, 170, -15)], 'u': [(330, 60, 0), (620, 100, -17), (2400, 150, -30), (2700, 170, -28)], 'm': [(240, 80, -3), (1000, 200, -30), (2200, 200, -36), (2700, 200, -38)]},
    'women': {'a': [(790, 110, 0), (1180, 130, -4), (2850, 180, -11), (3600, 220, -16)], 'e': [(460, 80, 0), (1850, 140, -10), (2750, 180, -13), (3500, 220, -17)],
              'o': [(470, 90, 0), (860, 120, -7), (2800, 180, -15), (3600, 220, -20)], 'u': [(370, 80, 0), (740, 120, -13), (2600, 180, -30), (3500, 220, -38)], 'm': [(270, 90, -3), (1100, 220, -30), (2500, 220, -38), (3500, 240, -42)]}}
def throat(kind, mixv):
    """f -> how loud: a mix of vowels {vowel: how much}, their rings blended; a chest under them"""
    r = [[0.0, 0.0, 0.0] for _ in range(4)]; tot = sum(mixv.values()) + 1e-9
    for v, w in mixv.items():
        for i, (f, b, d) in enumerate(VOWEL[kind][v]): r[i][0] += w / tot * np.log(f); r[i][1] += w / tot * b; r[i][2] += w / tot * d
    def H(f):
        h = .30 / np.sqrt(1 + ((f - 185) / 170) ** 2 * 1.6) * lp_m(f, 900, 1)
        for f0, bw, d in r: f0 = np.exp(f0); h = h + 10 ** (d / 20.0) / np.sqrt(1.0 + ((f * f - f0 * f0) / (f * bw * 1.5)) ** 2)
        return h
    return H
def sing(lines, who, words, seed, fmax=4600.0, vib=17.0, breath=.05):
    """a group singing: lines [(pan, [(beat, beats, note, how hard)])], `who` 'men' or 'women', three throats to a line, each with
    its own time, tuning and tremble; words [(beat, vowel)]: all of them on the same vowels. A loop"""
    rng = np.random.default_rng(seed); src = np.zeros((N, 2)); t = np.arange(N) / SR; T = N / SR; env = np.zeros(N)
    for p, notes in lines:
        for g in range(3):
            lat = rng.normal(0, .011); cents = rng.normal(0, 6.0); lf = np.full(N, np.nan); amp = np.zeros(N); lag = int(lat * SR)
            for (b, d, m, v) in notes:
                i = at(b) + lag; L = int(d * SPB); up = int(rng.uniform(.028, .05) * SR); dn = int(rng.uniform(.06, .10) * SR); k = np.arange(-up // 2, L + dn)
                e = np.clip((k + up // 2) / up, 0, 1); e = e * e * (3 - 2 * e) * np.clip((L + dn - k) / (2.0 * dn), 0, 1) ** 1.3
                e = e * (1.0 - .26 * np.clip(k / max(1.0, L), 0, 1) if d < 1.6 else 1.0)
                j = (i + k) % N; amp[j] = np.maximum(amp[j], v * e); lf[(i + np.arange(0, L)) % N] = np.log2(hz(m))
            lf = hold(lf); lf = smooth(lf, np.hanning(int(.055 * SR)))   # (sliding from note to note)
            vr = round(rng.uniform(4.9, 5.9) * T) / T; wob = vib * np.sin(2 * np.pi * (vr * t + rng.random())) * (.35 + .65 * drift(N, rng, 10, 60)) + 9.0 * (drift(N, rng, 40, 260) - .5)
            ph = np.cumsum(2.0 ** (lf + (cents + wob) / 1200.0)) / SR; ph *= np.round(ph[-1]) / ph[-1]; f_top = 2.0 ** np.max(lf); z = np.exp(2j * np.pi * ph); w = z.copy(); y = np.zeros(N)
            for h in range(1, int(fmax / f_top * 1.35) + 1):
                th = rng.random() * 2 * np.pi; y += (w.real * np.cos(th) - w.imag * np.sin(th)) * h ** -.12; w *= z
            src += pan(y * amp, np.clip(p + rng.uniform(-.13, .13), -1, 1)); env += amp / 3.0 / len(lines)
    air = filt(rng.standard_normal((N, 2)), lambda f: hp_m(f, 500, 1) * lp_m(f, 6000, 1)); src = src / np.std(src) + breath * 6.0 * air / np.std(air) * (env / env.max())[:, None]
    V_ = sorted(words); vs = sorted(set(v for _, v in V_)); W = {v: np.zeros(N) for v in vs}
    for i, (b, v) in enumerate(V_): e = V_[i + 1][0] if i + 1 < len(V_) else V_[0][0] + BEATS; W[v][np.arange(at(b), at(e)) % N] = 1.0
    W = {v: smooth(x, np.hanning(int(.075 * SR))) for v, x in W.items()}
    def H(u, f): i = min(N - 1, int(u * N)); return throat(who, {v: max(0.0, float(W[v][i])) for v in vs})(f)
    return np.stack([tv(src[:, c], H, 2048) for c in range(2)], axis=1)
def hold(x):
    """a loop's curve with its gaps filled by what came before"""
    i = np.where(np.isnan(x), -1, np.arange(len(x))); i = np.maximum.accumulate(i); last = np.max(i); return x[np.where(i < 0, last, i)]
def horns(lines, seed, swell):
    """French horns, far off and warm: a line each, brighter as they are louder; swell (beat, level) points of the loop"""
    rng = np.random.default_rng(seed); out = np.zeros((N, 2)); t = np.arange(N) / SR; T = N / SR; x = np.arange(N) / SPB; s = np.interp(x, [q[0] for q in swell] + [BEATS], [q[1] for q in swell] + [swell[0][1]])
    for p, notes in lines:
        for g in range(2):
            lf = np.full(N, np.nan); amp = np.zeros(N); lag = int(rng.normal(0, .009) * SR)
            for b, d, m, v in notes:
                i = at(b) + lag; L = int(d * SPB); up = int((.055 if d > 1 else .024) * SR); dn = int(.09 * SR); k = np.arange(0, L + dn); e = np.minimum(1, k / up) ** .8 * np.clip((L + dn - k) / (2.0 * dn), 0, 1)
                j = (i + k) % N; amp[j] = np.maximum(amp[j], v * e); lf[(i + np.arange(0, L)) % N] = np.log2(hz(m))
            lf = smooth(hold(lf), np.hanning(int(.035 * SR))); A = np.clip(amp * s, 0, 1.3); vr = round(rng.uniform(4.2, 5.0) * T) / T
            ph = np.cumsum(2.0 ** (lf + (rng.normal(0, 4) + 5.0 * np.sin(2 * np.pi * vr * t + rng.random() * 6)) / 1200.0)) / SR; ph *= np.round(ph[-1]) / ph[-1]; y = np.zeros(N)
            for h in range(1, 13): y += np.sin(2 * np.pi * h * ph + rng.random() * 6.28) * np.exp(-(h - 1) * .52 / (.35 + A)) * (1.0 + .5 * (h in (2, 3)))
            out += pan(y * A, p + rng.uniform(-.06, .06))
    return filt(out, lambda f: hp_m(f, 110, 1) * (.6 + bump(f, 420, 1.2, .8)) * lp_m(f, 2100, 1))

def choir_lines():
    """the pad the guide asks for, sung: a soft "oo" that breathes with the beat all the way (not in the bridge), the men and the
    women calling over it from bar 5 where the djembe strikes (one, the and of two, three, four), "ho - ya he - ya"; in the fight
    short cries; horns under the second half of the song and up into the fight's last bars. Who sings what, when"""
    level = lambda b: .42 if b in INTRO else .68 if b in FIGHT else .62   # (the guide's)
    soft = [[], [], [], []]; bass = []; men = [[], []]; women = [[], []]; words = []; hl = [[], [], []]
    for b, (root, pad) in enumerate(CHORDS):
        o = 4.0 * b; v = level(b)
        for i in range(4): soft[i].append((o, 4.0, pad[i], v))
        r = midi(root) + (12 if midi(root) < 41 else 0); bass.append((o, 3.7, name(r), v))
        if b in LOVE:
            high = b >= 8; grand = 1.0 if high else .84
            for q, d, a in [(0, .95, 1.0), (1.5, .34, .72), (2, .72, .92), (3, .62, .80)]:
                for i in (0, 1): men[i].append((o + q, d, pad[i + (1 if high else 0)], a * grand))
                for i in (0, 1): women[i].append((o + q, d, pad[3 - i], a * grand * (1.0 if high else .8)))
            words += [(o, 'o'), (o + 1.5, 'a'), (o + 2, 'e'), (o + 3, 'a' if b % 2 else 'o')]
        elif b in FIGHT:
            cry = [(0, 3.95, .95)] if b == 18 else [(0, 2.3, 1.08)] if b == 19 else [(0, .36, 1.0), (1.5, .36, .86), (2, 1.40, .92)]
            for q, d, a in cry:
                for i in (0, 1): men[i].append((o + q, d, pad[i + 1], a)); women[i].append((o + q, d, pad[3 - i], .92 * a))
            words += [(o, 'o'), (o + 2, 'a')] if b == 18 else [(o, 'a')] if b == 19 else [(o, 'e'), (o + 1.5, 'e'), (o + 2, 'a')]
        else: words += [(o, 'u')]
        if b in range(8, 20):
            third = root[:-1] + '3' if b < 12 else pad[0]
            for i, m in enumerate((pad[0], pad[2], third) if b < 12 else (pad[1], pad[2], third)): hl[i].append((4.0 * b, 2.3 if b == 19 else 3.88, m, .8 if b < 12 else .7))
    return soft, bass, men, women, words, hl
def soft():
    q = choir_lines()[0]; y = sing([([-.45, -.15, .15, .45][i], q[i]) for i in range(4)], 'men', [(4.0 * b, 'm' if b == 0 else 'u') for b in range(BARS)], 3305, 2600.0, 13.0, .035)
    x = np.arange(N) / SPB; lfo = .78 + .22 * np.sin(2 * np.pi * (x + .17)); br = smooth(((x >= 80) & (x < 96)).astype(float), np.hanning(int(.3 * SR)))   # (the guide's pulse: a breath a beat; still in the bridge)
    return y * (lfo * (1 - br) + .92 * br)[:, None]
def low(): q = choir_lines()[1]; return sing([(-.08, q), (.10, q)], 'men', [(4.0 * b, 'u' if b in INTRO or b in BRIDGE else 'o') for b in range(BARS)], 3306, 1500.0, 10.0, .02)
def men(): q = choir_lines(); return sing([(-.5, q[2][0]), (.42, q[2][1])], 'men', q[4], 3307, 5200.0, 16.0, .06)
def women(): q = choir_lines(); return sing([(.55, q[3][0]), (-.35, q[3][1])], 'women', q[4], 3308, 6500.0, 19.0, .07)
def choir_horns():
    q = choir_lines()[5]
    return horns([(-.3, q[0]), (.28, q[1]), (0.0, q[2])], 3309, [(0, 0), (31.5, 0), (32, .55), (35, .85), (36, .6), (43, .75), (46, 1.0), (47.8, 1.1), (48, .62), (55, .62), (63, .80), (64, .62), (71, .72), (72, .55), (76, 1.12), (78.3, .9), (79.5, 0), (95, 0)])

# ---------------- the flute, and the whistle ----------------
SECOND = [(32, 1, 'C5'), (33, .5, 'E5'), (33.5, .5, 'F5'), (34, 2, 'F5'), (36, 1, 'F5'), (37, .5, 'F5'), (37.5, .5, 'D5'), (38, 2, 'D5'), (40, 1, 'F5'), (41, 1, 'E5'), (42, 1, 'C5'), (43, 1, 'A4'),
          (44, 2.5, 'C5'), (46.5, .5, 'D5'), (47, 1, 'E5')]       # a second flute under the song's higher half
GRACE = {34: 'G5', 36: 'A5', 40: 'G5', 50: 'G5', 58: 'F5', 62: 'G5', 68: 'A5', 74: 'F5'}   # (a finger's flick before a long note)
def wind_line(notes, seed, whistle=False, dark=False):
    """a line blown on a wooden flute (or whistled): one breath over the short notes, the tongue on the beats, a scoop up into the
    long ones, the tremble coming in once they are held; the breath heard at each start and all through"""
    rng = np.random.default_rng(seed); lf = np.full(N, np.nan); amp = np.zeros(N); chiff = np.zeros(N); vib = np.zeros(N); t = np.arange(N) / SR; T = N / SR; prev = None; bend = np.zeros(N)
    for i, (b, d, m, v) in enumerate(notes):
        fresh = prev is None or b > prev + .01; tongue = fresh or d >= 1 or abs(b - round(b)) < 1e-6 and d != .5 and d != .25
        i0 = at(b, rng.normal(0, .0025)); L = int(d * SPB); k = np.arange(L)
        up = (.045 if whistle else .034) if fresh else (.030 if tongue else .016); floor = 0.0 if fresh else (.34 if tongue else .80)
        rel = int((.10 if whistle else .075) * SR); nxt = notes[i + 1][0] if i + 1 < len(notes) else 999; end = nxt > b + d + .01
        e = floor + (1 - floor) * np.minimum(1.0, k / (up * SR)) ** .9; e *= 1.0 - .13 * np.clip((k / SR - .25) / 1.2, 0, 1)   # (the breath spent a little)
        if end or (d >= 1.5): e *= np.clip((L - k) / (rel if end else .055 * SR), 0 if end else .55, 1)
        j = (i0 + k) % N; amp[j] = v * e; lf[j] = np.log2(hz(m))
        if b in GRACE and not whistle and not dark: g = int(.058 * SR); lf[j[:g]] = np.log2(hz(GRACE[b]))
        if tongue: q = np.arange(int(.09 * SR)); chiff[(i0 - int(.006 * SR) + q) % N] += v * np.minimum(1, q / (.004 * SR)) * np.exp(-q / (.018 * SR))
        if d >= 1: vib[j] = np.clip((k / SR - .20) / .30, 0, 1) * (1.0 if d >= 1.5 else .7)
        if (d >= 1 and (fresh or rng.random() < .55)) or whistle and d >= 1: s = np.arange(int(.12 * SR)); bend[(i0 + s) % N] -= (95.0 if whistle else 48.0) * np.exp(-s / (.030 * SR))
        if end: s = np.arange(int(.10 * SR)); bend[(i0 + L - len(s) + s) % N] -= (60.0 if whistle else 30.0) * (s / len(s)) ** 2
        prev = b + d
    lf = smooth(hold(lf), np.hanning(int((.075 if whistle else .036) * SR)))
    vr = round(rng.uniform(5.2, 5.5) * T) / T; w = np.sin(2 * np.pi * vr * t + rng.random() * 6.28); amp = np.maximum(0.0, smooth(amp, np.hanning(int(.012 * SR)))); vib = np.maximum(0.0, smooth(vib, np.hanning(int(.05 * SR))))
    f = 2.0 ** (lf + (bend + vib * (24.0 if whistle else 15.0) * w + 5.0 * (drift(N, rng, 60, 300) - .5)) / 1200.0); ph = 2 * np.pi * np.cumsum(f) / SR
    A = amp * (1.0 + (.05 if whistle else .13) * vib * np.sin(2 * np.pi * vr * t + 1.1)) * (.95 + .10 * drift(N, rng, 60, 400))
    parts = [(1, 1.0, 0.0), (2, .018, 1.0)] if whistle else ([(1, 1.0, 0.0), (2, .22, .8), (3, .07, 1.2)] if dark else [(1, 1.0, 0.0), (2, .54, .7), (3, .32, 1.1), (4, .15, 1.6), (5, .085, 2.0), (6, .04, 2.4), (7, .02, 2.6)])
    y = sum(a * A ** (1.0 + br) * np.sin(h * ph + .7 * h) for h, a, br in parts)
    noise = rng.standard_normal(N); step = 1024
    def tube(u, q):   # (the breath rings in the tube at the note and its octave; the rest of it hisses past)
        fi = f[min(N - 1, int(u * N))]; return bump(q, fi, 9.0, 1.0) + bump(q, 2 * fi, 9.0, .55) + (.12 if whistle else .20) * hp_m(q, 700, 1) * lp_m(q, 8000, 1)
    air = tv(noise, tube, 4 * step); air /= np.std(air)
    y += air * ((.050 if whistle else .070) * A + (.10 if whistle else .20) * chiff)
    return y
def lead(): return pan(wind_line([q for q in MELODY if q[0] < 80], 3311), .06)
def second(): return pan(wind_line([(q, d, m, .80) for q, d, m in SECOND], 3312, False, True), -.34)
def whistle(): return pan(wind_line([q for q in MELODY if q[0] >= 80], 3313, True), .06)

# ---------------- the fight's own band ----------------
def dundun(f, vel, rng, dur=.62):
    """a big drum on its side, struck with a stick: a deep skin, the shell, the stick's knock"""
    return skin([(f, 1.0, .16), (f * 1.58, .62, .10), (f * 2.24, .42, .07), (f * 3.1, .24, .045), (f * 4.6, .12, .03)], [(180, 2600, .60, .006)], dur, vel, rng, .16, .022)
def clap(vel, rng):
    """six pairs of hands, no two at once"""
    n = int(.20 * SR); y = np.zeros((n, 2)); t = t_of(n)
    for i in range(6):
        d = int(abs(rng.normal(0, .0085)) * SR); f = rng.uniform(900, 1500); m = n - d
        z = filt(rng.standard_normal(m), lambda q: bump(q, f, 1.6, 1.0) + .30 * bump(q, 2.3 * f, 2.0, 1.0), False) * np.exp(-t[:m] / rng.uniform(.012, .022)); y[d:] += pan(unit(z), rng.uniform(-.7, .7))
    return vel * y / 3.0 * np.minimum(1.0, t / .0006)[:, None]
def spiccato(m, vel, rng):
    """cellos and basses, the bow bounced: short, rough, low"""
    n = int(.22 * SR); t = t_of(n); y = np.zeros(n); f = hz(m)
    for c in (-6.0, 0.0, 7.0):
        w = 2 * np.pi * f * 2 ** (c / 1200.0) * t; p = rng.random() * 6.28
        for h in range(1, int(2400 / f) + 1): y += np.sin(h * w + h * p) / h ** .9 * (.35 + abs(np.sin(np.pi * h * .11))) * np.exp(-t * (6.0 + 1.1 * h))
    bow = filt(rng.standard_normal(n), lambda q: hp_m(q, 400, 1) * lp_m(q, 2600, 1), False) * np.exp(-t / .016)
    return vel * filt(unit(y) + .16 * unit(bow), lambda q: (.5 + bump(q, 190, 3, .6) + bump(q, 420, 2, .5)) * lp_m(q, 1900, 2), False) * np.minimum(1.0, t / .006) * np.clip((.22 - t) / .06, 0, 1)
def shout(vel, seed, up=1.0):
    """the men of the choir, one short cry: "hey!" """
    rng = np.random.default_rng(seed); n = int(.62 * SR); t = t_of(n); y = np.zeros((n, 2))
    for i in range(7):
        d = rng.uniform(0, .028); tt = np.maximum(0.0, t - d); f = up * rng.uniform(165, 225) * (.86 + .22 * np.exp(-((tt - .07) / .09) ** 2) - .20 * np.clip((tt - .16) / .3, 0, 1)); ph = np.cumsum(f) / SR; s = np.zeros(n)
        for h in range(1, 24): s += np.sin(2 * np.pi * h * ph + rng.random() * 6.28) * h ** -.2
        e = np.minimum(1.0, tt / .022) * np.exp(-np.clip(tt - .15, 0, 9) / .085); h_ = rng.standard_normal(n) * np.exp(-((tt - .012) / .018) ** 2) * 2.6
        y += pan(s / np.std(s) * e + h_, rng.uniform(-.75, .75))
    y = np.stack([tv(y[:, c], lambda u, f: throat('men', {'e': max(.05, 1.0 - 2.2 * abs(u - .30)), 'a': .5 * max(0.0, 1.0 - 3.5 * u)})(f), 1024, False) for c in range(2)], axis=1)
    return vel * y / np.max(np.abs(y)) * np.clip((.62 - t) / .1, 0, 1)[:, None]
# heard only once an animal has you in its sights: two dunduns, a second djembe that never rests, hands on two and four, the low
# strings running in eighths, and in the fight's bars the horns' short blows and the men's cries. In the dawn and the bridge a heart
KIND = ['rest' if b in INTRO or b in BRIDGE else 'fight' if b in FIGHT else 'love' for b in range(BARS)]
TURN = (11, 15, 19)
def dunduns():
    rng = np.random.default_rng(3321); L = Loop(N); lay = lambda s=.0022: rng.normal(0, s)
    deep = {'love': [(0, 1.0), (1.5, .62), (2, .86), (3.5, .52)], 'fight': [(0, 1.0), (.75, .56), (1.5, .78), (2, .92), (2.75, .60), (3.5, .84)], 'rest': [(0, .62), (2, .42)]}
    high = {'love': [(1, .74), (3, .80), (3.75, .40)], 'fight': [(.5, .56), (1, .80), (2.5, .60), (3, .84), (3.25, .40), (3.75, .56)], 'rest': []}
    for b, k in enumerate(KIND):
        for q, v in deep[k]: L.put(dundun(58.3, v * rng.uniform(.96, 1.03), rng, .62), at(4.0 * b + q, lay(.0016)), -.06)
        for q, v in high[k]: L.put(.80 * dundun(103.8, v * rng.uniform(.95, 1.04), rng, .5), at(4.0 * b + q, lay()), .20)
        if b in TURN:   # (a roll round the corner)
            for i in range(8): L.put(.9 * dundun([104, 104, 88, 88, 74, 74, 62, 62][i], .42 + .07 * i, rng, .4), at(4.0 * b + 3 + i * .125), [-.5, -.3, -.1, .1, .3, .4, .1, 0][i])
    return L.y
def hands():
    rng = np.random.default_rng(3322); L = Loop(N); fast = {'love': 's.tts.t.s.tts.tt', 'fight': 'sttsstt.sttsttst', 'rest': '.' * 16}
    for b, k in enumerate(KIND):
        for s, c in enumerate(fast[k]):
            if c != '.' and not (b in TURN and s >= 12): L.put(djembe(c, (.62 if c == 's' else .46) * (1.0 if s % 4 == 0 else .80) * rng.uniform(.9, 1.08), rng), at(4.0 * b + .25 * s, rng.normal(0, .0032)), -.52)
    return L.y
def claps():
    rng = np.random.default_rng(3323); C = Loop(N)
    for b, k in enumerate(KIND):
        for q, v in {'rest': [], 'love': [(1, .88), (3, 1.0)], 'fight': [(1, .88), (3, 1.0), (3.75, .6)]}[k]: C.put(v * clap(1.0, rng), at(4.0 * b + q, rng.normal(0, .0022)))
    return C.y
def strings():
    rng = np.random.default_rng(3324); S = Loop(N)
    for b, (root, _) in enumerate(CHORDS):
        r = midi(root); k = KIND[b]
        if k == 'rest':
            for q in (range(4) if b in BRIDGE else []): S.put(.55 * spiccato(root, .7, rng), at(4.0 * b + q, rng.normal(0, .0022)), .16)
            continue
        run = [0, 0, -5, 0, 0, 0, -5, 0] if r >= 45 else [0, 0, 7, 0, 0, 12, 7, 0] if k == 'love' else [0, 0, 12, 0, 0, 0, 12, 7]
        for s, iv in enumerate(run): S.put(spiccato(name(r + iv), (.92 if s % 2 == 0 else .66) * rng.uniform(.95, 1.04), rng), at(4.0 * b + .5 * s, rng.normal(0, .002)), .16)
    return S.y
def blows():
    hl = [[], [], []]
    for b in FIGHT:
        beats = [(0, .36, 1.0), (1.5, .34, .84)] if b != 18 else [(0, .36, 1.0), (1, .34, .8), (2, .34, .9), (3, .34, 1.0)]
        for q, d, v in beats + ([(3.5, .34, .8)] if b in (13, 15) else []):
            for i, m in enumerate((CHORDS[b][1][3], CHORDS[b][1][2], CHORDS[b][1][0])): hl[i].append((4.0 * b + q, d, m, v))
    return horns([(-.34, hl[0]), (.30, hl[1]), (0.0, hl[2])], 3325, [(0, 1.0), (95, 1.0)])
def cries():
    Y = Loop(N)
    for i, (b, v) in enumerate([(16, .6), (31.5, .55), (47, .7), (48, .9), (63, .8), (64, .95), (79, .75)]): Y.put(shout(v, 3330 + i, 1.0 if i % 2 == 0 else 1.12), at(b) - int(.018 * SR))
    return Y.y

CALL_PRE = .06                                       # (silence before its first note: the game lets it in up to this much late and it is on its beat)
def call():
    """tamed: a beat's run up the kalimba (heard on the last beat before the bridge), a whistle rising with it, ringing on over it"""
    rng = np.random.default_rng(3341); n = int(2.6 * SR); y = np.zeros((n, 2)); s16 = .25 * BEAT
    for i, m in enumerate(['A4', 'C5', 'F5', 'A5']):
        p = int((i * s16 + (SWING * BEAT if i % 2 else 0.0)) * SR); z = pan(kalimba(m, .8 + .07 * i, rng), -.3 + .2 * i); k = min(len(z), n - p); y[p:p + k] += z[:k]
    t = t_of(n); f = np.interp(t, [0, .06, .30, .46, 2.6], [820, 860, 1080, 1400, 1396.9]); f = f * (1 + .006 * np.sin(2 * np.pi * 5.6 * t) * np.clip((t - .5) / .2, 0, 1)); a = np.interp(t, [0, .05, .28, .46, .62, .86], [0, .30, .42, .60, .48, 0])
    w = a * np.sin(2 * np.pi * np.cumsum(f) / SR); nz = tv(rng.standard_normal(n), lambda u, q: bump(q, f[min(n - 1, int(u * n))], 9.0, 1.0) + .1 * hp_m(q, 900, 1) * lp_m(q, 5000, 1), 2048, False); w += .06 * nz / np.std(nz) * a
    y += pan(.55 * w, .1); y = np.concatenate([y, np.zeros((int(.9 * SR), 2))]); y = y + .32 * conv(y, savanna_ir(rng, 1.8), False)[:len(y)]
    y *= np.clip((len(y) - np.arange(len(y))) / (.8 * SR), 0, 1)[:, None]; return np.concatenate([np.zeros((int(round(CALL_PRE * SR)), 2)), y])

# ---------------- the stems at their levels ----------------
JOBS = {'soft': soft, 'women': women, 'men': men, 'low': low, 'horns': choir_horns, 'blows': blows, 'flute': lead, 'second': second, 'whistle': whistle, 'hands': hands, 'dundun': dunduns, 'djembe': djembes,
        'kalimba': kalimbas, 'bass': basses, 'shaker': shakers, 'claps': claps, 'strings': strings, 'cries': cries, 'call': call}
FILES = ['s_' + k for k in STEMS] + ['s_call']
def _job(k): return k, JOBS[k]()
def render():
    """every part, raw"""
    with mp.Pool(min(4, os.cpu_count() or 1)) as pool: return dict(pool.imap_unordered(_job, list(JOBS), chunksize=1))
def stem(k, P):
    """a file's parts at their levels, in the open air"""
    parts, (seed, rt) = STEMS[k]; dry = np.zeros((N, 2)); wet = np.zeros((N, 2))
    for q, (db, send) in parts.items(): y = P[q] * 10 ** ((db - lufs(P[q])) / 20.0); dry += y; wet += send * y
    return dry + conv(filt(wet, lambda f: hp_m(f, 160, 1)), savanna_ir(np.random.default_rng(seed), rt))
def together(S, lv=None): return sum((1.0 if lv is None else lv.get(k, 0.0)) * S['s_' + k] for k in STEMS)
_P = {}
def _stem(k):
    """a file mastered: stage 2's line (high-pass 30 Hz, 3 dB out at 2.4 kHz for the guns), its few highest peaks bent, its level"""
    y = V.tame(V.master(stem(k, _P)), {'band': .95, 'war': .90}.get(k, 1.2)); return 's_' + k, y * 10 ** ((LEVEL[k] - 20.0 - lufs(y)) / 20.0)
def level(P):
    """the files at their levels; one gain for all, so that all of them together are LUFS and under PEAK_DB"""
    _P.update(P)   # (the processes find it there)
    with mp.Pool(min(4, os.cpu_count() or 1)) as pool: S = dict(pool.map(_stem, list(STEMS), chunksize=1))
    g = 10 ** ((LUFS - lufs(together(S))) / 20.0); S = {k: v * g for k, v in S.items()}
    # the few moments where everything lands at once: all the files down together for some milliseconds, so that they add up under PEAK_DB
    m = np.minimum(1.0, 10 ** ((PEAK_DB - .4) / 20.0) / np.maximum(np.max(np.abs(together(S)), axis=1), 1e-9)); w = 1
    while w < 256: m = np.minimum(m, np.minimum(np.roll(m, w), np.roll(m, -w))); w *= 2
    m = smooth(m, np.hanning(2 * 255 + 1)); print('held under: %.1f dB at the most, %.1f %% of the time' % (20 * np.log10(m.min()), 100.0 * np.mean(m < .995))); S = {k: v * m[:, None] for k, v in S.items()}
    c = V.master(P['call'], False); S['s_call'] = c * 10 ** ((LUFS - 6.0 - lufs(c, False)) / 20.0)
    return S

# the game's own mixing (godot/scripts/music.gd's S_MIX, number for number): each state's level for each stem, at the least of it and at the most
S_MIX = {
    'calm': {'band': (.80, .90), 'choir': (.55, .80), 'flute': (.60, 1.0)},                       # nobody after you: x is how near an animal you could ride is
    'fight': {'band': (1.0, 1.0), 'choir': (.85, 1.0), 'flute': (1.0, 1.0), 'war': (.55, 1.0)},   # one has you in its sights: x is how many
}
PARTS = {'dawn': (0, 4), 'song': (4, 12), 'fight': (12, 20), 'whistle': (20, 24)}   # (bars)
S_GAIN = .38                                         # the whole of it in the game (times the player's "music" and "volume")

def write(name_, y, d):
    os.makedirs(TMP, exist_ok=True); os.makedirs(d, exist_ok=True); wav = os.path.join(TMP, name_ + '.wav'); ogg = os.path.join(d, name_ + '.ogg'); V.write24(wav, y)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '6', '-page_duration', '100000', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-map_metadata', '-1', ogg], check=True)
    print('%-8s %7.3f s  %6.1f LUFS  peak %5.1f dBTP  %7.1f KB' % (name_, len(y) / SR, lufs(y, name_ != 's_call'), true_peak(y), os.path.getsize(ogg) / 1024.0))

def preview(S, path):
    """a listen, as the game goes through it: the dawn and the song; an animal charges (the fight's bars, the song over the fight's
    band, the fight again, louder); one is tamed (the call, the whistle), and the song as you ride; the whistle and out"""
    seq = [(0, 12, 'calm', .5), (12, 20, 'fight', .3), (4, 12, 'fight', .6), (12, 20, 'fight', 1.0), (20, 24, 'calm', 1.0), (4, 12, 'fight', .4), (20, 24, 'calm', .6)]
    bar = 4 * SPB; tot = sum(b - a for a, b, _, _ in seq); n = int((tot * bar) + 1.5 * SR); y = np.zeros((n, 2)); pos = 0.0; f = int(.03 * SR); call_at = None
    for i, (a, b, st, x) in enumerate(seq):
        i0 = int(round(pos)); L = int(round((b - a) * bar)); k = np.arange(-f, L + f); e = np.clip((k + f) / f, 0, 1) * np.clip((L + f - k) / f, 0, 1); lv = {q: lo + (hi - lo) * x for q, (lo, hi) in S_MIX[st].items()}
        z = sum(v * S['s_' + q][(int(round(a * bar)) + k) % N] for q, v in lv.items()) * e[:, None]; j = i0 + k; ok = (j >= 0) & (j < n); y[j[ok]] += z[ok]
        if i == 4: call_at = i0 - int(SPB + CALL_PRE * SR)
        pos += (b - a) * bar
    c = S['s_call']; m = min(len(c), n - call_at); y[call_at:call_at + m] += c[:m]; y *= np.minimum(1.0, (n - np.arange(n)) / (4.0 * SR))[:, None]
    tmp = os.path.join(TMP, 'savanna_preview.wav'); os.makedirs(TMP, exist_ok=True); V.write24(tmp, y * .94 / max(1.0, np.max(np.abs(y))))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmp, '-c:a', 'libmp3lame', '-q:a', '2', path], check=True); print('preview', path, '%.1f s' % (n / SR))

def main():
    a = sys.argv[1:]; d = os.path.abspath(a[a.index('--out') + 1]) if '--out' in a else OUT
    S = level(render())
    for k in FILES: write(k, S[k], d)
    m = together(S); print('all together: %.1f LUFS, %.1f dBTP' % (lufs(m), true_peak(m)))
    if '--preview' in a: preview(S, a[a.index('--preview') + 1])

if __name__ == '__main__':
    main()
