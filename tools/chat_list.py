#!/usr/bin/env python3
"""The owner's messages in a Claude Code session, numbered 1, 2, 3... as Markdown (CLAUDE.md, 말투와 진행 방식: an answer's first
line carries the number of the message it answers, and this list is where those numbers come from). Since 1.78.1 (the owner's
word) each session about this game has a letter, A, B, C... in the order they began (the table is in CLAUDE.md), and a message's
number carries it: B-61 is the 61st message of session B. Since the 23rd of December (the owner's word) those are the main
sessions; one that helps beside main session C is C-ㄱ, C-ㄴ... (C-ㄱ-7), and one that looks after them all is ㄱ, ㄴ... (ㄱ-7).
--label gives the sign.

This file holds no chat. It reads a session's transcript (the newest one under ~/.claude/projects unless one is named) and writes
the list where it is told. The list has the owner's own words in it, so it goes to the private repository (fps-), never into this
public one, and is not printed in a public place either.

  python3 tools/chat_list.py --label B -o LIST.md        the newest transcript on this machine, its numbers B-1, B-2, ...
  python3 tools/chat_list.py SESSION.jsonl -o LIST.md    a given one (no label: 1번, 2번, ... as before 1.78.1)
  python3 tools/chat_list.py --label B --count           only the last message's number (B-61)

What is counted: what the owner typed or pasted (with its pictures, uploads and the messages sent while Claude was working).
What is not: Claude's answers, tool results, system notices, task notifications, slash commands (/model, /autocompact) and the
"interrupted" marks (a message sent after one says so); nor a message the owner took back in the app and what followed it (a
rewind, after 1.100.0): the message sent in its place takes its number, as in the chat they see. An app's own button texts (go on after the usage limit, try again) are
counted, as they come in as messages, and marked. A long pasted guide about the signing keys or other secrets is cut to its first
line. The releases after a message are this repository's "Release x.y.z: web..." and "...: Android..." commits made before the
next message.
"""
import argparse, datetime as dt, glob, json, os, re, subprocess, sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
SR = re.compile(r'<system-reminder>.*?</system-reminder>', re.S)
UP = re.compile(r'@"/root/\.claude/uploads/[^/"]+/(?:[0-9a-f]{8}-)?([^"]+)"')
VIDEO = ('.mp4', '.mov', '.webm', '.mkv', '.avi')
APP_CONT = '작업 중에 사용량 제한에 도달했지만'   # the app's "go on" after a usage limit
APP_RETRY = '다시 시도해 주세요.'               # the app's "try again"
CARD = '이 작업을 여기에서 진행해 주세요:'        # a suggested task card's "run it here"
SECRET = re.compile(r'서명 키|keystore|\.jks|비밀번호|password|pepper|비밀값', re.I)
SECRET_LONG = 600   # (a long paste that talks about them: its first line only; a short message stays whole)
WD = '월화수목금토일'


def newest_transcript() -> str:
	files = glob.glob(os.path.expanduser('~/.claude/projects/*/*.jsonl'))
	if not files: sys.exit('no session transcript under ~/.claude/projects')
	return max(files, key=os.path.getmtime)


def _clean(t: str) -> str:
	t = SR.sub('', t)
	return UP.sub(lambda m: '[%s: %s]' % ('영상' if m.group(1).lower().endswith(VIDEO) else '파일', m.group(1)), t).strip()


def _text(c) -> tuple:
	if isinstance(c, str): return c, 0
	txt = '\n'.join(b.get('text', '') for b in c if isinstance(b, dict) and b.get('type') == 'text')
	return txt, sum(1 for b in c if isinstance(b, dict) and b.get('type') == 'image')


