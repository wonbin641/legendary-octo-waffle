"""빛 지우기와 섞기"""
import mouth as MO, body as B, rast
import numpy as np, cv2, time, rast
from head import O
from uv import OUT,IN,HEAD,H1,H2,EO,EI,TL,SF,SH_,LF
VS=('side','front','back','top','bottom')
def sh(n):
    x,y,z=n.T; return np.c_[np.ones(len(n)),x,y,z,x*y,y*z,3*z*z-1,x*z,x*x-y*y]
def view_n(n,v): return n
def delight(N,o,rng,reg=2e-3):
    """로그 밝기를 법선의 낮은 차수 함수로 맞춰 사진마다의 빛을 구한다(색마다)."""
    a,f,w=o; k=np.where((w>.12)&(f>.25))[0]; k=k[rng.permutation(len(k))[:60000]]; A=sh(N[k]); y=np.log(np.clip((a[k]/255.0)**2.2,2e-3,1)); q=np.ones(len(k))*np.clip(w[k],0,1)
    for it in range(6):
        M=A.T@(A*q[:,None])+np.eye(9)*reg*len(k); c=np.linalg.solve(M,A.T@(y*q[:,None])); r=(y-A@c).mean(1); sg=1.48*np.median(np.abs(r))+1e-3; q=np.clip(w[k],0,1)/np.maximum(1,np.abs(r)/(1.4*sg))
    return c
