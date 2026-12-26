"""총마다 두 손의 자리와 자세. 왼손은 총을 좌우로 뒤집어 오른손으로 풀고 다시 뒤집는다"""
from hold import *
import sys, os
TAG = os.environ.get('TAG', '')
MX = np.array([-1., 1, 1])
# 오른손: (손잡이가 시작하는 곳의 한가운데 y·z, 기운 각, 앞뒤 깊이의 반, 너비의 반, 방아쇠의 앞면 (x, y, z), 가운뎃손가락이 내려간 만큼)
RIGHT = {
 'rifle':   dict(top=(0, -.055, .096), L=23.5, half=(.0145, .027), trig=(-.001, -.0665, .0535), dn=.030),
 'pistol':  dict(top=(0, -.022, .0165), L=11, half=(.0145, .021), trig=(-.001, -.0335, -.0195), dn=.026),
 'shotgun': dict(top=(0, -.045, .111), L=13, half=(.015, .031), trig=(-.001, -.0480, .0725), dn=.032),
 'smg':     dict(top=(0, -.045, .078), L=22, half=(.0135, .021), trig=(-.001, -.0600, .0365), dn=.030),
 'sniper':  dict(top=(0, -.050, .130), L=20, half=(.020, .022), trig=(-.001, -.0780, .0415), dn=.040),
 'gl':      dict(top=(0, -.005, .153), L=19, half=(.0165, .029), trig=(-.001, -.0175, .0870), dn=.032),
 'lmg':     dict(top=(0, -.035, .153), L=10.5, half=(.0145, .028), trig=(-.001, -.0450, .0965), dn=.032),
 'rocket':  dict(top=(0, -.070, -.262), L=8.5, half=(.0150, .026), trig=(-.001, -.0880, -.3060), dn=.030),
}
def right(g, V, F, ph=20., el=(.14, -.24, .20), tilt=16., most=45., **kw):
    q = dict(RIGHT[g]); q.update(kw); top = np.array(q['top'], float); H = Hold(V, F, top + [0, -.05, -.01], .125); R, t = grip(top, None, q['L'], ph, q['half'], q['dn'], tilt=tilt); tr = np.array(q['trig'], float) + [0, 0, -.0005]
    opt = {2: dict(trig=tr, w=(0, 0, 0), ab=(-8, 0, 8), nat=[25, 0, 0, 50, 25], lo=np.array([-14, -14, 0, -4, -4])), 3: dict(ab=(0, 4)), 4: {}, 5: dict(ab=(-6, 0))}
    p = H.solve(R, t, opt=opt, th=dict(w=(0, .5, 1.)), say=g + ' R', wp={'web': .5, 'palm': 1., 'heel': .25}); p['el'] = p['t'] + np.array(el); p['H'] = H; p['most'] = most; return p
def cradle(top, axis_z, bottom, be, tilt=0., roll=0., z=0., dep=None):
    """아래에서 받쳐 듦(뒤집은 총, 오른손): bottom 밑면의 높이, be 손가락이 가리키는 방향, roll 손바닥이 안쪽을 보는 각"""
    b, r, k = np.radians(be), np.radians(roll), np.radians(tilt); zh = np.array([-np.sin(b), 0, -np.cos(b)]); y = np.array([0, 1., 0]); y = rot(np.array([0, 0, 1.]), r) @ y; zh = nz(zh - y * (zh @ y)); y = rot(nz(np.cross(y, zh)), k) @ y; zh = nz(zh - y * (zh @ y)); x = np.cross(y, zh); return np.stack([x, y, zh], 1)
LEFT = {'rifle': ('c', (0, -.0315, -.195)), 'shotgun': ('c', (0, -.049, -.300)), 'sniper': ('c', (0, -.0395, -.235)), 'lmg': ('c', (0, -.0165, -.150)),
 'smg': ('g', dict(top=(0, -.045, -.032), L=-20, half=(.011, .0145), dn=.045)), 'gl': ('g', dict(top=(0, -.012, -.227), L=0, half=(.015, .012), dn=.030)), 'rocket': ('g', dict(top=(0, -.095, -.4755), L=0, half=(.016, .025), dn=.034))}
class Two(Hold):
    """총과 먼저 쥔 손을 함께: 거리는 둘 가운데 가까운 쪽"""
    def __init__(s, V, F, Y, c, r=.125): Hold.__init__(s, V, F, c, r); s.b = Hold(Y, F1[:, ::-1], c, r)
    def d(s, P): return np.minimum(Hold.d(s, P), s.b.d(P))
