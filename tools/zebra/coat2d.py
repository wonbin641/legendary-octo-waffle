"""줄무늬를 영상에서 떼어 '쉬는 자세의 옆모습' 위에 놓는다: 바깥 면(out)과 다리의 안쪽 면(inn). 값은 -1(검은 털) ~ +1(흰 털), 믿을 만한 정도(c)도 함께.
   목·머리·어깨·엉덩이·뒷다리는 걷는 영상(그 자세로 깎았으므로 그대로), 안장에 가린 몸통은 풀 뜯는 영상, 다리의 안쪽 면은 풀 뜯는 영상의 먼 다리에서."""
from place import W, O, K, zy, uv
import numpy as np, cv2
from scipy.interpolate import PchipInterpolator as PC, RBFInterpolator as RB
from scipy.ndimage import maximum_filter, minimum_filter
S3=3; BOX=(330,1140,95,690); WD,HT=(BOX[1]-BOX[0])*S3,(BOX[3]-BOX[2])*S3
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
def stripes(name):
    """빛을 지운 줄무늬: 둘레에서 가장 밝은 털과 가장 어두운 털 사이의 자리(0~1)"""
    im=cv2.imread(W+name+'.png').astype(np.float32); L=cv2.GaussianBlur(im@np.array([.11,.59,.30],np.float32),(0,0),1.6); q=cv2.resize(L,None,fx=1/3,fy=1/3,interpolation=cv2.INTER_AREA); hi=cv2.GaussianBlur(maximum_filter(q,31),(0,0),9); lo=np.minimum(cv2.GaussianBlur(minimum_filter(q,31),(0,0),9),hi*.42); r=lambda a: cv2.resize(a,(L.shape[1],L.shape[0])); hi,lo=r(hi),r(lo); return ((L-lo)/(hi-lo)).clip(0,1),im
def fine(name,n=11,sg=4.0,mid=.5):
    """얼굴의 가는 줄: 좁은 둘레에서 읽는다(콧등의 줄은 한 쌍이 5픽셀뿐). 배경은 가장 가까운 털로 메운 뒤에"""
    import shape as SH; from scipy.ndimage import distance_transform_edt as edt
    im=cv2.imread(W+name+'.png').astype(np.float32); q=cv2.resize(cv2.GaussianBlur(im@np.array([.11,.59,.30],np.float32),(0,0),1.8),None,fx=1/3,fy=1/3,interpolation=cv2.INTER_AREA); m=np.zeros(q.shape,np.uint8); cv2.fillPoly(m,[np.array(SH.OUT,float).round().astype(np.int32)],1); m=cv2.erode(m,np.ones((3,3),np.uint8)); i=edt(m==0,return_distances=False,return_indices=True); q=q[i[0],i[1]]; hi=cv2.GaussianBlur(maximum_filter(q,n),(0,0),sg); lo=cv2.GaussianBlur(minimum_filter(q,n),(0,0),sg); w=ss((hi-lo)/hi,.05,.11); L=cv2.GaussianBlur(im@np.array([.11,.59,.30],np.float32),(0,0),1.6); r=lambda a: cv2.resize(a.astype(np.float32),(L.shape[1],L.shape[0])); t=((L-r(lo))/r(hi-lo+1)).clip(0,1); w=r(w); t=np.clip((t-mid)*1.25+.5,0,1); return t*w+(1-w)
