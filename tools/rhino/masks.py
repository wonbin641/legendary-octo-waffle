"""사진마다 동물만 오려낸 가림판(out/mask_*.png): 흰 바닥과 옅은 그림자를 밝기와 채도로 나눈다."""
import numpy as np, cv2, os
from place import O, U
V={'side':'side.png','front':'front.png','back':'back.png','top':'top.png','bottom':'underside.png'}
for k,f in V.items():
    im=cv2.imread(U+f); h,w=im.shape[:2]
    # 배경: 흰 바닥과 옅은 그림자. 채도와 밝기로 나눔
    lab=cv2.cvtColor(im,cv2.COLOR_BGR2LAB).astype(np.float32); L=lab[...,0]; a=lab[...,1]-128; b=lab[...,2]-128
    c=np.hypot(a,b)
    print(k,(w,h),'corner',im[5,5],im[5,w-5],im[h-5,5],im[h-5,w-5], 'bg chroma', c[:40].mean())
    m=((L<205)|((c>5)&(L<235))).astype(np.uint8)
    m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
    n,lb,st,_=cv2.connectedComponentsWithStats(m,connectivity=8); i=1+np.argmax(st[1:,4]); m=(lb==i).astype(np.uint8)
    # 안쪽 구멍 메우기(작은 것만)
    inv=1-m; n,lb,st,_=cv2.connectedComponentsWithStats(inv,connectivity=4)
    for j in range(1,n):
        if st[j,4]<6000: m[lb==j]=1
    ys,xs=np.where(m); print('  bbox',xs.min(),xs.max(),ys.min(),ys.max(),'area',m.sum())
    cv2.imwrite(O+'mask_%s.png'%k,m*255)
    o=im.copy(); cs,_=cv2.findContours(m,cv2.RETR_LIST,cv2.CHAIN_APPROX_NONE); cv2.drawContours(o,cs,-1,(0,0,255),2)
    cv2.imwrite(O+'mask_%s_o.jpg'%k,cv2.resize(o,(w//2,h//2),interpolation=cv2.INTER_AREA))
