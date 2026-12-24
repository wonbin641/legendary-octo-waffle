"""How the surface leans in each of the owner's pictures, read off by a network that was taught to (Marigold, trained end to end
   in one step: GonzaloMG/marigold-e2e-ft-normals, Apache-2.0; run here, nothing is sent anywhere), piece by piece at a
   large size. -> w/nrm/<piece>.npz: the piece's place in the picture and its normals"""
import torch, numpy as np, cv2, sys, os, time
from place import W, REF, O
D = os.environ['GIANT_E2E'] + '/'; OUT = W + 'nrm/'; os.makedirs(OUT, exist_ok=True)
#        picture, x0, y0, x1, y1
PIECES = {'1head': (1, 620, 60, 880, 340), '1torso': (1, 540, 290, 960, 610), '1armR': (1, 270, 280, 620, 700), '1armL': (1, 880, 280, 1230, 700), '1handR': (1, 230, 640, 480, 1010), '1handL': (1, 1020, 640, 1270, 1010), '1briefs': (1, 420, 520, 1080, 900), '1thighR': (1, 420, 640, 740, 1130), '1thighL': (1, 760, 640, 1080, 1130),
          '1shinR': (1, 370, 980, 690, 1500), '1shinL': (1, 810, 980, 1130, 1500), '1footR': (1, 100, 1350, 560, 1930), '1footL': (1, 940, 1350, 1400, 1930), '1all': (1, 90, 60, 1410, 1960),
          '2head': (2, 560, 90, 940, 660), '2face': (2, 590, 370, 910, 650), '2chest': (2, 430, 580, 1070, 1090), '2shR': (2, 190, 380, 640, 900), '2shL': (2, 860, 380, 1310, 900), '2belly': (2, 480, 940, 1020, 1400), '2armR': (2, 90, 820, 420, 1280), '2armL': (2, 1080, 820, 1410, 1280), '2handR': (2, 80, 1200, 320, 1540), '2handL': (2, 1180, 1200, 1420, 1540),
          '2thigh': (2, 440, 1240, 1060, 1640), '2feet': (2, 430, 1560, 1070, 1960), '2all': (2, 60, 80, 1440, 1960),
          '3head': (3, 560, 70, 940, 420), '3back': (3, 460, 330, 1040, 880), '3loin': (3, 500, 760, 1000, 1130), '3armR': (3, 880, 420, 1190, 860), '3armL': (3, 310, 420, 620, 860), '3handR': (3, 1000, 800, 1200, 1310), '3handL': (3, 300, 800, 500, 1310), '3thigh': (3, 500, 980, 1000, 1460), '3calf': (3, 490, 1360, 1010, 1940), '3all': (3, 280, 60, 1220, 1960),
          '4head': (4, 640, 70, 900, 350), '4neck': (4, 520, 260, 900, 640), '4torso': (4, 620, 400, 920, 880), '4arm': (4, 500, 420, 760, 900), '4hand': (4, 540, 860, 800, 1270), '4hip': (4, 560, 780, 960, 1230), '4knee': (4, 560, 1150, 940, 1620), '4foot': (4, 540, 1560, 980, 1960), '4all': (4, 480, 60, 1000, 1960)}
SIZE = 832
def size(w, h, S=SIZE):   # (the longer side S, both in steps of 64, the shape nearly kept)
    k = S / max(w, h); f = lambda a: max(int(round(a * k / 64)) * 64, 256); return f(w), f(h)
def main(names):
    torch.set_num_threads(int(os.environ.get('NT', '4'))); torch.set_grad_enabled(False)
    from diffusers import UNet2DConditionModel, AutoencoderKL
    t = time.time(); vae = AutoencoderKL.from_pretrained(D + 'vae', use_safetensors=True).eval(); un = UNet2DConditionModel.from_pretrained(D + 'unet', use_safetensors=True).eval()
    dt = torch.bfloat16 if os.environ.get('BF16') else torch.float32; un = un.to(dt)
    if not os.path.exists(W + 'nrm/empty.npy'):
        from transformers import CLIPTextModel, CLIPTokenizer
        tk = CLIPTokenizer.from_pretrained(D + 'tokenizer'); te = CLIPTextModel.from_pretrained(D + 'text_encoder', use_safetensors=True).eval(); np.save(W + 'nrm/empty.npy', te(tk('', padding='do_not_pad', max_length=77, truncation=True, return_tensors='pt').input_ids)[0].numpy()); del te
    e = torch.from_numpy(np.load(W + 'nrm/empty.npy')).to(dt); print('loaded %.0f s' % (time.time() - t), flush=True)
    b = torch.linspace(.00085 ** .5, .012 ** .5, 1000, dtype=torch.float64) ** 2; ab = float(torch.cumprod(1 - b, 0)[999]); K = float(vae.config.scaling_factor)
    for n in names:
        t = time.time(); v, x0, y0, x1, y1 = PIECES[n]; im = cv2.cvtColor(cv2.imread(REF + '%d.jpg' % v), cv2.COLOR_BGR2RGB)[y0:y1, x0:x1]; w, h = size(x1 - x0, y1 - y0); o = 0
        for flip in ((0, 1) if os.environ.get('FLIP') else (0,)):
            a = cv2.resize(im, (w, h), interpolation=cv2.INTER_CUBIC); a = a[:, ::-1].copy() if flip else a; x = torch.from_numpy(a).float().permute(2, 0, 1)[None] / 127.5 - 1
            z = vae.encode(x).latent_dist.mode() * K; q = un(torch.cat([z, torch.zeros_like(z)], 1).to(dt), torch.tensor(999), encoder_hidden_states=e).sample.float()
            p = -(1 - ab) ** .5 * q / 1.0 if True else q; r = vae.decode(p / K).sample[0].permute(1, 2, 0).numpy(); r = r / np.maximum(np.linalg.norm(r, axis=2, keepdims=True), 1e-6)
            if flip: r = r[:, ::-1] * [-1, 1, 1]
            o = o + r
        o = o / np.maximum(np.linalg.norm(o, axis=2, keepdims=True), 1e-6); np.savez_compressed(OUT + n + '.npz', at=np.array([v, x0, y0, x1, y1]), n=o.astype(np.float16)); cv2.imwrite(OUT + n + '.jpg', ((o[:, :, ::-1] * .5 + .5) * 255).clip(0, 255).astype(np.uint8)); print(n, (w, h), '%.0f s' % (time.time() - t), flush=True)
if __name__ == '__main__': main(sys.argv[1:] or list(PIECES))
