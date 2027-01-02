"""오려 내기: 사진 다섯 장에서 밝은 바탕을 떼고 고릴라만 남긴 가림판(out/mask_*.png)을 만든다. bake.py와 hair.py가 views.py를 거쳐 읽는다.
   바탕은 그 둘레에서 가장 밝은 값을 넓게 펴서 어림하고, 그보다 두 할 넘게 어두운 가장 큰 덩어리가 고릴라다(발치의 옅은 그늘은 빠진다)."""
from place import O, U
import cv2, numpy as np
def mask(im):
    l=cv2.GaussianBlur(im,(0,0),1.5).astype(np.float32).max(2)
    bg=cv2.GaussianBlur(cv2.dilate(cv2.resize(l,None,fx=.125,fy=.125,interpolation=cv2.INTER_AREA),np.ones((61,61))),(0,0),20); bg=cv2.resize(bg,(im.shape[1],im.shape[0]))
    k=cv2.morphologyEx((l<bg*.78).astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)); _,lb,st,_=cv2.connectedComponentsWithStats(k); k=(lb==1+np.argmax(st[1:,4])).astype(np.uint8)
    n,lb,st,_=cv2.connectedComponentsWithStats(1-k,connectivity=4)      # 작은 구멍은 메운다
    for i in range(1,n):
        if st[i,4]<2500: k[lb==i]=1
    return k*255
if __name__=='__main__':
    for n in ('side','front','rear','above','below'):
        im=cv2.imread(U+n+'.png'); assert im is not None,'사진이 없다: '+U+n+'.png'; m=mask(im); cv2.imwrite(O+'mask_%s.png'%n,m); print(n,im.shape[:2],'고릴라 %.3f'%(m>0).mean())
