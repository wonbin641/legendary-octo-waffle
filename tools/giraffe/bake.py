"""사진 다섯 장을 한 장의 가죽 그림으로. 사진마다 무늬가 조금씩 달라서(같은 기린이지만 얼룩의 자리가 꼭 맞지는 않는다) 두 사진을 겹쳐 섞으면 얼룩이 두 겹으로 흐려진다.
   그래서 곳마다 사진 하나만 쓰고, 바뀌는 줄은 두 사진이 같은 색인 곳(크림색 줄)을 따라 지나가게 고른다(그래프 자르기). 색의 차이는 겉면을 따라 넓게 풀어 없앤다.
   사진의 부드러운 빛은 크림색 줄의 밝기와 법선에서 재서 지운다. 어느 사진에도 없는 곳은 둘레의 색을 번지게 한다.
   결과: W/coat.npz (칸마다의 색 C(로그, BGR), 얼룩의 정도 T, 믿을 만한 정도, 고른 사진), 미리 보는 그림 coat.png"""
from place import W, O, U, K; from place import uv as uv_side
import numpy as np, cv2, time, sys, rast, bones as BN, body as B, views as VW, scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.spatial import cKDTree; from scipy.ndimage import distance_transform_edt as edt, maximum_filter, minimum_filter
from unfold import TOR,NEK,STR,HEAD,EO as EIN,EI as EBK,MO,FLO,FLI,HLO,HLI,HOF,SOL,TAI,BEL
IX=BN.IX; ss=B.ss; lin=lambda a: np.clip((np.asarray(a,np.float32)/255.0)**2.2,8e-4,1); NM=('side','front','rear','above','below','inner','rump','inn2','inn3'); NA=len(NM);      # rump: 꼬리에 가린 엉덩이 가운데는 뒤 사진의 바로 옆 털로. inn2, inn3: 가까운 다리에 가린 먼 다리의 안쪽은 보이는 곳의 털로
SHIFT=(-64,0); SHIN=((-44,0),(-88,0)); Y=np.array([.114,.587,.299],np.float32)
# 쓰지 않는 자리(사진 픽셀): 배 뒤쪽의 가운데(둘레의 털로 덮는다), 꼬리에 가린 엉덩이, 땅의 그림자
NO={'side':[[(1005,1222),(1085,1214),(1085,1275),(1005,1275)]],'front':[[(716,1222),(784,1222),(784,1300),(716,1300)]],'rear':[[(712,1205),(788,1205),(788,1300),(712,1300)]],'above':[],'below':[[(712,1385),(788,1385),(788,1560),(712,1560)]]}
def manes():
    """갈기가 덮은 자리: 옆 사진에서는 갈기의 뿌리 줄 위쪽 모두, 뒤와 위 사진에서는 한가운데의 좁은 띠"""
    q=np.stack(uv_side(B.MANE[:,1],B.MANE[:,0]),-1); q=q[2:]+[-2.5,2.5]; NO['side'].append([tuple(a) for a in q]+[(q[-1,0]+60,q[-1,1]-40),(1100,300),(500,100),(430,200)]); NO['rear'].append([(741,212),(759,212),(759,722),(741,722)]); NO['above'].append([(741,420),(759,420),(759,1075),(741,1075)])
def take(im,uv):
    n=len(uv); w=2048; h=(n+w-1)//w; q=np.zeros((h*w,2),np.float32); q[:n]=uv; q=q.reshape(h,w,2); r=cv2.remap(im,q[...,0],q[...,1],cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE); return np.clip(r.reshape(h*w,-1)[:n],0,255) if im.ndim==3 else r.reshape(h*w,-1)[:n]
