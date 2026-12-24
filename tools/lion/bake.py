"""사진 다섯 장을 한 장의 가죽 그림으로: 사진마다 갈기에 덮이지 않은 짧은 털만 골라, 사진 속 빛을 지우고, 색(넓은 것)은 넓게 털결(잔 것)은 좁게 섞는다.
갈기 밑의 목과 어깨, 다리 안쪽처럼 어느 사진에도 없는 곳은 겉면을 따라 이웃 색을 번지게 하고 옆구리의 털결을 입힌다."""
from place import W, O, U, K
import numpy as np, cv2, time, sys, rast, bones as BN, body as B, views as VW, scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.spatial import cKDTree; from scipy.ndimage import distance_transform_edt as edt
from unfold import OUT,IN,HEAD,EO,EI,TL,MO,SF,SH,LF,LH
import weights as WT
IX=BN.IX; ss=B.ss; lin=lambda a: np.clip((np.asarray(a,np.float64)/255.0)**2.2,1.5e-3,1)
# 갈기와 배경을 뺀, 짧은 털이 보이는 자리(사진 픽셀)
OK={'side':[[(0,250),(960,300),(950,400),(930,440),(934,500),(950,560),(968,620),(984,680),(994,740),(990,800),(972,850),(955,866),(700,1230),(0,1230)],
            [(1136,815),(1236,815),(1244,930),(1258,1100),(1335,1130),(1335,1200),(1140,1200),(1150,1100),(1136,950)],
            [(1560,262),(1558,300),(1551,345),(1556,400),(1572,440),(1592,460),(1616,468),(1645,474),(1700,488),(1765,490),(1765,250),(1662,262),(1650,250),(1612,216),(1572,230)]],
    'front':[[(690,300),(778,292),(866,300),(905,345),(935,400),(960,470),(975,550),(968,600),(955,650),(925,700),(898,755),(870,800),(850,826),(778,838),(706,826),(686,800),(658,755),(631,700),(601,650),(588,600),(581,550),(596,470),(621,400),(651,345)]],
    'top':[[(505,440),(1030,430),(1025,735),(505,730)]],
    'under':[[(835,455),(1080,455),(1180,480),(1240,520),(1240,660),(1180,690),(1080,705),(835,705)]],
    'back':[[(612,560),(830,585),(884,690),(904,800),(912,1000),(918,1150),(904,1300),(892,1560),(884,1650),(930,1800),(870,1880),(800,1800),(780,1640),(778,1500),(774,1400),(750,1300),(738,1200),(718,1080),(704,960),(694,900),(704,800),(612,735)]]}
EARP=[(930,290),(985,280),(1030,277),(1055,284),(1074,302),(1085,330),(1083,360),(1070,388),(1054,407),(1030,402),(1000,395),(930,380)]      # 앞 사진의 귀
def fillout(im,ok): i=edt(~ok,return_distances=False,return_indices=True); return im[i[0],i[1]]
def photo(v,nm):
    m=cv2.erode((cv2.imread(O+'mask_%s.png'%VW.FILE[nm][:-4],0)>127).astype(np.uint8),np.ones((7,7),np.uint8)); g=np.zeros(v.im.shape[:2],np.uint8); cv2.fillPoly(g,[np.array(p,np.int32) for p in OK[nm]],1); ok=(g&m)>0; a=fillout(v.im,ok).astype(np.float32); return a,cv2.GaussianBlur(a,(0,0),12.0),np.clip(cv2.distanceTransform(ok.astype(np.uint8),cv2.DIST_L2,5)/22.0,0,1)
def sh(n): x,y,z=n.T; return np.c_[np.ones(len(n)),x,y,z,x*y,y*z,3*z*z-1,x*z,x*x-y*y]
def delight(N,l,q,rng,reg=3e-3):
    """로그 밝기를 법선의 낮은 차수 함수로 맞춰 사진마다의 빛을 구한다."""
    k=np.where(q>.12)[0]; k=k[rng.permutation(len(k))[:60000]]; A=sh(N[k]); y=l[k].mean(1); w=q[k].copy()
    for it in range(6): M=A.T@(A*w[:,None])+np.eye(9)*reg*len(k); c=np.linalg.solve(M,A.T@(y*w)); r=y-A@c; sg=1.48*np.median(np.abs(r))+1e-3; w=q[k]/np.maximum(1,np.abs(r)/(1.4*sg))
    return c
