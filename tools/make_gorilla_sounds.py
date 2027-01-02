#!/usr/bin/env python3
"""스테이지 3·3-1·3-2의 고릴라가 내는 소리를 만듭니다 (1.121.0, 이 판의 주인의 말 "울음소리, 포효소리, 스킬동작 만들어.").
주인의 영상 둘(가슴을 두드리며 포효하는 것, 사바나를 달리는 것)에서 재서 새로 만듭니다: 45 Hz ~ 11 kHz를 28칸으로 나눠 40분의 1초마다
칸의 크기를 잰 표와 목청의 높이입니다(사자의 소리와 같은 길, make_lion_sounds.py). 영상의 소리를 그대로 담지는 않습니다.
- gorilla_roar(.wav, __1), gorilla_big_roar: 포효. 목청이 330 Hz에서 열려 400 Hz까지 올라가 버티다가 꺼지는, 쉬어서 찢어지는 외침.
- gorilla_beat, gorilla_big_beat: 가슴을 두드리는 동안 끊이지 않는 포효 1.7초. 두드리는 소리는 따로입니다:
  gorilla_chest(.wav, __1~2), gorilla_big_chest: 두 주먹이 한꺼번에 가슴을 치는 소리(탁 하고, 0.1초 동안 200에서 50 Hz로 내려가는 울림).
- gorilla_grunt(.wav, __1~3): 평화로울 때 낮게 끙끙대는 울음. 영상의 세 번을 잰 표입니다. gorilla_hoot(.wav, __1): 멀리 부르는 "후, 후, 후" 울음(영상에는 없어서
  진짜 고릴라가 가슴을 두드리기 전에 내는 울음의 높이와 박을 따름).
- gorilla_bark(.wav, __1~2), gorilla_big_bark: 덤비기 직전에 짧게 내지르는 외침. gorilla_big_growl(.wav, __1): 두목이 낮게 으르렁거리는 소리.
- gorilla_hurt(.wav, __1~2), gorilla_big_hurt: 맞았을 때. gorilla_die, gorilla_big_die: 쓰러지며 내는 마지막 소리.
- gorilla_swing(.wav, __1~2), gorilla_big_swing: 주먹을 휘두르는 기합과 바람. gorilla_fist(.wav, __1): 주먹이 꽂히는 소리. gorilla_big_slam(.wav, __1): 뛰어내려 두 주먹으로 내리찍는 소리.
- gorilla_step(.wav, __1~3), gorilla_big_step: 주먹 쥔 손과 발이 땅을 딛는 소리. gorilla_land: 지붕에서 뛰어내려 네 발로 떨어지는 소리. gorilla_fall, gorilla_big_fall: 옆으로 쓰러지는 소리.
"big"은 두목(키가 세 배)의 것입니다: 목청이 더 낮고 느리며, 아래에 으르렁이 한 겹 더 깔립니다.
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 모노 16비트, 절반 크기(SCALE)로 적습니다.
  python3 tools/make_gorilla_sounds.py                 # 모두
  python3 tools/make_gorilla_sounds.py gorilla_roar    # 이름(앞부분)을 주면 그것만 (DS_OUT=폴더: 다른 곳에)
numpy와 scipy가 필요합니다."""
import sys
import numpy as np
from scipy import signal
import make_lion_sounds as L
from make_lion_sounds import SR, FPS, BANDS, LEVELS, voiced, shape, fade, filt, field, level, rms, line, thump, BREATHY

