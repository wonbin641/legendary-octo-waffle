import human as H, ras as R, numpy as np, cv2
from place import O, W
F=H.read()[2][H.group('body')]; m='macrodetails/'
sh={m+'caucasian-male-young':.5,m+'caucasian-male-old':.5,m+'universal-male-young-maxmuscle-averageweight':.7,m+'universal-male-young-maxmuscle-minweight':.3,'stomach/stomach-tone-incr':1,'torso/torso-muscle-pectoral-incr':1,'torso/torso-muscle-dorsi-incr':1,'torso/torso-vshape-incr':.6,**{'armslegs/%s-%s'%(s,n):1 for s in 'lr' for n in ('upperarm-muscle-incr','lowerarm-muscle-incr','upperleg-muscle-incr','lowerleg-muscle-incr','upperarm-shoulder-muscle-incr')}}
V=H.shape(sh)*.1; lo=V[np.unique(F)][:,1].min(); V=V-[0,lo,0]; np.save(W+'pick_V.npy',V)
def grid(im,s,x0,y0,step):
    h,w=im.shape[:2]
    for k in range(0,w,step): cv2.line(im,(k,0),(k,h),(90,90,60) if k%(step*5) else (0,200,255),1); cv2.putText(im,str(k),(k+2,10),0,.35,(0,255,255),1)
    for k in range(0,h,step): cv2.line(im,(0,k),(w,k),(90,90,60) if k%(step*5) else (0,200,255),1); cv2.putText(im,str(k),(2,k-2),0,.35,(0,255,255),1)
    return im
views={'face':((0,1.60,3),(0,1.60,.05),(1000,1000),3*4000/1.0),'facer':((-3,1.60,.05),(0,1.60,.05),(1000,1000),12000),'front':((0,1.15,8),(0,1.15,0),(1000,1400),8*1350),'back':((0,1.15,-8),(0,1.15,0),(1000,1400),8*1350)}
import json; cams={}
for n,(e,a,(w,h),f) in views.items():
    c=R.Cam(e,a,f,w/2,h/2); im,mk,tid,bc=R.shade(V,F,c,w,h,amb=.35); cv2.imwrite(O+'pick_%s.jpg'%n,grid(im,1,0,0,50),[1,90]); np.savez_compressed(W+'pick_%s.npz'%n,tid=tid,bc=bc)
