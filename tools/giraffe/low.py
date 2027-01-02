"""가까이의 가죽: 반쪽 덩어리를 곳마다 다른 촘촘함으로 줄인다(눈·입·귀·발굽은 촘촘, 몸통은 성기게). 법선과 뼈의 몫을 함께 지킨다. (사자, 고릴라의 low.py와 같은 길)"""
from place import W, O
import numpy as np, time, rast, bones as BN, body as B
from geo import simp, compact, transfer, sheets, split, righted, cutline
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
IX=BN.IX; ss=B.ss
_C={}
# ---- 펼칠 때의 조각(unfold.py)이 갈라지는 줄. 점마다의 값이 0인 곳이고, 모두 자리로만 정한다
_LEGX=([.10,.40,.75,1.11,1.50,1.95],[.256,.241,.233,.220,.237,.290]),([.10,.40,.75,1.17,1.45,1.95],[.327,.307,.296,.283,.290,.300])      # 높이마다의 다리 가운데 x (앞, 뒤)
_LEGW=([.10,.40,.75,1.11,1.50,1.95],[.095,.066,.055,.102,.082,.118]),([.10,.40,.75,1.17,1.45,1.95],[.090,.058,.0485,.089,.105,.163])
_bot=np.array([(*B.sp(*q[1]),q[2]) for q in B.NECK_PX])[::-1]      # 목의 앞 가장자리와 그 높이의 너비 반
def line(k,P,Wt=None):
    x,y,z=P.T
    if k=='leg': return np.where(z>.05,1.93,1.90)-y                                             # 다리의 위 끝
    if k=='in': f=z>.05; return x-np.where(f,np.interp(y,*_LEGX[0]),np.interp(y,*_LEGX[1]))+.42*np.where(f,np.interp(y,*_LEGW[0]),np.interp(y,*_LEGW[1]))      # 다리의 바깥(+)과 안쪽
    if k=='belly': return .285*np.sqrt(np.clip(1-((z-.13)/.66)**2,0,1))-.02-x                   # 배
    if k=='strip': return z-(np.interp(y,_bot[:,1],_bot[:,2])-.60*np.interp(y,_bot[:,1],_bot[:,3]))      # 목 앞의 띠
    if k=='neck': a,b=B.sp(588,920),B.sp(800,660); g=(y-a[1])*(b[2]-a[2])-(z-a[2])*(b[1]-a[1]); return g*np.sign(b[2]-a[2])/np.hypot(b[2]-a[2],b[1]-a[1])      # 목이 시작되는 주름
    if k=='head': return Wt[:,[IX[q] for q in('head','jaw','lipu','lipd','lidu_l','lidl_l','ear_l')]].sum(1)-.5
    if k=='tail': return 2.58-y
    if k=='ear': return Wt[:,IX['ear_l']]-.42
TAILBOX=lambda P: (P[:,2]<-.93)&(P[:,0]<.10)&(P[:,1]>1.4)
CUTS=(('leg',lambda P,n: (P[:,1]>1.7)&(P[:,1]<2.1)&(P[:,0]>.04)&((P[:,2]>.22)|(P[:,2]<-.25))&~TAILBOX(P)),('in',lambda P,n: (P[:,1]<1.96)&(P[:,1]>.07)&~TAILBOX(P)),('belly',lambda P,n: (P[:,1]<2.25)&(P[:,1]>1.78)&(P[:,2]<.84)&(P[:,2]>-.58)),
 ('strip',lambda P,n: (P[:,1]>2.66)&(P[:,1]<4.20)&(P[:,2]>.55)&(P[:,2]<1.72)),('neck',lambda P,n: (P[:,1]>2.75)&(P[:,2]>.18)&(P[:,1]<3.6)),('head',lambda P,n: (P[:,1]>3.9)&(P[:,2]>1.2)),('tail',TAILBOX and (lambda P,n: TAILBOX(P)&(P[:,1]<2.7))),('ear',lambda P,n: (P[:,1]>4.4)&(P[:,0]>.12)&(P[:,2]<1.72)))