def limb(name,T,mid=.5,n=17,sg=4.0,inset=1.6):
    """다리의 고리: 다리 안의 털끼리만 견준다. 밝은 풀밭이 섞이면 가장자리의 고리가 지워지고 흐린 고리는 모두 검게 읽힌다"""
    from scipy.ndimage import distance_transform_edt as edt
    im=cv2.imread(W+name+'.png').astype(np.float32); L=cv2.GaussianBlur(im@np.array([.11,.59,.30],np.float32),(0,0),1.6); q=cv2.resize(L,None,fx=1/3,fy=1/3,interpolation=cv2.INTER_AREA); T=np.array(T,float); v=np.arange(q.shape[0])[:,None]; u=np.arange(q.shape[1])[None]; m=(v>=T[0,0]-14)&(v<=T[-1,0])&(u>np.interp(v,T[:,0],T[:,1])+inset)&(u<np.interp(v,T[:,0],T[:,2])-inset); i=edt(~m,return_distances=False,return_indices=True); q=q[i[0],i[1]]; k=np.ones((n,5),bool); hi=cv2.GaussianBlur(maximum_filter(q,footprint=k),(0,0),sg); lo=cv2.GaussianBlur(minimum_filter(q,footprint=k),(0,0),sg); w=ss((hi-lo)/hi,.06,.16); r=lambda a: cv2.resize(a.astype(np.float32),(L.shape[1],L.shape[0])); m3=np.kron(m,np.ones((3,3),bool)); i=edt(~m3,return_distances=False,return_indices=True); t=((L[i[0],i[1]]-r(lo))/r(hi-lo+1)).clip(0,1); t=np.clip((t-mid)*1.2+.5,0,1); w=r(w); g=r(ss(q,60,110)); return t*w+(1-w)*g