def events(path: str) -> list:
	"""the transcript's messages from the owner, and the notices and commands between them, in time order"""
	ev = []; at = {}   # (at: how many of them came before each line, by the line's uuid, for a rewind to go back to)
	with open(path, encoding='utf-8') as f:
		for line in f:
			try: d = json.loads(line)
			except ValueError: continue
			t = d.get('type')
			if d.get('uuid'): at[d['uuid']] = len(ev)
			if d.get('rewound') and d.get('cutUuid') in at: del ev[at[d['cutUuid']]:]; continue
			if t == 'user':
				if d.get('isMeta') or d.get('isCompactSummary') or d.get('isSidechain'): continue
				c = (d.get('message') or {}).get('content')
				if c is None: continue
				if not isinstance(c, str) and any(isinstance(b, dict) and b.get('type') == 'tool_result' for b in c): continue
				txt, imgs = _text(c); s = txt.lstrip()
				o = d.get('origin'); kind = o.get('kind') if isinstance(o, dict) else None
				if s.startswith('[Request interrupted by user'): ev.append(dict(k='interrupt', ts=d['timestamp']))
				elif s.startswith('<task-notification>') or kind == 'task-notification': ev.append(dict(k='notif', ts=d['timestamp']))
				elif s.startswith('<command-name>') or s.startswith('<local-command'):   # (a slash command, and what it printed)
					cm = re.match(r'<command-name>(.*?)</command-name>', s, re.S); ev.append(dict(k='cmd', ts=d['timestamp'], name=cm.group(1).strip() if cm else None))
				elif kind not in (None, 'human'): ev.append(dict(k='notif', ts=d['timestamp']))
				else:
					txt = _clean(txt)
					if txt or imgs: ev.append(dict(k='msg', ts=d['timestamp'], text=txt, imgs=imgs, queued=False))
			elif t == 'attachment':   # (a message sent while Claude was working comes in as a queued command)
				a = d.get('attachment') or {}; o = a.get('origin')
				if a.get('type') != 'queued_command' or not (isinstance(o, dict) and o.get('kind') == 'human'): continue
				txt, imgs = _text(a.get('prompt') or '')
				ev.append(dict(k='msg', ts=d.get('timestamp') or a.get('timestamp'), text=_clean(txt), imgs=imgs, queued=True))
	ev.sort(key=lambda e: e['ts'])   # (stable: the same moment keeps the file's order)
	return ev


def releases(since: dt.datetime, tz: dt.timedelta) -> list:
	try:
		log = subprocess.run(['git', '-C', str(REPO), 'log', '--all', '--since=' + since.isoformat(), '--format=%cI %s'],
			capture_output=True, text=True, check=True).stdout
	except (OSError, subprocess.CalledProcessError): return []
	out = set()
	for line in log.splitlines():
		m = re.match(r'(\S+) Release (\d+\.\d+\.\d+): (web|Android)', line)
		if m: out.add((dt.datetime.fromisoformat(m.group(1)).astimezone(dt.timezone(tz)), m.group(2), m.group(3)))
	return sorted(out)


def build(ev: list, tz: dt.timedelta) -> tuple:
	zone = dt.timezone(tz); msgs = []; stop = False; n = {'notif': 0, 'cmd': {}, 'interrupt': 0}
	for e in ev:
		if e['k'] == 'cmd':
			if e.get('name'): n['cmd'][e['name']] = n['cmd'].get(e['name'], 0) + 1
			continue
		if e['k'] != 'msg':
			n[e['k']] += 1; stop = stop or e['k'] == 'interrupt'; continue
		m = dict(e); m['t'] = dt.datetime.fromisoformat(e['ts'].replace('Z', '+00:00')).astimezone(zone); m['after_stop'] = stop; stop = False
		msgs.append(m)
	for i, m in enumerate(msgs, 1):
		m['n'] = i; app = m['text'].startswith(APP_CONT) or m['text'] == APP_RETRY
		m['dup'] = None if app or len(m['text']) <= 20 else next((p['n'] for p in msgs[:i - 1] if p['text'] == m['text'] and p['imgs'] == m['imgs']), None)
		m['ext'] = None   # (an earlier message sent again with lines added at its end)
		if not m['dup']:
			for p in msgs[:i - 1]:
				if len(p['text']) > 40 and m['text'].startswith(p['text']) and len(m['text']) > len(p['text']): m['ext'] = (p['n'], m['text'][len(p['text']):].strip())
	if msgs:
		rel = releases(msgs[0]['t'], tz); keys = [m for m in msgs if not m['dup']]
		for j, m in enumerate(keys):
			end = keys[j + 1]['t'] if j + 1 < len(keys) else dt.datetime.max.replace(tzinfo=zone); got = {}
			for t, v, kind in rel:
				if m['t'] <= t < end: got.setdefault(v, set()).add(kind)
			m['rel'] = [v if 'web' in k else v + ' 안드로이드' for v, k in got.items()]
	for m in msgs: m.setdefault('rel', [])
	return msgs, n


