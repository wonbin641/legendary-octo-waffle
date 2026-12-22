#!/usr/bin/env python3
"""스테이지 5-3(장난감 거실, 1.92.0까지 5-4)의 배경 음악 「괘종시계 왈츠」를 만듭니다. 필요한 것: python3, numpy, ffmpeg(libvorbis).

G장조 3/4, 180 BPM(한 마디 = 1초), 32마디(A 16 + B 16 = 32초)를 함께 도는 여섯 층(l_*)과, 마트료시카 대모의 싸움을 위한
G단조의 여섯 층(lb_*), 로비의 오르골(l_lobby), 시작(l_leadin), 일곱 시 종(l_chime, l_strike), 끝(l_end)입니다.
  box      오르골 선율과 마디마다 근음(발레리나의 층: 가까울수록 크게, 마지막 발레리나가 쓰러지면 끝)
  waltz    피치카토 베이스(쿵)와 토이 피아노 화음(짝짝)
  tick     괘종시계의 째깍(홀수 마디)과 똑딱(짝수 마디), 레코드판 잡음
  melody   첼레스타 선율, B(17~32마디)에 리코더와 첫 박의 글로켄슈필
  strings  활로 켜는 현(마디마다 한 음의 대선율), B에 근음, 단조 세트에 리드 오르간 화음
  war      토이 트럼펫(첫 박, 선율 아래 화음음), 브러시 스네어(2·3박), 심벌과 팀파니(여덟 마디마다), 프레이즈 끝의 팀파니 롤
층과 고리(loop)는 모두 끝이 처음으로 이어지게 만듭니다(make_music.Loop). 같은 씨앗(2020)이라 몇 번을 돌려도 같은 소리가 나옵니다.
L_MIX(상태마다)와 LB_MIX(대모의 껍데기마다)는 music.gd의 같은 이름 표와 숫자가 같아야 합니다(시험 M-03이 견줌).
만든 뒤에는 tools/check_living_music.py로 길이·이음매·박·꼭대기·크기를 검사합니다.
  python3 tools/make_living_music.py            # 모두 만들기 (godot/music/)
  python3 tools/make_living_music.py --check    # 악보만 검사: 마디마다 3박, 첫 박은 화음음이거나 화음음으로 한 걸음, 대선율은 화음음
  python3 tools/make_living_music.py --out DIR  # 다른 곳에 만들기 (시험용)
"""
import os, sys
import numpy as np
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_music as mm

mm.RNG = np.random.default_rng(2020)   # (its own seed: the march's sounds stay as they are)
SR = mm.SR
BPM = 180.0; SPB = 60.0 / BPM; BEATS = 3; BAR = SPB * BEATS; BARS = 32; SEC = BAR * BARS   # one bar a second, 32 s
LAYERS = ['box', 'waltz', 'tick', 'melody', 'strings', 'war']
L_MIX = {   # music.gd's L_MIX: each state's level for each layer (box comes on top of these by the ballerinas' distance)
    'spawn': {'box': 0.8, 'waltz': 0.35, 'tick': 0.9, 'strings': 0.3},
    'explore': {'waltz': 0.75, 'tick': 0.7, 'melody': 0.9, 'strings': 0.45},
    'hide': {'waltz': 0.5, 'tick': 1.0, 'strings': 0.8},
    'battle': {'waltz': 1.0, 'tick': 0.5, 'melody': 1.0, 'strings': 0.85, 'war': 1.0},
}
LB_MIX = [   # music.gd's LB_MIX: the boss set's levels by shell (1..5); the lullaby (box) only in shell 4, from the real doll (3D)
    {'waltz': 1.0, 'tick': 0.5, 'melody': 1.0, 'strings': 0.85, 'war': 1.0},   # 1: the whole theme from its first bar
    {'waltz': 1.0, 'tick': 0.5, 'melody': 1.0, 'strings': 1.0, 'war': 0.6},    # 2: her flowers: the strings up, the drums back
    {'waltz': 0.8, 'tick': 1.0, 'melody': 0.6, 'strings': 0.9, 'war': 1.0},    # 3: she spins: the clock and the drums
    {'box': 1.0, 'waltz': 0.35, 'tick': 1.0, 'strings': 0.5},                  # 4: the shell game: the lullaby over a thin bed
    {'waltz': 0.6, 'tick': 1.0, 'melody': 0.5},                                # 5: the gold baby runs: light and quick
]
WET = {'box': 0.34, 'waltz': 0.14, 'tick': 0.3, 'melody': 0.22, 'strings': 0.26, 'war': 0.12}

