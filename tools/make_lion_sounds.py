#!/usr/bin/env python3
"""스테이지 3의 사자가 내는 소리를 만듭니다 (1.103.0, 이 판의 주인의 말 "동영상은 사자가 스킬인 포효를 쓰는 순간이다").
- lion_roar(.wav, __1): 포효 3.3초(들판에서 되돌아오는 소리까지 3.75초). 주인의 동영상에서 포효를 재서 맞췄습니다: 45 Hz ~ 11 kHz를 28칸으로 나눠 40분의 1초마다 칸의
  크기를 잰 표(ROAR, 풀벌레와 새 소리는 뺌)와 목청의 높이(ROAR_F0). 소리는 새로 만듭니다: 목청이 여닫히는 박(고르지 않게)과 그 박에 맞춰
  새는 숨을 표대로 거릅니다. 한 번 길게 울고(1.1초), 숨이 끊겼다가, 가장 크게 울부짖고, 짧은 그르렁으로 끝납니다.
- lion_call(.wav, __1): 싸우지 않을 때의 짧은 울음 1.45초(1.9초). 동영상의 6.4초에 나는 두 번째 울음의 표(CALL)입니다.
- lion_growl(.wav, __1~2): 이를 드러내고 으르렁거리는 소리. lion_snap(.wav, __1~2): 물 때 짧게 으르렁하고 이가 맞부딪는 소리.
- lion_huff(.wav, __1): 숨을 몰아쉬는 소리. lion_step(.wav, __1~3): 두툼한 발바닥이 땅을 딛는 소리. lion_fall(.wav): 옆으로 쓰러지는 소리.
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 모노 16비트(포효와 울음과 으르렁은 44.1 kHz, 나머지는 22.05 kHz),
render_sounds.js와 같이 절반 크기(SCALE)로 적습니다.
  python3 tools/make_lion_sounds.py              # 모두
  python3 tools/make_lion_sounds.py lion_roar    # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import os, sys, wave
import numpy as np
from scipy import signal

SCALE = 0.5   # stored at half level, as tools/render_sounds.js stores the rest; the game turns it back up (godot/scripts/snd.gd)
OUT = os.environ.get('DS_OUT') or os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds')   # (DS_OUT: somewhere else, to look at first)
SR = 44100
FPS = 40.0                                 # how often the tables say how loud each band is
BANDS = np.geomspace(45.0, 11000.0, 29)    # their edges
LEVELS = '.0123456789ABCDEFGHIJKLMNOPQRSTUVW'   # 2 dB a step, '.' nothing

# ---- the owner's film, measured: a row a band (45 Hz first), a letter each 25 ms ----
ROAR = [
    'HGGGGFEEEEDDEDEDEEEEEEEDAA968869B89720557A999860CEC9EJKJIIIIIGDFD9BCGGFGFCEFECCCBADC8AA665579ABB96.79EGGFFFDBA67BDDC9ABDBDEEDFEDA6..',
    'IIIIIHHHHHHHGFEDEEFFFEEECB9685ACCBAA8.467AA7AA87EHGDFIJIEGGGIGFFE9CEFE9DCCDEEDAABADBBBBA67997AA9BBCA5CED7BA83628CACCCDDDCCCCADCA6...',
    'EEEFFEEDEEEEEA9678AA89798725858B998A877769566626DIHDDCDE8CCCFAABFEAB868ABAAA89036ADA98794889979BEFECA9AD98402..69ABBBAA6887A98963...',
    '878854486765979B89767BEGGFGFGHGFGFGFEFGEECDEDA.6FHGFDC9BDBDDECEFHECACBCACB9775178CEDEFFGGGFGHGGDFEFHIGEDC73....2.7804.4889A75795....',
    'GHIJKKKKJJIGFCCDCDCACDCFECDCEFEBEEFDCEDDCDDCDA79FHFFGGEFECFFFFEDFDBABDFEDACDDA89B8BDDCCEEECEGEDDEFGFGKLKIEB82..5559BB8AEDCAC97550...',
    '9BDFHGGGGGIGIKJJIEIHDIHJGHHEHJGHJLLKKLMMKIJKLJFFMOMIKJLIGFHIJIGEGIICFGJJFGGDHHHIIJKIIJHIHJJLOOOQQRRSTSQPMHGAA99ACEEDFGEIJKIGECCB6896',
    'ABCFIJJKLMJJLPQQPOPRSSUVVVVVWWVVWWWVVVWWVVVUSQLJPRRRMNPQQPQRPOQPMOOQPNQRQPQQRPQSSSSTUTSUVVVVVVUSQQRQRQONMMJHGCDFFIKKIJKLMMLIHFGFDB9B',
    '5689CCDFFGGFFBCCB9EGFDFGGIIHHFIGIIIJHHHIHHFIGEBFKOPQOLONMNONILMOPNNPPNNOOOPOONPPPOMNQQPMJMJGIHFDHGFDDHIFDD9986..7CABCA59AA8663555254',
    '8AABBCBA999AA89888989ACDABEDDDCBADCBACDABBBA3..9CFHFHGGFADIJGHHHIFFEDEGFDCGGBDFEDBBAAEDCECB9BB9ACCAA98776.........43..2464..........',
    'ABCDCB9ABBCEFDBCDBABDEEBCCEDDCCDDEDDCDEDCCCB83.4CHJKLMLIHJIGEEDFGFDACCDDCCFGECDCBCDDCECADFFEEDA7AB9878677..............2.77.........',
    'EFEFDDFGGGHIKLLMMJJKJJJJKIIGEFGFEEGFEFDEFGFCCB88IMMNOPQQORPRRNPQQPQRRRQMLLNQONNMLOOMKMLJIIGJKHHILKJHJHGGGA6687BBB98BEFDDFFCBBC985765',
    'GIJJLLLLMNQPOOOQQRQQSQPPNNONMMMLKLMNMLNNMLMNONLIOSUUUTUVVTTUVVUUVVUTUUUUVTTTTTSTUSSRQRRPOOONMPQPOPPOMOMNMJEABBBBEGGHIHGHGHHHHDDB998A',
    '...3789755669A89ABBA9BCAEEEFGIKKJJJKJIIIIHHHFC.6AGLLJLLGGIHFEEGGGGGGEGFEDDFGEEEEEFECEHFFFECCEDB9CDC9CEDA54......164.0768AB9275.1....',
    '.....69AA99ACCCDGEFHIIIHGFFFEFFFEEFFFFGGHFDGFFCDILPRRQQPPQPOPPOOMOPPPPNOPONMLOPONONONOPNLKKLLLMKJMMJHIIIIF96557689BBBAA9AA99A8788756',
    'BDEDDFHIHFJJJIJJKKJJJKKJJJJIJJLLJIJIIIIIIIIHHFBBILNPPONPOQQNOPPMNOOLMONNOQPOPQONOOONNPNKKLLLLLKLKLKHFHGGFC86.28A89BCDDDDDDC9A8888763',
    'BDEEEFGHGFFGGFDEFFHIIKJHIGFGEFFFEEHGGHGFHHGFFFABGJLNNNMNNNNMMLNMLLMLKLLMMMMLKNNLLNNMKNNLJJIJJIJJIJJHHGFEC94...9BBCDEEEEDCGGCB97753.1',
    '78BDBCEFFEFHHHHIHIIHHJJHHIHHHHIJIHHIIHIJKJIHHEBBGJMNOOMKLNNLLMMLLLLMMMNNLLLKLNNMLKLLKMLIHHHHJIHHIJIHIJIGFD93..07ABAAABCDCCBAB96..675',
    '.156607A9789999899BBACDDDDDCDDDFFDEEFFEDFFDB96..ACEHJJIHHHIGGHIIIIIIHHHIIJJIHIIHFFGGFGGEDDCEFDDEDEEC9ACB65.........320698774.365134.',
    '..7ABBBBBCBCEDDEFGFEFEFFFEEFFFEDEEFEFHHGFGEEDB76EIJJKJJIHIIHFFFFFFFGGGFGGGHHGHHGFFGGFGGFEFFEFFEFFGGEEEDDB72.....4799BCCAA8998773..04',
    '269BBABBBBCDEEFFFFGGFFFEEEEEEFEFFEEFFFEFGFFEC8.4CGIJJIIJIIJJIIJJIJJIHHGHIHHIHHHIHIIHGGGGFFFEFFFFGGFFFFEDB5.....3688899899AA65463....',
    '....3477.7ABCBABACCCCABBBBBBDCCBBCDECBCCCDDB7615DGGFEEFFEEEEFEFFFEGGFGFEFEDEDDDEECBAAEECAAB9ABBDEEFFDCBA71.........375079885545.1567',
    '..........674...487679A97688898A97789BDB97772...9CDFFFFFEFFGGEEEEEFEDDCDECBCDDCDECCDDDDCB998A98BCBBB98A94.........6603565564..32....',
    '....376780488777888BB9689998678A98989ABBBBA96...7CEFFEEEEEEDDDCCCDDEEFDDDCCEEDDDEFFDCEEDBBBBCBCDDDCBBABA3........35.57655760.362.243',
    '........057666789ABCBABBA889AA9AAAAABCBABBA97...6CEEEEEEDEDCDCCDCCCCCCCCCDDDCCCCCCCBBDDB9CBAABCCCDCCBB985.............145531.2632...',
    '..................2235..4874.475788757997671684.38ACCAABABBBBAAAA98A99899678AA71799889983.4788717988674................2............',
    '..............05647988689988998998778998997883.068AAABBAABB9ABBAABBAAAA9889AA9899898688898865378987679861.42.............261........',
    '.................................................28999877787877767776766645676566665577543323525565555.........................02323',
    '...................................................466544454544322.2131.........022..1..........242.............................1323',]
CALL = [
    'LLNPPONNNNOPPPPPONNOPQQQPQQPPPPPPQQQQPPQQPPPPPNNMLKHHFHHFGF',
    'FEMPPPPQQQQQQPPOOPOOOPPONONONOMNNNOOOMLNMLLMKNJIDGHIIIJJIIH',
    'DHJJJKLNOONMKIMIHLJIHGIEFEDHIKIHIKKJJGHGGJKKKKIEEGEGGHJHHHF',
    'FGIHFECCGJKJHLNKJHKKKMLIIJKJIJJKLKMLKLKIIIKKLLGFHHIFABGD7.9',
    '7ILMMMLPQRQOOOOPQQRQSRSRRQSSSSQRQNSTUTQSSRRSRRPOPRPNMIGFB.A',
    'AIKKGMOOQRSSRRSSSUVTUTVTTTVVUVUWVTSVVVVTUUSSTTROOQQNNMLJGEB',
    '6DILKMORQRTRQQSSSSRSPSUUQSVUTORURSRNSTRRPOPRSRPLMMIIHGCECC7',
    '.9BEGHJKKIGGGHEIIKKLLMKJIJJIGFGIHIIIJJHIIDGIIIBB2C8.6A8....',
    '...BFFHGFHHFEFEGHHIIHHHCDGHFEFDAEFHHHHFCDGE9EFCE7.....CA...',
    '.7ADEBDEGGGGFECFGFFFHGDFHIKHEGFEFEFDFEE6BFEEEFED...........',
    '.BAFKMNKKNNPQQRQPSSSQNPPPRQMONMONLKLNKNLKLLOPOLGKLJMKHED...',
    'CHMPRQPQRQRSRRRSSSSTSRRRSSSTRPQRRSRRRRRQQQPSRTRPOMOQOMJJFDC',
    '9...5AEBAEFFDEHGDFFGE.8B.DC97EDB677.DEB.....GGDA.....6..78D',
    '....9DD7...ADEECB.9FFB.ACCE9...BC.7..BCBEFD6ACBD...........',
    '.6DGKLLNMOOQRPOPPOOQQPOOQQPPPPOOPNPOMNNNMNNNNPMMMMJHFFED...',
    '.EHIKOPNOMKMLMLLMKLONLLLLLKKJJJHIJLKJKKHHHGFJKHCCB59FFFC...',
    '.6EGIKMMLLMMNNMLLLLNONNMNNNNNONMONNNNOOMMMLLLMIIKKFBFF7....',
    '..6BEEFEBBDA9..BDB...81...9..B8............................',
    '....GIIIKKJJKJKJIJKIIJJJIIJJJJIJIIIIJIHGFGGHHIEEFGDD.......',
    '...7FIIGHIJJIJJLLLKJJLMKJHIJJLKIIJKJJIGIIIIGFFDE9B.........',
    '........CFFECFGFCAD99BADEEGGEECED.....CFD9..EGD...FJHKNNKD.',
    '.............................EGC..................BIKLJ....',
    '.....AE97CDC88DFGEHGCFGGHFFFEEEDA.EFGHGC9.CFA..............',
    '..........ADC.BCDDEACFFEB.BBDGEE9AFFFCBAA6.................',
    '...........................................................',
    '...........................................................',
    '...........................................................',
    '...........................................................',]
# the throat's pitch in the film (s, Hz): it opens on a creak, climbs, holds a long note, breaks, roars out roughly, and ends on a grunt
ROAR_F0 = [(0, 55), (.15, 57), (.25, 69), (.5, 74), (.6, 81.5), (1.05, 81), (1.12, 73), (1.2, 70), (1.6, 69), (1.7, 67.5), (2.1, 66.5), (2.2, 78.5), (2.35, 76), (2.45, 71), (2.6, 69), (2.8, 75), (3.1, 75), (3.3, 70)]
# ...how even its beats are there: 1 a clean note, 0 torn (every beat its own length and strength, some of them missing)
ROAR_EVEN = [(0, .3), (.25, .5), (.55, .97), (1.05, .97), (1.12, .3), (1.25, .15), (2.1, .2), (2.2, .75), (2.45, .6), (2.65, .4), (2.8, .7), (3.3, .5)]
CALL_F0 = [(0, 62), (.2, 74), (.6, 78), (1.0, 73), (1.5, 58)]
CALL_EVEN = [(0, .6), (.3, .85), (1.0, .8), (1.5, .4)]

def rms(x): return float(np.sqrt(np.mean(x * x)) + 1e-12)
def line(P, t): return np.interp(t, [p[0] for p in P], [p[1] for p in P])
def lin(db): return 10.0 ** (db / 20.0)

def beats(rng, n, f0, even):
    """the throat opening and shutting: a push of air at each beat, no two alike where it is torn; and how open it is between them"""
    t = np.arange(n) / SR; F = line(f0, t); E = line(even, t); out = np.zeros(n); wide = np.zeros(n); i = 0.0; two = 1.0
    while i < n:
        k = int(i); e = E[k]; T = SR / F[k] * (1.0 + (0.012 + 0.16 * (1 - e)) * rng.randn()); T = max(T, SR / F[k] * 0.45); a = max(0.05, 1.0 + (0.05 + 0.5 * (1 - e)) * rng.randn()); two = 1.0 - two
        a *= 1.0 - 0.35 * (1 - e) * two   # (torn, every second beat is the weaker)
        m = int(min(T, n - k)); u = np.arange(m) / T; out[k] += a; wide[k:k + m] += a * np.exp(-u * 3.2); i += T
    return out, wide

def spect(x, N=1024, H=128): return signal.stft(np.r_[x, np.zeros(N)], SR, nperseg=N, noverlap=N - H, window='hann')

def voiced(table, f0, even, dur, seed, breath, low=1.0, bright=0.0, rounds=5):
    """beats and breath through 28 bands that move as the table does. breath(f) is how much of a band is breath (0..1)"""
    rng = np.random.RandomState(seed); n = int(dur * SR); src, wide = beats(rng, n, [(a, b * low) for a, b in f0], even); air = rng.randn(n) * (0.18 + 0.82 * np.minimum(wide, 1.6))
    air = np.diff(np.r_[0, air]) * 0.6 + air * 0.4
    f, t, A = spect(src); _, _, B = spect(air); mid = np.sqrt(BANDS[:-1] * BANDS[1:]); lf = np.log(np.maximum(f, 20.0)); lm = np.log(mid)
    D = np.array([[(LEVELS.index(c) * 2.0 - 66.0) if c != '.' else -90.0 for c in r] for r in table]) if isinstance(table[0], str) else table
    T = np.minimum(t, dur); fr = np.clip(T * FPS - 0.5, 0, D.shape[1] - 1); lo = np.floor(fr).astype(int); hi = np.minimum(lo + 1, D.shape[1] - 1); W = D[:, lo] * (1 - (fr - lo)) + D[:, hi] * (fr - lo)
    W = W + (bright * np.exp(-((np.log2(mid / 1400.0)) / 1.3) ** 2))[:, None]   # (a little more where a small speaker still speaks)
    m = [(f >= a) & (f < b) if ((f >= a) & (f < b)).any() else np.arange(len(f)) == np.argmin(np.abs(f - c)) for a, b, c in zip(BANDS[:-1], BANDS[1:], mid)]
    ea = np.array([np.mean(np.abs(A[q]) ** 2) for q in m]); eb = np.array([np.mean(np.abs(B[q]) ** 2) for q in m]); w = np.clip(breath(mid), 0.0, 0.95); G = W.copy(); Y = None
    for r in range(rounds):   # (made, measured as the film was, and set right where the bands run into each other)
        ga = np.sqrt((1 - w)[:, None] / ea[:, None]) * lin(G); gb = np.sqrt(w[:, None] / eb[:, None]) * lin(G)
        X = np.empty_like(A); up = lambda g: np.array([np.interp(lf, lm, np.log(g[:, i] + 1e-9)) for i in range(g.shape[1])]).T
        X = A * np.exp(up(ga)) + B * np.exp(up(gb)); X[f < 30] = 0
        _, y = signal.istft(X, SR, nperseg=1024, noverlap=1024 - 128, window='hann'); y = y[:n]; _, _, Y = spect(y)
        got = np.array([10 * np.log10(np.mean([np.sum(np.abs(Y[q]) ** 2, 0)], 0) + 1e-12) for q in m]); k = np.ones(9) / 9; got = np.array([np.convolve(np.pad(g, 4, 'edge'), k, 'valid') for g in got])
        off = np.median((got - W)[W > W.max() - 30]); G = np.clip(G + 0.8 * np.clip(W - (got - off), -12, 12) * (W > -80), -110, 20)
    # and as loud as the table from moment to moment (a clean low note falls between these wide bands)
    want = 10 * np.log10(np.sum(10 ** (W / 10), 0) + 1e-9); k = np.ones(15) / 15; have = 10 * np.log10(np.convolve(np.pad(np.sum([np.sum(np.abs(Y[q]) ** 2, 0) for q in m], 0), 7, 'edge'), k, 'valid') + 1e-12); d = want - have; loud = want > want.max() - 34
    d = np.clip(d - np.median(d[loud]), -10, 10) * np.clip((want - want.max() + 44) / 10, 0, 1); d = np.convolve(np.pad(d, 7, 'edge'), k, 'valid'); return y * lin(np.interp(np.arange(n) / SR, t, d))

def fade(x, a=0.004, b=0.05):
    n = len(x); i = int(a * SR); o = int(b * SR); e = np.ones(n); e[:i] = np.linspace(0, 1, i); e[n - o:] *= np.linspace(1, 0, o) ** 1.5; return x * e
def filt(x, kind, f, order=2): return signal.sosfilt(signal.butter(order, f, kind, fs=SR, output='sos'), x)
def field(x, seed, after=0.45, db=-27.0):
    """open country gives a little of it back, dull and late"""
    n = len(x) + int(after * SR); y = np.zeros(n); y[:len(x)] = x; rng = np.random.RandomState(seed); k = int(after * SR); h = rng.randn(k) * np.exp(-np.arange(k) / SR * 9.0); h[:int(0.03 * SR)] = 0
    w = filt(np.r_[signal.fftconvolve(x, h), 0.0][:n], 'lowpass', 1500.0); return y + w * (rms(x) / rms(w)) * lin(db)
def level(x, loud, peak=0.97):
    """as loud as said over its loudest 50 ms (rms), the few highest tips rounded off"""
    k = int(0.05 * SR); e = np.sqrt(np.convolve(x * x, np.ones(k) / k, 'same').max()); x = x * loud / e; return np.where(np.abs(x) > peak * 0.7, np.sign(x) * (peak * 0.7 + peak * 0.3 * np.tanh((np.abs(x) - peak * 0.7) / (peak * 0.3))), x)

BREATHY = lambda f: np.clip(0.16 + 0.62 * np.log2(np.maximum(f, 200.0) / 200.0) / 5.0, 0.0, 0.9)

def roar(seed, low): return level(field(fade(voiced(ROAR, ROAR_F0, ROAR_EVEN, 3.3, seed, BREATHY, low, 3.0), 0.01, 0.12), seed + 1), 0.62)
def call(seed, low): return level(field(fade(voiced(CALL, CALL_F0, CALL_EVEN, 1.45, seed, BREATHY, low, 3.0), 0.02, 0.2), seed + 1), 0.34)

def shape(dur, loud, peaks, tilt=-6.0):
    """a table of my own: the throat's hollows (Hz, dB, octaves wide) under a loudness that moves"""
    n = int(dur * FPS); t = (np.arange(n) + 0.5) / FPS; mid = np.sqrt(BANDS[:-1] * BANDS[1:]); L = line(loud, t); D = np.full((28, n), -90.0)
    for j, f in enumerate(mid):
        v = tilt * abs(np.log2(f / 260.0)) - 14.0; D[j] = np.maximum(v, max(d - 11.0 * (np.log2(f / c) / w) ** 2 for c, d, w in peaks)) + L
    return D