def ao(P,N,V,F,n=24,far=.05):
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; sc=rs.EmbreeScene(); M=V.copy(); M[:,0]*=-1; TriangleMesh(sc,np.r_[V,M][np.r_[F,F[:,::-1]+len(V)]].astype(np.float32)); r=np.random.RandomState(3); h=np.zeros(len(P))
    for i in range(n): d=r.normal(size=(len(P),3)); d/=np.linalg.norm(d,axis=1,keepdims=True); d=d+N*1.02; d/=np.linalg.norm(d,axis=1,keepdims=True); q=sc.run((P+N*.0012).astype(np.float32),d.astype(np.float32),query='DISTANCE'); h+=np.clip(1-q/far,0,1)
    return 1-h/n
def spot(h,S=1024,seed=7,p=84,n=2600):
    """사진 한 조각의 털결을 끝없이 이어지는 무늬로: 작은 조각들을 부드러운 가장자리로 겹겹이 흩뿌린다(대비가 줄지 않게 나눈다)."""
    r=np.random.RandomState(seed); a,b=h.shape[:2]; h=h-h.mean((0,1)); w=np.outer(np.hanning(p),np.hanning(p))[...,None]**1.5; q=np.zeros((S,S,3)); g=np.zeros((S,S,1))
    for i in range(n): y,x=r.randint(0,a-p),r.randint(0,b-p); u,v=r.randint(0,S,2); I=np.ix_((u+np.arange(p))%S,(v+np.arange(p))%S); q[I]+=h[y:y+p,x:x+p]*w; g[I]+=w*w
    q/=np.sqrt(np.maximum(g,1e-6)); return (q*(h.std()/q.std())).astype(np.float32)
