"""가죽 그림 세 장: 털(밝기: 털 결, 파랑 차: 줄무늬까지의 거리, 빨강 차: 그늘), 바탕색, 결(기울기 둘 + 젖은 정도).
   그림의 칸마다 정밀한 겉면의 자리를 찾고, 영상에서 읽은 줄무늬를 그 자리에서 바로 읽는다(안 보이는 곳은 coat3d가 이어 그린 값)."""
from place import W, O, zy, uv as px
import numpy as np, cv2, time, sys, rast, body as B, coat3d as C3, coat2d as C2, relief as RL, unfold as U
from scipy.spatial import cKDTree
ss=B.ss; S=2048; MM=6.0      # 줄무늬 가장자리까지의 거리를 적는 폭(mm)
nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9)
def pad(im,m,n=10):
    """펼친 조각 밖으로 가장 가까운 칸의 값을"""
    from scipy.ndimage import distance_transform_edt as edt; i=edt(~m,return_distances=False,return_indices=True); return im[i[0],i[1]]
def texel(S=S):
    d=np.load(W+'near_uv.npz'); V,F,N,L,q=[d[k] for k in ('V','F','N','L','uv')]; h=np.load(W+'half.npz'); HV,HF,HN=h['V'].astype(np.float32),h['F'].astype(np.int64),h['N']; c=np.load(W+'coat3d.npz'); p=q.reshape(-1,2)*[S,-S]+[0,S]-.5; T=np.arange(len(p)).reshape(-1,3); tid,_,bc=rast.raster(np.c_[p,np.zeros(len(p))],T,S,S); m=tid>=0; f=tid[m]; b=np.c_[bc[m],1-bc[m].sum(1)].astype(np.float32); P=(V[F[f]].astype(np.float32)*b[...,None]).sum(1); Nl=nz((N[F[f]].astype(np.float32)*b[...,None]).sum(1))
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; sc=rs.EmbreeScene(); TriangleMesh(sc,HV[HF]); off=.008; r=sc.run((P+Nl*off).astype(np.float32),(-Nl).astype(np.float32),output=1); ok=(r['primID']>=0)&(r['tfar']<.024); pi=np.where(ok,r['primID'],0); hb=np.c_[1-r['u']-r['v'],r['u'],r['v']].astype(np.float32); hf=HF[pi]; Nh=nz((HN[hf]*hb[...,None]).sum(1)); ok&=(Nh*Nl).sum(1)>.2; Ph=np.where(ok[:,None],(HV[hf]*hb[...,None]).sum(1),P); Nh=np.where(ok[:,None],Nh,Nl); u=np.where(ok,(c['u'][hf]*hb).sum(1),0)
    if not ok.all(): i=np.flatnonzero(~ok); k=cKDTree(HV).query(P[i],workers=4)[1]; u[i]=c['u'][k]
    print('칸 %d, 겉면에 닿은 비율 %.4f'%(m.sum(),ok.mean())); return dict(m=m,f=f,P=Ph.astype(np.float64),Nl=Nl,Nh=Nh,u=u.astype(np.float32),L=L[f]),d
def grads(d):
    """삼각형마다 그림의 u, v가 늘어나는 기울기(칸/m)와 접선"""
    V,F,q=d['V'].astype(float),d['F'],d['uv']; P=V[F]; e1=P[:,1]-P[:,0]; e2=P[:,2]-P[:,0]; n=np.cross(e1,e2); a=np.maximum((n*n).sum(1),1e-20)[:,None]; g1=np.cross(e2,n)/a; g2=np.cross(n,e1)/a; d1=q[:,1]-q[:,0]; d2=q[:,2]-q[:,0]; gu=g1*d1[:,:1]+g2*d2[:,:1]; gv=g1*d1[:,1:]+g2*d2[:,1:]; D=d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]; D=np.where(np.abs(D)<1e-14,1e-14,D)[:,None]; tu=(e1*d2[:,1:]-e2*d1[:,1:])/D; tv=(e2*d1[:,:1]-e1*d2[:,:1])/D; return gu,gv,nz(tu),nz(tv),np.sqrt(np.abs(D[:,0])/np.maximum(np.sqrt(a[:,0]),1e-12))