def load():
    if not _C:
        d=np.load(W+'half.npz'); V,F,N=d['V'].astype(np.float64),d['F'].astype(np.int64),d['N'].astype(np.float64); m=np.load(W+'mid.npz'); Wt=transfer(V,N,m['V'],m['F'],m['W'].astype(np.float64)); x,y,z=V.T
        hd=Wt[:,[IX[k] for k in('head','jaw','lipu','lipd','lidu_l','lidl_l')]].sum(1); up_=[IX[k] for k in('head','lipu')]; dn_=[IX['jaw'],IX['lipd']]
        k=(hd>.9)&(z>B.ZC+.003)&(y<4.36); dn=k&(y<B.lipy(x,z)); q=Wt[dn].copy(); q[:,IX['jaw']]+=q[:,up_].sum(1); q[:,up_]=0; Wt[dn]=q; up=k&~dn; q=Wt[up].copy(); q[:,IX['head']]+=q[:,dn_].sum(1); q[:,dn_]=0; Wt[up]=q      # (입술의 위아래가 서로의 몫을 옮겨 받지 않게)
        q=(hd>.3)&(z>B.ZC-.24)&(y<4.36)&(y>4.10); k=np.full(len(V),9.0); k[q]=B.full(V[q],False); cav=q&(k<-.0060)
        c=np.where(cav)[0]; h=y[c]-B.lipy(x[c],z[c]); w_=.0045-.0032*ss(z[c],B.ZC-.004,B.ZC+.010)*(1-ss(-k[c],.020,.028)); u=ss(h/w_,-1,1); bk=1-ss(z[c],B.ZC-.175,B.ZC-.145); u=(u*(1-bk)+ss(h,-.024,.022)*bk)[:,None]; q=Wt[c].copy(); al=up_+dn_; s=q[:,al].sum(1,keepdims=True)
        fl=(1-ss(-k[c],.016,.036))[:,None]; lu=q[:,up_[1:]]*fl*u; ld=q[:,dn_[1:]]*fl*(1-u); q[:,al]=0; q[:,up_[1:]]=lu; q[:,dn_[1:]]=ld; q[:,[IX['head']]]+=s*u-lu.sum(1,keepdims=True); q[:,[IX['jaw']]]+=s*(1-u)-ld.sum(1,keepdims=True); Wt[c]=q      # (입천장은 머리를, 입 바닥은 턱을 그대로 따라간다. 둘 사이에서 늘어나는 것은 볼 안쪽과 목구멍뿐)
        _C.update(V=V,F=F,N=N,Wt=Wt,hd=hd,cav=cav); print('입안의 점',cav.sum())
    return _C
def build(nh=5200,ny=1500,nm=1900,nc=800,ne=1500,ng=2600,nl=4200,nt=260,nb=4200,log=True):
    t=time.time(); C=load(); V,F,N,Wt,hd,cav=[C[k] for k in('V','F','N','Wt','hd','cav')]; Q=Wt.copy()
    pairs=[('tail%d'%i,'neck%d'%i) for i in range(1,8)]+[('tail8','neck7'),('thigh_l','hum_l'),('stif_l','elb_l'),('shank_l','fore_l'),('hock_l','car_l'),('meta_l','can_l'),('hpast_l','past_l'),('hhoof_l','hoof_l'),('lidu_l','can_l'),('lidl_l','past_l'),('ear_l','fore_l'),('thigh_r','hum_r')]
    for k,p in pairs: Q[:,IX[p]]+=Q[:,IX[k]]; Q[:,IX[k]]=0      # (함께 지킬 값은 한 번에 32개까지: 멀리 떨어진 뼈끼리 한 칸을 쓴다)
    use=[i for i in range(BN.NB) if Q[:,i].max()>.05]; at=np.c_[N,Q[:,use]]; assert at.shape[1]<=32,at.shape
    def less(f,Kp,n,wn=.012,ww=.012):
        """Kp의 점이 든 면만 떼어 n개로 줄이고 도로 붙인다(둘레의 점은 못 박는다). 온몸을 한꺼번에 넣고 나머지를 못 박으면 한쪽에 삼각형이 몰린다. wn, ww: 법선과 뼈의 몫이 1만큼 다른 것을 몇 m의 어긋남으로 칠지"""
        m=Kp[f].any(1); g,u=compact(f[m]); l=np.ptp(V[u],0).max(); aw=np.r_[np.full(3,wn),np.full(len(use),ww)]/l; q,e=simp(V[u],g,n,.02,lock=~Kp[u],at=at[u],aw=aw); return np.r_[f[~m],u[q]],e*l*1e3
    x,y,z=V.T; er=Wt[:,IX['ear_l']]>.35; Lb=np.linalg.norm(V-B.eye_c(),axis=1); Ey=(Lb<B.EYE['r']+.0200)&(x>.10)&(hd>.5); H=(hd>.35)&~er&~Ey; h=y-B.lipy(x,z); Mo=H&~cav&(np.abs(h)<.016)&(z>B.ZC-.03); Hf=y<.160; Tl=(z<-.965)&(x<.085)&(y>1.45)&(y<2.62); Lg=(y<1.78)&~Hf&~Tl; f=F; r=[]
    for nm_,Kp,n in (('입안',cav,nc),('귀',er,ne),('입',Mo,nm),('눈',Ey,ny),('머리',H&~Mo&~cav,nh),('발굽',Hf,ng),('다리',Lg,nl),('꼬리',Tl,nt),('몸',~H&~er&~Hf&~Lg&~Tl&~cav&~Ey,nb)):
        f,e=less(f,Kp,n); r.append((nm_,int(Kp[f].any(1).sum()),round(e,2)))
    # 나눈 자리에 남은 촘촘한 띠를 한 번 더
    bd=(np.abs(hd-.35)<.33)|(np.abs(Wt[:,IX['ear_l']]-.35)<.30)|(np.abs(y-.160)<.045)|((np.abs(y-1.78)<.09)&(z>-.95))|((np.abs(z+.965)<.05)&(x<.13)&(y>1.45)&(y<2.72))|((np.abs(y-2.62)<.08)&(z<-.85)&(x<.1))|((np.abs(Lb-B.EYE['r']-.020)<.009)&(x>.10)&(hd>.5))|(H&(np.abs(np.abs(h)-.016)<.011)&(z>B.ZC-.05)); f,e=less(f,bd,int(.42*bd[f].any(1).sum())); r.append(('경계',int(bd[f].any(1).sum()),round(e,2)))
    if log: print('(이름, 면, 어긋남 mm)',r,'면',len(f),'%.1fs'%(time.time()-t))
    f=split(f,V,N,.13)
    for k,ok in CUTS: n0=len(f); f,c=cutline(f,V,N,lambda u: line(k,V[u],Wt[u]),ok); r.append((k,len(f)-n0))
    if log: print('솔기를 따라 가르기: 늘어난 면',r[-len(CUTS):],'면',len(f))
    f=f[~(Lb[f]<B.EYE['r']-.0060).all(1)]      # (눈알 속에 묻힌 바닥은 버린다)
    ar=np.linalg.norm(np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]]),axis=1); lg=np.linalg.norm(V[f]-V[np.roll(f,1,1)],axis=2).max(1); bad=ar<lg*lg*2e-3; f=f[~bad]; k=np.sort(f,1); _,i,c=np.unique(k,axis=0,return_inverse=True,return_counts=True); dbl=c[i.ravel()]>1; f=f[~dbl]
    if log: print('버린 가는 면',bad.sum(),'지운 두 겹',dbl.sum())
    f,u,v,n,w=compact(f,V,N,Wt); f,o=sheets(f,v)
    A=coo_matrix((np.ones(len(f)*2),(np.r_[f[:,0],f[:,1]],np.r_[f[:,1],f[:,2]])),(len(o),len(o))); l=connected_components(A,directed=False)[1]; c=np.bincount(l[f[:,0]],minlength=l.max()+1); k=c[l[f[:,0]]]>60
    if log and (len(o)>len(v) or not k.all()): print('가른 점',len(o)-len(v),'버린 티끌의 면',int((~k).sum()))
    f=f[k]; q,i=np.unique(f,return_inverse=True); o=o[q]; f=i.reshape(-1,3); return v[o],f,righted(v[o],f,n[o]),w[o],u[o]