def growl(seed, low, dur):
    """lips drawn back: a slow tearing beat (40 a second), the breath fluttering over it"""
    D = shape(dur, [(0, -26), (0.12, -6), (dur * 0.35, 0), (dur * 0.55, -5), (dur * 0.75, -1), (dur - 0.12, -9), (dur, -34)], [(210, 0, 0.8), (470, -3, 0.6), (1050, -9, 0.6), (2100, -15, 0.8)])
    f0 = [(0, 36), (dur * 0.3, 44), (dur * 0.6, 40), (dur * 0.8, 45), (dur, 33)]; return level(fade(voiced(D, f0, [(0, 0.35)], dur, seed, lambda f: BREATHY(f) + 0.1, low, 3.0), 0.02, 0.1), 0.26)
def tick(rng, f, d, q):
    n = int(d * SR); t = np.arange(n) / SR; return np.sin(2 * np.pi * f * t + rng.rand()) * np.exp(-t * q)
def snap(seed, low):
    """a short tearing snarl, and the teeth meet"""
    rng = np.random.RandomState(seed); dur = 0.34; D = shape(dur, [(0, -20), (0.05, -2), (0.13, 0), (0.17, -12), (0.24, -10), (dur, -36)], [(330, 0, 0.8), (760, -2, 0.7), (1700, -7, 0.7), (3000, -13, 0.8)])
    y = fade(voiced(D, [(0, 96), (0.13, 74), (dur, 52)], [(0, 0.2)], dur, seed, lambda f: BREATHY(f) + 0.15, low, 3.0), 0.004, 0.09); y /= np.abs(y).max(); k = int(0.155 * SR); c = np.zeros(len(y))
    for f, g, q, at in ((1450, 0.75, 210, 0), (2350, 0.8, 260, 0.0006), (3700, 0.55, 330, 0.0012), (620, 0.9, 120, 0), (2750, 0.35, 300, 0.011)):
        w = tick(rng, f * low * (0.97 + 0.06 * rng.rand()), 0.05, q) * g; a = k + int(at * SR); m = min(len(w), len(c) - a); c[a:a + m] += w[:m]
    return level(y * 0.75 + c * 0.6, 0.36)