def main(S=2048):
    t0=time.time(); T=np.load(W+'texel_%d.npz'%S); m,P,L=T['m'],T['P'].astype(np.float64),T['L']; N=T['Nl'].astype(np.float64)*.5+T['Nh'].astype(np.float64)*.5; N/=np.linalg.norm(N,axis=1,keepdims=True); Wt=T['W'].astype(np.float32); n=len(P); x,y,z=P.T; d=np.load(W+'mid.npz'); MV,MF,MW=d['V'].astype(float),d['F'],d['W'].astype(float); rng=np.random.RandomState(1); Q=B.body().Q; B.eye_fit(Q)
    hd=Wt[:,[IX[k] for k in('head','jaw','lip_l','lidu_l','lidl_l')]].sum(1); leg=(L==LF)|(L==LH)|((L==IN)&(y<.60)&((z>.30)|(z<-.30))); skin=~np.isin(L,(EO,EI,MO,SF,SH)); D={}; info={}
    for nm in ('side','front','back','top','under'):
        v=VW.View(nm,MV,MF,MW); im,lo,ok=photo(v,nm); uv,p,dd=v.uv(P); see=v.see(p,dd,.022); f=np.clip(VW.FACE[nm](N),0,1); c=np.ones(n)
        if nm=='side': k=leg&(N[:,0]<0); f=np.where(k,np.abs(N[:,0])*.55,f); see=np.where(leg,1.0,see)      # 다리 안쪽은 바깥 살을 비춰 쓴다
        if nm=='front': c=ss(z,.93,1.03)*np.where(y>1.0,1.5,0)
        if nm=='side': c=(1-.96*ss(z,1.225,1.250)*ss(y,1.215,1.235)*(1-ss(y,1.285,1.305)))*(1-.97*ss(-N[:,2],.25,.55)*ss(-z,.34,.44)*(y>.45))      # 코와 콧구멍의 둘레는 앞 사진만, 엉덩이의 뒤는 뒤 사진만(옆에서는 그늘진 테두리다)
        if nm=='top': c=ss(y,.80,1.0)*(1-ss(z,.10,.24))*(1-ss(np.abs(x),.12,.20))
        if nm=='under': c=ss(.80-y,0,.12)*(1-ss(np.abs(x),.13,.19))*~leg*(y>.35)*ss(z,-.20,-.10)*(1-ss(z,.30,.40))
        if nm=='back': c=ss(-z,.24,.42)*np.where(y<.30,.6,1)*(1-ss(.040-x,0,.02)*(y<1.06))
        w=(c*see*f**1.5*rast.samp(ok.astype(np.float32),uv)[:,0]*skin).astype(np.float32); a,l=np.log(lin(rast.samp(im,uv))),np.log(lin(rast.samp(lo,uv))); D[nm]=[a-l,l,w]; print(nm,'쓰이는 칸 %.2f'%((w>.05).mean()),'%.1fs'%(time.time()-t0)); info[nm]=v
        if nm=='under': g_=cv2.erode((cv2.imread(O+'mask_underside.png',0)>127).astype(np.uint8),np.ones((9,9),np.uint8))>0; solim=(fillout(v.im,g_).astype(np.float32),)
        if nm=='side': flank=(im,lo)
    # 빛 지우기, 그리고 사진 사이의 색 맞추기(겹치는 자리의 차이로)
    for nm in D: c=delight(N,D[nm][1],D[nm][2],rng); g=sh(N)@c; g-=g[D[nm][2]>.12].mean(); D[nm][1]=D[nm][1]-(np.clip(g,-.7,.55)*{'side':.75,'front':.12,'back':.7,'top':.5,'under':.6}[nm])[:,None]
    for nm in ('front','back','top','under'):
        k=(D['side'][2]>.06)&(D[nm][2]>.06); q=np.median(D[nm][1][k]-D['side'][1][k],0) if k.sum()>500 else 0; print(nm,'겹친 칸',k.sum(),'색 차이',np.round(q,2)); D[nm][1]=D[nm][1]-q*{'front':.6,'back':1,'top':1,'under':.55}[nm]
    nl=sum(D[k][1]*(D[k][2]**2)[:,None] for k in D); dl=sum(D[k][2]**2 for k in D); nh=sum(D[k][0]*(D[k][2]**6)[:,None] for k in D); dh=sum(D[k][2]**6 for k in D); best=np.max([D[k][2] for k in D],0); lo=nl/np.maximum(dl,1e-9)[:,None]; hi=nh/np.maximum(dh,1e-14)[:,None]
    # ---- 안 보이는 곳의 색: 겉면을 따라 번지게(가운데 메시의 점에서 풀고) 밑그림 쪽으로 조금 끌리게
    fl=(D['side'][2]>.6)&(L==OUT)&(z<.05)&(y>.75)&(y<1.0); tan=np.median(D['side'][1][fl],0); info['tan']=np.exp(tan); print('옆구리의 털빛(선형, BGR)',np.round(np.exp(tan),3))
    def prior(p,nn): X,Y,Z=p.T; k=np.zeros((len(p),3)); up=ss(nn[:,1],.55,.95)*(Y>.9); lowr=ss(-nn[:,1],-.05,.75)*(Y>.40)*(Y<1.25); ins=(nn[:,0]<-.25)&(Y<.75); k+=up[:,None]*np.array([-.30,-.26,-.20]); k+=lowr[:,None]*np.array([.75,.55,.38]); k+=(ins*.55)[:,None]*np.array([.55,.40,.28]); return tan+k
    MN=rast.normals(MV,MF); e_=skin&(best>.05); kd=cKDTree(MV); dk,nk=kd.query(P,k=3,workers=4); wk=1/np.maximum(dk,1e-4)**2; wk/=wk.sum(1,keepdims=True); cnf=np.clip((best-.05)/.25,0,1); s=np.bincount(nk[:,0],cnf*skin,len(MV)); u=np.stack([np.bincount(nk[:,0],cnf*skin*lo[:,c],len(MV)) for c in range(3)],1)/np.maximum(s,1e-9)[:,None]; Lc,Ar=WT.cotan(MV,MF); C_=Lc.tocoo(); G=sp.coo_matrix((-np.abs(C_.data)*(C_.row!=C_.col),(C_.row,C_.col)),C_.shape).tocsr(); G=sp.diags(-np.asarray(G.sum(1)).ravel())+G; cf=np.clip(s/2.0,0,1); pr=prior(MV,MN); sv=sl.splu((sp.diags(Ar*(cf*8.0+.02))+G*.030**2).tocsc()); fill=np.stack([sv.solve(Ar*(cf*8.0*np.nan_to_num(u[:,c])+.02*pr[:,c])) for c in range(3)],1); fz=(fill[nk]*wk[...,None]).sum(1); q=ss(best,.04,.30)[:,None]*skin[:,None]; lo=np.where(q>0,lo,0)*q+fz*(1-q); print('번짐 %.1fs'%(time.time()-t0))
    # ---- 털결: 보이지 않는 곳은 옆구리의 털결을 세 방향에서
    y0,y1,x0,x1=470,740,690,930; tex=spot((np.log(lin(flank[0]))-np.log(lin(flank[1])))[y0:y1,x0:x1]); wrap=lambda a,b: rast.samp(np.pad(tex,((0,1),(0,1),(0,0)),'wrap'),np.c_[(a/K)%1024,(b/K)%1024]); an=np.abs(N)**5; an/=an.sum(1,keepdims=True); an/=np.sqrt((an**2).sum(1,keepdims=True)); don=wrap(z,-y)*an[:,:1]+wrap(z+.31,x+.17)*an[:,1:2]+wrap(x*1.0+.4,-y+.2)*an[:,2:]; don=np.where(don>0,don*.52,don*.80); h=ss(best,.10,.34)[:,None]; hi=np.where(h>0,hi,0)*h+don*(1-h)
    # ---- 꼬리: 뒤 사진에서는 엉덩이와 밝기가 같고 조금 잿빛이다(다리 사이의 그늘이 묻어 절반이나 어두웠다). 뿌리의 옆과 앞, 사진에 안 보이는 주머니는 사진에 조금 보이는 뿌리 옆처럼 밝은 살빛
    tw=Wt[:,[i for i,n_ in enumerate(BN.NAMES) if n_.startswith('tail')]].sum(1); rump=np.median(lo[(N[:,2]<-.5)&(x>.08)&(x<.16)&(y>.98)&(y<1.08)],0); k=(ss(tw,.35,.8)*ss(z,-.84,-.70)*(z<-.5)*.9)[:,None]; lo=lo*(1-k)+(rump+np.log([1.16,.99,.92])+.22*ss(y,.68,.88)[:,None]+.25*(lo-np.median(lo[(k[:,0]>.5)],0)))*k; hi*=1-.35*k
    pk=(1-ss(np.abs(x),.085,.125))*ss(y,.64,.76)*(1-ss(y,.95,1.02))*ss(-z,.47,.53)*(1-ss(-z,.64,.70))*(1-ss(-N[:,2],.45,.80)); k=(.92*pk)[:,None]; lo=lo*(1-k)+(tan+np.log([1.25,1.18,1.10]))*k; hi*=1-.6*k; print('꼬리의 칸',(tw>.5).sum(),'주머니',(pk>.5).sum())
    # ---- 발바닥: 아래 사진의 살
    for l_,k in ((SF,'f'),(SH,'h')): q=L==l_; g=VW.sole_uv(P[q],k); a=np.log(lin(rast.samp(solim[0],g))); lo[q]=a; hi[q]=0
    # ---- 귀: 겉은 까맣고 테두리와 뿌리는 털빛, 속은 밝은 잔털 사이로 어둡다
    s_,u_,o_=B.ear_axes(); c=P-np.array(B.EAR['c']); a,b,e=c@s_,c@u_,c@o_; r=np.hypot(a/B.EAR['r'][0],b/B.EAR['r'][1]); st=np.sin(np.arctan2(a,b+.05)*46+np.sin(r*21)*1.1)*.5+.5
    q=L==EO; bk=(ss(b,-.046,-.010)*(1-ss(r,.80,1.0)))[q]; gold=tan+np.array([-.10,.02,.10]); lo[q]=gold*(1-bk[:,None])+np.log([.012,.014,.019])*bk[:,None]; hi[q]=hi[q]*(1-.4*bk[:,None])
    q=L==EI; dp=1-ss(r[q],.25,.95); lo[q]=(gold+.22)*(1-dp[:,None])+np.log([.040,.052,.075])*dp[:,None]+((st[q]-.5)*.55*ss(r[q],.2,.6))[:,None]
    q=np.where(np.isin(L,(EO,EI)))[0]; fr=VW.FACE['front'](N[q]); g=info['front'].im; pl=np.zeros(g.shape[:2],np.uint8); cv2.fillPoly(pl,[np.array(EARP,np.int32)],1); im_=fillout(g,cv2.erode(pl,np.ones((5,5),np.uint8))>0).astype(np.float32); e_=VW.proj(P[q],'front')[0]-VW.proj(np.array(B.EAR['c'],float)[None],'front')[0]+np.array([1030.0,342.0]); w_=ss(fr,.02,.40)[:,None]; lo[q]=lo[q]*(1-w_)+(np.log(lin(rast.samp(im_,e_)))-.10)*w_; hi[q]=hi[q]*(1-w_)      # 앞에서 보이는 귀는 앞 사진의 귀 그대로
    # ---- 이마: 갈기로 넘어가는 줄로 갈수록 갈기의 빛깔
    import manehull as MH; q=np.where((hd>.4)&(y>1.34)&(z>.86)&~np.isin(L,(EO,EI)))[0]; h_=MH.hull(P[q,0],P[q,1],P[q,2]); lo[q]+=((1-ss(h_,.002,.062))*ss(y[q],1.355,1.415))[:,None]*np.log([.40,.54,.72])
    # ---- 입안: 잇몸과 입천장은 분홍, 깊을수록 어둡다. 입술의 안쪽과 눈·코 구멍의 속은 까맣다
    q=L==MO; dp=1-ss(z[q],1.03,1.17); ru=np.where(y[q]>B.lipy(x[q],z[q]),np.sin(z[q]*620+np.abs(x[q])*160)*.14*ss(z[q],1.06,1.10),0); lp=1-ss(-B.full(x[q].astype(np.float32),y[q].astype(np.float32),z[q].astype(np.float32),Q,False),.012,.020)      # (입술의 안쪽은 까맣다)
    lo[q]=(np.log([.105,.115,.290])*(1-dp[:,None])+np.log([.014,.013,.034])*dp[:,None]+ru[:,None])*(1-lp[:,None])+np.log([.012,.011,.015])*lp[:,None]; hi[q]=0
    q=np.where((hd>.4)&(z>.95)&(L!=MO))[0]; k=-B.full(x[q].astype(np.float32),y[q].astype(np.float32),z[q].astype(np.float32),Q,False); me,ee,fe,ne,he=B.eye_axes(); ed=np.linalg.norm(P[q]-me,axis=1)<he*1.35; xq,yq,zq=x[q],y[q],z[q]; ho=B.nose_hole(xq,yq,zq,.02); k2=np.where(ed,-((P[q]-me)@ne)-.0005,-1); dk=np.maximum.reduce([ss(k,.0008,.0030),np.where((P[q]-me)@fe>.004,ss(k2,.0040,.0100),ss(k2,.0010,.0050))*ed,.92*(1-ss(ho,-.0002,.0026))])[:,None]; lo[q]=lo[q]*(1-dk)+np.log([.010,.009,.012])*dk; hi[q]*=1-.8*dk
    A=ao(P[::1],T['Nh'].astype(np.float64),MV,MF,14); j=np.clip((1-A-.22)/.55,0,1)*np.where(np.isin(L,(EI,HEAD,LF,LH,IN)),1,0)*(1-pk); lo-=(j*1.1)[:,None]; print('그늘 %.1fs'%(time.time()-t0))
    C=np.zeros((S,S,3),np.float32); C[m]=np.exp(lo+hi); i=edt(~m,return_distances=False,return_indices=True); C=C[i[0],i[1]]; im=(np.clip(C,0,1)**(1/2.2)*255+.5).clip(0,255).astype(np.uint8); import parts; im=parts.paint(im); cv2.imwrite(W+'coat.png',im); cv2.imwrite(O+'coat.jpg',cv2.resize(im,(1400,1400),interpolation=cv2.INTER_AREA),[1,90]); np.savez(W+'coat_info.npz',tan=np.exp(tan)); print('끝 %.1fs'%(time.time()-t0))
if __name__=='__main__': main()
