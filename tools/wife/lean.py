"""How the surface leans in the pictures of her face, her neck and shoulders, read off by a network that was taught to (Marigold, trained
   end to end in one step: GonzaloMG/marigold-e2e-ft-normals, Apache-2.0; run here, nothing is sent anywhere). -> w/nrm/<piece>.npz"""
import torch, numpy as np, cv2, sys, os, time
from place import *
import bigger as G
D = os.environ['WIFE_E2E'] + '/'; OUT = W + 'nrm/'; os.makedirs(OUT, exist_ok=True); SIZE = 832
PIECES = {**{'face_' + k: (k, *b) for k, b in G.BOX.items()}, 'neck_g': ('g', 500, 360, 1000, 720), 'neck_a': ('a', 510, 360, 960, 720), 'neck_h': ('h', 480, 330, 1020, 740), 'neck_f': ('f', 600, 330, 900, 720), 'near_g': ('g', 612, 170, 862, 430), 'near_a': ('a', 610, 180, 830, 430)}
def size(w, h, S=SIZE): k = S / max(w, h); f = lambda a: max(int(round(a * k / 64)) * 64, 256); return f(w), f(h)
def main(names):
    torch.set_num_threads(int(os.environ.get('NT', '3'))); torch.set_grad_enabled(False)
    from diffusers import UNet2DConditionModel, AutoencoderKL
    t = time.time(); vae = AutoencoderKL.from_pretrained(D + 'vae', use_safetensors=True).eval(); un = UNet2DConditionModel.from_pretrained(D + 'unet', use_safetensors=True).eval()
    if not os.path.exists(OUT + 'empty.npy'):
        from transformers import CLIPTextModel, CLIPTokenizer
        tk = CLIPTokenizer.from_pretrained(D + 'tokenizer'); te = CLIPTextModel.from_pretrained(D + 'text_encoder', use_safetensors=True).eval(); np.save(OUT + 'empty.npy', te(tk('', padding='do_not_pad', max_length=77, truncation=True, return_tensors='pt').input_ids)[0].numpy()); del te
    e = torch.from_numpy(np.load(OUT + 'empty.npy')); b = torch.linspace(.00085 ** .5, .012 ** .5, 1000, dtype=torch.float64) ** 2; ab = float(torch.cumprod(1 - b, 0)[999]); K = float(vae.config.scaling_factor); print('loaded %.0f s' % (time.time() - t), flush=True)
    for n in names:
        t = time.time(); v, x0, y0, x1, y1 = PIECES[n]; big = G.BOX.get(v)
        if big and x0 >= big[0] and y0 >= big[1] and x1 <= big[2] and y1 <= big[3]: im = cv2.imread(W + 'big_%s.png' % v)[(y0 - big[1]) * 4:(y1 - big[1]) * 4, (x0 - big[0]) * 4:(x1 - big[0]) * 4]
        else: im = pic(v)[y0:y1, x0:x1]
        w, h = size(x1 - x0, y1 - y0); o = 0; im = cv2.resize(cv2.cvtColor(im, cv2.COLOR_BGR2RGB), (w, h), interpolation=cv2.INTER_AREA if im.shape[1] > w else cv2.INTER_CUBIC)
        for flip in (0, 1):
            a = im[:, ::-1].copy() if flip else im; x = torch.from_numpy(a).float().permute(2, 0, 1)[None] / 127.5 - 1; z = vae.encode(x).latent_dist.mode() * K; q = un(torch.cat([z, torch.zeros_like(z)], 1), torch.tensor(999), encoder_hidden_states=e).sample.float(); r = vae.decode(-(1 - ab) ** .5 * q / K).sample[0].permute(1, 2, 0).numpy(); r = r / np.maximum(np.linalg.norm(r, axis=2, keepdims=True), 1e-6); o = o + (r[:, ::-1] * [-1, 1, 1] if flip else r)
        o = o / np.maximum(np.linalg.norm(o, axis=2, keepdims=True), 1e-6); np.savez_compressed(OUT + n + '.npz', v=v, at=np.array([x0, y0, x1, y1]), n=o.astype(np.float16)); cv2.imwrite(OUT + n + '.jpg', ((o[:, :, ::-1] * .5 + .5) * 255).clip(0, 255).astype(np.uint8)); print(n, (w, h), '%.0f s' % (time.time() - t), flush=True)
if __name__ == '__main__': main(sys.argv[1:] or list(PIECES))