LABEL = ''   # the session's sign (--label): 'B' writes B-61, 'C-ㄱ' C-ㄱ-61, 'ㄱ' ㄱ-61; none writes 61번
SIGN = re.compile(r'[A-Z]{1,2}(-[ㄱㄴㄷㄹㅁㅂㅅㅇㅈㅊㅋㅌㅍㅎ])?|[ㄱㄴㄷㄹㅁㅂㅅㅇㅈㅊㅋㅌㅍㅎ]')   # (main, helper; meta)


def lab(n: int) -> str: return '%s-%d' % (LABEL, n) if LABEL else '%d번' % n


def _anchor(n: int) -> str: return lab(n).lower()   # (a heading's id as GitHub makes it: "### B-61" is #b-61, "### 61번" is #61번)


def _when(t: dt.datetime, day=True) -> str:
	return ('%d/%d (%s) ' % (t.month, t.day, WD[t.weekday()]) if day else '') + t.strftime('%H:%M')


def _tags(m: dict) -> list:
	t = []
	if m['imgs']: t.append('사진 %d장' % m['imgs'])
	if m['after_stop']: t.append('%s의 작업을 멈추고 보냄' % lab(m['n'] - 1))
	if m['queued']: t.append('작업하는 중에 보냄')
	if m['text'].startswith(APP_CONT): t.append('앱 버튼 문구로 보여요(%s의 작업을 이어 가라는 글)' % lab(m['n'] - 1))
	if m['text'] == APP_RETRY: t.append('앱 버튼 문구로 보여요')
	if m['text'].startswith(CARD): t.append('제안 작업 카드에서 "여기서 진행"을 누름')
	return t


def _secret(text: str) -> bool: return len(text) > SECRET_LONG and SECRET.search(text) is not None


def _body(m: dict) -> list:
	if m['dup']: return ['> (%s의 글과 사진이 한 번 더 들어왔어요.)' % lab(m['dup'])]
	if m['ext']:
		n, extra = m['ext']
		return ['> (%s의 글을 그대로 다시 보내면서 끝에 아래 줄을 더했어요.)' % lab(n), '>'] + ['> ' + l.rstrip() + '  ' if l.strip() else '>' for l in extra.splitlines()]
	text = m['text']
	if _secret(text):
		return ['> ' + text.splitlines()[0].rstrip(), '>', '> (이어서 붙여 넣은 글 {:,}자는 줄였어요: 서명 키나 비밀값을 다루는 안내라서요.)'.format(len(text))]
	return ['> ' + l.rstrip() + '  ' if l.strip() else '>' for l in text.splitlines()]


def _excerpt(m: dict) -> str:
	if m['dup']: return '(%s의 글과 같음)' % lab(m['dup'])
	s = m['ext'][1] if m['ext'] else (m['text'].splitlines()[0] if _secret(m['text']) else m['text'])
	s2 = re.sub(r'\[(영상|파일): [^\]]+\]\s*', '', s).replace('\n', ' ').strip() or s.replace('\n', ' ').strip()
	if m['ext']: s2 = '(%s 다시 +) ' % lab(m['ext'][0]) + s2
	s2 = s2.replace('|', '\\|')
	return s2 if len(s2) <= 36 else s2[:36].rstrip() + '…'


