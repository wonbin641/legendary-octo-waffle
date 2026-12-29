#!/usr/bin/env python3
"""The account server as it runs on Cloudflare, asked from outside: makes one throwaway account, saves, reads back, is
refused a stale save, sets a new password with the recovery code, checks which pages may ask from a browser, hands money and
coins to a second throwaway account, and deletes both again (nothing is left behind). Standard library only.
Run: python3 test/live.py https://accounts.yarr07.workers.dev [https://the-web-game's-origin]"""
import hashlib, json, os, secrets, sys, urllib.error, urllib.request
sys.dont_write_bytecode = True   # (no __pycache__ left in tools/)
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
from final_tests import Ledger   # the ledger of test runs (godot/tests/ledger.gd): each check told

BASE = sys.argv[1].rstrip('/') if len(sys.argv) > 1 else sys.exit(__doc__)
PAGE = sys.argv[2] if len(sys.argv) > 2 else 'https://wonbin641.github.io'
fails = 0
ledger = Ledger('live')

def check(name, ok, info=''):
    global fails
    print(('ok   ' if ok else 'FAIL ') + name + (' ' + str(info) if info != '' else ''))
    if not ok: fails += 1
    ledger.note(name, ok)

def key_of(i, pw):  # what the game sends for a password
    return hashlib.pbkdf2_hmac('sha256', pw.encode(), ('yarr07:' + i).encode(), 100000, 32).hex()

def call(method, path, body=None, token=None, origin=None):
    q = urllib.request.Request(BASE + path, method=method, data=json.dumps(body).encode() if body is not None else None)
    q.add_header('User-Agent', 'yarr07-live-check')
    if body is not None: q.add_header('Content-Type', 'application/json')
    if token: q.add_header('Authorization', 'Bearer ' + token)
    if origin: q.add_header('Origin', origin)
    try:
        r = urllib.request.urlopen(q, timeout=30); status, text, head = r.status, r.read().decode(), r.headers
    except urllib.error.HTTPError as e:
        status, text, head = e.code, e.read().decode(), e.headers
    try: j = json.loads(text) if text else {}
    except ValueError: j = {}
    return status, j, head