def hairs(P,N,L):
    """털이 눕는 쪽: 몸은 뒤로, 목은 뒤아래로, 다리는 아래로, 얼굴은 이마의 가마에서 코로·뺨으로, 귀는 끝으로"""
    x,y,z=P.T; h=np.zeros_like(P); h[:]=(0,-.30,-1); nk=ss(z,.45,.75)[:,None]; h=h*(1-nk)+np.array([.05,-.72,-.70])*nk; br=(ss(z,.62,.74)*(1-ss(y,1.10,1.25)))[:,None]; h=h*(1-br)+np.array([0,-1,.0])*br; th=(ss(-z,.42,.72)*(1-ss(y,1.05,1.28)))[:,None]; h=h*(1-th)+np.array([.05,-1,-.32])*th; lg=((1-ss(y,.66,.90))*((z>.42)|(z<-.5)))[:,None]; h=h*(1-lg)+np.array([0,-1,-.12])*lg
    hd=(L==U.HEAD); a=np.array([.55*0,-.80,.62]); b=np.array([.10,-.55,-.80]); k=ss(x,.055,.095)[:,None]*ss(1.52-z,-.10,.12)[:,None]; up=ss(y,1.53,1.60)[:,None]; q=(a*(1-k)+b*k)*(1-up)+np.array([.25,.72,-.62])*up; h[hd]=q[hd]; h[L==U.TL]=(0,-.95,-.3); h[L==U.MN]=(0,1,-.25); e=np.array(B.EAR['tip'])-np.array(B.EAR['base']); h[(L==U.EO)|(L==U.EI)]=e/np.linalg.norm(e); h=h-N*(h*N).sum(1,keepdims=True); return nz(h)
def lic(D,noise,n,st):
    """줄기를 따라 번진 잡음"""
    H,W_=noise.shape; X,Y=np.meshgrid(np.arange(W_,dtype=np.float32),np.arange(H,dtype=np.float32)); acc=noise.copy(); w=1.0
    for s in (1,-1):
        x,y=X.copy(),Y.copy()
        for i in range(n): d=cv2.remap(D,x,y,cv2.INTER_NEAREST); x+=s*st*d[...,0]; y+=s*st*d[...,1]; k=.5+.5*np.cos(np.pi*(i+1)/(n+1)); acc+=k*cv2.remap(noise,x,y,cv2.INTER_LINEAR); w+=k
    return acc/w
def sdf(f,m,den,L,big=2):
    """0을 넘나드는 줄까지의 거리(mm, 흰 쪽 +). 티끌은 지운다"""
    g=cv2.resize(f,None,fx=big,fy=big,interpolation=cv2.INTER_CUBIC); b=(g>0).astype(np.uint8)
    for v in (0,1):
        n,l,st,_=cv2.connectedComponentsWithStats((b==v).astype(np.uint8),connectivity=4); sm=st[:,4]<(big*big*(55 if v==0 else 40)); sm[0]=False; b[sm[l]]=1-v
    d=cv2.distanceTransform(b,cv2.DIST_L2,5)-cv2.distanceTransform(1-b,cv2.DIST_L2,5); d=np.where(d>0,d-.5,d+.5)/big; d=cv2.resize(d,(f.shape[1],f.shape[0]),interpolation=cv2.INTER_AREA); return d/den