def pistol_left(V, F, Y, ph=-24., cant=30., half=(.0245, .034), top=(0, -.030, .012), dn=.030, el=(.19, -.24, .17), out=0., tip=(.021, -.020, -.030), **kw):
    """권총을 두 손으로: 왼손(뒤집은 총, 오른손)이 오른손의 손가락을 감싸고 엄지는 총구 쪽으로"""
    V = V * MX; F = F[:, ::-1]; Y = Y * MX; c = np.array(top, float) + [0, -.045, -.012]; H = Two(V, F, Y, c); R, t = grip(top, None, 11., ph, half, dn, tilt=11. - cant); t = t + R[:, 1] * -out
    p = H.solve(R, t, opt={2: dict(ab=(0, 5), nat=[52, 0, 0, 52, 26]), 3: dict(nat=[52, 0, 0, 52, 26]), 4: dict(nat=[52, 0, 0, 52, 26]), 5: dict(ab=(-6, 0), nat=[52, 0, 0, 52, 26])}, th=dict(w=(0, .1, .4), nat=[-8, 14, 0, 4, 4], trig=np.array(tip)), say='pistol L', wp={'web': .1, 'palm': .8, 'heel': .5}, **kw); p['el'] = p['t'] + np.array(el); p['H'] = H; p['mirror'] = True; p['most'] = 62.; return p
def left(g, V, F, be=38., roll=0., ph=48., el=(.15, -.17, .30), up=0., **kw):
    V = V * MX; F = F[:, ::-1]; k, q = LEFT[g]
    if k == 'c':
        c = np.array(q, float); H = Hold(V, F, c, .125); R = cradle(None, None, None, be, roll=roll); h = np.array([-.004, XU[PAD['palm']][:, 1].mean() - .004 - up, .096]); t = c - R @ h
        opt = {f: dict(ab=(-4, 0, 4), nat=[38, 0, 0, 48, 28]) for f in (2, 3, 4, 5)}; p = H.solve(R, t, opt=opt, th=dict(w=(0, .5, 1.), nat=[0, 30, 0, 10, 10]), say=g + ' L', wp={'web': .3, 'palm': 1., 'heel': .5})
    else:
        q = dict(q); q.update(kw); top = np.array(q['top'], float); H = Hold(V, F, top + [0, -.05, 0], .125); R, t = grip(top, None, q['L'], ph, q['half'], q['dn'])
        p = H.solve(R, t, opt={2: dict(ab=(0, 5)), 3: {}, 4: {}, 5: dict(ab=(-6, 0))}, th=dict(w=(0, .5, 1.), nat=[10, 24, 0, 18, 14]), say=g + ' L', wp={'web': .5, 'palm': 1., 'heel': .25})
    p['el'] = p['t'] + np.array(el); p['H'] = H; p['mirror'] = True; return p
def mesh(p):
    Y, want = body(p, p['el'], p.get('most', 38.)); return (Y * MX if p.get('mirror') else Y), want
if __name__ == '__main__':
    import cv2; g = sys.argv[1]; side = sys.argv[2] if len(sys.argv) > 2 else 'RL'; V, F = ray.gun(g); hs = []; at = []
    kw = eval('dict(%s)' % sys.argv[3]) if len(sys.argv) > 3 else {}
    for s in side:
        if g == 'pistol' and s == 'L': p = pistol_left(V, F, mesh(pickle.load(open('w/pose_pistol_R.pkl', 'rb')))[0], **kw.get(s, {}))
        else: p = (right if s == 'R' else left)(g, V, F, **kw.get(s, {}))
        Y, w = mesh(p); print(g, s, '손목 %.0f' % w); hs.append((Y, (.8, .55, .42))); at.append(np.array(json.load(open('w/%s.json' % g))['hands'][0 if s == 'R' else 2][:3])); H = p.pop('H'); pickle.dump(p, open('w/pose_%s_%s.pkl' % (g + TAG, s), 'wb'))
    im = [pic(V, F, hs if False else [h], c, 'w/tmp_%s_%s.png' % (g, side), W=360, es=((-1, .25, .35), (1, .2, .2), (-.45, .8, 1), (-.5, -.2, -1)) if s == 'R' else ((-1, .25, .35), (1, .1, .1), (-.45, .8, 1), (-.3, -1, .25))) for h, c, s in zip(hs, at, side)]; cv2.imwrite('w/pose_%s%s.png' % (g, '' if side == 'RL' else '_' + side), np.vstack([i[:, :, :] if i.shape[0] < 5000 else i for i in im]))
