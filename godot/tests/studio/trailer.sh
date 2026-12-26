#!/bin/bash
# 스팀용 한 벌. 순서표는 trailer.json입니다. 저장소의 맨 위에서 부릅니다:  bash godot/tests/studio/trailer.sh <할 일>
#   films     순서표에 있는데 ../film/에 아직 없는 영상을 찍기 (오래 걸림)
#   make      트레일러 만들기 -> ../film/steam/trailer.mp4, 한눈에 보는 그림 trailer.jpg
#   stills    스크린샷 찍기 -> ../film/steam/<영상>_<초>.png
#   check     스팀의 규격에 맞는지 (크기, 초당 장면 수, 비트레이트, 코덱, 길이, 소리 크기, 스크린샷)
HERE="$(cd "$(dirname "$0")" && pwd)"; FILM="$(cd "$HERE/../../../.." && pwd)/film"; mkdir -p "$FILM/steam"
command -v ffmpeg >/dev/null || for d in "$(cygpath -u "${LOCALAPPDATA:-/}" 2>/dev/null)"/Microsoft/WinGet/Packages/Gyan.FFmpeg*/*/bin; do PATH="$PATH:$d"; done
PY="$(command -v python3 || command -v python)"; python -c "" 2>/dev/null && PY=python
command -v cygpath >/dev/null && { HERE="$(cygpath -m "$HERE")"; FILM="$(cygpath -m "$FILM")"; }
case "$1" in films|make|stills|check) ;; *) sed -n '2,7p' "$0"; exit ;; esac
PYTHONUTF8=1 "$PY" - "$1" "$HERE" "$FILM" <<'PY'
import json, os, re, subprocess, sys, glob
do, here, film = sys.argv[1:4]
plan = json.load(open(f'{here}/trailer.json', encoding='utf-8')); out = f'{film}/steam/trailer.mp4'; beat = plan['bar']
def sh(*a): return subprocess.run(a, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding='utf-8', errors='replace')
def studio(*a): return subprocess.run(['bash', f'{here}/studio.sh', *a]).returncode
def probe(f): return json.loads(subprocess.run(['ffprobe', '-v', 'error', '-show_streams', '-show_format', '-of', 'json', f], stdout=subprocess.PIPE, text=True).stdout or '{}')
def loud(f, extra=''):   # (what loudnorm measures)
    t = sh('ffmpeg', '-hide_banner', '-i', f, '-vn', '-af', f'loudnorm=I=-16:TP=-1.5:LRA=11{extra}:print_format=json', '-f', 'null', '-').stdout
    return json.loads(t[t.rindex('{'):t.rindex('}') + 1])
if do == 'films':
    bad = 0
    for n in dict.fromkeys(c['film'] for c in plan['cuts']):
        if not os.path.exists(f'{film}/{n}.mp4'): bad |= studio(*(['film', 'title', '--title', '--secs=6'] if n == 'title' else ['shot', n]))
    sys.exit(bad)
if do == 'stills':
    for f in glob.glob(f'{film}/steam/*_*.png'): os.remove(f)   # (only what this makes: <film>_<second>.png)
    by = {}
    for s in plan['stills']: by.setdefault(s['film'], []).append(s['at'])
    sys.exit(max(studio('snap', n, ','.join(map(str, sorted(t)))) for n, t in by.items()))
if do == 'make':
    cuts = plan['cuts']; args = []; g = []; total = 0.0
    for i, c in enumerate(cuts):
        f = f"{film}/{c['film']}.mp4"
        if not os.path.exists(f): sys.exit(f"없는 영상: {c['film']} (trailer.sh films)")
        secs = c['bars'] * beat; long = float(probe(f)['streams'][0]['duration'])
        if c['from'] + secs > long + 0.02: sys.exit(f"{c['film']}: {c['from']}초부터 {secs}초를 쓰려는데 영상은 {long:.1f}초")
        n = round((total + secs) * 60) - round(total * 60); total += secs   # (whole frames, never drifting off the beat)
        args += ['-ss', str(c['from']), '-t', str(secs + 0.1), '-i', f]; join = c.get('join', 'cut')
        v = f'[{i}:v]fps=60,setpts=PTS-STARTPTS,trim=end_frame={n},setsar=1' + (f",fade=t=in:s=0:n={c.get('fade', 15)}:color={join}" if join != 'cut' else '')
        if c.get('zoom'): a, b = c['zoom']; v += f",scale=w='2*trunc(960*({a}+({b}-{a})*n/{n}))':h=-2:eval=frame:flags=lanczos,crop=1920:1080:(iw-1920)/2:(ih-1080)*0.2"
        if c.get('out'): v += f",fade=t=out:s={n - c['out']}:n={c['out']}:color=black"
        g.append(v + f'[v{i}]'); d = n / 60
        g.append(f"[{i}:a]aresample=48000,aformat=channel_layouts=stereo,asetpts=PTS-STARTPTS,apad,atrim=0:{d},volume={c.get('sound', 0.35)},afade=t=in:d=0.02,afade=t=out:st={d - 0.05}:d=0.05[a{i}]")
    m = plan['music']; k = len(cuts); args += ['-ss', str(m['from']), '-t', str(total), '-i', f"{here}/../../music/{m['file']}.ogg"]
    g.append(''.join(f'[v{i}][a{i}]' for i in range(k)) + f'concat=n={k}:v=1:a=1[v][fx]')
    g.append(f"[{k}:a]aresample=48000,aformat=channel_layouts=stereo,asetpts=PTS-STARTPTS,volume={m['volume']},apad,atrim=0:{total},afade=t=out:st={total - m['fade']}:d={m['fade']}[m];[m][fx]amix=inputs=2:normalize=0[a]")
    raw = f'{film}/steam/_raw.mkv'
    r = sh('ffmpeg', '-v', 'error', '-y', *args, '-filter_complex', ';'.join(g), '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-preset', 'slow', '-crf', '15', '-maxrate', '40M', '-bufsize', '60M', '-pix_fmt', 'yuv420p', '-profile:v', 'high', '-g', '60',
           '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', '-c:a', 'pcm_f32le', raw)
    if r.returncode: sys.exit(r.stdout)
    q = loud(raw)   # (measured first, so that the second time only the volume changes and the loud and the quiet stay as they are)
    norm = f":measured_I={q['input_i']}:measured_TP={q['input_tp']}:measured_LRA={q['input_lra']}:measured_thresh={q['input_thresh']}:offset={q['target_offset']}:linear=true"
    r = sh('ffmpeg', '-v', 'error', '-y', '-i', raw, '-c:v', 'copy', '-af', f'loudnorm=I=-16:TP=-1.5:LRA=11{norm},aresample=48000', '-c:a', 'aac', '-b:a', '320k', '-ar', '48000', '-movflags', '+faststart', out)
    os.remove(raw)
    if r.returncode: sys.exit(r.stdout)
    sh('ffmpeg', '-v', 'error', '-y', '-i', out, '-vf', f'fps=30/{total},scale=320:-2,tile=5x6', '-frames:v', '1', f'{film}/steam/trailer.jpg')
    print(f'트레일러 {total:.1f}초, 장면 {k}개: ../film/steam/trailer.mp4'); sys.exit()
bad = 0
def told(name, ok, info):
    global bad; bad |= not ok; print(('ok   ' if ok else 'BAD  ') + name + ': ' + str(info))
p = probe(out); s = {x['codec_type']: x for x in p.get('streams', [])}
if len(s) < 2: sys.exit('BAD  trailer.mp4가 없습니다 (trailer.sh make)')
v, a = s['video'], s['audio']; secs = float(p['format']['duration'])
told('크기', (v['width'], v['height']) == (1920, 1080), f"{v['width']} x {v['height']}")
told('초당 장면 수', v['r_frame_rate'] in ('60/1', '30/1') and v['avg_frame_rate'] == v['r_frame_rate'], v['r_frame_rate'])
told('코덱', (v['codec_name'], a['codec_name'], v['pix_fmt']) == ('h264', 'aac', 'yuv420p'), f"{v['codec_name']} + {a['codec_name']}, {v['pix_fmt']}")
told('비트레이트', int(v['bit_rate']) >= 5_000_000, f"{int(v['bit_rate']) // 1000:,} Kbps")
told('길이', 60 <= secs <= 90, f'{secs:.1f}초')
told('영상과 소리의 길이', abs(float(v['duration']) - float(a['duration'])) < 0.1, f"{v['duration']}, {a['duration']}")
q = loud(out); told('소리 크기', abs(float(q['input_i']) + 16) <= 1 and float(q['input_tp']) <= -1.0, f"{q['input_i']} LUFS, 가장 큰 곳 {q['input_tp']} dBTP")
told('파일 크기', True, f"{os.path.getsize(out) / 1e6:.0f} MB")
want = [f"{x['film']}_{x['at']:.2f}.png" for x in plan['stills']]; there = [n for n in want if os.path.exists(f'{film}/steam/{n}')]
told('스크린샷', len(there) == len(want) >= 5, f'{len(there)}장 (순서표에 {len(want)}장)')
sizes = {(x['width'], x['height']) for n in there for x in probe(f'{film}/steam/{n}')['streams']}
told('스크린샷의 크기', all(w >= 1920 and h >= 1080 and w * 9 == h * 16 for w, h in sizes), sizes)
told('피와 폭력이 없는 것', sum(bool(x.get('clean')) for x in plan['stills']) >= 4, f"{sum(bool(x.get('clean')) for x in plan['stills'])}장 (순서표의 clean; 사람이 보고 적은 것)")
sys.exit(bad)
PY