def ao(P,N,rays=40,far=.50,seed=3):
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; d=np.load(W+'mid.npz'); V,F=d['V'].astype(np.float32),d['F']; T=np.r_[V[F],(V*[-1,1,1])[F[:,::-1]]].astype(np.float32); sc=rs.EmbreeScene(); TriangleMesh(sc,T); n=len(P); acc=np.zeros(n,np.float32); a=np.where(np.abs(N[:,:1])<.9,[[1,0,0]],[[0,1,0]]); t=nz(np.cross(a,N)); b=np.cross(N,t); o=(P+N*.006).astype(np.float32); r=np.random.RandomState(seed)
    for i in range(rays): u=(i+r.rand(n))/rays; ph=2*np.pi*((i*.618034)%1+r.rand(n)*.13); s=np.sqrt(u); q=sc.run(o,(t*(s*np.cos(ph))[:,None]+b*(s*np.sin(ph))[:,None]+N*np.sqrt(1-u)[:,None]).astype(np.float32),output=1); hit=(q['primID']>=0)&(q['tfar']<far); acc+=np.where(hit,1-np.clip(q['tfar']/far,0,1)**.7,0)
    return 1-acc/rays
c_=lambda r,g,b: np.array([r,g,b],np.float32)
_F=None
def _front():
    """얼굴 앞 윤곽: 높이마다 가장 앞의 z"""
    global _F
    if _F is None:
        V=np.load(W+'half.npz')['V']; ys=np.arange(1.08,1.72,.006); _F=(ys,np.array([V[(np.abs(V[:,1]-y)<.005)&(V[:,0]<.05)][:,2].max() for y in ys]))
    return _F