def fillout(im,ok): i=edt(~ok,return_distances=False,return_indices=True); return im[i[0],i[1]]
def eyehole(v,wide=0.0):
    """사진 속 눈(뜬 눈의 테두리 안)의 픽셀 자리"""
    c,e,g,n=B.eye_axes(); r=B.EYE['r']+B.EYE['skin']; o=[]
    for E,s in ((B.EU,1),(B.ED,-1)): a=np.linspace(E[0,0],E[-1,0],40); T=np.radians(np.interp(a,*E.T)+s*wide); a=np.radians(a); P=c+r*(np.sin(a)[:,None]*e+np.cos(a)[:,None]*(np.cos(T)[:,None]*n+np.sin(T)[:,None]*g)); m=np.zeros((len(P),len(VW.PART))); m[:,1]=1; o.append(v.uv(P,m)[0])
    return np.r_[o[0],o[1][::-1]]
WIN={'side':(43,1.0),'front':(43,1.0),'rear':(43,1.0),'above':(47,1.0),'below':(51,1.0),'inner':(43,1.0)}
def spots(a,nm):
    """얼룩의 정도(0 크림색 줄 ~ 1 갈색 얼룩): 둘레에서 가장 밝은 털과 가장 어두운 털 사이의 어디인지(로그 밝기)"""
    w,_=WIN[nm]; L=np.log(lin(cv2.GaussianBlur(a,(0,0),.7))@Y); q=cv2.GaussianBlur(L,(0,0),1.5); k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*w+1,2*w+1)); k2=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(41,41)); hi=cv2.GaussianBlur(cv2.dilate(q,k),(0,0),w*.45); lo=cv2.GaussianBlur(cv2.erode(q,k2),(0,0),9.0); lo=np.clip(lo,hi-2.6,hi-.62); return ((hi-.10-L)/(hi-.10-lo)).clip(0,1).astype(np.float32),hi.astype(np.float32),lo.astype(np.float32)
def photo(v):
    nm='side' if v.name=='inner' else v.name; g=np.ones(v.im.shape[:2],np.uint8)
    g0=g.copy()
    for p in NO[nm]: cv2.fillPoly(g,[np.array(p,np.int32)],0)
    if nm in('side','front') and v.name!='inner':
        h=np.zeros_like(g); q=np.round(eyehole(v,3.0)).astype(np.int32); cv2.fillPoly(h,[q],1)
        if nm=='front': cv2.fillPoly(h,[np.c_[1500-q[:,0],q[:,1]]],1)
        g[h>0]=0
    l=cv2.GaussianBlur(v.im,(0,0),1.5).astype(np.float32); y=np.arange(g.shape[0])[:,None]; grey=(l.max(2)-l.min(2)<9)&(l.mean(2)>150)
    low={'side':1835,'front':1835,'rear':1835}.get(nm)
    if low: g[grey&(y>low)]=0      # 땅의 그림자와 바닥
    m=cv2.erode(v.mask.astype(np.uint8),cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(7,7)))
    if nm in('rear','above','front','side') and v.name!='inner':      # 하얀 귀는 배경과 색이 비슷해서 마스크에 구멍이 있다: 모델의 귀 윤곽으로 메운다
        k=v.a[:,2]>=.5; f=v.F[k[v.F].all(1)]; n=len(v.V); e_=np.zeros_like(m)
        for o in ((0,) if nm=='side' else (0,n)): tid,_,_=rast.raster(v.Q.copy(),f+o,*v.sz); e_|=(tid>=0).astype(np.uint8)
        m=np.where(cv2.dilate(e_,np.ones((15,15),np.uint8))>0,0,m)|cv2.erode(e_,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(15,15))) if nm!='side' else np.where(cv2.dilate(e_,np.ones((9,9),np.uint8))>0,np.where(v.im.astype(int).max(2)-v.im.astype(int).min(2)<7,0,m),m)|cv2.erode(e_,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(17,17)))      # (귀의 가장자리에 회색 배경이 묻지 않게 넉넉히 깎는다)
    ok=(g>0)&(m>0); a=v.im.astype(np.float32); a=np.clip(a+.55*(a-cv2.GaussianBlur(a,(0,0),1.1)),1,255); near=lambda k: np.clip(cv2.distanceTransform(k.astype(np.uint8),cv2.DIST_L2,5)/10.0,0,1).astype(np.float32); return fillout(a,ok),near(ok),near((g0>0)&(m>0))      # 마지막: 꼬리처럼 그 앞에 있는 것이 쓸 자리