i = 'check_' + secrets.token_hex(4); pw = secrets.token_urlsafe(12); k = key_of(i, pw)
s, j, _ = call('GET', '/')
check('the server answers at its address', s == 200 and j.get('ok') is True and j.get('name') == 'yarr07-accounts', [s, j])
s, j, _ = call('POST', '/register', {'id': i, 'key': k, 'kdf': 1})
tok, code = j.get('token'), j.get('recovery')
check('a new account: a token and a recovery code', s == 201 and bool(tok) and bool(code) and len(code) == 19, s)
try:
    s, j, _ = call('PUT', '/save', {'data': {'v': 4, 'money': 1234, 'cleared': [1]}, 'base': 0}, tok)
    check('its first save is rev 1', s == 200 and j.get('rev') == 1, [s, j])
    s, j, _ = call('POST', '/login', {'id': i.upper(), 'key': k})
    tok2 = j.get('token')
    check('signing in (the id in any case) gives the save back', s == 200 and (j.get('save') or {}).get('rev') == 1 and j['save']['data'].get('money') == 1234, s)
    s, j, _ = call('PUT', '/save', {'data': {'v': 4, 'money': 5000}, 'base': 1}, tok2); r2 = s == 200 and j.get('rev') == 2
    s, j, _ = call('PUT', '/save', {'data': {'v': 4, 'money': 1}, 'base': 1}, tok)
    check('a second device saves (rev 2); the first, not having seen it, is refused with what is there', r2 and s == 409 and (j.get('save') or {}).get('rev') == 2 and j['save']['data'].get('money') == 5000, s)
    s, j, _ = call('POST', '/login', {'id': i, 'key': key_of(i, 'not the password')})
    check('a wrong password is refused', s == 401 and j.get('error') == 'wrong', [s, j])
    s, j, _ = call('GET', '/save'); s2, _, _ = call('GET', '/save', token='A' * 43)
    check('no token, or a made-up one: no save', s == 401 and s2 == 401, [s, s2])
    pw = secrets.token_urlsafe(12); k = key_of(i, pw)
    s, j, _ = call('POST', '/recover', {'id': i, 'recovery': code.lower().replace('-', ' '), 'key': k, 'kdf': 1})
    tok3 = j.get('token'); s2, _, _ = call('GET', '/save', token=tok)
    check('the recovery code sets a new password: a new code, the old sign-ins ended, the save kept', s == 200 and bool(tok3) and j.get('recovery') not in (None, code) and (j.get('save') or {}).get('rev') == 2 and s2 == 401, [s, s2])
    tok = tok3 or tok
    s, j, _ = call('GET', '/shop/orders', token=tok); s2, _, _ = call('GET', '/shop/orders')
    check("1.91.0: the coin history's purchases (GET /shop/orders): a new account has none; with no token none are asked for", s == 200 and j.get('orders') == [] and s2 == 401, [s, j, s2])
    s, j, _ = call('GET', '/save', token=tok); rev = (j.get('save') or {}).get('rev', 0)
    coin = {'d0': 20803, 'use': {'aa': 1}, 't0': 1797382807, 'log': [[1797382900000, 9, 'fe']]}
    s1, _, _ = call('PUT', '/save', {'data': {'v': 4, 'money': 5000, 'coin': coin}, 'base': rev}, tok)
    s2, _, _ = call('PUT', '/save', {'data': {'v': 4, 'money': 5000, 'coin': {'d0': 20803, 'use': {'aa': 1}}}, 'base': rev + 1}, tok)   # (a game before 1.91.0: no log, no t0)
    s3, j3, _ = call('GET', '/save', token=tok); kept = ((j3.get('save') or {}).get('data') or {}).get('coin') or {}
    check("1.91.0: a save from a game before 1.91.0 (no coin history in it) keeps the account's: when and where each coin was used (log), when the coins began (t0)",
          s1 == 200 and s2 == 200 and s3 == 200 and kept.get('log') == coin['log'] and kept.get('t0') == coin['t0'], [s1, s2, kept])
    # (the owner's C-38: the game's money and gifts. The shop is shut till the owner's keys are in: nothing is ordered here)
    s, j, _ = call('GET', '/shop'); cash = [(p.get('w'), p.get('krw'), p.get('usd')) for p in (j.get('cash') or [])] if isinstance(j, dict) else []
    s2, j2, _ = call('GET', '/shop/orders?v=2', token=tok); s4, j4, _ = call('GET', '/save', token=tok); rev = (j4.get('save') or {}).get('rev', 0)
    his = {'d0': 20803, 'use': {'aa': 1}, 'cspent': {'aa': 1000}, 'got': {'aa': 2}, 'gspent': {'aa': 1}, 'gifts': [[1798455000000, 'c+', 2, 'x']], 'cash': {'y7' + '0' * 24: 5000000}}
    s5, _, _ = call('PUT', '/save', {'data': {'v': 4, 'money': 5000, 'coin': his}, 'base': rev}, tok)
    s6, _, _ = call('PUT', '/save', {'data': {'v': 4, 'money': 5000, 'coin': {'d0': 20803, 'use': {'aa': 1}}}, 'base': rev + 1}, tok)   # (a game before 1.118.0)
    _, j7, _ = call('GET', '/save', token=tok); kept = ((j7.get('save') or {}).get('data') or {}).get('coin') or {}
    check("1.118.0: the shop's packs of the game's money, a hundred for each won; a new account has no order, gifts asked for too; what a game before 1.118.0 leaves out of a save is kept (what is used of what was bought or came from friends), and money no order paid for is not, nor coins of friends' that no hand-over brought (1.120.0)",
          s == 200 and cash == [(50000, 500, '0.33'), (150000, 1500, '1.00'), (500000, 5000, '3.33'), (1500000, 15000, '10.00'), (5000000, 50000, '33.33')] and s2 == 200 and j2.get('orders') == [] and s5 == 200 and s6 == 200
          and all(kept.get(q) == his[q] for q in ('cspent', 'gspent', 'gifts')) and 'cash' not in kept and 'got' not in kept, [s, cash, s2, j2, s5, s6, kept])
    # (the owner's C-41: what changes hands goes from account to account, here)
    b = 'check_' + secrets.token_hex(4); bk = key_of(b, pw); s, j, _ = call('POST', '/register', {'id': b, 'key': bk, 'kdf': 1}); btok = j.get('token')
    try:
        s1, may, _ = call('GET', '/give?to=' + b, token=tok); g = 'y791fe' + secrets.token_hex(10); ask = {'id': g, 'to': b, 'won': 30000, 'free': 2, 'used': {'free': 1}, 'd0': 20803}
        s2, j2, _ = call('POST', '/give', ask, tok); s3, j3, _ = call('POST', '/give', ask, tok); s4, j4, _ = call('GET', '/give/' + g, token=btok); s5, j5, _ = call('GET', '/save', token=btok)
        s6, j6, _ = call('POST', '/give', {'id': 'y791fe' + secrets.token_hex(10), 'to': b, 'won': 970001, 'used': {}, 'd0': 20803}, tok); s7, j7, _ = call('POST', '/give', {'id': 'y791fe' + secrets.token_hex(10), 'to': b, 'got': 1, 'used': {}, 'd0': 20803}, tok)
        s8, j8, _ = call('GET', '/gives', token=btok); s9, _, _ = call('GET', '/give/' + g)
        check("1.120.0: money and coins handed from one account to another: asked how much may go (a million won and five coins a day), done once however often it is asked for, known to both by its number, in the other's own record, and in his list; past the day's limit, or of coins a friend never gave, nothing goes",
              s1 == 200 and may.get('give') == {'won': 1000000, 'coin': 5} and may.get('take') == {'won': 3000000, 'coin': 15} and s2 == 200 and s3 == 200 and j2.get('at') == j3.get('at') and (j2.get('give') or {}) == {'won': 970000, 'coin': 3}
              and s4 == 200 and (j4.get('coin') or {}).get('wgot') == {'ace': 30000} and (j4.get('coin') or {}).get('got') == {'ace': 2} and s5 == 200 and s6 == 409 and j6.get('error') == 'day' and s7 == 409 and j7.get('error') == 'short'
              and s8 == 200 and [(q.get('way'), q.get('who'), q.get('won'), q.get('coin')) for q in j8.get('gives', [])] == [('from', i, 30000, 2)] and s9 == 401, [s1, may, s2, j2, s3, s4, j4, s5, s6, j6, s7, j7, s8, j8, s9])
    finally:
        s, j, _ = call('POST', '/delete', {'key': bk}, btok); check('the second throwaway account is deleted again', s == 200 and j.get('ok') is True, [s, j])
    s, j, h = call('OPTIONS', '/login', origin=PAGE); pre = s == 204 and h.get('access-control-allow-origin') == PAGE
    s, j, h = call('POST', '/login', {'id': i, 'key': k}, origin=PAGE); ok_page = s == 200 and h.get('access-control-allow-origin') == PAGE
    tok = j.get('token') or tok
    s, j, h = call('POST', '/login', {'id': i, 'key': k}, origin='https://example.org')
    check("the web game's page may ask from a browser, another site's page gets nothing", pre and ok_page and s == 403 and not h.get('access-control-allow-origin'), [pre, ok_page, s])
finally:
    s, j, _ = call('POST', '/delete', {'key': k}, tok)
    s2, _, _ = call('POST', '/login', {'id': i, 'key': k})
    check('the throwaway account is deleted again, with its save and sign-ins', s == 200 and j.get('ok') is True and s2 == 401, [s, s2])
ledger.save()
print('ALL OK' if fails == 0 else '%d FAILED' % fails)
sys.exit(1 if fails else 0)