# ---------------- the score ----------------
# (note beats) by commas, bars by |. Written pitch: each instrument plays it in its own octave (the box and the celesta +12)
MELODY = (
    'D4 1,B4 2 | A4 1,G4 1,D4 1 | E4 1,C5 2 | B4 1,A4 1,E4 1 | A4 1,C5 1,E5 1 | D5 1,C5 1,F#4 1 | G4 2,B4 1 | A4 3 |'
    'D4 1,B4 2 | A4 1,G4 1,D4 1 | E4 1,G#4 1,D5 1 | C5 2,A4 1 | G4 1,Eb5 1,C5 1 | B4 1,D5 1,G5 1 | F#5 1,E5 1,C5 1 | B4 1,G4 2 |'
    'B4 1,E5 2 | D#5 1,E5 1,G5 1 | C5 1,E5 1,A5 1 | F#5 2,D#5 1 | E5 1,B4 1,G4 1 | C5 1,E5 1,G5 1 | E5 1,C5 1,A4 1 | B4 2,D#5 1 |'
    'D5 1,B5 2 | A5 1,G5 1,D5 1 | E5 1,C6 2 | C6 1,G5 1,Eb5 1 | D5 1,G5 1,B5 1 | A5 1,C#6 1,G5 1 | F#5 1,A5 1,C6 1 | G5 1,D5 1,B4 1')
CHORDS = ('G G C Cmaj7 Am D7 G D7 G G E7 Am Cm G/D D7 G '
          'Em Em Am B7 Em C Am7 B7 G G C Cm G/D A7 D7 G').split()
STRINGS = ('D4 D4 E4 E4 E4 F#4 G4 F#4 D4 D4 D4 C4 Eb4 D4 C4 B3 '
           'B3 B3 C4 D#4 E4 E4 E4 D#4 D4 D4 E4 Eb4 D4 C#4 C4 B3').split()
# the matryoshka's fight: G minor, the same tempo and length
BOSS_MELODY = (
    'D5 1,G5 1,Bb5 1 | A5 1,G5 1,F#5 1 | G5 1,Eb5 2 | D5 1,C5 1,Bb4 1 | A4 1,C5 1,F#5 1 | Eb5 2,D5 1 | D5 1,Bb4 1,G4 1 | G4 3 |'
    'Bb4 1,Eb5 1,G5 1 | F5 1,Eb5 1,D5 1 | C5 1,Eb5 1,G5 1 | Ab5 1,G5 1,Eb5 1 | D5 1,F#5 1,A5 1 | C6 2,A5 1 | Bb5 1,A5 1,G5 1 | G5 3 |'
    'Eb5 1,G5 2 | C6 1,Bb5 1,G5 1 | Bb5 1,D5 2 | G5 1,F#5 1,G5 1 | Bb5 1,G5 1,Eb5 1 | Eb5 1,C5 1,G4 1 | F#4 1,A4 1,C5 1 | Eb5 2,D5 1 |'
    'D5 1,G5 1,Bb5 1 | D6 2,Bb5 1 | C6 1,Bb5 1,G5 1 | Eb6 2,C6 1 | Ab5 1,C6 1,Eb6 1 | D6 1,C6 1,F#5 1 | G5 1,D5 1,Bb4 1 | G4 3')
BOSS_CHORDS = ('Gm Gm Cm Cm D7 D7 Gm Gm Eb Eb Cm Cm D D7 Gm Gm '
               'Cm Cm Gm Gm Eb Cm D7 D7 Gm Gm Cm Cm Ab D7 Gm Gm').split()
BOSS_STRINGS = ('D4 D4 Eb4 Eb4 F#4 F#4 G4 G4 G4 G4 G4 G4 F#4 F#4 G4 G4 '
                'Eb4 Eb4 D4 D4 Eb4 Eb4 D4 C4 Bb3 D4 Eb4 Eb4 Eb4 D4 D4 D4').split()