def take(im,u,v): return cv2.remap(im,((u+.5)*3-.5).astype(np.float32),((v+.5)*3-.5).astype(np.float32),cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
def poly(P,soft=0.0):
    m=np.zeros((HT,WD),np.uint8); cv2.fillPoly(m,[((np.array(P,float)-[BOX[0],BOX[2]])*S3).round().astype(np.int32)],1)
    if soft<=0: return m.astype(np.float32)
    d=cv2.distanceTransform(m,cv2.DIST_L2,5)-cv2.distanceTransform(1-m,cv2.DIST_L2,5); return ss(d/S3,-soft,soft).astype(np.float32)
# 풀 뜯는 영상(100번째)을 걷는 영상(0번째)의 몸 위로: 엉덩이에서 잰 닮음 변환 + 어깨 앞의 흰 줄 하나(S1) + 옆구리에서 잰 어긋남
_t=np.radians(-.6)
def sim(p): p=np.atleast_2d(np.array(p,float)); return np.c_[1.13*(p[:,0]*np.cos(_t)-p[:,1]*np.sin(_t))-91.8,1.13*(p[:,0]*np.sin(_t)+p[:,1]*np.cos(_t))-91.7]
S1=[((672,228),(650,158)),((668,255),(659,183)),((663,285),(664,210)),((662,305),(668,229)),((667,330),(679,248)),((676,350),(692,267)),((690,372),(709,288))]
def graze_warp():
    g=[(u,v) for u in range(800,1121,40) for v in range(210,481,45)]+[(760,440),(760,470),(745,460)]; dx=lambda u: np.interp(u,[760,800,840,880,920,960,1000,1040,1080,1120],[8.5,7.6,6.4,5.0,4.0,2.4,.9,-1.2,-2.6,-3.5]); P=np.array([a for a,_ in S1]+g,float); Q=np.r_[np.array([b for _,b in S1],float),sim([(u+dx(u),v) for u,v in g])]; f=RB(P,Q-sim(P),kernel='thin_plate_spline',smoothing=1.0); return lambda p: sim(p)+f(p)
# 다리의 앞·뒤 가장자리: 높이(v)마다 u
A_FORE=[(440,598.5,670),(450,598,668),(467,597.5,654),(484,597,648),(502,595.5,641),(517,592.5,634.5),(537,588.5,626.5),(547,586,623),(556,584,620.5),(564,583,617),(573,581.5,612),(588,580,605.5),(602,579.5,602),(618,576,598.5),(625,573,597),(632,569,596),(640,565,595.5),(647,560,595),(655,554,592),(664,545,580),(676,540,565)]
A_HIND=[(455,1015,1083),(470,1024.5,1084),(480,1031,1086.5),(490,1037,1092),(500,1043,1099),(510,1050,1104),(520,1055,1107),(530,1060,1107.5),(540,1066,1106.5),(550,1070,1104.5),(560,1072.5,1103.5),(580,1075,1102.5),(600,1077,1100.5),(620,1077.5,1099),(640,1075.5,1099.5),(650,1070,1099.5),(662,1062,1098.5),(677,1055,1086)]
B_FORE=[(395,603,680),(410,606,674),(420,608,670),(440,610,664),(460,610.5,659),(480,610,654.5),(500,609,651),(515,608,650.5),(525,608.5,645.5),(540,611,641.5),(550,611,639.5),(570,607,636),(590,603,634),(600,600,633.5),(610,595,632),(618,585,630),(626,574,622),(636,570,608)]
B_HIND=[(400,1090,1135),(415,1095,1138),(440,1101,1152),(455,1106,1162.5),(468,1111,1172.5),(478,1114,1178.5),(490,1119,1180),(507,1131,1180.5),(520,1139,1180.5),(535,1145,1181),(550,1149,1181.5),(570,1151.5,1182.5),(590,1152.5,1183.5),(605,1153.5,1186),(620,1154,1190.5),(630,1153.5,1191.5),(642,1150,1187),(655,1144,1178)]
YV={'af':[(.80,440),(.76,451),(.452,548),(.165,628),(.07,655),(0,676)],'ah':None,'bf':[(.86,388),(.80,405),(.452,517),(.165,609),(.07,630),(0,640)],'bh':[(.86,392),(.598,482),(.165,623),(.07,645),(0,656)]}
def edges(V):
    """깎은 다리의 앞·뒤 가장자리(z): 높이마다"""
    r={}
    for k,m in (('f',(V[:,2]>.25)&(V[:,0]>.03)),('h',(V[:,2]<-.45)&(V[:,0]>.03))):
        P=V[m]; ys=np.arange(.012,.86,.008); a=[];b=[]
        for y in ys: q=P[np.abs(P[:,1]-y)<.006]; a.append(np.percentile(q[:,2],99.7)); b.append(np.percentile(q[:,2],.3))
        r[k]=(ys,np.array(a),np.array(b))
    return r
def leg_map(u,v,E,T,yv):
    """쉬는 자세의 (u,v) -> 영상의 (u,v): 앞뒤 가장자리 사이의 몫을 지킨다"""
    z,y=zy(u,v); ys,a,b=E; f=(np.interp(y,ys,a)-z)/np.maximum(np.interp(y,ys,a)-np.interp(y,ys,b),1e-3); T=np.array(T,float); w=v if yv is None else PC(*np.array(sorted(yv)).T)(np.clip(y,0,sorted(yv)[-1][0])); return np.interp(w,T[:,0],T[:,1])*(1-f)+np.interp(w,T[:,0],T[:,2])*f,w,f
def match(o,i,lim=24,pen=.35):
    """안쪽 면의 고리를 바깥 면의 고리에 맞추는 위아래 어긋남(줄마다, 3배 픽셀): 이웃 줄과 크게 달라지지 않게"""
    from scipy.ndimage import uniform_filter1d as uf
    n=lambda a: (lambda c: c/np.sqrt(uf(c*c,70)+.03))(a-uf(a,70)); o,i=n(o),n(i); N=len(o); D=np.arange(-lim,lim+1); C=np.full((N,len(D)),2.0)
    for k,d in enumerate(D): j=np.arange(N)+d; ok=(j>=0)&(j<N); C[ok,k]=(o[ok]-i[j[ok]])**2*.5
    C=C+(D/lim)**2*.15; A=C.copy(); B=np.zeros(C.shape,int)
    for r in range(1,N):
        P=np.stack([np.r_[9e9,A[r-1,:-1]]+pen,A[r-1],np.r_[A[r-1,1:],9e9]+pen]); q=P.argmin(0); A[r]=C[r]+P.min(0); B[r]=q-1
    k=int(A[-1].argmin()); r_=np.zeros(N)
    for r in range(N-1,-1,-1): r_[r]=D[k]; k=np.clip(k+B[r,k],0,len(D)-1)
    from scipy.ndimage import gaussian_filter1d as gf; return gf(r_,5.0,mode='nearest')
def rings(out,inn,ci,f,cols,rows):
    """다리 하나: 앞·뒤 가장자리에서 안팎의 고리가 이어지게 안쪽 그림을 위아래로 민다"""
    def edge(a,w,lo,hi): m=(f>=lo)&(f<=hi)&cols*(w>.5); return np.array([a[r][m[r]].mean() if m[r].any() else 0.0 for r in rows])
    one=np.ones_like(ci); d=[match(edge(out,one,*q),edge(inn,ci,*q)) for q in ((.08,.22),(.78,.92))]; t=np.clip((f-.15)/.70,0,1); H,W_=out.shape; X,Y=np.meshgrid(np.arange(W_,dtype=np.float32),np.arange(H,dtype=np.float32)); full=[np.interp(np.arange(H),rows,q)[:,None] for q in d]; dy=(full[0]*(1-t)+full[1]*t).astype(np.float32); print('   고리 맞춤: 앞 %.0f~%.0f, 뒤 %.0f~%.0f mm'%tuple(v*K*1000/3 for q in d for v in (q.min(),q.max()))); r=lambda a: np.where(cols,cv2.remap(a,X,Y+dy,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE),a); return r(inn),r(ci)
MUZZLE=[(330,262),(366,270),(376,284),(381,300),(383,316),(396,321),(412,322),(424,323),(432,332),(424,350),(400,372),(330,372)]
def build():
    d=np.load(W+'half.npz'); E=edges(d['V']); A,ca=stripes('walk_000'); B,cb=stripes('graze_100'); U,V=np.meshgrid(BOX[0]+(np.arange(WD)+.5)/3-.5,BOX[2]+(np.arange(HT)+.5)/3-.5); _,Y=zy(U,V)
    # 바깥 면: 걷는 영상(앞다리는 쉬는 자세로 되돌림)
    ua,va=U.copy(),V.copy(); fu,fv,ff=leg_map(U,np.maximum(V,446),E['f'],A_FORE,YV['af']); near=(U>560)&(U<740); k=ss(V,372,446)*np.where(V>446,1,ss(ff,-.75,-.05)*(1-ss(ff,1.05,1.9))); du=(fu-U)*k; ua=np.where(near,ua+du,ua); va=np.where(near&(V>440),va+(fv-V)*ss(V,440,462),va); hu,hv,hf=leg_map(U,V,E['h'],A_HIND,None); k=ss(V,455,490)*(U>960); ua=ua+(hu-U)*k
    a=take(A,ua,va)*2-1; col=take(ca,ua,va); hf_=poly([(330,90),(430,90),(452,118),(470,170),(476,230),(470,280),(452,318),(430,345),(330,345)],9.0); a=a*(1-hf_)+(take(fine('walk_000'),ua,va)*2-1)*hf_; h7=poly([(330,100),(430,108),(434,150),(428,192),(410,214),(400,232),(409,250),(399,285),(386,303),(330,303)],6.0); a=a*(1-h7)+(take(fine('walk_000',7,2.6,.56),ua,va)*2-1)*h7
    # 다리는 다리끼리, 어깨 앞의 고리는 가까운 털끼리 견주어 읽는다
    k=ss(V,438,456)*((U>560)&(U<740)); a=a*(1-k)+(take(limb('walk_000',A_FORE,.52),ua,va)*2-1)*k; k=ss(V,462,482)*(U>960); a=a*(1-k)+(take(limb('walk_000',A_HIND,.50),ua,va)*2-1)*k; h=poly([(592,380),(634,384),(640,438),(596,440)],5.0); a=a*(1-h)+(take(fine('walk_000',13,4.0,.42),ua,va)*2-1)*h
    # 몸통: 풀 뜯는 영상
    w=graze_warp(); g=4; gu,gv=np.meshgrid(np.arange(640,981,g),np.arange(190,501,g)); q=w(np.c_[gu.ravel(),gv.ravel()].astype(float)).reshape(gu.shape+(2,)).astype(np.float32); m=cv2.remap(q,((U-640)/g).astype(np.float32),((V-190)/g).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE); b=take(B,m[...,0],m[...,1])*2-1; cb_=take(cb,m[...,0],m[...,1])
    seam=[(672,190),(672,228),(668,255),(663,285),(662,305),(667,330),(676,350),(690,372),(700,384),(712,396),(721,412),(727,430),(729,460),(729,500)]; kb=poly(seam+[(946,500),(946,190)],1.2); kr=1-ss(U,928,950); kb=kb*kr; out=a*(1-kb)+b*kb; col=col*(1-kb[...,None])+cb_*kb[...,None]
    wh=poly([(692,394),(712,398),(727,412),(738,440),(738,476),(700,476),(692,440)],3.0); out=out*(1-wh)+wh*np.maximum(out,.8)      # 팔꿈치 뒤는 흰 털
    wh=poly([(720,452),(760,446),(830,452),(890,449),(930,432),(962,428),(977,432),(990,447),(984,470),(960,492),(720,500)],3.0); out=out*(1-wh)+wh      # 배 밑은 밋밋하게
    # 고삐가 지나간 자리와 재갈은 모르는 곳으로
    line=np.array([(410,335),(430,331.5),(470,325),(512,317),(560,295),(610,263),(655,229),(684,204),(706,187)],float); m=np.zeros((HT,WD),np.uint8); cv2.polylines(m,[((line-[BOX[0],BOX[2]])*S3).round().astype(np.int32)],False,1,int(S3*11.5)); c=1-cv2.GaussianBlur(m.astype(np.float32),(0,0),2.0)*(1-kb)
    mz=poly(MUZZLE,2.5); eye=1-ss(np.hypot((U-421)/17.5,(V-228)/10.5),.85,1.15); out=out*(1-mz)+mz; out=out*(1-eye)+eye
    # 안쪽 면: 풀 뜯는 영상의 먼 다리
    inn=np.ones((HT,WD),np.float32); ci=np.zeros((HT,WD),np.float32); BF,BH=limb('graze_100',B_FORE,.50),limb('graze_100',B_HIND,.50); iu,iv,f1=leg_map(U,V,E['f'],B_FORE,YV['bf']); k=(U>560)&(U<740)&(Y<.86)&(f1>-.05)&(f1<1.05); inn=np.where(k,take(BF,iu,iv)*2-1,inn); ci=np.where(k,1.0,ci); iu,iv,f2=leg_map(U,V,E['h'],B_HIND,YV['bh']); k=(U>960)&(Y<.86)&(f2>-.05)&(f2<1.05); inn=np.where(k,take(BH,iu,iv)*2-1,inn); ci=np.where(k,1.0,ci)
    zz=np.interp(iv,[400,478,490],[1.0,1.0,0.0]); hid=k&(iu<np.interp(iv,[400,430,450,478,489],[1112,1109,1110,1118,1120])+3)&(zz>0); ci=np.where(hid,0,ci); star=(np.abs((iu-1159)/27.0)+np.abs((iv-600)/24.0)<1.05)&k; ci=np.where(star,0,ci)
    row=lambda a,b: np.arange(int((a-BOX[2])*3),int((b-BOX[2])*3)); inn,ci=inn.astype(np.float32),ci.astype(np.float32); inn,ci=rings(out,inn,ci,f1,(U>560)&(U<740)&(V>440),row(446,648)); inn,ci=rings(out,inn,ci,f2,(U>960)&(V>440),row(470,648)); ci=np.where((ci>.98),1.0,0.0)
    return dict(out=out.astype(np.float32),c=c.astype(np.float32),inn=inn.astype(np.float32),ci=ci.astype(np.float32),col=col.clip(0,255).astype(np.uint8),mz=mz,eye=eye,ff=f1.astype(np.float32),fh=f2.astype(np.float32))
if __name__=='__main__':
    import time; t=time.time(); R=build(); np.savez(W+'coat2d.npz',**R); print('%.1fs'%(time.time()-t)); g=lambda a:((a*.5+.5)*255).clip(0,255).astype(np.uint8); o=np.dstack([g(R['out'])]*3); o[...,1]=(o[...,1]*(.5+.5*R['c'])).astype(np.uint8); i=np.dstack([g(R['inn'])]*3); i[R['ci']<.5]=(90,60,40); d=np.load(W+'half.npz'); V=d['V']; f=lambda a: cv2.resize(a,None,fx=.62,fy=.62,interpolation=cv2.INTER_AREA)
    cv2.imwrite(O+'coat2d.jpg',f(o),[1,88]); y0=int((400-BOX[2])*3); cv2.imwrite(O+'coat2di.jpg',np.hstack([i[y0:,int((560-330)*3):int((740-330)*3)],i[y0:,int((960-330)*3):]]),[1,88])