# ---- the owner's films, measured: a row a band (45 Hz first), a letter each 25 ms, 2 dB a letter. The blows on its chest are taken out of the roars ----
ROAR = [
    '........................................................',
    '........................................................',
    '........................................................',
    '........................................................',
    '........................................................',
    '........................................................',
    '........................................................',
    '.EA..GLPUOGJIAF.BJKJGGJLNPJ.EHD..GEFFE.HMRD.8....DC.BBBB',
    '..EHDHKNQPNLGMLGJGEJHIKLNOIKHIIFIFHFHFDIMPGJKJGIH.HDEEEE',
    'BMOSTSSRRTTTPQONLLOOLKLMMNKLNMKNMHJHKIMORTHLMLLOKPOMNNNN',
    'FLONTSQPNPTVTUWWWWSRRPOONNOQPQTTQRTRSSRSSTQRRUQTVRQRUUUU',
    '....JJJJJKONMJOSORUUURRQPOPQQRQSSRRTRSSRQQRVSVVUVWWURRRR',
    'D...IJKKLMMJMKMNONRQPMNNOPMPPMQSRPQTRSWUTSTRSUTSUSPOPPPP',
    '....KMNPQRPQSPPPRPRVTQRTUWRSWTSRSTRSRSQQQRRPRQRRQQOOIIII',
    '.CH.HKMOQPNOMMORRRQRVWWWWWVUVVTUWUTVSSSTUUSRRRQPOOOMLLLL',
    'GE5JIKLMNOPONOOOSPRRTPPPPQQQRRRPRPQQPQSSRRSRSQTRRSRPOOOO',
    '..HDFIKMONNNPPOQRRPPQQQQPPQOQRQRTTRQSQOPQRSPOOPQOPONKKKK',
    'BDDHJJKKLONNMQOPORPMOQPPOOQPPRPOPPPQSRQQRRQPPPQRPOPOOOOO',
    '.CEGIJJKLNMLJLNNNNNONPPOONMNLMMKMONKNOKLMNNPMLLMMMKLKKKK',
    '8AACDFHIKIJIJJJKLLMNNPOONNMNNMLNNNOMNONNNONOOONNOMLKKKKK',
    'B4ACDFHJKJLKKKJIJKJKKKLLMMKKKKLLLKLLKKJLMONJKKLJKKIJJJJJ',
    'F..BBFHKMIJGGHHGIIIJJKKKLLKKJJJHIHHHIIIKMNLIJIIJJIJJIIII',
    '...DDFHJLHIHIIIJIHIHIJKKLLJIJIIIIIIKJJJKLMJIIIIIJIJKIIII',
    '...9CFHJLHHFGHGGGGGGHIIJJJIIHGHHHJIIIHIJKLIIIGGIJJJHJJJJ',
    '...ABFHJLGGGGHGHGGHIHIIJJJIIIIIGHHHIHGHJKLHHHGHHHIHIGGGG',
    '...99DGIKGGGFFGGGGGGHHIIJJIHHHIGGHHHHHHIJKHHGGGHHHHHGGGG',
    '.....ADFHFFFEFEDEEEEFGGHHIGGFFFEEFFGGFGHIJGFFFFGGGGGGGGG',
    '4....ADEGDEEDDCCBDCDFGGGGGFFEEFEDEEFEEEGHIFEEDDFFEFFFFFF',]
ROAR2 = [
    '........................................',
    '........................................',
    '........................................',
    '........................................',
    '........................................',
    '........................................',
    '........................................',
    'JNRVTMNMNHHL.JGMLJGKLKCJGKJHCIJF..CEJKJM',
    'MPSVSNQUSLLKJAJLIECHJGLIDIIECIIHIJHHILKK',
    'RSUWPRWVVWVUSSPMLLLOLILKMOMMQNMONMNSVORM',
    'RSTVRUSVWWSTSRSRRSSRQRPRRSRSSTVWWVWWWWTI',
    'KMPRPQQQQTTTUWUSTUUSSTSTTUUTUTUUVUUTUSQN',
    '.LPSORUQOPTUTQQPPQOOPQONRQRRPSQQRRNMOQPO',
    '.INPRQOSSSUTTSVSTTVSRTSSRSTRRTRQUUOPNON.',
    '.KPTUUVWVVWWVWWWVVWWWVWVSSUTSSSSSUTRQQOP',
    'ILOQQQROSSVUSTUTSRRUUTUVUUWVVWVSSURQPRSP',
    '.IMPPPQRSRQRRRRRSSTRTRSTRRRSPTUSQSRRQPNL',
    'DIMPPSSSRSSTTQSUTRPSRTSTSQQSSRURRQOQOMNN',
    'FJMQNONMNNPPOOPQQPOPQONQQPPPOORROOOOOOML',
    'FJNQOMLNMPONMONNOQONPPOPOPOOPPQPPNMONOLL',
    '.HLOJLLLLLLLLLMMLMNMLMLMMONNNNLMLMNMMMLK',
    '.HLPKJJLMMMLLLLLKJLLKJLLLLKLKLKKKLMLKJKK',
    'EILOLJKLLMMLLKMLLKKKKKKKKKKKKJLLMMMLLLLJ',
    'BHKOJIJJJJJKKKKKKKLLLKKKLKLLKKLKLKLJLKJJ',
    'BHKOJIJJJJJIJJKJIJJJJJJJKKJJJJJJJIJIJJIH',
    '7GKOJIIIJJJJIIJJJJJJJJJJJJIIJIJJJJJJJJIH',
    '.FJMHGHHHHHHHIIIIHIIHHIHIHHHHHHIHIIIHHGG',
    '.EILFFGGGGGHGGHGHHGGGGGGGGGFGGGHGHHGGGFF',]
