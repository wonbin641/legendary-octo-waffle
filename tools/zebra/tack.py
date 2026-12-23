"""걷는 영상의 안장과 고삐: 적갈색 가죽 안장(앞가지·뿔·앉는 자리·뒷가지), 깔개, 치맛자락, 발걸이, 뱃대끈, 은장식과 가죽끈, 재갈 고리와 고삐.
   몸의 겉면을 따라 짓고 같은 뼈에 맨다. 점의 색은 M(빨강·초록·파랑·윤기). SH는 영상에서보다 뒤로 물린 만큼(타는 사람의 자리에 맞춤)."""
from place import W, O
import numpy as np, sys, bones as BN, body as B, weights as WT, final as FN
from scipy.interpolate import RegularGridInterpolator as RG, PchipInterpolator as PC
from scipy.spatial import cKDTree
nz=FN.nz; ss=B.ss; SH=-.055; IX=BN.IX
LE=(101,55,38); LD=(70,38,28); DK=(52,32,26); PALE=(176,158,140); FL=(164,148,110); ST=(158,158,154); BR=(72,42,32)
class Skin:
    """몸통의 단면: (앞뒤 z, 등줄기에서 잰 길이 s) -> 겉면의 점과 바깥쪽"""
    def __init__(o):
        from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
        d=np.load(W+'mid.npz'); V,F=d['V'].astype(np.float32),d['F']; sc=rs.EmbreeScene(); TriangleMesh(sc,V[F]); zs=np.arange(-.60,.505,.01); th=np.radians(np.arange(.5,176,1.5)); Z,T=np.meshgrid(zs,th,indexing='ij'); D=np.stack([np.sin(T),np.cos(T),0*T],-1).reshape(-1,3).astype(np.float32); C=np.stack([0*Z+.0006,0*Z+1.08,Z],-1).reshape(-1,3).astype(np.float32); r=sc.run(C,D,output=1); t=np.where(r['primID']>=0,r['tfar'],np.nan).reshape(Z.shape)
        for i in range(len(zs)): k=np.isfinite(t[i]); t[i]=np.interp(th,th[k],t[i][k])
        from scipy.ndimage import gaussian_filter as gf; t=gf(t,(1.6,1.2),mode='nearest'); P=C.reshape(Z.shape+(3,))+D.reshape(Z.shape+(3,))*t[...,None]; P[:,0,0]=0; s=np.concatenate([np.zeros((len(zs),1)),np.cumsum(np.linalg.norm(np.diff(P,axis=1),axis=2),1)],1); o.sm=float(s[:,-1].min()); S=np.arange(0,1.05,.01); Q=np.stack([[np.interp(S,s[i],P[i,:,k]) for k in range(3)] for i in range(len(zs))]).transpose(0,2,1); dz=np.gradient(Q,axis=0); ds=np.gradient(Q,axis=1); N=nz(np.cross(ds,dz)); N=np.where((N*(Q-[0,1.08,0]*np.array([0,1,0]))).sum(-1,keepdims=True)*0+np.sign((N*(Q-np.stack([0*Q[...,0],0*Q[...,0]+1.08,Q[...,2]],-1))).sum(-1,keepdims=True))<0,-N,N); o.p=RG((zs,S),Q,bounds_error=False,fill_value=None); o.n=RG((zs,S),N,bounds_error=False,fill_value=None)
    def at(o,z,s,off=0.0): q=np.stack(np.broadcast_arrays(z,s),-1); n=nz(o.n(q)); return o.p(q)+n*np.asarray(off)[...,None],n
