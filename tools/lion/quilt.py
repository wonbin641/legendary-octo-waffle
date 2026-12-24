"""사진에 털이 없는 자리(배경, 얼굴에 가린 목, 다리)를 그 옆의 진짜 털로 메운다. 네모 조각을 하나씩 옮겨 붙이는데, 이미 있는 털과 가장 잘
이어지고 그 자리의 큰 빛깔(둘레의 털을 넓게 번지게 한 것)에도 맞는 조각을 골라 가장 덜 어긋나는 줄을 따라 자른다. 거울처럼 접어 늘이면 나뭇결처럼 뭉개진다."""
import numpy as np, cv2
def seam(d,k,new):
    """겹친 곳에서 새 조각을 받을 자리: 새 자리에 이어진, 어긋남이 작은 쪽. d: 어긋남, k: 이미 있는 곳, new: 새로 메울 곳"""
    from scipy.ndimage import distance_transform_edt as edt
    if not new.any(): return np.zeros_like(k,bool)
    r=edt(~new); lim=cv2.GaussianBlur(d,(0,0),2.0); lo=np.median(lim[k]) if k.any() else 0; return k&(r<4+7*np.clip(1.4-lim/(lo+1e-6),0,1))
def fill(a,m,B=72,ov=26,R=300,seed=3,far=230,free=None):
    """a: 그림(실수, h×w×3), m: 진짜 털이 있는 곳. 돌려주는 것: 다 메운 그림. free: 조각을 떠 올 수 있는 곳(기본은 m)"""
    from scipy.ndimage import distance_transform_edt as edt
    rs=np.random.RandomState(seed); h,w=m.shape; P=B; A=cv2.copyMakeBorder(a.astype(np.float32),P,P,P,P,cv2.BORDER_CONSTANT); K=cv2.copyMakeBorder(m.astype(np.uint8),P,P,P,P,cv2.BORDER_CONSTANT)>0; S0=A.copy(); src=K if free is None else cv2.copyMakeBorder(free.astype(np.uint8),P,P,P,P,cv2.BORDER_CONSTANT)>0
    H,W=K.shape; s6=55.0; goal=np.sqrt(cv2.GaussianBlur(A*K[...,None],(0,0),s6)/np.maximum(cv2.GaussianBlur(K.astype(np.float32),(0,0),s6),1e-6)[...,None]); O=A*K[...,None]; g=lambda q: np.sqrt(np.maximum(q,0)); ig=cv2.integral(src.astype(np.uint8)); full=(ig[B:,B:]-ig[:-B,B:]-ig[B:,:-B]+ig[:-B,:-B])>=B*B*.985; G=g(S0).astype(np.float32); st=B-ov; dist=edt(~K)
    cells=[(y,x) for y in range(P-ov,H-P-ov+1,st) for x in range(P-ov,W-P-ov+1,st) if y+B<=H and x+B<=W]; todo={c for c in cells if not K[c[0]:c[0]+B,c[1]:c[1]+B].all() and dist[c[0]+B//2,c[1]+B//2]<far}
    ys,xs=np.where(full)
    if len(ys)==0: raise ValueError('털 조각이 없다')
    while todo:
        best=max(todo,key=lambda c: K[c[0]:c[0]+B,c[1]:c[1]+B].mean()+1e-6*c[0]); todo.remove(best); y,x=best; k=K[y:y+B,x:x+B]; new=~k
        if not new.any(): continue
        d2=(ys-y)**2+(xs-x)**2; q=np.where(d2<R*R)[0]
        if len(q)<60: q=np.argsort(d2)[:4000]
        if len(q)>900: q=rs.choice(q,900,replace=False)
        T=g(O[y:y+B,x:x+B]); z=cv2.resize(k.astype(np.uint8),(B//3,B//3),interpolation=cv2.INTER_NEAREST)>0; t=cv2.resize(T,(B//3,B//3),interpolation=cv2.INTER_AREA)
        if z.sum()>8:
            c=np.stack([cv2.resize(G[ys[i]:ys[i]+B,xs[i]:xs[i]+B],(B//3,B//3),interpolation=cv2.INTER_AREA) for i in q]); e=((c-t[None])**2).sum(-1)[:,z].mean(1); e=(e+1.6*((c.mean((1,2))-goal[y:y+B,x:x+B].mean((0,1)))**2).sum(1))*(1+.35*np.sqrt(d2[q])/R); i=q[rs.choice(np.argsort(e)[:3])]
        else: i=q[rs.randint(len(q))]
        s=S0[ys[i]:ys[i]+B,xs[i]:xs[i]+B].copy(); own=cv2.copyMakeBorder(m.astype(np.uint8),P,P,P,P,cv2.BORDER_CONSTANT)[y:y+B,x:x+B]>0
        if k.any(): r=(cv2.GaussianBlur(O[y:y+B,x:x+B],(0,0),9)[k].mean()+1e-4)/(cv2.GaussianBlur(s,(0,0),9)[k].mean()+1e-4); s*=np.clip(r,.72,1.38)
        d=((g(s)-T)**2).sum(-1).astype(np.float32); take=new|(seam(d,k,new)&~own); f=cv2.GaussianBlur(take.astype(np.float32),(0,0),1.6); f=np.where(new,1,np.where(own&~cv2.dilate(new.astype(np.uint8),np.ones((5,5),np.uint8)).astype(bool),0,f))[...,None]; O[y:y+B,x:x+B]=O[y:y+B,x:x+B]*(1-f)+s*f; K[y:y+B,x:x+B]=True
    j=edt(~K,return_distances=False,return_indices=True); O=O[j[0],j[1]]; return O[P:-P,P:-P]