GRUNT = [
    'DHLMSTTSNSMRROMJ',
    'DIPJSTTTSUJQSPNL',
    '.LRISSTUVVNNROML',
    '.OTPSRSVWWQPQNLL',
    '.KQQSTRRTTQROLHG',
    'BJMNORRPQSPOK.F.',
    '.HKNNPNLQOOHGCKI',
    '..EIKLIANKCJB...',
    '..GFJJHHHKHHFE..',
    '.EHAHJKJLKIFGHF.',
    '..DHLKMIIK.FFGH.',
    '..IDMPKLLKKIK...',
    'JL..NPPNMPNIJGK.',
    'G.MMIPRPBJLLK...',
    'E.KMLLMNLLLMHGFH',
    '.IKILMOMKJJGK...',
    '.IGLKMPMLLLGJGB.',
    'IKLNNNPQQOMOMIDI',
    '5GIKKMKMIKHKIFGE',
    '6FIJLLMNLLLKMICD',
    '..DHKJKNNLJIIF..',
    '..DHJKKLJIIHFDE.',
    'DEGHIJIIHHGFGC..',
    'A9EGIJIJJIGHFE..',
    '..EFGHJIHHFFFBB.',
    '6.CEGHIIIIGGFCC8',
    '..A7DEFGFFEDE8..',
    '.....BCDDBA.9...',]
GRUNT2 = [
    '...JOOQQSSROMI',
    '...MQRTTUVSPNH',
    '...ORSUUVWRPNF',
    '...RTTVWWWORME',
    '..HPRSTRTTQQIF',
    '..GKQPRMNKKKGG',
    '...ELNLJNJJE.D',
    '...FDGLIJKH...',
    '6...FBIE.JGE..',
    'D99BEJIJHGI...',
    '.C...FHJKKKF..',
    '...HJHLLMJNGJ.',
    '..KNLQNPPNNMHJ',
    'JM.MPOPOG.OJ..',
    'ILNOPPQPOOMME.',
    'IKKPQPQVRQPP..',
    'FEILMNMMNMKLG.',
    'EKLNPPOPPOLME.',
    'ADHIJKILLLJIDA',
    'EIJKNOOMNMKKE.',
    '9EJIJJLLJJIG..',
    '.DEIIJKJIIIF..',
    '.GHIJJKKKKIH..',
    '..EGFHIHHGGE..',
    '.BDEHIIIIHGF3.',
    '.5CGGHHGHHGF8.',
    '..6DCEFEFECA.6',
    '...BACEDDC67.3',]
GRUNT3 = [
    '...CJOPLPLOLKC.',
    '...GNRSRQBRPNE.',
    '...IQSUUPQTROF.',
    '...JTUWWSVUSOG.',
    '..HJSRWUVVPNJ..',
    '..HLNQQSSPOKK..',
    '...JNQQQPNKGDB.',
    '..9.NHKNN.GG...',
    '...ELIKKI.ID...',
    'C.DHKHKKIFJE...',
    'IEFJJKJIMKJK...',
    'E.IFIKJL.JIIHE.',
    'I8KHLMMLLF7H...',
    'KKMLOOQPPII....',
    '.HOQOPTSQPLJFEE',
    '.BJPRRTSRPOMA7.',
    '.FJJOPMONKJHH.A',
    'BCJLNONONLJK..D',
    'CDFHLLMKMKHJFAA',
    '..IKLNLMNMLKHB.',
    '.9EIHJJLJIJHC.5',
    '..EGHIHJIGHFA..',
    '..FGJJJJJIIGD..',
    '..8GGGGIIGHGD3.',
    '..AFGGGGFFGE9..',
    '..BEFFFGFFGE8..',
    '...9CDCEECCA...',
    '....7.89BBD9...',]
HUFF = [
    'OFLMJLKJNMMMKKC',
    'MJPMMMNKONNOKMA',
    'INROONPLNMOPHNG',
    'FRURQQROONSRIOI',
    'HRTOQQTOQSTRING',
    'KSRSVTVUQTTQNKE',
    'OTTWWVVVRUTQNKJ',
    'OTUSRVUVUSNNIJI',
    'NTSVVSOUTVRRHFE',
    'NSSSRRVUTRLOLEJ',
    'NVTVUVTVSPMMLJL',
    'HTTSUUTSRNKNIIM',
    'NSSVVVWWVSPKPLM',
    'NSSVWUTWUSNOLMK',
    'OTSRVUUVVUSNRQM',
    'NPQRQQRQSROMONI',
    'OPOPRQRURRQOPML',
    'OPSSTSUTTRTSQTP',
    'JMNMOOPONPROKKI',
    'JMNPQRRPRPQRNMK',
    'HKLKMNONNNMNLIH',
    'GKJJMMONNMMMJII',
    'HKJKMLNOMMMLJJI',
    'ILLLNMOPNNNMLII',
    'ILLMLLMNMNNLJIH',
    'JLJKLKMMLLMJJHH',
    'IKJJJJKLKKJIHFG',
    'HJIJIIJKIIIHGEG',]