LULLABY = (   # the boss set's music box: a grandmother's lullaby, the real doll of the shell game hums it (6.11)
    'G4 2,Bb4 1 | D5 2,Bb4 1 | C5 2,Eb5 1 | G4 3 | F#4 2,A4 1 | C5 2,A4 1 | Bb4 1,A4 1,G4 1 | G4 3 |'
    'Bb4 2,G4 1 | Eb5 3 | C5 2,Eb5 1 | G4 3 | F#4 2,A4 1 | D5 2,C5 1 | Bb4 1,A4 1,G4 1 | G4 3 |'
    'G4 2,C5 1 | Eb5 3 | D5 2,Bb4 1 | G4 3 | Bb4 2,Eb5 1 | C5 2,G4 1 | F#4 1,A4 1,C5 1 | D5 3 |'
    'G4 2,Bb4 1 | D5 3 | Eb5 2,C5 1 | G4 3 | Ab4 2,C5 1 | F#4 2,A4 1 | G4 1,Bb4 1,D5 1 | G4 3')
TONES = {'G': 'G B D', 'C': 'C E G', 'Cmaj7': 'C E G B', 'Am': 'A C E', 'D7': 'D F# A C', 'E7': 'E G# B D', 'Cm': 'C Eb G',
         'G/D': 'G B D', 'Em': 'E G B', 'B7': 'B D# F# A', 'Am7': 'A C E G', 'A7': 'A C# E G',
         'Gm': 'G Bb D', 'Eb': 'Eb G Bb', 'D': 'D F# A', 'Ab': 'Ab C Eb'}
BASS_OF = {'G/D': 'D'}   # an inversion: its bass

def bars_of(s):
    return [[(tok.split()[0], float(tok.split()[1])) for tok in bar.split(',') if tok.strip()] for bar in s.split('|')]

def seq3(bars):
    """bars of (note, beats) -> [(beat, beats, midi)]; every bar three beats"""
    ev = []; b = 0.0
    for i, bar in enumerate(bars):
        assert abs(sum(d for _, d in bar) - BEATS) < 1e-9, ('bar', i + 1, bar)
        for note, d in bar:
            if note != 'r': ev.append((b, d, mm.midi(note)))
            b += d
    return ev

def accent3(b):
    """a waltz's weight: the downbeat, then the second beat, the third, anything between"""
    p = b % 3.0
    if abs(p) < 1e-6: return 1.0
    if abs(p - 1.0) < 1e-6: return 0.72
    if abs(p - 2.0) < 1e-6: return 0.6
    return 0.55

def pcs(ch): return {mm.midi(n + '4') % 12 for n in TONES[ch].split()}
def root_of(ch, octave): return mm.midi(BASS_OF.get(ch, TONES[ch].split()[0]) + str(octave))
def upper3(ch):
    """the chord in the toy piano's hand: its top three tones, from middle C up"""
    ms = sorted({m for n in TONES[ch].split() for m in [mm.midi(n + '4')] + [mm.midi(n + '4') + 12] if 60 <= m < 72})
    return ms[-3:]
def below_in(ch, m):
    """the nearest tone of the chord under m (a third or so below the tune, for the toy trumpets)"""
    p = pcs(ch); k = m - 1
    while k % 12 not in p or m - k < 3: k -= 1
    return k

def check(name, melody, chords, strings):
    bars = bars_of(melody)
    assert len(bars) == BARS and len(chords) == BARS and len(strings) == BARS, (name, len(bars), len(chords), len(strings))
    seq3(bars)
    for i, (bar, ch) in enumerate(zip(bars, chords)):
        t = pcs(ch); a = mm.midi(bar[0][0])
        if a % 12 not in t:   # an appoggiatura: it steps into a chord tone on the next note
            assert len(bar) > 1 and abs(mm.midi(bar[1][0]) - a) <= 2 and mm.midi(bar[1][0]) % 12 in t, (name, 'bar', i + 1, ch, bar)
        assert mm.midi(strings[i]) % 12 in t, (name, 'strings', i + 1, ch, strings[i])
    print('%-7s 32 bars of 3/4: every downbeat a chord tone or a step into one, the counter-line on chord tones' % name)

# ---------------- the new instruments ----------------
def v_celesta(f, dur, vel):    # struck steel plates over wooden boxes: a soft bell, sweeter than the glockenspiel
    y = mm.sines(f, 1.8, [(1, 1.0, 0.9), (2.0, 0.16, 0.4), (3.98, 0.1, 0.13), (6.9, 0.04, 0.05)], att=0.0015)
    return vel * mm.add(y, 0.04 * mm.burst(0.01, 1500, 6000, 0.002))