class Tack:
    def __init__(o): o.V=[];o.F=[];o.M=[];o.R=[];o.n=0; o.sk=Skin()
    def add(o,V,F,M,rigid=1.0):
        V=np.asarray(V,float); n=len(V); M=np.asarray(M,float); M=np.tile(M,(n,1)) if M.ndim==1 else M; o.V.append(V); o.F.append(np.asarray(F,int)+o.n); o.M.append(M); o.R.append(np.broadcast_to(np.asarray(rigid,float),(n,)).copy()); o.n+=n
    def grid(o,P,M,close=False,rigid=1.0,flip=False):
        a,b=P.shape[:2]; i=np.arange(a*b).reshape(a,b); j=np.roll(i,-1,1) if close else i[:,1:]; i0=i if close else i[:,:-1]; q=[i0[:-1],i0[1:],j[1:],j[:-1]]; F=np.r_[np.stack([q[0],q[1],q[2]],-1).reshape(-1,3),np.stack([q[0],q[2],q[3]],-1).reshape(-1,3)]; F=F[:,::-1] if flip else F; M=np.broadcast_to(M,(a,b,4)).reshape(-1,4) if np.ndim(M)!=2 else M; o.add(P.reshape(-1,3),F,M,np.broadcast_to(rigid,(a,b)).reshape(-1))
    def sheet(o,z,s,off,th,col,edge,rigid=1.0,face=True):
        """겉면을 덮는 판: z, s는 격자(가로 x 세로), 바깥으로 off, 두께 th. 둘레는 안으로 접힌다"""
        P,n=o.sk.at(z,s,off); a,b=z.shape; o.grid(P,col,rigid=rigid,flip=face)
        ring=[(i,b-1) for i in range(a)]; L=[(0,j) for j in range(b)]; Rr=[(a-1,j) for j in range(b)]
        for w,fl in ((L,face),(ring,not face),(Rr,not face)):
            I=np.array(w); top=P[I[:,0],I[:,1]]; bot=top-n[I[:,0],I[:,1]]*th; o.grid(np.stack([top,bot]),np.r_[edge],rigid=rigid if np.ndim(rigid)==0 else rigid[I[:,0],I[:,1]][None].repeat(2,0),flip=fl)
    def tube(o,P,r,k,M,rigid=1.0,flat=1.0,up=None,cap=True):
        P=np.asarray(P,float); r=np.broadcast_to(np.asarray(r,float),(len(P),)); t=nz(np.gradient(P,axis=0)); u=np.array([0,1.0,0]) if up is None else np.asarray(up,float); a=np.broadcast_to(u,P.shape); e=nz(np.cross(a,t)); e2=np.cross(t,e); th=np.arange(k)/k*2*np.pi; G=P[:,None]+(e[:,None]*np.cos(th)[None,:,None]*flat+e2[:,None]*np.sin(th)[None,:,None])*r[:,None,None]; o.grid(G,np.r_[M],close=True,rigid=np.broadcast_to(np.asarray(rigid,float).reshape(-1,1) if np.ndim(rigid) else rigid,G.shape[:2]))
        if cap:
            for q,f in ((0,False),(-1,True)): F=[(k,(j+1)%k,j) if f else (k,j,(j+1)%k) for j in range(k)]; o.add(np.r_[G[q],P[q][None]],F,M,np.asarray(rigid)[q] if np.ndim(rigid) else rigid)
    def disc(o,c,n,r,h,M,k=12,rigid=1.0):
        n=nz(np.asarray(n,float)); e=nz(np.cross(n,[.1,.9,.2])); e2=np.cross(n,e); th=np.arange(k)/k*2*np.pi; q=lambda a,b: c+n*b+(e*np.cos(th)[:,None]+e2*np.sin(th)[:,None])*a; o.grid(np.stack([q(r,0),q(r*.96,h*.6),q(r*.6,h)]),np.r_[M],close=True,rigid=rigid,flip=True); o.add(np.r_[q(r*.6,h),(c+n*h*1.15)[None]],[(k,j,(j+1)%k) for j in range(k)],M,rigid)
    def ribbon(o,P,side,wd,th,M,rigid=1.0,nm=None):
        """가죽끈: 길이 P, 너비 방향 side"""
        P=np.asarray(P,float); S=np.broadcast_to(np.asarray(side,float),P.shape); S=nz(S); n=nz(np.cross(nz(np.gradient(P,axis=0)),S)); h=np.broadcast_to(np.asarray(wd,float),(len(P),))[:,None]*.5; G=np.stack([P-S*h+n*th,P+S*h+n*th,P+S*h,P-S*h],1); o.grid(G,np.r_[M],close=True,rigid=np.broadcast_to(np.asarray(rigid,float).reshape(-1,1) if np.ndim(rigid) else rigid,G.shape[:2]))