HUFF2 = [
    'OQRQOLRMKKOOKIK',
    'PTRPONRMFJPPLHI',
    'PUQNPOSNKLPQLHF',
    'SWOQOOUOPNPQNGH',
    'VUNORPSOOMKLKFJ',
    'WRIMSPPQGNPMJJJ',
    'WRMRPNOMOOSNLMK',
    'VMMOQRLPRJRPKKL',
    'RJJQKQOOSNQNLLH',
    'RMMRMQQSOOPQMII',
    'RLMRRRSLPNPRPKM',
    'SNRRTPRPOPPNPML',
    'TPRSSRTQQONONNK',
    'TOSSSWVUSQPPKMK',
    'PPSVWUUUSSOOPNL',
    'PNPTSRRPPNMKLJL',
    'OQPRTSSQPQQPNKL',
    'OQQSVSTURROSQQN',
    'OPPQSSQRPNNOKHH',
    'OMQRSQQQONONNKH',
    'NLOOPQPQNNMLLIF',
    'MLNNOOOPOMMNLIH',
    'NLMONNNNMLMKKHG',
    'MLKMNNNNMKLKJIG',
    'LKKMMMMMLJLLLIG',
    'MKKMMLMMLKLKKIH',
    'MKKMLKKKKKKKKIG',
    'LJKLKHIJKJKJKIH',]
# the throat's pitch in the film (s, Hz) and how even its beats are (1 a clean note, 0 torn): it opens low, climbs, holds, and lets go
ROAR_F0 = [(0, 318), (0.18, 326), (0.34, 350), (0.46, 398), (0.75, 404), (1.0, 412), (1.18, 424), (1.28, 380), (1.4, 318)]
ROAR_EVEN = [(0, 0.55), (0.2, 0.72), (0.48, 0.88), (0.8, 0.8), (1.1, 0.74), (1.4, 0.45)]
BEAT_F0 = ROAR_F0[:-2] + [(1.26, 372), (1.36, 344), (1.46, 392), (1.62, 402), (1.75, 340)]
BEAT_EVEN = ROAR_EVEN[:-1] + [(1.3, 0.5), (1.45, 0.86), (1.65, 0.8), (1.75, 0.5)]
MID = np.sqrt(BANDS[:-1] * BANDS[1:])
TORN = lambda f: np.clip(BREATHY(f) + 0.08, 0.0, 0.92)

def tab(T): return np.array([[(LEVELS.index(c) * 2.0 - 66.0) if c != '.' else -90.0 for c in r] for r in T])
def span(D, n):
    """the same table over n frames"""
    k = D.shape[1]; return np.array([np.interp(np.linspace(0, k - 1, n), np.arange(k), d) for d in D])
def env(D, loud): return D + line(loud, (np.arange(D.shape[1]) + 0.5) / FPS)
def slow(x, k): return signal.resample_poly(x, int(round(k * 100)), 100)   # (lower and longer: a throat k times as long)
def mix(*parts):
    """[a sound, how loud it is to be (rms), when it begins (s)], one over another"""
    n = max(int(at * SR) + len(x) for x, g, at in parts); y = np.zeros(n)
    for x, g, at in parts: i = int(at * SR); y[i:i + len(x)] += x * g / rms(x)
    return y
def chesty(dur, seed, f=(34.0, 43.0, 36.0)):
    """what a great chest adds under the voice: a slow tearing beat, low"""
    D = shape(dur, [(0, -22), (0.12, -4), (dur * 0.3, 0), (dur * 0.7, -2), (dur - 0.1, -12), (dur, -36)], [(92, 0, 0.8), (205, -3, 0.7), (430, -9, 0.6), (900, -17, 0.6)])
    return voiced(D, [(0, f[0]), (dur * 0.35, f[1]), (dur, f[2])], [(0, 0.3)], dur, seed, lambda f: np.clip(BREATHY(f), 0, 0.6), 1.0, 0.0)
def great(voice, dur, seed, k=1.34, under=0.5):
    """the boss's: a longer throat (k), and its chest under it. voice(dur): the same cry made shorter by as much"""
    y = slow(voice(dur / k), k); y = y / rms(y); c = chesty(len(y) / SR, seed); return mix([y, 1.0, 0.0], [c, under, 0.0])

def roar_(dur, seed, low, D, f0, even):
    s = dur / (D.shape[1] / FPS); return fade(voiced(span(D, int(round(dur * FPS))), [(t * s, f) for t, f in f0], [(t * s, e) for t, e in even], dur, seed, TORN, low, 1.5), 0.012, 0.13)
def roar(seed, low, big=False):
    D = tab(ROAR)[:, 3:]
    if big: return level(field(great(lambda d: roar_(d, seed, 0.80 * low, D, ROAR_F0, ROAR_EVEN), 1.75, seed + 5), seed + 1, 0.6, -24.0), 0.66)
    return level(field(roar_(1.35, seed, low, D, ROAR_F0, ROAR_EVEN), seed + 1, 0.45), 0.52)