def v_bow(f, dur, vel):        # a small bowed string section, made: a bright tone, vibrato coming in, a slow bow, rosin
    rel = 0.22; n = int((dur + rel) * SR); t = mm.t_of(n)
    vib = 0.0045 * np.sin(2 * np.pi * 5.3 * t) * np.minimum(1.0, t / 0.35) + 0.0015 * mm.slow_noise(n, 3)
    ph = mm.glide_phase(f, n, vib); y = np.zeros(n)
    for k in range(1, 16):
        if f * k >= SR * 0.45: break
        y += (1.0 / k) * np.sin(k * ph)
    y = mm.band(y, 0, 3400) + 0.03 * mm.band(mm.RNG.standard_normal(n), 2500, 7000)
    return vel * 0.3 * y * mm.env_note(n, dur, 0.14, rel)

def v_reed(f, dur, vel):       # a reed organ: two reeds a hair apart, beating slowly
    rel = 0.12; n = int((dur + rel) * SR); t = mm.t_of(n); y = np.zeros(n)
    for det in (1.0, 1.0012):
        ph = 2 * np.pi * f * det * t
        for k, a in [(1, 1.0), (2, 0.55), (3, 0.42), (4, 0.25), (5, 0.2), (6, 0.12), (7, 0.08)]:
            if f * k < SR * 0.45: y += a * np.sin(k * ph)
    return vel * 0.16 * mm.band(y, 0, 2800) * mm.env_note(n, dur, 0.06, rel)

def v_brush(vel):              # a brush swept over a snare: a hiss and a soft tap
    return vel * mm.add(0.5 * mm.burst(0.22, 2200, 9000, 0.08, att=0.025), 0.25 * mm.v_snare(0.5, 0.7))

def v_timp(f, dur, vel):       # a toy kettle drum: its pitch settling as it rings
    n = int(1.6 * SR); t = mm.t_of(n)
    ph = mm.glide_phase(f, n, 0.04 * np.exp(-t / 0.03))
    y = (np.sin(ph) * np.exp(-t / 0.55) + 0.5 * np.sin(1.5 * ph) * np.exp(-t / 0.3) + 0.3 * np.sin(1.98 * ph) * np.exp(-t / 0.2)
         + 0.15 * np.sin(2.44 * ph) * np.exp(-t / 0.12)) * np.minimum(1.0, t / 0.002)
    return vel * mm.add(y, 0.25 * mm.burst(0.04, 60, 900, 0.01))

def v_chime(f, dur, vel):      # a grandfather clock's chime rod: a free bar's partials, ringing long
    y = mm.sines(f, max(dur, 3.2), [(1, 1.0, 2.4), (2.756, 0.45, 1.2), (5.404, 0.22, 0.5), (8.933, 0.1, 0.22)], att=0.0008)
    return vel * mm.add(y, 0.06 * mm.burst(0.01, 2000, 8000, 0.002))

def tick(vel, hi):             # the pendulum's escapement: a sharp tick or a duller tock, the case's wood answering
    return mm.add(mm.v_click(2700 if hi else 1600, vel, 0.012 if hi else 0.017), 0.25 * mm.v_wood(1400 if hi else 950, vel))

def crackle(n):                # a record's surface: dust clicks over a soft hiss
    y = 0.004 * mm.band(mm.RNG.standard_normal(n), 400, 5000)
    for at in mm.RNG.integers(0, n - 64, int(n / SR * 22)):
        y[at:at + 64] += mm.RNG.uniform(0.02, 0.09) * (1 if mm.RNG.random() < 0.5 else -1) * mm.burst(0.002, 1500, 9000, 0.0004)[:64]
    return y