def markdown(msgs: list, n: dict) -> str:
	who = '세션 %s' % LABEL if LABEL else '이 세션'
	if not msgs: return '# %s에서 보낸 말\n\n(아직 없어요.)\n' % who
	a, b = msgs[0]['t'], msgs[-1]['t']
	L = ['# %s에서 보낸 말: %s부터 %s까지' % (who, lab(1), lab(len(msgs))), '',
		'- 기간: %d년 %d월 %d일 (%s) %s부터 %d년 %d월 %d일 (%s) %s까지 (UTC%+d).' % (a.year, a.month, a.day, WD[a.weekday()], a.strftime('%H:%M'),
			b.year, b.month, b.day, WD[b.weekday()], b.strftime('%H:%M'), a.utcoffset().total_seconds() // 3600),
		'- 넣은 것: 직접 보낸 질문·요청·대답 %d개를 보낸 순서대로 적었어요. 사진은 "사진 3장"처럼, 올린 영상과 파일은 [영상: 이름], [파일: 이름]으로 적었어요.' % len(msgs),
		'- 뺀 것: 시스템 알림 %d건, 명령 %d번%s, 작업 멈춤 %d번(멈춘 뒤 보낸 말에 따로 적어 두었어요).' % (n['notif'], sum(n['cmd'].values()),
			'(' + ', '.join('%s %d번' % kv for kv in sorted(n['cmd'].items(), key=lambda kv: -kv[1])) + ')' if n['cmd'] else '', n['interrupt']),
		'- 그 뒤 낸 판: 그 말을 보내고 다음 말을 보내기 전까지 내놓은 판이에요. 작업하는 중에 보낸 말이 끼면 앞 요청의 판이 그 줄에 적힐 수 있어요.',
		'- 답의 첫 줄에 있는 번호(예: **%s**)가 이 목록의 번호예요. 번호를 누르면 그 말로 가요(보기 프로그램에 따라 안 될 수도 있어요). 찾기(Ctrl+F)로 "%s"처럼 찾아도 돼요.' % (lab(23), lab(23)),
		'', '## 차례', '', '| 번호 | 보낸 때 | 첫머리 | 그 뒤 낸 판 |', '|---:|---|---|---|']
	for m in msgs: L.append('| [%s](#%s) | %s | %s | %s |' % (lab(m['n']), _anchor(m['n']), _when(m['t']), _excerpt(m), ', '.join(m['rel'])))
	L.append(''); day = None
	for m in msgs:
		d = (m['t'].year, m['t'].month, m['t'].day)
		if d != day: day = d; L += ['## %d월 %d일 (%s)' % (d[1], d[2], WD[m['t'].weekday()]), '']
		meta = [_when(m['t'], day=False)] + _tags(m) + (['그 뒤 낸 판 ' + ', '.join(m['rel'])] if m['rel'] else [])
		L += ['### %s' % lab(m['n']), ' · '.join(meta), ''] + _body(m) + ['']
	return '\n'.join(L).rstrip() + '\n'


def main() -> None:
	ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0], formatter_class=argparse.RawDescriptionHelpFormatter)
	ap.add_argument('transcript', nargs='?', help='a session transcript (.jsonl); the newest under ~/.claude/projects if left out')
	ap.add_argument('-o', '--out', help='write the list here (it has the owner\'s words: a private place)')
	ap.add_argument('--tz', type=float, default=9.0, help='hours from UTC for the times (9: Korea)')
	ap.add_argument('--count', action='store_true', help='print only the last message\'s number (B-61 with --label B, else 61)')
	ap.add_argument('--label', default='', help='the session\'s sign (CLAUDE.md\'s table), B, C-ㄱ or ㄱ: its numbers B-1, B-2, ...')
	o = ap.parse_args()
	global LABEL
	LABEL = o.label.strip().upper()
	if LABEL and not SIGN.fullmatch(LABEL): sys.exit('--label is a session\'s sign: A to Z (then AA...), C-ㄱ beside a main one, or ㄱ')
	msgs, n = build(events(o.transcript or newest_transcript()), dt.timedelta(hours=o.tz))
	if o.count: print(lab(len(msgs)) if LABEL else len(msgs)); return
	md = markdown(msgs, n)
	if o.out: Path(o.out).write_text(md, encoding='utf-8'); print('%d messages -> %s' % (len(msgs), o.out))
	else: sys.stdout.write(md)


if __name__ == '__main__':
	main()