def beat(seed, low, big=False):
    D = np.c_[tab(ROAR)[:, 3:51], tab(ROAR2)[:, 9:31]]
    if big: return level(field(great(lambda d: roar_(d, seed, 0.80 * low, D, BEAT_F0, BEAT_EVEN), 1.72, seed + 5), seed + 1, 0.6, -24.0), 0.62)
    return level(field(roar_(1.6, seed, low, D, BEAT_F0, BEAT_EVEN), seed + 1, 0.45), 0.48)
def bark(seed, low, big=False):
    """one torn shout, all of it at once"""
    D = tab(ROAR2)[:, 10:34]; f0 = [(0, 290), (0.05, 392), (0.17, 424), (0.32, 340), (0.5, 205)]; ev = [(0, 0.5), (0.12, 0.72), (0.5, 0.3)]; loud = [(0, -16), (0.03, -1), (0.09, 0), (0.24, -3), (0.36, -12), (0.5, -36)]
    v = lambda d: fade(voiced(env(span(D, int(round(d * FPS))), [(t * d / 0.5, g) for t, g in loud]), [(t * d / 0.5, f) for t, f in f0], [(t * d / 0.5, e) for t, e in ev], d, seed, TORN, low * (0.80 if big else 1.0), 1.5), 0.005, 0.1)
    return level(field(great(v, 0.72, seed + 5, 1.36, 0.45) if big else v(0.5), seed + 1, 0.4), 0.58 if big else 0.42)
def grunt(T, f0, dur, seed, low=1.0, loud=0.2):
    """what they say to each other in peace: short, low, with the mouth all but shut"""
    return level(field(fade(voiced(tab(T), f0, [(0, 0.8), (dur, 0.6)], dur, seed, lambda f: np.clip(BREATHY(f) + 0.04, 0, 0.9), low, 5.0), 0.025, 0.09), seed + 1, 0.3, -31.0), loud)
G1 = [(0, 94), (0.12, 80), (0.2, 60), (0.4, 55)]; G2 = [(0, 86), (0.12, 98), (0.35, 70)]; G3 = [(0, 104), (0.06, 126), (0.13, 95), (0.24, 98), (0.375, 76)]
def grunts(seed):
    """...or two of them, the second the higher"""
    a, b = grunt(GRUNT, G1, 0.4, seed, 0.97), grunt(GRUNT3, G3, 0.375, seed + 7, 1.05); return level(mix([a, 0.9, 0.0], [b, 1.0, 0.46]), 0.2)
def hoot(seed, low):
    """hoo, hoo, hoo: clear and round, quicker and higher as they go, the last ones breaking"""
    rng = np.random.RandomState(seed); at = []; t = 0.02; gap = 0.31
    for i in range(7): at.append(t); t += gap * rng.uniform(0.95, 1.05); gap *= 0.90
    dur = t + 0.08; n = int(dur * FPS); T = (np.arange(n) + 0.5) / FPS; f0 = []; loud = np.full(n, -90.0)
    for i, a in enumerate(at):
        w = 0.150 - 0.008 * i; f = (300 + 21 * i) * low; f0 += [(a, f * 0.93), (a + w * 0.4, f * 1.06), (a + w, f * 0.86)]; u = (T - a) / w; loud = np.maximum(loud, np.where((u > -0.15) & (u < 1.2), -14.0 + 2.2 * i - 60.0 * np.clip(np.abs(u - 0.5) - 0.32, 0, None) ** 1.3, -90.0))
    F = line(f0, T); D = np.full((28, n), -90.0)
    for h, g in ((1, 0.0), (2, -11.0), (3, -19.0), (4, -27.0)): D = np.maximum(D, g - 11.0 * (np.log2(MID[:, None] / (h * F[None])) / 0.30) ** 2)
    D = np.maximum(D, -34.0 - 7.0 * np.abs(np.log2(MID / 900.0))[:, None]) + loud
    return level(field(fade(voiced(D, f0, [(0, 0.97), (dur * 0.7, 0.95), (dur, 0.75)], dur, seed + 3, lambda f: np.clip(0.10 + 0.5 * np.log2(np.maximum(f, 500.0) / 500.0) / 3.0, 0, 0.8), 1.0, 1.0), 0.01, 0.05), seed + 1, 0.6, -21.0), 0.26)
def growl(seed, low, dur):
    D = shape(dur, [(0, -26), (0.15, -5), (dur * 0.3, 0), (dur * 0.5, -5), (dur * 0.72, -1), (dur - 0.14, -10), (dur, -36)], [(96, 0, 0.8), (225, -2, 0.7), (520, -7, 0.6), (1100, -13, 0.6), (2100, -20, 0.8)])
    return level(field(fade(voiced(D, [(0, 31), (dur * 0.3, 40), (dur * 0.6, 35), (dur * 0.8, 42), (dur, 29)], [(0, 0.35)], dur, seed, lambda f: BREATHY(f) + 0.08, low, 4.0), 0.03, 0.12), seed + 1, 0.4), 0.36)