def main(S=2048,tag='',keep=.0,save=True):
    t0=time.time(); T=np.load(O+'../w/texel_%d.npz'%S); m,P,Nl,Nh,L=T['m'],T['P'],T['Nl'].astype(np.float64),T['Nh'].astype(np.float64),T['L']; D=np.load(O+'../w/sampled%s.npz'%tag); rng=np.random.RandomState(1); N=Nl*.5+Nh*.5; N/=np.linalg.norm(N,axis=1,keepdims=True); n=len(P)
    lin=lambda a: np.clip((a/255.0)**2.2,1.5e-3,1); 
    deep=T['deep'] if 'deep' in T else None
    dn=np.load(O+'../w/donor%s.npz'%tag); best=np.zeros(n,np.float32); pw=np.where(((L==IN)|(L==LF)|(L==OUT))&(P[:,1]<.72),3.0,7.0).astype(np.float32)      # 다리에서는 잔무늬도 조금 넓게 섞는다
    num_l=np.zeros((n,3),np.float32); den_l=np.zeros(n,np.float32); num_h=np.zeros((n,3),np.float32); den_h=np.zeros(n,np.float32); base=None; info={}
    skin=(L!=H1)&(L!=H2)&(L!=EI)&(L!=SF)&(L!=SH_)
    for v in VS:
        a,l,w,f=D[v+'_a'],D[v+'_l'],D[v+'_w'],D[v+'_f']; c=delight(N,(l,f,w*skin),rng); g=(sh(N)@c); mean=c[0]+0; g=g-g[(w>.12)&skin].mean(0); g=np.clip(g,-.75,.6); g=np.where(g<0,g*np.clip((f+.05)/.35,0,1)[:,None],g)      # 비스듬히 보인 곳을 억지로 밝히지 않는다
        ll=np.log(lin(l))-g; hh=np.log(lin(a))-np.log(lin(l)); k=(w>.2)&skin; mu=np.median(ll[k],0)
        if base is None:
            base=mu; gm=(sh(N)@c)[(w>.12)&skin].mean(0)
            for q in ('leg1','leg2'):   # 같은 옆 사진의 살을 다리 둘레로 돌려 붙인 겹: 빛은 그 살이 찍힌 자리의 법선으로 지운다
                i=D[q+'_i']; w_=D[q+'_w']; g_=np.clip(sh(D[q+'_n'].astype(np.float64))@c-gm,-.75,.6); l_=np.log(lin(D[q+'_l'])); L_=l_-g_-(mu-base)*.9; H_=np.log(lin(D[q+'_a']))-l_; best[i]=np.maximum(best[i],w_); num_l[i]+=(L_*(w_**2)[:,None]).astype(np.float32); den_l[i]+=w_**2; num_h[i]+=(H_*(w_**pw[i])[:,None]).astype(np.float32); den_h[i]+=w_**pw[i]
        info[v]=np.round(np.exp(mu),3).tolist(); ll=ll-(mu-base)*.9
        best=np.maximum(best,np.clip(w,0,1)*np.clip(f,0,1)); wl=(w**2)+1e-9*w; wh=np.maximum(w,0)**pw; num_l+=ll.astype(np.float32)*wl[:,None]; den_l+=wl; num_h+=hh.astype(np.float32)*wh[:,None]; den_h+=wh
    print('사진마다의 살빛(선형)',info,'%.1fs'%(time.time()-t0)); ok=den_l>2e-5; lo=num_l/np.maximum(den_l,1e-12)[:,None]; hi=num_h/np.maximum(den_h,1e-30)[:,None]; hi[~ok]=0; lo[~ok]=base
    q=np.clip((best-.02)/.06,0,1)[:,None]; q=np.where((L==EI)|(L==EO)|(L==TL),1.0,q[:,0])[:,None]; dh=np.log(lin(dn['a']))-np.log(lin(dn['l'])); hi=hi*q+dh*(1-q); ok&=(q[:,0]>.35); print('잔무늬를 빌린 칸 %.3f'%(q<.5).mean())
    # 거울로 붙는 이마 한가운데: 얼룩이 마주 보는 무늬로 보이지 않게 색을 이웃과 섞는다
    fh=(L==HEAD)&(P[:,0]<.10)&(P[:,1]>.98)&(P[:,2]>1.10); q=np.zeros((S,S,3),np.float32); hd=np.zeros((S,S),np.float32); q[m]=lo*(L==HEAD)[:,None]; hd[m]=(L==HEAD); b=cv2.GaussianBlur(q,(0,0),55)/np.maximum(cv2.GaussianBlur(hd,(0,0),55),1e-4)[...,None]; k=np.where(fh,np.clip((.10-P[:,0])/.07,0,1)*np.clip((P[:,1]-.98)/.06,0,1),0)[:,None]; lo=lo*(1-.75*k)+b[m]*.75*k
    # 엉덩이와 허벅지 아래 접힌 살의 분홍빛은 줄인다(다리가 움직이면 넓게 드러나 막처럼 보인다)
    q=((L==OUT)|(L==IN)); y_=P[:,1]; z_=P[:,2]; k=np.where(q,.30+.55*np.clip((-z_-.55)/.3,0,1)*np.clip((1.05-y_)/.15,0,1),0)[:,None]; gy_=(lo@np.array([.114,.587,.299]))[:,None]; bc=(base-base@np.array([.114,.587,.299]))[None]; lo=gy_+(lo-gy_)*(1-k)+bc*k
    # 발바닥은 사진의 살빛(갈색 도는 회색)으로
    q=(L==SF)|(L==SH_); gy_=(lo[q]@np.array([.114,.587,.299]))[:,None]; tan=np.log(np.array([.128,.190,.246])); lo[q]=(gy_-gy_.mean())*.8+(lo[q]-gy_)*.6+tan
    # 귀 속은 깊을수록 어둡다
    e=dn['e']; et=dn['et']; inn=L[e]==EI; dk=np.clip((.52-et)/.36,0,1)**1.3; lo[e]-=np.where(inn,dk*2.6,0)[:,None]; hi[e]*=np.where(inn,1-.8*dk,1)[:,None]; print('어느 사진에도 안 보이는 칸 %.3f'%(1-ok.mean()))
    # 입 속(입술 선의 골)과 눈꺼풀 안쪽 테두리는 어둡다: 골의 벽은 턱을 벌리면 넓게 늘어나 보이고, 눈꺼풀의 두께는 햇빛을 받으면 희게 튄다
    mk=MO.dark(P,L==HEAD)[:,None]; lo=lo*(1-mk)+np.log(np.array([.0055,.0068,.0105]))*mk; hi*=1-mk; eu=(rast.U0-P[:,2]/rast.s-B.EYE['uv'][0])/24.0; ev=(rast.V0-P[:,1]/rast.s-B.EYE['uv'][1]+7.0*eu*eu-1.5)/12.5; r_=np.sqrt(eu*eu+ev*ev)
    dk=1.3*(1-np.clip((r_-1.0)/.14,0,1))*(P[:,0]>.12)*(L==HEAD); lo-=dk[:,None]; hi*=(1-.4*dk)[:,None]
    C=np.zeros((S,S,3),np.float32); C[m]=lo; H=np.zeros((S,S,3),np.float32); H[m]=hi; K=np.zeros((S,S),np.float32); K[m]=ok
    # 안 보이는 곳은 이웃 색을 번지게
    q=C*K[...,None]; w=K.copy(); 
    for sg in (3,8,20,50):
        b=cv2.GaussianBlur(q,(0,0),sg); bw=cv2.GaussianBlur(w,(0,0),sg); h=(K<.5)&(bw>1e-3)&(C.sum(2)*0+cv2.compare(w,.5,cv2.CMP_LT)/255>.5); C[h]=b[h]/bw[h][:,None]; q=np.where(h[...,None],C,q); w=np.where(h,1.0,w).astype(np.float32)
    np.savez(O+'../w/blend%s.npz'%tag,C=C.astype(np.float16),H=H.astype(np.float16),m=m,ok=K>.5,base=base); print('%.1fs'%(time.time()-t0)); return C,H,m
def pad(im,m,n=24):
    """그림 조각 밖을 가장 가까운 칸의 색으로(멀리서 섞일 때 흰 테가 생기지 않게)"""
    from scipy.ndimage import distance_transform_edt as edt; i=edt(~m,return_distances=False,return_indices=True); return im[i[0],i[1]]
if __name__=='__main__':
    C,H,m=main(); a=np.exp(C+H); im=(pad(np.clip(a,0,1),m)**(1/2.2)*255).clip(0,255).astype(np.uint8); cv2.imwrite(O+'../w/col0.png',im); cv2.imwrite(O+'atlas.jpg',cv2.resize(im,(1400,1400),interpolation=cv2.INTER_AREA),[1,88])