def mirror(v,f,w=None):
    """왼쪽 반 -> 온몸. 뼈의 몫은 왼쪽과 오른쪽을 바꿔 적는다"""
    m=v*[-1,1,1]; r=None
    if w is not None: P=np.array([IX[k[:-2]+('_r' if k.endswith('_l') else '_l')] if k[-2:] in('_l','_r') else i for i,k in enumerate(BN.NAMES)]); r=np.r_[w,w[:,P]]
    return np.r_[v,m],np.r_[f,f[:,::-1]+len(v)],r
if __name__=='__main__':
    import cv2; v,f,n,w,u=build(); np.savez(W+'near.npz',V=v,F=f,N=n,W=w,U=u,cav=load()['cav'][u]); print('점',len(v),'가운데',(v[:,0]<1e-7).sum()); e=np.linalg.norm(v[f]-v[np.roll(f,1,1)],axis=2); print('모서리 cm: 가운데값 %.2f, 95%% %.2f, 최대 %.2f'%tuple(np.percentile(e,[50,95,100])*100))
    vv,ff,_=mirror(v,f,w); nn=np.r_[n,n*[-1,1,1]]
    def wire(eye,tg,fov,W_=700,H=760,top=9):
        k=vv[ff][:,:,1].max(1)<top; ff_=ff[k]      # (카메라 뒤로 넘어가는 면은 뺀다)
        im=rast.view3(vv,ff_,eye,tgt=tg,fov=fov,w=W_,h=H,N=nn); P,_=rast.look(vv,eye,tg,fov,W_*2,H*2); tid,zb,bc=rast.raster(P,ff_,W_*2,H*2); o=cv2.resize(im,(W_*2,H*2)); cv2.polylines(o,[(P[ff_[t],:2]*8).astype(np.int32) for t in np.unique(tid[tid>=0])],True,(60,40,20),1,cv2.LINE_AA,3); return cv2.resize(o,(W_,H),interpolation=cv2.INTER_AREA)
    a=[wire((11,4.2,8),(0,2.5,.5),22),wire((1.9,4.9,4.4),(.04,4.50,1.86),17),wire((1.3,.55,2.2),(.24,.14,.62),12,top=1.2)]; cv2.imwrite(O+'wire.jpg',np.hstack(a),[1,88])
