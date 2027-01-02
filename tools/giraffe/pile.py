"""짧은 털의 무늬(끝없이 이어지는 네모 한 장, TILE m): 올마다 뿌리에서 끝으로 눕고, 끝이 이웃의 뿌리 위에 얹힌다.
   빨강 = 올의 밝기, 초록 = 그 자리가 올의 뿌리에서 얼마나 온 곳인지(0~1), 파랑 = 올이 옆으로 기운 정도(0.5가 평평).
   게임의 셰이더는 초록만큼 거슬러 올라간 곳(뿌리)의 가죽 색을 그 올에 입힌다(giraffeart.gd).   python pile.py"""
from place import W, O
import numpy as np, numba as nb, cv2
TILE=.17; LEN=.0155      # 한 장의 크기와 올의 길이(m)
@nb.njit(cache=True)
def lay(S,x0,y0,ln,wd,be,bt,tn,hi):
    A=np.zeros((S,S,4),np.float32); A[...,3]=-9.0
    for i in range(len(x0)):
        n=int(ln[i]*1.6)+2
        for k in range(n):
            t=k/(n-1); cx=x0[i]+be[i]*t*t*ln[i]+bt[i]*np.sin(t*3.0+i)*ln[i]; cy=y0[i]+t*ln[i]; r=wd[i]*(1-.75*max(0.0,(t-.45)/.55)**1.5)*min(1.0,t*5+.45); m=int(r)+2
            for dy in range(-1,2):
                for dx in range(-m,m+1):
                    px=int(np.floor(cx))+dx; py=int(np.floor(cy))+dy; e=(px+.5-cx)/max(r,.3)
                    if abs(e)>1 or abs(py+.5-cy)>.8: continue
                    h=t+hi[i]-.10*e*e; X=px%S; Y=py%S
                    if h>A[Y,X,3]: A[Y,X,3]=h; A[Y,X,0]=tn[i]*(1-.42*e*e)*(.74+.40*t); A[Y,X,1]=t; A[Y,X,2]=e
    return A
def tile(S=512,seed=9,up=2):
    S2=S*up; r=np.random.RandomState(seed); px=S2/TILE; n=int(TILE*TILE*1.7e6); g=int(np.sqrt(n)); i,j=np.mgrid[0:g,0:g]; x=((i.ravel()+r.rand(g*g))/g*S2); y=((j.ravel()+r.rand(g*g))/g*S2); n=g*g; o=r.permutation(n); x,y=x[o],y[o]
    def wav(f,k=10):      # 이어지는 물결: 이웃한 올은 함께 휘고 함께 밝다
        q=np.zeros(n)
        for _ in range(k): a,b=r.randint(-f,f+1,2); q+=np.sin(2*np.pi*(a*x+b*y)/S2+r.rand()*6.28)
        return q*np.sqrt(2/k)
    ln=LEN*px*(1+.10*wav(4)+.16*r.randn(n)).clip(.5,1.5); wd=.00040*px*r.uniform(.75,1.45,n); be=.055*wav(4)+.050*wav(8)+.055*r.randn(n); bt=.015*r.randn(n); tn=(.66+.060*wav(7)+.050*wav(14)+.115*r.randn(n)).clip(.25,1); A=lay(S2,x,y,ln,wd,be,bt,tn,.42*r.randn(n)+.06*wav(6))
    assert (A[...,3]>-5).mean()>.995,(A[...,3]>-5).mean(); R,G,Bt=A[...,0],A[...,1],A[...,2]*.5+.5; q=np.stack([Bt,G,R],-1).clip(0,1); q=cv2.resize(q,(S,S),interpolation=cv2.INTER_AREA); print('잔털 무늬: 밝기 가운데 %.3f, 뿌리에서의 자리 평균 %.3f'%(q[...,2].mean(),q[...,1].mean())); return q,(float(q[...,2].mean()),float(q[...,1].mean()))
if __name__=='__main__': q,_=tile(); cv2.imwrite(W+'pile.png',(q*255+.5).astype(np.uint8)); cv2.imwrite(O+'pile.jpg',np.hstack([cv2.resize((np.repeat(q[:256,:256,k:k+1],3,2)*255).astype(np.uint8),None,fx=3,fy=3,interpolation=cv2.INTER_CUBIC) for k in (2,1)]))