C=lambda c,g=.35: np.r_[np.array(c,float)/255,g]
def corner(s,S,r): t=np.clip((s-(S-r))/r,0,1); return r*(1-np.sqrt(np.maximum(1-t*t,0)))
def build(fine=1.0):
    o=Tack(); K=lambda n: max(int(round(n*fine)),2); sk=o.sk
    # 깔개와 치맛자락
    for off,th,z1,z0,Sm,r1,r0,c,ce in ((.013,.013,.400,-.430,.405,.09,.13,FL,FL),(.024,.011,.388,-.418,.392,.09,.13,LE,LD)):
        s=np.linspace(0,Sm,K(18)); s[-2 if len(s)>3 else -1]=Sm-.0025 if len(s)>3 else Sm; u=np.linspace(0,1,K(34)); zf=z1+SH-corner(s,Sm,r1)-.03*(1-np.minimum(s/.12,1))**2; zr=z0+SH+corner(s,Sm,r0)+.03*(1-np.minimum(s/.12,1))**2; Z=zf[None]*(1-u[:,None])+zr[None]*u[:,None]; S=np.broadcast_to(s,Z.shape); ed=np.minimum.reduce([(zf[None]-Z),(Z-zr[None]),(Sm-S)]); m=np.stack([np.full(Z.shape,v/255) for v in c]+[np.full(Z.shape,.34 if c is LE else .02)],-1)
        if c is LE: k=ss(ed,.010,.024)[...,None]; m[...,:3]=m[...,:3]*k+np.array(LD)/255*(1-k); q=ss(Z,-.36,-.44)[...,None]*ss(S,.20,.34)[...,None]; m[...,:3]=m[...,:3]*(1-.35*q)+np.array((150,98,66))/255*.35*q
        o.sheet(Z,S,np.full(Z.shape,off),th,m,C(ce,.05 if c is FL else .3))
    # 옆판 둘(앉는 자리 밑과 뒤): 겹쳐진 가죽
    for z1,z0,s0,Sm,r1,r0,off in ((.10,-.375,.06,.235,.05,.11,.033),(.330,.090,.05,.300,.07,.05,.034)):
        s=np.linspace(s0,Sm,K(9)); u=np.linspace(0,1,K(14)); zf=z1+SH-corner(s,Sm,r1); zr=z0+SH+corner(s,Sm,r0); Z=zf[None]*(1-u[:,None])+zr[None]*u[:,None]; S=np.broadcast_to(s,Z.shape); ed=np.minimum.reduce([(zf[None]-Z),(Z-zr[None]),(Sm-S)]); k=ss(ed,.004,.014)[...,None]; m=np.concatenate([np.array(LE)/255*k*1.04+np.array(DK)/255*(1-k),np.full(Z.shape+(1,),.4)],-1); o.sheet(Z,S,np.full(Z.shape,off),.010,m,C(LD))
    # 앉는 자리: 앞가지(불룩), 낮은 가운데, 뒷가지
    z=np.array([.335,.322,.300,.270,.235,.200,.165,.120,.060,.0,-.060,-.120,-.170,-.210,-.240,-.262,-.278,-.290,-.296,-.306,-.316]); yt=np.array([1.470,1.540,1.582,1.598,1.592,1.562,1.527,1.500,1.486,1.480,1.480,1.486,1.500,1.526,1.556,1.586,1.606,1.614,1.608,1.556,1.478]); sw=np.array([.10,.130,.155,.170,.175,.168,.150,.135,.135,.145,.158,.168,.172,.172,.170,.166,.160,.152,.146,.140,.135]); bl=np.array([.55,.62,.75,.86,.88,.80,.66,.56,.52,.52,.54,.58,.62,.68,.74,.80,.84,.86,.84,.74,.60]); lipz=np.array([0,0,0,0,0,0,0,0,0,0,0,0,.05,.2,.45,.75,1,1,1,.6,.1])
    zz=np.linspace(z[0],z[-1],K(44)); o_=np.argsort(z); f=lambda v: PC(z[o_],v[o_])(zz); T,SW,BL,LP=f(yt),f(sw),f(bl),f(lipz); q=np.linspace(0,1,K(12)); Pe,_=sk.at(zz+SH,SW,.036); G=np.empty((len(zz),len(q),3)); col=np.empty((len(zz),len(q),4))
    for i in range(len(zz)): a=q*np.pi/2; e=1/np.clip(BL[i],.3,1); x=Pe[i,0]*np.sin(a)**(2/(1+2*BL[i])); y=Pe[i,1]+(T[i]-Pe[i,1])*np.cos(a)**(2/(1+1.6*BL[i])); dish=-.018*(1-(np.clip(q/.5,0,1))**2)*ss(zz[i],.17,.05)*ss(zz[i],-.27,-.18); G[i]=np.c_[x,y+dish,np.full(len(q),zz[i]+SH)-LP[i]*.030*(1-q**2)]; k=LP[i]*ss(.72-q,0,.2); col[i,:,:3]=(np.array(LE)*(1.0-.12*ss(zz[i],.17,.05)*ss(zz[i],-.22,-.12))[...,None] if False else np.array(LE)*(1.06-.16*ss(zz[i],.17,.05)*ss(zz[i],-.22,-.12)))/255*(1-k[:,None])+np.array(PALE)/255*k[:,None]; col[i,:,3]=.55
    o.grid(G,col,flip=True)
    for i,fl in ((0,True),(-1,False)): o.add(np.r_[G[i],[[0,Pe[i,1]-.02,G[i,0,2]]]],[(len(q),j+1,j) if not fl else (len(q),j,j+1) for j in range(len(q)-1)],C(LD))
    # 뿔
    zc=.262+SH; P=[(0,1.578,zc-.004),(0,1.612,zc+.004),(0,1.640,zc+.012)]; o.tube(P,[.027,.0185,.021],K(12),C(LE,.6)); h=np.array([0,1.646,zc+.014]); n=nz(np.array([0,1.0,.22])); e=np.array([1.0,0,0]); e2=np.cross(n,e); th=np.arange(K(14))/K(14)*2*np.pi; r=[(.021,-.010),(.034,-.006),(.0385,.002),(.035,.010),(.020,.0145)]; o.grid(np.stack([h+n*b+(e*np.cos(th)[:,None]+e2*np.sin(th)[:,None])*a for a,b in r]),np.r_[C(LD,.65)],close=True,flip=True); o.add(np.r_[h+n*.0145+(e*np.cos(th)[:,None]+e2*np.sin(th)[:,None])*.020,(h+n*.0155)[None]],[(len(th),j,(j+1)%len(th)) for j in range(len(th))],C(LD,.65))
    half=o.n
    # 다리 가리개와 발걸이(왼쪽)
    s=np.linspace(.23,.60,K(12)); u=np.linspace(-1,1,K(6)); wz=np.interp(s,[.23,.32,.50,.58,.60],[.055,.075,.098,.090,.070]); Z=.055+SH-.010*(s[:,None]-.23)+wz[:,None]*u[None]; S=np.broadcast_to(s[:,None],Z.shape); k=(1-np.abs(u))[None]*np.ones_like(Z); m=np.concatenate([np.array(BR)/255*(.8+.5*ss(k,0,.25))[...,None],np.full(Z.shape+(1,),.25)],-1); o.sheet(Z.T,S.T,(.036+.018*ss(S,.35,.60)).T,.006,m.transpose(1,0,2),C(DK),face=False)
    Pp,_=sk.at(np.full(6,.050+SH),np.linspace(.57,.66,6),.050); Pp[:,0]=np.linspace(Pp[0,0],Pp[0,0]+.012,6); Pp[:,1]=np.linspace(Pp[0,1],Pp[0,1]-.115,6); Pp[:,2]=.050+SH; o.ribbon(Pp,(0,0,1),.042,.006,C(BR,.3)); b=Pp[-1]; w=.058; th=np.linspace(np.pi*1.0,0,K(9)); A=np.array([[b[0]+.004,b[1]-.022+.030*np.sin(t),b[2]+.050*np.cos(t)] for t in th]); A=np.r_[[[A[0,0],A[0,1]-.082,A[0,2]-.004]],A,[[A[-1,0],A[-1,1]-.082,A[-1,2]+.004]]]; o.tube(A,.0075,K(7),C(ST,.75),flat=2.6,up=(1,0,0)); o.tube([[A[0,0],A[0,1],A[0,2]-.006],[A[0,0],A[0,1]-.003,b[2]],[A[-1,0],A[-1,1],A[-1,2]+.006]],.0085,K(7),C(ST,.6),flat=1.0,up=(1,0,0))
    # 뱃대끈(앞): 고리에서 배 밑까지, 뒤의 고리와 늘어진 끈
    s=np.linspace(.345,sk.sm-.004,K(26)); zc=np.interp(s,[.345,.5,.75,1.05],[.285,.292,.300,.300])+SH; P,n=sk.at(zc,s,np.interp(s,[.345,.40,.46],[.030,.016,.0065])); P[-1,0]=0; o.ribbon(P,(0,0,1),np.interp(s,[.345,.42,.55,.70],[.040,.044,.075,.085]),-.005,C(DK,.12),rigid=1-ss(s,.36,.55))
    c,n0=sk.at(np.array([.285+SH]),np.array([.335]),.040); th=np.linspace(0,2*np.pi,K(14)+1); e=np.array([0,0,1.0]); e2=nz(np.cross(n0[0],e)); o.tube(c[0]+(e*np.cos(th)[:,None]+e2*np.sin(th)[:,None])*.030,.0048,K(6),C(ST,.8),up=n0[0],cap=False)
    c,n0=sk.at(np.array([-.170+SH]),np.array([.185]),.047); e2=nz(np.cross(n0[0],e)); o.tube(c[0]+(e*np.cos(th)[:,None]+e2*np.sin(th)[:,None])*.031,.0048,K(6),C(ST,.8),up=n0[0],cap=False); s=np.linspace(.200,.585,K(14)); P,_=sk.at(np.full(len(s),-.170+SH),s,np.interp(s,[.2,.26,.40,.44,.6],[.047,.040,.036,.018,.012])); o.ribbon(P,(0,0,1),.036,-.005,C(LD,.3))
    # 은장식과 가죽끈
    for zc,s0,ln,off in ((.318,.105,.40,.046),(-.290,.105,.30,.046),(-.185,.120,0,.050)):
        c,n0=sk.at(np.array([zc+SH]),np.array([s0]),off); o.disc(c[0],n0[0],.0185,.007,C(ST,.8),K(12))
        for dz in ((-.006,.007) if ln else ()): s=np.linspace(s0+.01,s0+ln*(1.0 if dz<0 else .88),K(10)); P,_=sk.at(zc+SH+dz*(1+2.2*(s-s0)/max(ln,.1))+.004*np.sin(s*24+dz*300),s,np.interp(s,[s0,.36,.42,.6],[off,.042,.020,.012])); o.ribbon(P,(0,0,1),.009,-.003,C(DK,.25))
    # 재갈 고리와 고삐: 입가에서 목 옆을 지나 뿔로
    d=np.load(W+'mid.npz'); V=d['V']; import coat3d; from place import zy; zm,ym=zy(431,333.5); k=np.argmin(np.hypot(V[:,2]-zm,V[:,1]-ym)-V[:,0]*.35); c=V[k]+np.array([.010,0,0]); th=np.linspace(0,2*np.pi,K(14)+1); o.tube(c+np.stack([0*th+.002*np.sin(th),np.sin(th)*.021,np.cos(th)*.021],1),.0038,K(6),C(ST,.8),rigid=0,up=(1,0,0),cap=False); o.rein0=o.n; tr=cKDTree(V[:,1:]); w=[]
    way=np.array([(c[2]-.018,c[1]-.004),(1.10,1.150),(.93,1.205),(.76,1.295),(.60,1.405),(.47,1.500),(.35,1.575),(.262+SH+.03,1.612)]); t=np.linspace(0,1,K(34)); tt=np.r_[0,np.cumsum(np.hypot(*np.diff(way,axis=0).T))]; tt/=tt[-1]; zz=PC(tt,way[:,0])(t); yy=PC(tt,way[:,1])(t); R=[]
    for a,b in zip(zz,yy): j=np.flatnonzero(np.hypot(V[:,2]-a,V[:,1]-b)<.035); R.append(V[j,0].max()+.010 if len(j) else np.nan)
    R=np.array(R); g=np.isfinite(R); R=np.interp(t,t[g],R[g]); R[0]=c[0]; R=np.where(t>.70,R*(1-ss(t,.70,1.0))+.026*ss(t,.70,1.0),R); from scipy.ndimage import gaussian_filter1d as gf; R=np.maximum(gf(R,2.0*fine),R-.004); R[0]=c[0]; P=np.c_[R,yy,zz]; o.ribbon(P,np.gradient(P,axis=0)[:, [0,2,1]]*np.array([0,1,-1])+1e-9,.017,-.004,C(DK,.3),rigid=ss(t,.80,1.0))
    return o,half