def prefer(nm,P,N,Wt,L,mb,sg):
    """사진마다 어디에 쓰고 싶은지(0이면 쓰지 않는다)"""
    x,y,z=P.T; x=np.abs(x); hd=mb[:,1]; er=mb[:,2]; hn=mb[:,3]; fo,hi,tl=mb[:,4],mb[:,5],mb[:,6]; leg=np.isin(L,(FLI,HLI)); one=np.ones(len(P),np.float32); head=L==HEAD; nose=head&(z>2.17)
    if nm=='side': c=np.where(leg&(N[:,0]*sg<.1),0,1)*(1-.97*(L==TOR)*ss(z,.62,.80)*ss(N[:,2],.38,.66))*(1-.85*(nose&(N[:,2]>.55)))*np.where((L==STR)&(x<.035),0,1)*np.where(L==SOL,0,1)*np.where(L==EBK,.6,1); return c*np.where(sg<0,.9,1)
    if nm=='front': c=np.where(L==NEK,0,1)*np.where((L==TOR)&(z<.05),0,1)*np.where(L==HLI,.35,1)*np.where(L==HLO,.15,1)*np.where(head&(z<1.72)&(y<4.5),.3,1)*np.where(nose,1.5,1)*np.where(L==EIN,1.4,1)*np.where(L==EBK,0,1)*np.where((L==STR)&(x<.05),1.6,1)*np.where(L==SOL,0,1)*np.where(L==TAI,0,1); return c
    if nm=='rear': c=np.where((L==STR)|(L==EIN),0,1)*np.where((L==TOR)&(z>-.10)&(y<3.0),0,1)*np.where((L==NEK)&(x>.085),.0,1)*np.where(head&(z>1.72)&(hn<.5),0,1)*np.where(L==FLI,.5,1)*np.where(L==FLO,.25,1)*np.where(L==SOL,0,1)*np.where(L==BEL,0,1)*np.where(L==EBK,1.3,1); return c
    if nm=='above': c=((L==TOR)*ss(N[:,1],.50,.74)*(z<.62)+head*(y>4.55)*(z<1.80)*ss(N[:,1],.4,.6)*.9+(hn>.5)*.6*(y>4.90)).astype(np.float32); return c
    if nm=='below': c=(np.isin(L,(BEL,TOR))*ss(-N[:,1],.25,.60)*(1-ss(z,.55,.78)*ss(N[:,2],.06,.20))*(y<2.6)*1.25+head*ss(-N[:,1],.45,.75)*(y<4.36)*.9+np.isin(L,(STR,NEK))*(y>3.86)*ss(-N[:,1],.35,.62)*.8+(L==SOL)*1.0).astype(np.float32); return c
    return np.isin(L,(FLI,HLI))*one
def ao(P,N,n=48,far=.45):
    """둘레에 가린 정도(1 트임 ~ 0 막힘)"""
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; d=np.load(W+'mid.npz'); V,F=d['V'],d['F']; M=V*[-1,1,1]; sc=rs.EmbreeScene(); TriangleMesh(sc,np.r_[V,M][np.r_[F,F[:,::-1]+len(V)]].astype(np.float32)); r=np.random.RandomState(3); h=np.zeros(len(P),np.float32); o=(P+N*.006).astype(np.float32)
    for i in range(n): q=r.normal(size=(len(P),3)).astype(np.float32); q/=np.linalg.norm(q,axis=1,keepdims=True); q=q+N*1.02; q/=np.linalg.norm(q,axis=1,keepdims=True); t=sc.run(o,q.astype(np.float32),query='DISTANCE'); h+=np.clip(1-t/far,0,1)
    return 1-h/n