# ---------------- the sets ----------------
def living_set(melody, chords, strings, box_tune, minor):
    L = {k: mm.Loop(SEC) for k in LAYERS}
    def put(k, z, beat): L[k].put(z, int(round(beat * SPB * SR)))
    mel = seq3(bars_of(melody)); box = seq3(bars_of(box_tune))
    # box: the tune on the music box (an octave up), the chord's root at each bar
    mm.part(L['box'], box, mm.v_box, BPM, 12, 0.33, vel_of=accent3)
    for i, ch in enumerate(chords): put('box', 0.16 * mm.v_box(mm.hz(root_of(ch, 4)), BAR, 0.8), i * 3.0)
    # waltz: oom (the root, the fifth every other bar) - pah - pah
    for i, ch in enumerate(chords):
        r = root_of(ch, 2); b = r if i % 2 == 0 else (r + 7 if r + 7 <= mm.midi('D3') else r - 5)
        put('waltz', 0.85 * mm.v_pizz(mm.hz(b), SPB, 1.0), i * 3.0)
        for q, v in ((1.0, 0.8), (2.0, 0.66)):
            for m in upper3(ch): put('waltz', 0.15 * mm.v_toypiano(mm.hz(m), SPB, v), i * 3.0 + q)
    # tick: tick on odd bars, tock on even ones, on the downbeat (the pendulum swings once a bar), and the record's surface
    for i in range(BARS): put('tick', tick(0.7, i % 2 == 0), i * 3.0)
    L['tick'].y += crackle(L['tick'].n)
    # melody: the celesta; in B a recorder with it and a glockenspiel on the downbeats
    mm.part(L['melody'], mel, v_celesta, BPM, 12, 0.42, vel_of=accent3)
    second = [e for e in mel if e[0] >= 48.0]
    mm.part(L['melody'], second, mm.v_recorder, BPM, 0, 0.17, vel_of=accent3)
    mm.part(L['melody'], [e for e in second if abs(e[0] % 3.0) < 1e-6], mm.v_glock, BPM, 12, 0.12, vel_of=accent3)
    # strings: the counter-line, a note a bar; in B the roots under it; the minor set's reed organ holding the chords
    mm.part(L['strings'], [(i * 3.0, 3.0, mm.midi(n)) for i, n in enumerate(strings)], v_bow, BPM, 0, 0.9, jit=0.0, vel_of=lambda b: 0.8)
    mm.part(L['strings'], [(i * 3.0, 3.0, root_of(ch, 3)) for i, ch in enumerate(chords) if i >= 16], v_bow, BPM, 0, 0.5, jit=0.0, vel_of=lambda b: 0.7)
    if minor:
        mm.part(L['strings'], [(i * 3.0, 3.0, m) for i, ch in enumerate(chords) for m in upper3(ch)], v_reed, BPM, -12, 0.35, jit=0.0, vel_of=lambda b: 0.6)
    # war: toy trumpets under the tune's downbeats, brushes on 2 and 3, a cymbal and a kettle drum every eight bars, a roll
    # into each phrase; the minor set's kettle drum on every downbeat
    for i, ch in enumerate(chords):
        top = [e for e in mel if abs(e[0] - i * 3.0) < 1e-6]
        if top: put('war', 0.22 * mm.v_trumpet(mm.hz(below_in(ch, top[0][2])), SPB * 0.95, 0.9), i * 3.0)
        put('war', v_brush(0.5), i * 3.0 + 1.0); put('war', v_brush(0.38), i * 3.0 + 2.0)
        if i % 8 == 0:
            put('war', mm.v_cymbal(0.45), i * 3.0); put('war', 0.7 * v_timp(mm.hz(root_of(ch, 2)), BAR, 1.0), i * 3.0)
        elif minor:
            put('war', 0.45 * v_timp(mm.hz(root_of(ch, 2)), BAR, 0.8), i * 3.0)
        if i % 8 == 7:
            nxt = chords[(i + 1) % BARS]
            for j in range(9): put('war', 0.35 * v_timp(mm.hz(root_of(nxt, 2)), SPB, 0.25 + 0.5 * j / 8.0), i * 3.0 + 1.5 + j * (1.5 / 9.0))
    for k, amt in WET.items(): L[k].y = mm.wet(L[k].y, amt, True)
    return {k: v.y for k, v in L.items()}

def lobby():
    """the briefing: the music box alone, slower (126 BPM), the A strain with its roots"""
    bpm = 126.0; spb = 60.0 / bpm; sec = 16 * 3 * spb; L = mm.Loop(sec)
    mm.part(L, seq3(bars_of(MELODY)[:16]), mm.v_box, bpm, 12, 0.6, jit=0.004, vel_of=accent3)
    for i, ch in enumerate(CHORDS[:16]):
        L.put(0.3 * mm.v_box(mm.hz(root_of(ch, 4)), 3 * spb, 0.8), int(round(i * 3.0 * spb * SR)))
        for q in (1.0, 2.0):
            for m in upper3(ch)[1:]: L.put(0.12 * mm.v_box(mm.hz(m + 12), spb, 0.6), int(round((i * 3.0 + q) * spb * SR)))
    return mm.wet(L.y, 0.42, True), sec

