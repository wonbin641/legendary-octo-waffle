#!/usr/bin/env python3
"""최종장2의 무전과 말소리를 만듭니다 (1.121.0): godot/sounds/f3_c*.wav(사령부의 브리핑), f3_film*.wav(여는 영상), f3_<말>.wav
  GODOT=... python voice.py <말하기 모델 폴더> [--hear=<받아쓰기 모델 폴더>] [--takes=3] [--work=<작업 폴더>] [이름 앞부분 ...]
**모두 기계가 만든 목소리입니다.** 사람을 녹음하거나 흉내 낸 것이 아니고, 말하는 이의 이름도 실제 부대도 아닙니다(게임 안의 역할일 뿐).
무엇을 말하는지는 게임이 가진 표 하나(NightRaid.lines())에서 받아 옵니다: 표의 글을 고치면 여기서 다시 만들면 됩니다.
1. 말하기: Supertonic 2(한국어; huggingface.co/Supertone/supertonic-2, 모델은 OpenRAIL-M, 만든 소리에는 권리를 주장하지 않음). 숫자는 사람이
   읽는 대로 적어 줍니다(1.5km → 일 점 오 킬로미터). 말하는 이마다 목소리와 빠르기가 다릅니다(WHO).
2. 고르기: 받아쓰기 모델(faster-whisper)이 있으면 말마다 여러 번 만들어, 받아쓴 글이 원래 글과 가장 가까운 것을 씁니다. 다듬은 뒤에도 한 번 더
   받아써서 다르게 들리는 말을 알려 줍니다(이 도구를 돌리는 세션은 소리를 들을 수 없음).
3. 다듬기: 사령부·레이더·기상반·비호는 무전기로(좁은 소리, 눌린 크기, 잡음, 누르고 떼는 '칙'), 소대장과 감시병은 언덕 위에서 직접 외치는 소리로.
   '무전 끊김'의 한마디는 잡음이 말을 끊습니다.
필요한 것: numpy, scipy, soundfile, supertonic, (faster-whisper)."""
import difflib
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import wave
import numpy as np
from scipy import signal

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
_s = importlib.util.spec_from_file_location('drone_sounds', os.path.join(HERE, '..', 'make_drone_sounds.py'))
D = importlib.util.module_from_spec(_s)
_s.loader.exec_module(D)
SR = D.SR
OUT = os.environ.get('COAST_SOUNDS') or os.path.join(ROOT, 'godot', 'sounds')
# 목소리, 빠르기, 높이(1보다 크면 높음), 힘(외치는 만큼), 무전기로 들리는지
WHO = {
    '사령부': dict(v='M2', speed=1.24, up=1.00, push=0.35, radio=True),
    '기상반': dict(v='F1', speed=1.18, up=1.00, push=0.10, radio=True),
    '레이더': dict(v='M4', speed=1.24, up=1.02, push=0.30, radio=True),
    '비호': dict(v='M3', speed=1.16, up=0.97, push=0.35, radio=True),
    '소대장': dict(v='M5', speed=1.28, up=1.07, push=0.90, radio=False),
    '감시병': dict(v='M1', speed=1.32, up=1.04, push=1.00, radio=False),
}
STEPS = 16                      # 말하기 모델이 다듬는 횟수
LOUD = -19.5                    # 가장 크게 들리는 곳의 크기(dB(A), 파일에서)
SPOKEN = {'f3_jam': '북쪽. 안 들린다.'}          # 화면의 글과 다르게 말하는 것(치직은 잡음이 냄)


# ------------------------------------------------------------------------------------------------ 글
def number(n):
    """한자말로 읽는 수(9999까지)"""
    n, out = int(n), ''
    for unit, word in ((1000, '천'), (100, '백'), (10, '십')):
        k, n = divmod(n, unit)
        if k:
            out += ('' if k == 1 else '일이삼사오육칠팔구'[k - 1]) + word
    return out + ('일이삼사오육칠팔구'[n - 1] if n else '') or '영'


def spoken(tx):
    tx = re.sub(r'(\d+)\.(\d)km', lambda m: number(m[1]) + ' 점 ' + number(m[2]) + ' 킬로미터', tx)
    tx = re.sub(r'(\d+)km', lambda m: number(m[1]) + ' 킬로미터', tx)
    tx = re.sub(r'(\d+)m(?![a-z])', lambda m: number(m[1]) + ' 미터', tx)
    return re.sub(r'(\d+)(미터|초|분)', lambda m: number(m[1]) + ' ' + m[2], tx)


COUNT = {'한': 1, '두': 2, '세': 3, '네': 4, '다섯': 5, '여섯': 6}