FACE=VW.FACE
def graph(P,N,W3,sg):
    """마디(4칸마다 하나)들의 이웃: 겉면 위에서 가까운 것끼리. 오른쪽 띠(sg<0)의 바깥은 왼쪽 목의 거울과 이어진다"""
    L_=np.where(sg>0)[0]; Q=np.r_[P,P[L_]*[-1,1,1]]; M=np.r_[N,N[L_]*[-1,1,1]]; id_=np.r_[np.arange(len(P)),L_]; t=cKDTree(Q); d,i=t.query(P,k=9,distance_upper_bound=.0135,workers=4); a=np.repeat(np.arange(len(P)),9); b=i.ravel(); ok=(b<len(Q)); a=a[ok]; b=b[ok]; ok=(N[a]*M[b]).sum(1)>.25; a=a[ok]; b=id_[b[ok]]; ok=a!=b; e=np.unique(np.sort(np.c_[a,b][ok],1),axis=0); return e
def expand(Dc,C,e,w,l0,it=3,pen=.05):
    """알파 확장: 마디마다 사진 하나. Dc 마디×사진의 값, C 마디×사진×3의 색"""
    import maxflow
    n,k=Dc.shape; l=l0.copy(); i,j=e.T; r=np.arange(n); diff=lambda a,b,q: np.abs(C[q,a]-C[q,b]).mean(1)+pen*(a!=b)
    def V(a,b): return w*(diff(a,b,i)+diff(a,b,j))
    E=lambda: Dc[r,l].sum()+V(l[i],l[j]).sum()
    last=E(); print('   값 %.0f'%last,end='')
    for t in range(it):
        for al in range(k):
            A,Bv,Cv=V(l[i],l[j]),V(l[i],np.full(len(i),al)),V(np.full(len(i),al),l[j]); g=maxflow.Graph[float](n,len(e)); ids=g.add_nodes(n); u=Dc[:,al]-Dc[r,l]; u=u+np.bincount(i,Cv-A,n)+np.bincount(j,-Cv,n); g.add_grid_tedges(ids,np.maximum(u,0),np.maximum(-u,0)); g.add_edges(ids[i],ids[j],np.maximum(Bv+Cv-A,0),np.zeros(len(e))); g.maxflow(); q=g.get_grid_segments(ids); l=np.where(q,al,l)
        now=E(); print(' -> %.0f'%now,end='')
        if now>last-1: break
        last=now
    print(); return l
def shfit(N):
    x,y,z=N.T; return np.stack([y,z,x*x-.33,y*y-.33,y*z,np.ones(len(N))],1)