def hurt(seed, low, big=False):
    f0 = [(0, 195), (0.045, 262), (0.13, 186), (0.3, 112)]; loud = [(0, -16), (0.022, 0), (0.11, -3), (0.2, -12), (0.3, -38)]; pk = [(250, 0, 0.7), (560, -2, 0.6), (1080, -6, 0.5), (2100, -13, 0.8)]
    v = lambda d: fade(voiced(shape(d, [(t * d / 0.3, g) for t, g in loud], pk), [(t * d / 0.3, f) for t, f in f0], [(0, 0.55), (d, 0.3)], d, seed, TORN, low, 2.5), 0.004, 0.07)
    return level(field(great(v, 0.46, seed + 5, 1.4, 0.5) if big else v(0.3), seed + 1, 0.3, -29.0), 0.42 if big else 0.28)
def die(seed, low, big=False):
    f0 = [(0, 250), (0.1, 318), (0.35, 226), (0.7, 138), (1.15, 78)]; loud = [(0, -12), (0.05, 0), (0.3, -2), (0.62, -9), (0.9, -19), (1.15, -40)]; pk = [(280, 0, 0.8), (610, -3, 0.6), (1200, -8, 0.6), (2300, -15, 0.8)]
    v = lambda d: fade(voiced(shape(d, [(t * d / 1.15, g) for t, g in loud], pk), [(t * d / 1.15, f) for t, f in f0], [(0, 0.6), (d * 0.4, 0.55), (d, 0.25)], d, seed, TORN, low, 2.0), 0.008, 0.2)
    return level(field(great(v, 1.7, seed + 5, 1.42, 0.55) if big else v(1.15), seed + 1, 0.5), 0.56 if big else 0.4)

# ---- blows, and its weight ----
def noise(rng, n, a, b): return filt(rng.randn(n), 'bandpass', [a, b])
def chest(seed, low, big=False):
    """both fists on the chest at once: a flat crack, and the hollow of it sliding down (the film: 200 to 50 Hz within a tenth of a second)"""
    rng = np.random.RandomState(seed); k = 1.0 if not big else 0.72; n = int((0.42 if not big else 0.62) * SR); t = np.arange(n) / SR; y = np.zeros(n)
    for at, g in ((0.002, 1.0), (0.002 + rng.uniform(0.005, 0.011), 0.8)):
        q = np.maximum(t - at, 0.0); on = t >= at; f = (50 + 165 * np.exp(-q / 0.034)) * low * k; ph = 2 * np.pi * np.cumsum(f * on) / SR
        y += g * on * (np.sin(ph) * np.exp(-q / (0.085 / k)) + 0.45 * np.sin(2.02 * ph) * np.exp(-q / (0.045 / k)) + 0.35 * np.sin(2 * np.pi * 50 * low * k * q) * np.exp(-q / 0.14)) * np.minimum(q / 0.0015, 1)
        y += g * on * (0.75 * noise(rng, n, 420 * k, 1500 * k) * np.exp(-q / 0.013) + 0.5 * noise(rng, n, 1500, 6000) * np.exp(-q / 0.006))
    y = np.tanh(1.5 * y / np.abs(y).max()) ; return level(field(fade(y, 0.0008, 0.12), seed + 1, 0.35, -25.0), 0.62 if big else 0.44)
def air(n, seed, fc, loud, wide=0.75):
    """a great arm through the air: breath-like noise in a band that slides (fc: s, Hz)"""
    f, t, S = L.spect(np.random.RandomState(seed).randn(n)); g = np.exp(-(np.log2(np.maximum(f, 20.0)[:, None] / line(fc, t)[None]) / wide) ** 2) * 10 ** (line(loud, t)[None] / 20); _, y = signal.istft(S * g, SR, nperseg=1024, noverlap=1024 - 128, window='hann'); return y[:n]
def swing(seed, low, big=False):
    d = 0.42 if not big else 0.62; k = d / 0.42; n = int(d * SR); w = air(n, seed, [(0, 240 / k), (0.17 * k, 900 / k), (0.3 * k, 520 / k), (d, 260 / k)], [(0, -46), (0.07 * k, -18), (0.17 * k, 0), (0.25 * k, -10), (d, -52)])
    h = fade(voiced(env(tab(HUFF2)[:, :11], [(0, -10), (0.03, 0), (0.16, -5), (0.275, -30)]), [(0, 150), (0.05, 172), (0.275, 96)], [(0, 0.4)], 0.275, seed + 3, lambda f: np.clip(BREATHY(f) + 0.2, 0, 0.92), low, 2.0), 0.006, 0.08)
    h = slow(h, 1.35) if big else h; return level(fade(mix([w, 1.0, 0.0], [h, 0.75, 0.05 * k]), 0.004, 0.08), 0.27 if big else 0.15)
