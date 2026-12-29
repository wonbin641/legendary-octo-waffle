"""Her cut out of each of the owner's pictures (BiRefNet lite as onnx, MIT; run here): once as a whole, then nearer at head, hands and feet. Run by the finders' own Python. -> w/matte_?.png"""
import os, sys, numpy as np, cv2, pickle, time, onnxruntime as ort
Y = os.environ['WIFE_WORK'] + '/'; D = pickle.load(open(Y + 'w/mp.pkl', 'rb'))
N = {'a': 'a_34l.jpg', 'b': 'b_backlow.jpg', 'c': 'c_top.jpg', 'd': 'd_high.png', 'e': 'e_low.png', 'f': 'f_side.png', 'g': 'g_front.png', 'h': 'h_back.png'}
o = ort.SessionOptions(); o.intra_op_num_threads = 4; o.enable_cpu_mem_arena = False; o.enable_mem_pattern = False; s = ort.InferenceSession(Y + 'models/birelite/model.onnx', o, providers=['CPUExecutionProvider']); inp = s.get_inputs()[0].name
def run(a):
    h, w = a.shape[:2]; k = max(h, w); b = np.zeros((k, k, 3), np.uint8); b[:] = np.median(a.reshape(-1, 3), 0); b[:h, :w] = a
    x = cv2.resize(b, (1024, 1024), interpolation=cv2.INTER_AREA if k > 1024 else cv2.INTER_CUBIC)[..., ::-1] / 255.; x = ((x - [.485, .456, .406]) / [.229, .224, .225]).transpose(2, 0, 1)[None].astype(np.float32); y = s.run(None, {inp: x})[-1].squeeze(); y = 1 / (1 + np.exp(-y)) if y.min() < -.01 or y.max() > 1.01 else y
    return cv2.resize(y.astype(np.float32), (k, k), interpolation=cv2.INTER_CUBIC)[:h, :w].clip(0, 1)
for k in (sys.argv[1] if len(sys.argv) > 1 else 'abcdefgh'):
    t = time.time(); a = cv2.imread(Y + 'ref/' + N[k]); p = D[k]['pose']; m = run(a)
    # nearer looks at the head, the hands' height and the feet: finer edges there
    ys, xs = np.where(m > .5); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max(); H = y1 - y0
    for ya, yb in ((y0 - 40, y0 + .36 * H), (y0 + .28 * H, y0 + .64 * H), (y0 + .56 * H, y1 + 50)):
        ya, yb = int(max(ya, 0)), int(min(yb, a.shape[0])); c = (x0 + x1) // 2; r = max((yb - ya) // 2, (x1 - x0) // 2 + 60); xa, xb = max(c - r, 0), min(c + r, a.shape[1]); q = run(a[ya:yb, xa:xb]); f = np.zeros_like(m); g = np.clip(np.minimum(np.arange(yb - ya), np.arange(yb - ya)[::-1]) / 60, 0, 1)
        if ya < y0: g[:80] = 1
        if yb > y1: g[-80:] = 1
        w = g[:, None]; m[ya:yb, xa:xb] = m[ya:yb, xa:xb] * (1 - w) + q * w
    cv2.imwrite(Y + 'w/matte_%s.png' % k, (m * 255).round().astype(np.uint8)); print(k, (x0, y0, x1, y1), round(time.time() - t, 1), flush=True)