def sample(S=2048):
    """칸마다 사진마다의 색(로그), 얼룩의 정도, 쓸 만한 정도를 읽어 둔다 -> sampled.npz"""
    manes(); t0=time.time(); say=lambda *a: print(*a,'%.1fs'%(time.time()-t0),flush=True); T=np.load(W+'texel_%d.npz'%S); m,P,L,sg=T['m'],T['P'],T['L'],T['s'].astype(np.float32); N=T['Nl']*.5+T['Nh']*.5; N/=np.linalg.norm(N,axis=1,keepdims=True); Wt=T['W'].astype(np.float32); n=len(P); d=np.load(W+'mid.npz'); MV,MF,MW=d['V'].astype(float),d['F'],d['W'].astype(float); M0,M1=VW.member(P,Wt),VW.member(P,Wt,False); Na=N.copy(); Na[:,0]*=sg; say('읽기',n)      # Na: 왼쪽 반으로 비춘 법선
    idx=-np.ones((S,S),int); idx[m]=np.arange(n); gi,gj=np.mgrid[1:S:4,1:S:4]; nd=idx[gi,gj]; nd=nd[nd>=0]; nd=nd[L[nd]!=MO]; nn=len(nd); col=np.zeros((n,NA,3),np.float16); Q=np.zeros((n,NA),np.float32); Tt=np.zeros((n,NA),np.float16); nc=np.zeros((nn,NA,3),np.float32)
    def put(a,im,sp_,uv): col[:,a]=np.log(lin(take(im,uv))); Tt[:,a]=take(sp_,uv)[:,0]; nc[:,a]=np.log(lin(take(cv2.GaussianBlur(im,(0,0),1.8),uv[nd])))
    for a,nm in enumerate(NM[:6]):
        v=VW.View(nm,MV,MF,MW); im,ok,ok0=photo(v); mb=M0 if v.low else M1; uv,dd=v.uv(P,mb); see=v.see(uv,dd,.022,P,mb); f=np.clip((N if nm not in('side','inner') else Na)@FACE[nm],0,1); hn=M0[:,3]>.5; f=np.where(hn,np.abs(Na[:,0]),f) if nm=='side' else f; see=np.where(hn&(Na[:,0]<0),1,see) if nm=='side' else see; g=f**1.5*ss(f,.10,.34)*np.where(np.isin(L,(EIN,EBK)),ss(f,.30,.48),1); q=(prefer(nm,P,N,Wt,L,M0,sg)*see*g*np.where(M0[:,6]>.5,np.clip(rast.samp(ok0,uv)[:,0]*2.5,0,1),rast.samp(ok,uv)[:,0])).astype(np.float32); q[L==MO]=0; Q[:,a]=q; sp_,_,_=spots(im,nm); put(a,im,sp_,uv); say(nm,'쓰이는 칸 %.2f'%((q>.05).mean()))
        if nm=='rear': tm=np.zeros(im.shape[:2],np.uint8); q2=np.r_[v.a,v.a][:,VW.PART.index('tail')]>.5; h=len(v.V); G=np.r_[v.F,v.F[:,::-1]+h]; [cv2.fillConvexPoly(tm,t_,1) for t_ in np.round(v.Q[G[q2[G].all(1)]][:,:,:2]).astype(np.int32)]; tm=cv2.GaussianBlur(cv2.dilate(tm,np.ones((25,25),np.uint8)).astype(np.float32),(0,0),2); Q[:,a]*=np.where(M0[:,6]>.5,1,1-rast.samp(tm,uv)[:,0])      # 꼬리의 얼룩이 엉덩이에 묻지 않게
        if nm=='rear': k=(np.isin(L,(TOR,TAI))&(P[:,2]<-.55)&(np.abs(P[:,0])<.20)&(P[:,1]>1.75)&(P[:,1]<2.86)&(M0[:,6]<.3)); u2=uv+np.where(P[:,:1]<0,-1,1)*np.array(SHIFT,float); Q[:,6]=(k*.30*ss(-N[:,2],.25,.65)*ss(P[:,1],2.26,2.40)*rast.samp(ok,u2)[:,0]).astype(np.float32); put(6,im,sp_,u2)
        if nm=='inner':
            for b,sh in enumerate(SHIN): u2=uv+np.array(sh,float); Q[:,7+b]=((.26-.06*b)*np.isin(L,(FLI,HLI))*v.see(u2,dd,.022,P,mb)*np.clip(-Na[:,0]*1.5+.2,0,1)*rast.samp(ok,u2)[:,0]).astype(np.float32); put(7+b,im,sp_,u2)
    A=ao(P[nd],N[nd]); say('그늘'); np.savez(W+'sampled.npz',col=col,Q=Q,T=Tt,nd=nd,nc=nc,ao=A); say('저장')
def spot(h,S=1024,seed=7,p=50,n=7000):
    """사진 한 조각의 결을 끝없이 이어지는 무늬로: 작은 조각들을 부드러운 가장자리로 겹겹이 흩뿌린다(대비가 줄지 않게 나눈다)"""
    r=np.random.RandomState(seed); a,b=h.shape[:2]; p=min(p,a-2,b-2); h=h-h.mean((0,1)); w=(np.outer(np.hanning(p),np.hanning(p))[...,None]**1.5).astype(np.float32); q=np.zeros((S,S,3),np.float32); g=np.zeros((S,S,1),np.float32)
    for i in range(n): y,x=r.randint(0,a-p),r.randint(0,b-p); u,v=r.randint(0,S,2); I=np.ix_((u+np.arange(p))%S,(v+np.arange(p))%S); q[I]+=h[y:y+p,x:x+p]*w; g[I]+=w*w
    q/=np.sqrt(np.maximum(g,1e-6)); return (q*(h.std()/q.std())).astype(np.float32)