def bare(tx):
    """견줄 글: 띄어쓰기와 문장 부호를 빼고, 수와 단위를 한 가지로"""
    for w, n in COUNT.items():
        tx = re.sub(r'(^|[\s,])%s ?대' % w, r'\g<1>%d대' % n, tx)
    tx = re.sub(r'킬로미터|킬로|KM|Km', 'km', tx)
    tx = re.sub(r'(\d) ?(미터|m(?![a-z]))', r'\1m', tx)
    return re.sub(r'[^0-9a-z가-힣.]', '', tx).replace('.', '') if not re.search(r'\d\.\d', tx) else re.sub(r'[^0-9a-z가-힣]', '', tx)


def alike(a, b):
    return difflib.SequenceMatcher(None, bare(a), bare(b), autojunk=False).ratio()


def lines():
    godot = os.environ.get('GODOT', 'godot')
    f = os.path.join(tempfile.mkdtemp(), 'lines.json')
    subprocess.run([godot, '--headless', '--path', os.path.join(ROOT, 'godot'), 'res://tests/night_lines.tscn', '--', '--out=' + f], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return json.load(open(f))


# ------------------------------------------------------------------------------------------------ 소리
def trim(x, under=-44.0):
    e = np.sqrt(np.convolve(x * x, np.ones(441) / 441, 'same'))
    on = np.where(e > e.max() * D.db(under))[0]
    return x[max(0, on[0] - 600):min(len(x), on[-1] + 2200)]


def slow(x, up):
    """높이를 up배로(길이는 그만큼 짧아짐)"""
    return x if abs(up - 1) < 1e-3 else signal.resample(x, int(round(len(x) / up)))


def squeeze(x, floor=-26.0, ratio=0.36):
    """작은 소리를 끌어올림: 무전기의 누름"""
    e = signal.sosfiltfilt(signal.butter(1, 14, 'lowpass', fs=SR, output='sos'), np.abs(x)) + 1e-6
    e = np.maximum(e / e.max(), D.db(floor))
    return x * e ** (ratio - 1), e


def shelf(x, f, g, high=True):
    """f보다 높은(낮은) 소리를 g dB"""
    y = signal.sosfilt(signal.butter(1, f, 'highpass' if high else 'lowpass', fs=SR, output='sos'), x)
    return x + (D.db(g) - 1) * y


def voice(x, who):
    """목소리만: 높이, 크기 고르기, 외치는 힘(목청의 높은 소리가 커지고 낮은 소리가 줄어듦)"""
    x = trim(slow(x, who['up']))
    p = who['push']
    x = shelf(shelf(x, 1100, 7.0 * p), 260, -7.0 * p, False)
    x, e = squeeze(x, -28.0, 0.62 - 0.18 * p)
    return x / D.rms(x), e


def radio(x, who, seed):
    x, e = voice(x, who)
    rng = np.random.default_rng(9300 + seed)
    a, b = int(0.085 * SR), int(0.23 * SR)
    x = np.concatenate([np.zeros(a), x, np.zeros(b)])
    e = np.concatenate([np.zeros(a), e, np.zeros(b)])
    n = len(x)
    t = np.arange(n) / SR
    x = D.band(x, 340, 3150, 3)
    x = np.tanh(1.7 * x / D.rms(x) * 0.5) / 0.85
    hiss = D.band(rng.standard_normal(n), 420, 3300, 2)
    hiss /= D.rms(hiss)
    x += hiss * (0.030 + 0.034 * (1 - np.clip(e * 3, 0, 1)))                    # 말이 쉬는 사이에 잡음이 올라옴
    crack = (rng.random(n) < 9 / SR) * rng.uniform(-1, 1, n)
    x += 4.0 * D.band(crack, 600, 3000, 1)
    x += 1.5 * hiss * np.exp(-t / 0.010)                                       # 누르는 '칙'
    tail = t - (n / SR - 0.165)
    x += 0.62 * hiss * (tail > 0) * np.exp(-((tail - 0.045) / 0.045) ** 2)      # 떼는 '치익'
    return D.band(x, 330, 3400, 2)


def jammed(x, who, seed):
    """잡음에 말이 끊김: 휘파람 같은 울림이 오르내리고, 큰 잡음이 덮침"""
    x = radio(x, who, seed)
    rng = np.random.default_rng(9400 + seed)
    lead, tail = int(0.75 * SR), int(0.8 * SR)
    x = np.concatenate([np.zeros(lead), x, np.zeros(tail)])
    n = len(x)
    t = np.arange(n) / SR
    hiss = D.band(rng.standard_normal(n), 500, 3300, 2)
    hiss /= D.rms(hiss)
    gate = np.interp(t, np.arange(0, t[-1] + 0.2, 0.047), np.clip(rng.normal(0.35, 0.75, int(t[-1] / 0.047) + 6), 0, 1.6)[:len(np.arange(0, t[-1] + 0.2, 0.047))])
    gate = np.maximum(gate, np.clip(1 - np.abs(t - 0.35) / 0.4, 0, 1) * 1.1)
    gate = np.maximum(gate, np.clip(1 - np.abs(t - t[-1] + 0.4) / 0.42, 0, 1) * 1.3)
    f = 900 + 700 * np.sin(2 * np.pi * 0.37 * t + 1) + 240 * np.sin(2 * np.pi * 1.9 * t)
    whistle = np.sin(2 * np.pi * np.cumsum(f) / SR)
    cut = np.clip(1.35 - 0.95 * gate, 0.12, 1)
    x = x * cut + 0.62 * hiss * gate + 0.11 * whistle * (0.4 + 0.6 * gate)
    return D.band(np.tanh(1.3 * x) / 1.3, 330, 3400, 2)


def outdoors(x, who, seed):
    """언덕 위에서 직접 듣는 외침: 모래주머니와 신궁포대에 되튄 소리가 짧게 따라옴"""
    x, _e = voice(x, who)
    x = D.band(np.concatenate([np.zeros(int(0.02 * SR)), x, np.zeros(int(0.32 * SR))]), 150, 8200, 2)
    x = np.tanh(0.8 * x) / 0.8
    dull = D.band(x, 220, 2600, 1)
    out = x.copy()
    for at, g in ((0.0117, 0.20), (0.0296, 0.15), (0.0613, 0.12), (0.118, 0.075), (0.176, 0.045)):
        k = int(at * SR)
        out[k:] += g * dull[:-k]
    return out


def write(name, x, sr):
    y = signal.resample_poly(x, sr // 50, SR // 50) if sr != SR else x
    y = np.clip(y, -0.98, 0.98)
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes((y * 32767).round().astype('<i2').tobytes())
    return len(y) / sr


# ------------------------------------------------------------------------------------------------ 듣기
class Ear:
    def __init__(self, folder):
        from faster_whisper import WhisperModel
        self.m = WhisperModel(folder, device='cpu', compute_type='int8', cpu_threads=int(os.environ.get('THREADS', 4)))

    def hears(self, x):
        y = signal.resample_poly(x, 160, 441).astype(np.float32)
        s = list(self.m.transcribe(y / (np.abs(y).max() + 1e-9) * 0.9, language='ko', beam_size=5, condition_on_previous_text=False)[0])
        return ''.join(q.text for q in s).strip(), (sum(q.avg_logprob for q in s) / len(s) if s else -9.0)


def main():
    flags = dict(a[2:].split('=', 1) for a in sys.argv[1:] if a.startswith('--') and '=' in a)
    names = [a for a in sys.argv[1:] if not a.startswith('--')]
    folder, want = names[0], names[1:]
    work = flags.get('work') or tempfile.mkdtemp()
    os.makedirs(work, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    ear = Ear(flags['hear']) if 'hear' in flags else None
    tts, odd, total = None, [], 0.0
    for i, (name, who, tx) in enumerate(lines()):
        if want and not any(name.startswith(w) for w in want):
            continue
        w = WHO[who]
        say = SPOKEN.get(name) or spoken(tx)
        shown = SPOKEN.get(name) or tx
        raw = os.path.join(work, name + '.npy')
        note = os.path.join(work, name + '.txt')
        if not os.path.exists(raw) or 'again' in flags:
            if tts is None:
                from supertonic import TTS
                tts = TTS(model='supertonic-2', model_dir=folder, auto_download=False)
            style, best = tts.get_voice_style(w['v']), None
            for k in range(int(flags.get('takes', 3)) if ear else 1):
                np.random.seed(1000 * k + i)
                x = np.asarray(tts.synthesize(say, style, total_steps=STEPS, speed=w['speed'] / w['up'], lang='ko')[0], float).reshape(-1)
                heard, sure = ear.hears(x) if ear else ('', 0.0)
                got = (alike(shown, heard) + 0.12 * sure if ear else 0.0, k, x, heard)
                if best is None or got[0] > best[0]:
                    best = got
                if ear and alike(shown, heard) > 0.985 and sure > -0.32:
                    break
            np.save(raw, best[2].astype(np.float32))
            open(note, 'w').write('%d %.3f %s' % (best[1], best[0], best[3]))
        x = np.load(raw).astype(float)
        y = jammed(x, w, i) if name == 'f3_jam' else radio(x, w, i) if w['radio'] else outdoors(x, w, i)
        y = D.level(D.finish(y, 0.02), LOUD, 0.86)
        long = write(name, y, 16000 if w['radio'] else 22050)
        total += long
        heard, sure = ear.hears(y) if ear else ('', 0.0)
        good = alike(shown, heard) if ear else 1.0
        if good < 0.93:
            odd.append((name, tx, heard, good))
        print('%-10s %-4s %4.2f초 %.2f %5.2f  %s  =>  %s' % (name, who, long, good, sure, tx, heard), flush=True)
    print('모두 %.1f초, 다르게 들린 말 %d' % (total, len(odd)))
    for q in odd:
        print('  %-10s %.2f  %s  =>  %s' % (q[0], q[3], q[1], q[2]))


if __name__ == '__main__':
    main()