def huff(seed, low):
    rng = np.random.RandomState(seed); n = int(0.62 * SR); t = np.arange(n) / SR; x = rng.randn(n); y = sum(g * filt(x, 'bandpass', [a * low, b * low]) for a, b, g in ((240, 520, 1.0), (760, 1300, 0.55), (1900, 3200, 0.2)))
    e = np.interp(t, [0, 0.05, 0.16, 0.4, 0.62], [0, 0.8, 1, 0.35, 0]) * (1 + 0.35 * np.sin(2 * np.pi * 27 * t + 6 * t * t)); return level(fade(y * e, 0.01, 0.1), 0.10)
def thump(rng, n, at, f, g, soft, sw):
    """a weight on a soft pad: the ground gives (a deep knock sliding down), the pad presses the dust and the grass aside"""
    t = np.arange(n) / SR - at; on = t >= 0; q = np.where(on, t, 0.0); body = np.sin(2 * np.pi * (f * 0.62 * q + f * 0.38 * (1 - np.exp(-q * 34)) / 34)) * np.exp(-q * soft) * np.minimum(q / 0.004, 1)
    d = filt(rng.randn(n), 'bandpass', [180, 900]) * np.exp(-q * soft * 1.5) * np.minimum(q / 0.003, 1); s = filt(rng.randn(n), 'bandpass', [1500, 5200]) * np.exp(-((q - 0.035) / 0.03) ** 2); return on * (body * g + d * g * 0.5 + s * sw)