def main(S=2048):
    t0=time.time(); say=lambda *a: print(*a,'%.1fs'%(time.time()-t0),flush=True); T=np.load(W+'texel_%d.npz'%S); m,P,L,sg=T['m'],T['P'],T['L'],T['s'].astype(np.float32); N=T['Nl']*.5+T['Nh']*.5; N/=np.linalg.norm(N,axis=1,keepdims=True); n=len(P); Na=N.copy(); Na[:,0]*=sg
    d=np.load(W+'sampled.npz'); col=d['col'].astype(np.float32); Q=d['Q']; Tt=d['T'].astype(np.float32); nd=d['nd']; nc=d['nc'].copy(); Ao=d['ao']; nq=Q[nd]; nn=len(nd); say('읽기 마디',nn)
    # ---- 빛: 크림색 줄의 밝기가 법선을 따라 어떻게 달라지는지, 그리고 같은 자리를 본 두 사진의 차이
    hide=np.isin(L[nd],(TOR,NEK,STR,FLO,HLO))&(P[nd,1]>1.7); t=Tt[nd]; rows=[];rhs=[];wts=[]; H=shfit(Na[nd]); k6=H.shape[1]; lum=nc@Y
    for a in range(5):
        if NM[a]=='below': pass
        q=(nq[:,a]>.12)&(t[:,a]<.12)&hide&(N[nd,1]>-.35)
        if q.sum()<50: continue
        R=np.zeros((q.sum(),5*k6+1),np.float32); R[:,a*k6:(a+1)*k6]=H[q]; R[:,-1]=1; rows.append(R); rhs.append(lum[q,a]); wts.append(np.full(q.sum(),.35))
        for b in range(a):
            q=(nq[:,a]>.12)&(nq[:,b]>.12)&(t[:,a]<.2)&(t[:,b]<.2)
            if q.sum()<50: continue
            R=np.zeros((q.sum(),5*k6+1),np.float32); R[:,a*k6:(a+1)*k6]=H[q]; R[:,b*k6:(b+1)*k6]=-H[q]; rows.append(R); rhs.append(lum[q,a]-lum[q,b]); wts.append(np.full(q.sum(),1.0)); print('  겹친 크림색',NM[a],NM[b],q.sum(),'밝기 차이 %.2f'%np.median(lum[q,a]-lum[q,b]))
    A=np.concatenate(rows); b_=np.concatenate(rhs); w_=np.concatenate(wts); reg=np.eye(5*k6+1)*6.0; reg[-1,-1]=0
    for it in range(4): r_=(A*w_[:,None]); sol=np.linalg.solve(r_.T@A+reg,r_.T@b_); e_=np.abs(A@sol-b_); w_=np.concatenate(wts)/(1+(e_/.15)**2)
    HT=shfit(Na); say('빛'); so=sol[:-1].reshape(5,k6)
    for a in range(NA):
        s_=so[a if a<5 else 2 if NM[a]=='rump' else 0]; q=.78*(HT@s_); q=np.clip(q,-.55,.40); print('  ',NM[a],'지운 빛 5%%/50%%/95%%',np.round(np.percentile(q[Q[:,a]>.1],[5,50,95]),2) if (Q[:,a]>.1).any() else '-'); col[:,a]-=q[:,None].astype(np.float32); nc[:,a]-=q[nd][:,None].astype(np.float32)
    la=-.55*np.log(np.clip(Ao,.35,1)).astype(np.float32); la-=.55*-np.log(.93); nc+=np.clip(la,0,.50)[:,None,None]; print('   그늘진 곳을 밝힌 만큼 50%%/95%%/99%% %s'%np.round(np.percentile(la,[50,95,99]),2))
    for a in range(NA):      # 사진끼리의 색(크림색과 갈색 따로)을 옆 사진에 맞춘다
        if NM[a] in('side','inner'): continue
        q=(nq[:,a]>.10)&(nq[:,0]>.10)
        for nm_,k in (('크림',(t[:,a]<.15)&(t[:,0]<.15)),('갈색',(t[:,a]>.8)&(t[:,0]>.8))):
            k=k&q; print('  ',NM[a],nm_,k.sum(),np.round(np.median(nc[k,a]-nc[k,0],0),2) if k.sum()>40 else '')
    # ---- 사진 고르기
    e=graph(P[nd],N[nd],None,sg[nd]); q=np.maximum(nq,1e-4); best=q.max(1,keepdims=True); Dc=np.minimum(.42*np.log(best/q),3.0)+np.where(nq<.012,3.0,0); un=best[:,0]<.02; Dc[un]=0; force=(L[nd]==NEK); Dc[:,1]=np.where(force,50,Dc[:,1]); sr=(sg[nd]<0); lab=expand(Dc.astype(float),nc.astype(float),e,np.full(len(e),.50),np.where(un,0,q.argmax(1))); print('고른 사진',{NM[a]:int((lab==a).sum()) for a in range(NA)}); say('자르기')
    cut=lab[e[:,0]]!=lab[e[:,1]]; i,j=e[:,0],e[:,1]; r=np.arange(nn); dl=.5*((nc[i,lab[i]]-nc[i,lab[j]])+(nc[j,lab[i]]-nc[j,lab[j]])); both=(nq[i,lab[j]]>.01)&(nq[j,lab[i]]>.01); ci,cj=nc[i,lab[i]],nc[j,lab[j]]; pl=lambda q,h:(q[:,2]-q[:,0]<np.where(P[nd[h],1]<1.35,1.25,.62))&(q@Y>np.log(.085)); on=(nq[i,lab[i]]>.01)&(nq[j,lab[j]]>.01)&pl(ci,i)&pl(cj,j); lim=np.where(on,1.3,.5)[:,None]; dl=np.where(on[:,None],(ci-cj)*.95,np.where(both[:,None],dl,0)); dl=np.where(cut[:,None],np.clip(dl,-lim,lim),0)      # (둘이 함께 본 자리가 없는 솔기는, 둘 다 옅은 털일 때 색의 차이 그대로)
    print('솔기의 마디 짝',cut.sum(),'색 차이(절대값) 50%%/90%% %s'%np.round(np.percentile(np.abs(dl[cut]).mean(1),[50,90]),2))
    G=sp.coo_matrix((np.ones(len(e)),(i,j)),(nn,nn)).tocsr(); G=G+G.T; Lp=sp.diags(np.asarray(G.sum(1)).ravel())-G; rh=np.stack([np.bincount(i,-dl[:,c],nn)+np.bincount(j,dl[:,c],nn) for c in range(3)],1); sv=sl.splu((Lp+sp.identity(nn)*.0025).tocsc()); g=np.stack([sv.solve(rh[:,c]) for c in range(3)],1); g=np.clip(g,-.65,.65); say('색 잇기')
    # ---- 마디에서 칸으로
    tr=cKDTree(np.c_[P[nd],N[nd]*.02,sg[nd]*np.where(L[nd]==STR,.03,0)]); dq,iq=tr.query(np.c_[P,N*.02,sg*np.where(L==STR,.03,0)],k=6,workers=4); ww=np.exp(-.5*(dq/.0048)**2)+1e-12; ww/=ww.sum(1,keepdims=True); C=np.zeros((n,3),np.float32); Tc=np.zeros(n,np.float32); cf=np.zeros(n,np.float32); wl=np.zeros((n,NA),np.float32)
    for a in range(NA): wl[:,a]=((lab[iq]==a)*ww).sum(1)*(Q[:,a]>.004)
    wl=wl**2; s_=wl.sum(1); wl/=np.maximum(s_,1e-9)[:,None]; gt=(g[iq]*ww[...,None]).sum(1)
    for a in range(NA): C+=wl[:,a:a+1]*col[:,a]; Tc+=wl[:,a]*Tt[:,a]; cf+=wl[:,a]*np.clip(Q[:,a]/.06,0,1)
    C+=gt.astype(np.float32)+(np.clip(la,0,.50)[iq]*ww).sum(1)[:,None]; cf[s_<1e-8]=0; say('칸으로')
    # ---- 어느 사진에도 없는 곳: 둘레의 색이 겉면을 따라 번진다
    kn=cf[nd]; pale=np.where(np.isin(L[nd],(HOF,SOL)),1,.02+.98*(1-ss(Tc[nd],.10,.45))); base=C[nd]; er=np.isin(L[nd],(EIN,EBK)); pale=np.maximum(pale,(1-ss(base[:,2]-base[:,0],.45,.90))*ss(base@Y,np.log(.10),np.log(.20))); pale=np.where(er,ss(base@Y,np.log(.22),np.log(.36)),pale); A_=Lp+sp.diags(kn*3.0*pale+1e-5); F_=sl.splu(A_.tocsc()); pr=np.where(er[:,None],np.median(base[er&(kn>.5)&(pale>.8)],0),np.median(base[~er&(kn>.5)&(pale>.8)],0)); fill=np.stack([F_.solve(kn*3.0*pale*base[:,c]+1e-5*pr[:,c]) for c in range(3)],1); q=ss(cf,.05,.85)[:,None]      # (옅은 털의 색만 번진다. 귀는 검은 털만 빼고 제 색이)
    im=cv2.imread(U+'front.png').astype(np.float32); lg=np.log(lin(im)); lg-=np.log(lin(cv2.GaussianBlur(im,(0,0),7.0))); hair=spot(lg[1645:1745,651:680],p=26,n=26000); an=np.abs(N)**5; an/=an.sum(1,keepdims=True); an/=np.sqrt((an**2).sum(1,keepdims=True)); tx=np.pad(hair,((0,1),(0,1),(0,0)),'wrap'); f=lambda a,b: rast.samp(tx,np.c_[(a/.00268)%1024,(b/.00268)%1024]); x,y,z=P.T; gr=f(z*sg,-y)*an[:,:1]+f(z*sg+.31,x+.17)*an[:,1:2]+f(x+.4,-y+.2)*an[:,2:]; say('잔털')
    C=C*q+((fill[iq]*ww[...,None]).sum(1)+gr*.9*np.where(np.isin(L,(HOF,SOL)),.2,np.where(np.isin(L,(EIN,EBK)),.30,1))[:,None])*(1-q); Tc=Tc*q[:,0]; say('번짐')
    print('값 없음',int((~np.isfinite(C).all(1)).sum())); np.savez(W+'coat.npz',C=C.astype(np.float32),T=Tc.astype(np.float16),cf=cf.astype(np.float16),lab=wl.argmax(1).astype(np.uint8)); draw(m,C,S); say('끝')
def draw(m,C,S,name='coat'):
    q=np.zeros((S,S,3),np.float32); q[m]=np.exp(np.minimum(C,0)); i=edt(~m,return_distances=False,return_indices=True); q=q[i[0],i[1]]; im=(np.clip(q,0,1)**(1/2.2)*255+.5).clip(0,255).astype(np.uint8); cv2.imwrite(W+name+'.png',im); cv2.imwrite(O+name+'.jpg',cv2.resize(im,(1400,1400),interpolation=cv2.INTER_AREA),[1,90])
def labels(S=2048):
    """고른 사진을 색으로"""
    T=np.load(W+'texel_%d.npz'%S); c=np.array([(90,160,255),(255,150,60),(80,220,80),(230,90,230),(60,220,240),(160,160,160),(40,40,200),(200,200,60),(60,120,120)],np.float32)/255; d=np.load(W+'coat.npz'); x=d['C']@Y; draw(T['m'],np.log(np.clip(c[d['lab']]**2.2*np.exp(x)[:,None]*3.0,1e-3,1)),S,'lab')
if __name__=='__main__':
    if 'cut' not in sys.argv: sample()
    main(); labels()