def tint(P,N,L,rs):
    """바탕색(sRGB 0~255)과 줄무늬를 지우는 정도, 젖은 정도: 크림빛 몸, 흰 배와 다리 안쪽, 붉은 콧등, 잿빛 주둥이, 검은 눈가, 귀, 발굽"""
    x,y,z=P.T; n=len(P); u,v=px(z,y); c=np.empty((n,3),np.float32); c[:]=c_(216,204,184); mix=lambda c,k,a: c*(1-a[:,None])+k*a[:,None]; no=np.zeros(n); wet=np.zeros(n)
    white=np.maximum.reduce([ss(-N[:,1],.1,.7)*(y>.55),ss(-N[:,0],.0,.5)*(y<1.0),.75*(1-ss(y,.55,1.0)),.8*(L==U.HEAD)*ss(z,1.18,1.30),.7*ss(-z,.62,.9)*ss(y,1.1,1.3)]); c=mix(c,c_(231,226,216),white*.9); c=mix(c,c_(196,176,146),.35*ss(y,1.20,1.38)*(1-ss(z,.5,.9))*(z>-.6))      # 등은 햇볕과 먼지에 조금 누렇다
    hd=L==U.HEAD; 
    # 콧등의 적갈색 무늬(영상 둘 다): 콧구멍 바로 위에서 콧등 가운데까지, 가장자리가 또렷하다
    dep=np.interp(y,*_front())-z; wv=.006*np.sin(y*95+x*60)+.004*np.sin(y*210-x*130); top=1.345-.55*np.abs(x)-.30*np.maximum(dep,0); nose=hd*(1-ss(dep+.35*np.abs(x)+wv,.043,.060))*(1-ss(y-top+wv,-.012,.012))*ss(y-1.160-.45*np.abs(x)+wv*2,-.012,.034)*(z>1.25); c=mix(c,c_(124,80,58),.90*nose); hl=hd*(1-ss(y,1.24,1.36))*ss(z,1.30,1.42); c=mix(c,c_(206,196,184),.6*hl*(1-nose)); no=np.maximum(no,hd*(1-ss(y+.30*np.abs(x)-.25*np.maximum(dep,0)+.008*np.sin(x*260),1.300,1.340))*(1-ss(dep+.35*np.abs(x),.050,.075))*(z>1.25))
    mt=.0065*np.sin(y*61+x*50+2*np.sin(z*37))*np.sin(z*83+x*70+1.7*np.sin(y*53))+.003*np.sin(z*170-y*140+3*np.sin(x*60)); gr=hd*ss(z,1.33,1.41)*(1-ss(y+.16*(1.45-z)+mt,1.125,1.205)); gr=np.maximum(gr,hd*(1-ss(np.hypot((u-383)/22.0,(v-343)/17.0)+mt*8,.6,1.25))); c=mix(c,c_(92,86,86),.88*gr); no=np.maximum(no,gr); nos=np.array([.055,zy(361.5,334)[1],zy(361.5,334)[0]]); dn=np.linalg.norm((P-nos)*[.6,1,1],axis=1); k=hd*(1-ss(dn,.014,.034)); c=mix(c,c_(64,52,48),.85*k); wet=np.maximum(wet,k*.6); no=np.maximum(no,k)
    s,t,_=RL.lip(y,z); lp=hd*(1-ss(np.abs(s),.004,.017))*(z>1.34)*(y<1.26); c=mix(c,c_(58,48,46),.85*lp); wet=np.maximum(wet,lp*.45); no=np.maximum(no,lp); chin=hd*(s>0)*(z>1.40)*(y<1.2); c=mix(c,c_(104,94,88),.6*chin*ss(z,1.40,1.48)); no=np.maximum(no,chin*1.0)
    e=np.load(W+'half.npz')['eye']; du=(u-B.EYE['uv'][0]); dv=(v-B.EYE['uv'][1]); a=np.radians(-6); p=(du*np.cos(a)+dv*np.sin(a))/11.0; q=(-du*np.sin(a)+dv*np.cos(a)+1.8*p*p-.9)/5.0; r=np.hypot(p,q); k=hd*(x>.05)*(1-ss(r,1.12,1.75)); c=mix(c,c_(30,23,21),.95*k); no=np.maximum(no,hd*(x>.05)*(1-ss(r,1.5,2.0))); k=hd*(x>.05)*(1-ss(np.hypot((p+1.18)/.55,(q-.45)/.50),.45,1.2)); c=mix(c,c_(34,26,23),.9*k); no=np.maximum(no,k); wet=np.maximum(wet,hd*(x>.05)*(1-ss(r,1.0,1.3))*.8)      # 눈가의 검은 살과 눈구석
    # 귀: 잎의 자리(뿌리 0 ~ 끝 1)와 가장자리까지의 거리
    ear=(L==U.EO)|(L==U.EI); i=np.flatnonzero(ear)
    if len(i):
        EP,EU=B.ear_surface(); k=cKDTree(EP).query(P[i],workers=4)[1]; tt=EU[k,0]; R=EP.reshape(-1,420,3); edge=np.r_[R[30:,0],R[30:,-1],R[-1]]; de=cKDTree(edge).query(P[i],workers=4)[0]; inn=L[i]==U.EI; j=rs.rand(len(i)); col=np.empty((len(i),3),np.float32); col[:]=c_(222,213,198)
        fz=cv2.GaussianBlur(rs.randn(64,64).astype(np.float32),(0,0),1.5); phi=EU[k,1]; core=np.exp(-(phi/.62)**2)*ss(tt,.18,.34)*(1-ss(tt,.70,.90)); col=np.where(inn[:,None],col*(1-.80*core[:,None])+c_(52,40,34)*.80*core[:,None],col)
        rim=(1-ss(de,.005,.0125))*ss(tt,.22,.36)*(1-ss(tt,.90,.965)); col=col*(1-.93*rim[:,None])+c_(44,29,22)*.93*rim[:,None]; back=(~inn)*ss(tt,.40,.60)*(1-ss(tt,.86,.94)); col=col*(1-.92*back[:,None])+c_(58,36,26)*.92*back[:,None]; b2=(~inn)*ss(tt,.12,.18)*(1-ss(tt,.24,.30)); col=col*(1-.85*b2[:,None])+c_(66,44,33)*.85*b2[:,None]; tip=ss(tt,.90,.95); col=col*(1-tip[:,None])+c_(236,230,220)*tip[:,None]; c[i]=col; no[i]=1
    hf=(L==U.HF)|(L==U.HH); ring=.5+.5*np.sin(y*900+2*np.sin(x*140)); k=ss(y,.0,.075); hc=c_(118,104,90)*(1-k[:,None])+c_(66,56,50)*k[:,None]; hc=hc*(.93+.10*ring[:,None]); toe=np.where(z>0,ss(z,.665,.705),ss(z,-.795,-.755))*(1-ss(y,.012,.045)); hc=hc*(1-.5*toe[:,None])+c_(178,164,144)*.5*toe[:,None]; sole=hf*ss(-N[:,1],.6,.9); hc=hc*(1-.4*sole[:,None])+c_(92,82,72)*.4*sole[:,None]; c[hf]=hc[hf]; no[hf]=1; band=(~hf)*(1-ss(y,.074,.090)); low=(~hf)*(1-ss(y,.11,.20)); c=mix(c,c_(150,130,112),.75*low); c=mix(c,c_(70,58,50),.9*band*(y<.12)); no=np.maximum(no,band*(y<.12)); fade=hd*(.35+.65*ss(z+.4*y,1.86,2.02)*ss(-(x-.075),-.02,.02))*(1-no); return c.clip(0,255),no,wet,fade      # 얼굴의 줄은 갈색에 가깝다