def step(seed, low):
    rng = np.random.RandomState(seed); n = int(0.2 * SR); return level(fade(thump(rng, n, 0.004, 92 * low, 1.0, 34, 0.09), 0.001, 0.05), 0.075)
def fall(seed):
    """the shoulder, the hips, the head; the breath goes out of it; the dust settles"""
    rng = np.random.RandomState(seed); n = int(1.5 * SR); y = thump(rng, n, 0.01, 74, 1.0, 13, 0.16) + thump(rng, n, 0.17, 66, 0.8, 14, 0.14) + thump(rng, n, 0.36, 98, 0.42, 22, 0.10); t = np.arange(n) / SR
    b = sum(g * filt(rng.randn(n), 'bandpass', [a, c]) for a, c, g in ((220, 480, 1.0), (700, 1200, 0.4))) * np.interp(t, [0, 0.1, 0.24, 0.8, 1.2], [0, 0.1, 0.42, 0.1, 0]); g = filt(rng.randn(n), 'bandpass', [2200, 6000]) * np.interp(t, [0, 0.02, 0.4, 1.4], [0, 0.06, 0.05, 0]); return level(fade(y + b * 0.5 + g, 0.001, 0.2), 0.19)

WHAT = {
    'lion_roar': (lambda: roar(9010, 1.0), 44100), 'lion_roar__1': (lambda: roar(9020, 0.955), 44100),
    'lion_call': (lambda: call(9030, 1.0), 44100), 'lion_call__1': (lambda: call(9040, 0.94), 44100),
    'lion_growl': (lambda: growl(9050, 1.0, 1.25), 44100), 'lion_growl__1': (lambda: growl(9060, 0.92, 1.45), 44100), 'lion_growl__2': (lambda: growl(9070, 1.08, 1.05), 44100),
    'lion_snap': (lambda: snap(9080, 1.0), 44100), 'lion_snap__1': (lambda: snap(9090, 0.93), 44100), 'lion_snap__2': (lambda: snap(9100, 1.07), 44100),
    'lion_huff': (lambda: huff(9110, 1.0), 22050), 'lion_huff__1': (lambda: huff(9120, 0.92), 22050),
    'lion_step': (lambda: step(9130, 1.0), 22050), 'lion_step__1': (lambda: step(9140, 0.93), 22050), 'lion_step__2': (lambda: step(9150, 1.06), 22050), 'lion_step__3': (lambda: step(9160, 0.97), 22050),
    'lion_fall': (lambda: fall(9170), 22050),
}
def write(name, x, sr):
    if sr != SR: x = signal.resample_poly(x, sr, SR)
    x = np.clip(x, -1, 1) * SCALE
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.round(x * 32767)).astype('<i2').tobytes())
    print('%-14s %.2f s  loudest %.2f  peak %.2f' % (name, len(x) / sr, np.sqrt(np.convolve(x * x, np.ones(int(.05 * sr)) / int(.05 * sr), 'same').max()) / SCALE, np.abs(x).max() / SCALE))
if __name__ == '__main__':
    for k, (make, sr) in WHAT.items():
        if len(sys.argv) < 2 or any(k.startswith(a) for a in sys.argv[1:]): write(k, make(), sr)
