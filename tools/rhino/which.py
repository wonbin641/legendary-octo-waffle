"""어느 사진이 어디를 칠했는지: 사진마다 색을 달리해 모델에 입혀 본다"""
import numpy as np, cv2, sys; from head import O; from show import Model; from zoom import VS
T=np.load(O+'../w/texel_2048.npz'); D=np.load(O+'../w/sampled.npz'); m=T['m']; K=dict(side=(60,60,230),front=(60,220,60),back=(230,120,40),top=(40,220,230),bottom=(220,60,220))
w=np.stack([D[k+'_w'] for k in K],1)**4; w/=np.maximum(w.sum(1,keepdims=True),1e-12); c=w@np.array(list(K.values()),float); im=np.zeros((2048,2048,3),np.uint8); im[m]=c.clip(0,255); M=Model(im); a=[]
for k in sys.argv[1].split(','): a.append(M.draw(*VS[k],w=560,h=520,amb=.9,sun=(.2,.5,.9)))
b=cv2.imread(O+'../w/col0.png'); M=Model(b)
for k in sys.argv[1].split(','): a.append(M.draw(*VS[k],w=560,h=520))
n=len(a)//2; cv2.imwrite(O+'which.jpg',np.vstack([np.hstack(a[:n]),np.hstack(a[n:])]),[1,88])