def ridge(z,R,h=.42):
    """갈기의 줄무늬: 밑동의 반쯤에서 읽은 값(위쪽은 영상에서도 털끝이 섞여 흐리다)"""
    lo=B.mane_lo(z); return C3.at(R['out'],*px(z,lo+h*(B.mane_hi(z)-lo)))
def crest(P,L,st,R):
    """갈기의 위쪽은 아래쪽 줄무늬를 그대로 올린다"""
    i=np.flatnonzero(L==U.MN); z=np.clip(P[i,2],*B.MZ); lo=B.mane_lo(z); h=(P[i,1]-lo)/np.maximum(B.mane_hi(z)-lo,.01); k=ss(h,.34,.46); o=st.copy(); o[i]=st[i]*(1-k)+np.clip(ridge(z,R)*1.6,-1,1)*k; return o
def main():
    t=time.time(); T,d=texel(); m,f,P,Nl,Nh,L=[T[k] for k in ('m','f','P','Nl','Nh','L')]; gu,gv,tu,tv,_=grads(d); rs=np.random.RandomState(11); den=np.sqrt(np.linalg.norm(np.cross(gu,gv),axis=1))*S/1000      # 칸/mm
    print('%.1fs'%(time.time()-t)); full=lambda a: (lambda o:(o.__setitem__(m,a),o)[1])(np.zeros((S,S)+a.shape[1:],np.float32))
    h=hairs(P,Nl.astype(np.float64),L); D=np.c_[(h*gu[f]).sum(1),-(h*gv[f]).sum(1)]*S/1000; D=pad(full(D.astype(np.float32)),m); n1=lic(D,rs.randn(S,S).astype(np.float32),8,1.0); n2=lic(D,cv2.GaussianBlur(rs.randn(S,S).astype(np.float32),(0,0),1.6),9,2.2); q=lambda a: (a-a[m].mean())/a[m].std(); hair=np.clip(q(n1)*.72+q(n2)*.55,-2.4,2.4)*np.where(pad(full(((L==U.HF)|(L==U.HH)).astype(np.float32)),m)>.5,.3,1); print('털 결 %.1fs'%(time.time()-t))
    # 줄무늬
    HV=np.load(W+'half.npz'); R=np.load(W+'coat2d.npz'); R={k:R[k] for k in ('out','c','inn','ci','ff','fh')}; sl=C3.sil(HV['V'].astype(float),HV['F'].astype(int)); fk,ck=C3.known(P,Nh.astype(np.float64),R,sl); st=T['u']*(1-ck)+np.clip(fk*1.15,-1,1)*ck; st=crest(P,L,st,R); col,no,wet,fade=tint(P,Nl.astype(np.float64),L,rs); st=st-.95*(1-ss(P[:,1],.085,.205))*((L!=U.HF)&(L!=U.HH)); st=st*(1-no)+1.0*no;      # 발목은 거의 검다
    F_=pad(full(st.astype(np.float32)),m); dn=pad(full(den[f].astype(np.float32)),m); sd=np.clip(sdf(F_,m,dn,L),-MM,MM)/MM; print('줄무늬 %.1fs'%(time.time()-t))
    sub=np.zeros((S,S),bool); sub[::4,::4]=True; k=sub[m]; A=ao(P[k],Nl[k].astype(np.float64)); a2=np.zeros((S//4,S//4),np.float32); w2=np.zeros_like(a2); a2[m[::4,::4]]=A; w2[m[::4,::4]]=1; a2=cv2.GaussianBlur(a2,(0,0),1.0)/np.maximum(cv2.GaussianBlur(w2,(0,0),1.0),1e-3); a2=pad(a2,w2>.02); AO=cv2.resize(a2,(S,S),interpolation=cv2.INTER_LINEAR); print('그늘 가운데 %.2f 5%% %.2f'%(np.median(A),np.percentile(A,5)),'%.1fs'%(time.time()-t))
    # 큰 결: 가벼운 모델이 놓친 근육과 주름
    o=lambda a: a-Nl*(a*Nl).sum(1,keepdims=True); a,b=nz(o(tu[f])),nz(o(tv[f])); z=np.clip((Nh*Nl).sum(1),.3,1); r=full(np.c_[-(Nh*a).sum(1)/z,-(Nh*b).sum(1)/z].astype(np.float32)); w=m.astype(np.float32); r=np.clip(cv2.GaussianBlur(r*w[...,None],(0,0),1.6)/np.maximum(cv2.GaussianBlur(w,(0,0),1.6),1e-3)[...,None],-1.2,1.2); r=pad(r,m); print('접힌 골 기울기 std %.3f'%r[m].std())
    np.savez(W+'paint.npz',m=m,hair=hair.astype(np.float16),sd=sd.astype(np.float16),ao=AO.astype(np.float16),tint=pad(full(col),m).astype(np.uint8),slope=r.astype(np.float16),wet=pad(full((.5+.5*wet-.5*fade).astype(np.float32)),m).astype(np.float16)); print('저장 %.1fs'%(time.time()-t))
def ycc(Y,Cb,Cr): return np.stack([Y+1.402*Cr,Y-.344136*Cb-.714136*Cr,Y+1.772*Cb],-1)
def pictures(out):
    """게임이 읽는 webp 셋"""
    d=np.load(W+'paint.npz'); q=lambda k: d[k].astype(np.float32); rgb=ycc(128+q('hair')*18,q('sd')*44,(q('ao')*2-1)*38).clip(0,255).round().astype(np.uint8); w=lambda n,a,ql: cv2.imwrite(out+'/'+n+'.webp',a[...,::-1],[cv2.IMWRITE_WEBP_QUALITY,ql]); w('zebra_coat',rgb,94); hf=lambda a: cv2.resize(a.astype(np.float32),(S//2,S//2),interpolation=cv2.INTER_AREA); w('zebra_tint',hf(d['tint']).round().astype(np.uint8),94); g=hf(q('slope')); n=1/np.sqrt(1+(g**2).sum(2)); w('zebra_bump',np.dstack([(g[...,0]*n*.5+.5)*255,(g[...,1]*n*.5+.5)*255,hf(q('wet'))*255]).clip(0,255).round().astype(np.uint8),94)
if __name__=='__main__':
    if len(sys.argv)>1: pictures(sys.argv[1])
    else: main()