def finish(o,name,n=None):
    V=np.concatenate(o.V); F=np.concatenate(o.F); M=np.concatenate(o.M); R=np.concatenate(o.R); d=np.load(W+'mid.npz'); BV,BW=d['V'].astype(float),d['W'].astype(float); r=.5*(1-ss(BV[:,0],0,.09))
    for b in FN.LB: q=BW[:,b]*r; BW[:,b]-=q; BW[:,FN.SWAP[b]]+=q
    dd,i=cKDTree(BV).query(V,k=8); w=1/(dd+.004)**2; w/=w.sum(1,keepdims=True); near=(BW[i]*w[...,None]).sum(1); legs=[IX[a+'_l'] for a in ('scap','hum','elb','fore','car','thigh','stif','shank')]
    rg=np.zeros(BN.NB); rg[IX['chest']]=.52; rg[IX['loin']]=.48; Wt=rg[None]*R[:,None]+near*(1-R[:,None]); P=V[F]; fn=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0])
    # 부드러운 겉면의 방향: 같은 자리의 점끼리, 45도 안에서만
    q=np.round(V*20000).astype(np.int64); _,g=np.unique(q,axis=0,return_inverse=True); g=g.reshape(-1); C_=np.repeat(np.arange(len(F)),3); vi=F.ravel(); u=nz(fn); acc={}; key=g[vi]; od=np.argsort(key,kind='stable'); st=np.r_[0,np.flatnonzero(np.diff(key[od]))+1,len(od)]; CN=np.empty((len(vi),3))
    for a,b in zip(st[:-1],st[1:]): j=od[a:b]; U_=u[C_[j]]; k=(U_@U_.T)>.64; CN[j]=nz(k@fn[C_[j]]+1e-12)
    key=np.c_[vi,np.round(CN*200).astype(np.int64)]; _,ii,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1); vs=vi[ii]; D=dict(V=V[vs],N=CN[ii],T=nz(np.cross(CN[ii],[.31,.7,.2])),w=np.ones(len(vs)),U=np.c_[V[vs,2]*3+V[vs,0]*1.3,V[vs,1]*3-V[vs,0]*.7],W=Wt[vs],M=M[vs]); F=inv.reshape(-1,3); from paint import ao; A=ao(D['V'],D['N'],24,.16); D['M'][:,:3]*=(.45+.55*A)[:,None]
    m={k:v.copy() for k,v in D.items()}
    for k in 'VNT': m[k][:,0]*=-1
    m['w']*=-1; m['W']=D['W'][:,FN.SWAP]; al=FN.join(D,m); af=np.r_[F,F[:,::-1]+len(D['V'])]; return FN.pack(al,af,name)
if __name__=='__main__':
    out=[]
    for i,f in enumerate((1.0,.45)): o,_=build(f); out.append(finish(o,'안장 %d'%i))
    FN.write(W+'tack.bin',out); np.savez(W+'tack.npz',**{'%s%d'%(k,i):v for i,(D_,F_) in enumerate(out) for k,v in list(D_.items())+[('F',F_)]})