def fist(seed, low):
    """a fist as big as a head, driven home"""
    rng = np.random.RandomState(seed); n = int(0.4 * SR); y = thump(rng, n, 0.002, 104 * low, 1.0, 17, 0.05) + 0.6 * thump(rng, n, 0.009, 168 * low, 1.0, 38, 0.0); q = np.arange(n) / SR
    y = y / np.abs(y).max() + 0.42 * noise(rng, n, 350, 1700) * np.exp(-q / 0.016) + 0.16 * noise(rng, n, 1700, 6500) * np.exp(-q / 0.007); return level(fade(np.tanh(1.3 * y), 0.0008, 0.12), 0.34)
def slam(seed):
    """five times a man's height of gorilla come down on its two fists: the fists, the feet, the floor under them, and what is thrown up falls again"""
    rng = np.random.RandomState(seed); n = int(1.75 * SR); t = np.arange(n) / SR; y = np.zeros(n)
    for at, f, g, s in ((0.002, 92, 1.0, 9.0), (0.030, 80, 0.9, 9.5), (0.115, 58, 0.8, 7.5), (0.150, 64, 0.6, 9.0)): y += thump(rng, n, at, f, g, s, 0.05)
    ph = 2 * np.pi * np.cumsum(34 + 58 * np.exp(-t / 0.07)) / SR; y += 0.9 * np.sin(ph) * np.exp(-t / 0.34); y = np.tanh(1.25 * y) + 0.40 * noise(rng, n, 240, 1300) * np.exp(-t / 0.075) + 0.20 * noise(rng, n, 1300, 5200) * np.exp(-t / 0.035)
    y += 0.10 * noise(rng, n, 60, 260) * np.interp(t, [0, 0.05, 0.4, 1.3], [0, 1, 0.55, 0]) * (1 + 0.5 * np.sin(2 * np.pi * 9 * t))
    for i in range(34):   # (splinters and grit)
        a = 0.16 + 1.15 * rng.rand() ** 1.5; f = rng.uniform(700, 3600); m = int(0.05 * SR); i0 = int(a * SR); q = np.arange(m) / SR; y[i0:i0 + m] += (0.30 * np.sin(2 * np.pi * f * q) + 0.5 * noise(rng, m, f * 0.6, f * 1.6)) * np.exp(-q * rng.uniform(90, 260)) * 0.30 * rng.uniform(0.3, 1.0) * (1.4 - a)
    return level(field(fade(y, 0.0008, 0.25), seed + 1, 0.5, -23.0), 0.66)
def step(seed, low, big=False):
    """knuckles and a broad bare foot: a knock without a claw or a hoof in it (the film's run: 100 to 200 Hz)"""
    rng = np.random.RandomState(seed)
    if big: n = int(0.5 * SR); q = np.arange(n) / SR; y = thump(rng, n, 0.003, 66 * low, 1.0, 13, 0.06) + 0.35 * thump(rng, n, 0.024, 118 * low, 1.0, 24, 0.04) + 0.05 * noise(rng, n, 900, 4000) * np.interp(q, [0, 0.03, 0.12, 0.4], [0, 1, 0.5, 0]); return level(fade(np.tanh(1.2 * y), 0.001, 0.15), 0.24)
    n = int(0.2 * SR); q = np.arange(n) / SR; y = thump(rng, n, 0.003, 122 * low, 1.0, 36, 0.05) + 0.25 * noise(rng, n, 380, 1300) * np.exp(-q / 0.008); return level(fade(y, 0.001, 0.06), 0.085)
def land(seed, big=False):
    """down on its hands, one and the other, then its feet (the film: two knocks a twentieth of a second apart, their low end a third of a second long)"""
    rng = np.random.RandomState(seed); k = 0.7 if big else 1.0; n = int((0.95 if big else 0.7) * SR); y = sum(thump(rng, n, at, f * k, g, s * k, sw) for at, f, g, s, sw in ((0.003, 104, 1.0, 12, 0.10), (0.052, 92, 0.9, 11, 0.12), (0.15, 76, 0.45, 15, 0.05), (0.19, 84, 0.35, 17, 0.05))); return level(field(fade(np.tanh(1.2 * y), 0.001, 0.2), seed + 1, 0.3, -28.0), 0.46 if big else 0.3)
def fall(seed, big=False):
    """over on its side: the hip, the shoulder, the head, an arm; the breath goes out of it"""
    rng = np.random.RandomState(seed); k = 0.70 if big else 1.0; n = int(1.5 * SR); y = sum(thump(rng, n, at / k, f * k, g, s * k, sw) for at, f, g, s, sw in ((0.004, 84, 1.0, 11, 0.12), (0.12, 72, 0.95, 12, 0.14), (0.28, 104, 0.45, 20, 0.08), (0.42, 128, 0.30, 26, 0.06)))
    t = np.arange(n) / SR; b = (noise(rng, n, 200, 460) + 0.5 * noise(rng, n, 760, 1350)) * np.interp(t, [0, 0.12, 0.26, 0.8, 1.25], [0, 0.08, 0.36, 0.08, 0]); g = noise(rng, n, 1800, 5600) * np.interp(t, [0, 0.03, 0.4, 1.4], [0, 0.06, 0.045, 0]); return level(fade(np.tanh(1.1 * y) + b * 0.45 + g, 0.001, 0.25), 0.46 if big else 0.24)