def leadin():
    """three bars into the waltz: the needle drops (bar 1), tick (bar 2), tock (bar 3), and the tune's first note, high, on bar 3's last beat"""
    y = np.zeros(int(3.6 * SR))
    y = mm.add(y, 0.5 * mm.burst(0.08, 60, 700, 0.03), 0)                    # the needle lands
    y = mm.add(y, np.linspace(0.0, 1.0, int(1.2 * SR)) * crackle(int(1.2 * SR)), 0)   # the groove's dust, coming up
    y = mm.add(y, crackle(int(1.8 * SR)), int(1.2 * SR))
    y = mm.add(y, tick(0.7, True), int(1.0 * SR)); y = mm.add(y, tick(0.7, False), int(2.0 * SR))
    y = mm.add(y, 0.25 * mm.v_glock(mm.hz(mm.midi('D5')), SPB, 0.6), int(round((2.0 + 2 * SPB) * SR)))
    return mm.wet(y, 0.2, False)

def chime():
    """seven o'clock: a quarter change on the chime rods over two bars (G B A | D), the hour's strikes are l_strike"""
    y = np.zeros(int(5.5 * SR))
    for k, (n, beat) in enumerate([('G4', 0), ('B4', 1), ('A4', 2), ('D4', 3)]):
        y = mm.add(y, (0.9 if k < 3 else 1.0) * v_chime(mm.hz(mm.midi(n)), 3.2, 1.0), int(round(beat * SPB * SR)))
    return mm.wet(y, 0.35, False)

def strike():
    """one of the hour's strikes: the low G rod and the case's wood"""
    return mm.wet(mm.add(v_chime(mm.hz(mm.midi('G3')), 3.2, 1.0), 0.3 * mm.v_wood(700, 0.8)), 0.35, False)

def ending():
    """cleared: the record slows (music.gd bends the set's pitch down), the needle lifts, the box sings the last two bars"""
    y = np.zeros(int(4.2 * SR))
    y = mm.add(y, 0.4 * mm.burst(0.05, 1500, 8000, 0.02), 0)                  # the needle's lift
    spb = 60.0 / 90.0
    for k, (n, d) in enumerate([('F#5', 1), ('A5', 1), ('C6', 1), ('G5', 1), ('D5', 1), ('B4', 1), ('G4', 3)]):
        y = mm.add(y, 0.5 * mm.v_box(mm.hz(mm.midi(n)), d * spb, 0.9 if k < 6 else 1.0), int(round((0.2 + k * spb) * SR)))
    return mm.wet(y, 0.4, False)

def main():
    args = sys.argv[1:]
    check('waltz', MELODY, CHORDS, STRINGS); check('boss', BOSS_MELODY, BOSS_CHORDS, BOSS_STRINGS); check('lullaby', LULLABY, BOSS_CHORDS, BOSS_STRINGS)
    if '--check' in args: return
    if '--out' in args:
        d = os.path.abspath(args[args.index('--out') + 1]); mm.OUT = d; mm.TMP = os.path.join(d, 'wav')
    mm.IR = mm.room_ir(0.75, 2300.0)   # the living room: a bigger, softer room than the bedroom's (rugs, curtains, a sofa)
    a = living_set(MELODY, CHORDS, STRINGS, MELODY, False)
    b = living_set(BOSS_MELODY, BOSS_CHORDS, BOSS_STRINGS, LULLABY, True)
    def worst(S, mixes, box):   # the loudest way the layers are put together (the waltz: each state's mix with the box at full)
        return max(np.max(np.abs(sum(lv * S[k] for k, lv in mix.items()) + box * S['box'])) for mix in mixes)
    g = 0.89 / max(worst(a, L_MIX.values(), 1.0), worst(b, LB_MIX, 0.0)); n = int(round(SEC * SR))
    for k in LAYERS: mm.write('l_' + k, a[k] * g, n)
    for k in LAYERS: mm.write('lb_' + k, b[k] * g, n)
    rms = np.sqrt(np.mean((sum(lv * a[k] for k, lv in L_MIX['battle'].items()) * g) ** 2))
    print('the battle mix: rms %.1f dBFS' % (20 * np.log10(rms)))
    ly, lsec = lobby(); mm.write('l_lobby', mm.norm(ly, 0.7), int(round(lsec * SR)))
    mm.write('l_leadin', mm.norm(leadin(), 0.8))
    mm.write('l_chime', mm.norm(chime(), 0.75)); mm.write('l_strike', mm.norm(strike(), 0.7))
    mm.write('l_end', mm.norm(ending(), 0.7))

if __name__ == '__main__':
    main()