A, B = 44100, 22050
WHAT = {
    'gorilla_roar': (lambda: roar(9210, 1.0), A), 'gorilla_roar__1': (lambda: roar(9220, 0.94), A), 'gorilla_big_roar': (lambda: roar(9230, 1.0, True), A), 'gorilla_big_roar__1': (lambda: roar(9240, 0.95, True), A),
    'gorilla_beat': (lambda: beat(9250, 1.0), A), 'gorilla_beat__1': (lambda: beat(9260, 1.05), A), 'gorilla_big_beat': (lambda: beat(9270, 0.98, True), A), 'gorilla_big_beat__1': (lambda: beat(9280, 1.03, True), A),
    'gorilla_chest': (lambda: chest(9290, 1.0), A), 'gorilla_chest__1': (lambda: chest(9300, 0.93), A), 'gorilla_chest__2': (lambda: chest(9310, 1.07), A), 'gorilla_big_chest': (lambda: chest(9320, 1.0, True), A), 'gorilla_big_chest__1': (lambda: chest(9330, 0.94, True), A), 'gorilla_big_chest__2': (lambda: chest(9340, 1.06, True), A),
    'gorilla_grunt': (lambda: grunt(GRUNT, G1, 0.4, 9350), A), 'gorilla_grunt__1': (lambda: grunt(GRUNT2, G2, 0.35, 9360), A), 'gorilla_grunt__2': (lambda: grunt(GRUNT3, G3, 0.375, 9370), A), 'gorilla_grunt__3': (lambda: grunts(9380), A),
    'gorilla_hoot': (lambda: hoot(9390, 1.0), A), 'gorilla_hoot__1': (lambda: hoot(9400, 1.1), A),
    'gorilla_bark': (lambda: bark(9410, 1.0), A), 'gorilla_bark__1': (lambda: bark(9420, 0.92), A), 'gorilla_bark__2': (lambda: bark(9430, 1.08), A), 'gorilla_big_bark': (lambda: bark(9440, 1.0, True), A), 'gorilla_big_bark__1': (lambda: bark(9450, 0.93, True), A),
    'gorilla_big_growl': (lambda: growl(9460, 1.0, 1.35), A), 'gorilla_big_growl__1': (lambda: growl(9470, 0.92, 1.6), A),
    'gorilla_hurt': (lambda: hurt(9480, 1.0), A), 'gorilla_hurt__1': (lambda: hurt(9490, 0.9), A), 'gorilla_hurt__2': (lambda: hurt(9500, 1.12), A), 'gorilla_big_hurt': (lambda: hurt(9510, 1.0, True), A), 'gorilla_big_hurt__1': (lambda: hurt(9520, 0.9, True), A),
    'gorilla_die': (lambda: die(9530, 1.0), A), 'gorilla_die__1': (lambda: die(9540, 0.9), A), 'gorilla_big_die': (lambda: die(9550, 0.95, True), A),
    'gorilla_swing': (lambda: swing(9560, 1.0), A), 'gorilla_swing__1': (lambda: swing(9570, 0.92), A), 'gorilla_swing__2': (lambda: swing(9580, 1.08), A), 'gorilla_big_swing': (lambda: swing(9590, 1.0, True), A), 'gorilla_big_swing__1': (lambda: swing(9600, 0.92, True), A),
    'gorilla_fist': (lambda: fist(9610, 1.0), A), 'gorilla_fist__1': (lambda: fist(9620, 0.92), A), 'gorilla_big_slam': (lambda: slam(9630), A), 'gorilla_big_slam__1': (lambda: slam(9640), A),
    'gorilla_step': (lambda: step(9650, 1.0), B), 'gorilla_step__1': (lambda: step(9660, 0.92), B), 'gorilla_step__2': (lambda: step(9670, 1.08), B), 'gorilla_step__3': (lambda: step(9680, 0.97), B),
    'gorilla_big_step': (lambda: step(9690, 1.0, True), B), 'gorilla_big_step__1': (lambda: step(9700, 0.92, True), B), 'gorilla_big_step__2': (lambda: step(9710, 1.07, True), B), 'gorilla_big_step__3': (lambda: step(9720, 0.96, True), B),
    'gorilla_land': (lambda: land(9730), B), 'gorilla_fall': (lambda: fall(9750), B), 'gorilla_big_fall': (lambda: fall(9760, True), B),
}
if __name__ == '__main__':
    for k, (make, sr) in WHAT.items():
        if len(sys.argv) < 2 or any(k.startswith(a) for a in sys.argv[1:]): L.write(k, make(), sr)
