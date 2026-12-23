"""사진 다섯 장을 한 장의 피부 그림으로: 자리마다 가장 바로 보이는 사진을 고르고, 사진 속 빛을 지우고, 낮은 주파수는 넓게 높은 주파수는 좁게 섞는다."""
import mouth as MO
import numpy as np, cv2, time, sys, rast, bones as BN, body as B, weights as WT
from scipy.spatial import cKDTree
from head import O,U; import views as VW; from views import View,headw,ss
from uv import OUT,IN,HEAD,H1,H2,EO,EI,TL,SF,SH_,LF
IX=BN.IX; S=2048
def lerp(P,t): P=np.array(P,float); return np.c_[np.interp(t,P[:,0],P[:,1]),np.interp(t,P[:,0],P[:,2])]
EFL=[(.0,1352,440),(.2,1364,436),(.35,1400,427),(.5,1445,409),(.65,1479,370),(.8,1498,320),(.92,1502,280),(1,1512,254)]
EFU=[(.0,1330,380),(.2,1368,424),(.35,1372,352),(.5,1382,292),(.65,1406,262),(.8,1440,245),(.92,1484,251),(1,1512,254)]
EBL=[(.0,985,352),(.2,955,348),(.35,925,345),(.5,899,336),(.65,878,311),(.8,867,274),(.92,862,236),(1,861,211)]
EBU=[(.0,1005,285),(.2,990,281),(.35,965,262),(.5,947,239),(.65,933,216),(.8,913,201),(.92,884,201),(1,861,211)]
def fillout(im,mask,er=4):
    """윤곽 밖(흰 바탕)을 가장 가까운 안쪽 색으로"""
    m=cv2.erode(mask.astype(np.uint8),np.ones((2*er+1,)*2,np.uint8)); from scipy.ndimage import distance_transform_edt as edt; i=edt(m==0,return_distances=False,return_indices=True); return im[i[0],i[1]],m
def prep(im,mask,sg):
    a,m=fillout(im,mask); a=a.astype(np.float32); lo=cv2.GaussianBlur(a,(0,0),sg); return a,lo
def main(S=2048,tag=''):
    t0=time.time(); T=np.load(O+'../w/texel_%d.npz'%S); m,P,Nl,Nh,W,L=T['m'],T['P'].astype(np.float64),T['Nl'],T['Nh'],T['W'].astype(np.float64),T['L']; w=headw(P,W); n=len(P); d=np.load(O+'../w/mid.npz'); MV,MF,MW=d['V'],d['F'],d['W'].astype(float)
    # 부드러운 법선(접힌 골의 잔주름보다 큰 모양)
    N=Nl.astype(np.float64); x,y,z=P.T; ear=(L==EO)|(L==EI); ang=VW.HA*w; c,k=np.cos(ang),np.sin(ang); nz_f=N[:,1]*-k*0+N[:,2]*c-N[:,1]*k; 
    # 귀의 매개변수
    e=np.where(ear)[0]; EP,EU=B.ear_surface(); ei=cKDTree(EP).query(P[e])[1]; et=EU[ei,0]; m0=420; row=ei//m0; EA=np.clip((ei%m0)/(m0-1.0),0.09,.91)
    out={}; V_={}; LEG={}; dh=np.full(n,9.0); df=np.full(n,9.0); q=y<1.0; dh[q]=B.leg(x[q],y[q],z[q],B.HIND); df[q]=B.leg(x[q],y[q],z[q],B.FORE)
    # 몸의 칸마다 가까운 점 셋: 사진이 보이는 자리의 끝을 겉면 위에서 부드럽게 흐리는 데 쓴다
    body=np.where((L==OUT)|(L==IN)|(L==LF))[0]; dk,nk=cKDTree(MV).query(P[body],k=3,workers=-1); wk=1/np.maximum(dk,1e-4)**2; wk/=wk.sum(1,keepdims=True); Lc,Ar=WT.cotan(MV,MF); C_=Lc.tocoo(); import scipy.sparse as sp, scipy.sparse.linalg as sl; G_=sp.coo_matrix((C_.data*.030**2,(C_.row,C_.col)),C_.shape).tocsr(); G_=sp.diags(np.asarray(G_.sum(1)).ravel())-G_; SV=sl.splu((sp.diags(Ar)+.5*G_).tocsc()); cn=np.bincount(nk[:,0],minlength=len(MV)).astype(float)
    def feather(wt,lo,hi):
        a=np.bincount(nk[:,0],(wt[body]>.03).astype(float),minlength=len(MV)); a=SV.solve(Ar*a/np.maximum(cn,1))/np.maximum(SV.solve(Ar*(cn>0)),1e-6); return ss((a[nk]*wk).sum(1),lo,hi)
    for nm in ('side','front','back','top','bottom'):
        v=View(nm,MV,MF,MW); mask=cv2.imread(O+'mask_%s.png'%nm,0)>127; im,lo=prep(v.im,mask,12.0); uv,p,dd=v.uv(P,w); see=v.see(p,dd,.022)
        fc={'side':N[:,0],'front':nz_f,'back':-N[:,2],'top':N[:,1]*np.cos(VW.TA)+N[:,0]*np.sin(VW.TA),'bottom':-N[:,1]}[nm]; conf=np.ones(n)
        if nm=='side':
            # 다리: 옆 사진은 바깥 면에만 곧장 쓰고(각도 0), 앞뒤와 안쪽은 같은 다리의 바깥 살을 접지 않고 돌려 붙인 두 겹(leg1, leg2)으로 잇는다.
            # (접으면 접힌 줄을 따라 무늬가 마주 본다.) 발은 예전처럼 옆 사진의 발가락을 접어 쓴다
            vl=cv2.GaussianBlur(im,(0,0),42)
            for T_,sel,dy,top in ((B.FORE,(L==LF)|((L==IN)&(z>.1)&(z<.9)&(y<.66)),(.03,.06),(.64,.55)),(B.HIND,((L==OUT)|(L==IN))&(z<-.62)&(y<.82),(.05,.0),(.80,.62))):
                T_=np.array(T_,float); ty=(rast.V0-T_[:,0])*rast.s; o_=np.argsort(ty); g_=lambda h,c:np.interp(h,ty[o_],T_[o_,c]); ys=y[sel]; uf,ur,xi,xo=[g_(ys,c) for c in (1,2,3,4)]; uc,ah=(uf+ur)/2,(ur-uf)/2; xc,bh=(xi+xo)/2,(xo-xi)/2
                ph=np.degrees(np.arctan2((uc-uv[sel,0])/ah,(x[sel]-xc)/bh)); a_=np.abs(ph); sg=np.where(ph>=0,1.0,-1.0); lim=60.0; pe=np.where(a_<=lim,a_,np.where(a_<=2*lim,2*lim-a_,30-np.abs(a_-150))); k_=ss(ys,*top)*(1-ss((dh if T_[0,0]==840 else df)[sel],.02,.06)); ft=ss(ys,.20,.13); at=lambda uc_,ah_,an:uc_-ah_*np.sin(np.radians(sg*an))*.96
                uv[sel,0]=uv[sel,0]*(1-k_)+at(uc,ah,np.minimum(pe*ft+np.minimum(a_,86)*(1-ft),86))*k_; f_=fc[sel]; q0=np.where(a_<=lim,np.maximum(f_,.5*k_),np.maximum(f_*(1-k_),.33*k_)); fc[sel]=q0*(ft+(1-ft)*(1-k_*ss(a_,38,68))); see[sel]=np.maximum(see[sel],k_)
                yy=ys+dy[0]*ss(ys,.13,.27)-dy[1]*ss(ys,.36,.66); um=at(uc,ah,pe); u1=at((g_(yy,1)+g_(yy,2))/2,(g_(yy,2)-g_(yy,1))/2,a_-92); u2=at(uc,ah,180-a_); on=k_*(1-ft)*.42; ix=np.where(sel)[0]
                for nm_,uu,vv,an,w_ in (('leg1',u1,rast.V0-yy/rast.s,a_-92,on*ss(a_,38,68)*(1-ss(a_,116,146))),('leg2',u2,rast.V0-ys/rast.s,180-a_,on*ss(a_,116,146))):
                    q=w_>1e-3; r=np.radians(sg*pe-ph)[q]; N_=N[ix[q]]; c_,s_=np.cos(r),np.sin(r); LEG.setdefault(nm_,[]).append((ix[q],np.c_[uu[q],vv[q]],w_[q],np.c_[N_[:,0]*c_-N_[:,2]*s_,N_[:,1],N_[:,0]*s_+N_[:,2]*c_],np.c_[um[q],uv[ix[q],1]]))
            # 뒷뿔의 앞면: 옆 사진의 앞 가장자리에서 둘레를 따라 뒤로
            q=(L==H2)&(np.abs(N[:,0])<.72); ue=np.interp(uv[q,1],[779,790,806,824,840,860,885],[372,369,368,369,371,373,376]); fr=N[q,2]>.0; uv[q,0]=np.where(fr,ue+3.5+x[q]/rast.s*.30,uv[q,0]+6); fc[q]=np.maximum(fc[q],.45)
            see=np.where((x<.36)&(y<.62)&(N[:,0]<.1),1.0,see); fc=np.where((y<.66)&((L==IN)|(L==LF)|(L==OUT)),np.maximum(fc,.30*np.abs(N[:,0])+.02),fc)      # 다리 안쪽은 바깥 사진을 그대로 비춰 쓴다
            conf*=1-.97*ear*ss(P[:,1],1.40,1.46); conf*=1-ss(uv[:,0],2062,2084)*(y>.75)          # 꼬리가 걸치는 엉덩이 끝
        if nm=='front':
            conf*=np.where((L==HEAD)|(L==H1)|(L==H2),1.25,.85); conf*=ss(z,.24,.46); arc=292+53*((uv[:,0]-1163)/125)**2; ab=np.abs(uv[:,0]-1163)<140; conf[ab&(z>1.0)&(uv[:,1]<arc+7)]=0; conf[ab&(z<=1.0)&(uv[:,1]>arc-9)]=0
            # 앞 사진에서 앞뿔에 가린 이마는 뿔 바로 옆의 살을 비춰 쓰고, 뒷뿔은 그 자리에서 앞 사진을 쓰지 않는다
            hh=np.interp(uv[:,1],[505,514,530,560,600,650,700,750,800,850,900,950,956],[0,3,13,21,28,36,46,58,78,104,96,30,0])+7; du=np.abs(uv[:,0]-1165.5); inh=(du<hh)&(uv[:,1]>505)&(uv[:,1]<955)&(L!=H1); fh=inh&(L==HEAD)&(uv[:,1]<585); sg=np.where(uv[:,0]>=1165.5,1.0,-1.0); uv[fh,0]=1165.5+sg[fh]*(2*hh[fh]-du[fh]); see[fh]=1.0; conf[inh&~fh]=0
            h2=np.interp(uv[:,1],[590,600,640,680,715,745,752],[0,8,44,82,113,100,0])+6; ih2=(du<h2)&(uv[:,1]>590)&(uv[:,1]<752)&(L==HEAD)&~fh; conf[ih2]=0; conf[(L==H1)&(du>hh+2)]=0; conf[(L==H2)&(du>h2+2)]=0
            q=e; r=lambda PX:PX; pr=VW.proj(P[e],np.ones(len(e)),'front')[0]; rl=VW.proj(EP[row*m0],np.ones(len(e)),'front')[0]; ru=VW.proj(EP[row*m0+m0-1],np.ones(len(e)),'front')[0]; a=EA; g=lerp(EFL,et)*(1-a)[:,None]+lerp(EFU,et)*a[:,None]
            b=ss(et,.10,.24)[:,None]; inn=(L[e]==EI); uv[e]=np.where(inn[:,None],uv[e]*(1-b)+g*b,uv[e]); f2=fc[e]; fc[e]=np.where(inn,np.maximum(f2,.8*b[:,0]),f2*(1-.8*b[:,0])); see[e]=np.where(inn,np.maximum(see[e],b[:,0]),see[e])
        if nm=='back':
            conf*=.95*ss(-z,.52,.74); 
            hw=np.interp(uv[:,1],[430,480,560,650,760,900,1040,1100,1200,1235],[0,66,74,58,46,40,52,70,70,70])+9; dx=1166-uv[:,0]; k=(dx<hw)&(uv[:,1]>440)&(L!=TL)&(z<-1.0); uv[k,0]=1166-(2*hw[k]-dx[k])       # 꼬리에 가린 자리는 바로 옆 살을 비춰서
            tl=L==TL; Tq=np.array(B.TAIL); dq=np.r_[0,np.cumsum(np.hypot(*np.diff(Tq[:,:2],axis=0).T))]; tq=np.linspace(0,dq[-1],600); Cq=np.c_[np.interp(tq,dq,Tq[:,0]),np.interp(tq,dq,Tq[:,1])]; Rq=np.interp(tq,dq,Tq[:,2]); _,ii=cKDTree(Cq).query(np.c_[z[tl],y[tl]]); a=np.clip(x[tl]/(Rq[ii]*1.28),0,.93); vv=np.interp(tq[ii]/dq[-1],[0,.15,1],[480,570,1080]); hh=np.interp(vv,[480,560,650,760,900,1040,1100],[62,70,54,42,31,20,18]); uv[tl]=np.c_[1166-a*hh,vv]; fc[tl]=.95; see[tl]=1; conf[tl]=1
            pr=VW.proj(P[e],np.ones(len(e)),'back')[0]; rl=VW.proj(EP[row*m0],np.ones(len(e)),'back')[0]; ru=VW.proj(EP[row*m0+m0-1],np.ones(len(e)),'back')[0]; a=EA; g=lerp(EBL,et)*(1-a)[:,None]+lerp(EBU,et)*a[:,None]; o_=L[e]==EO; b=np.maximum(ss(et,.02,.10),.45); uv[e]=np.where(o_[:,None],g,uv[e]); fc[e]=np.where(o_,.8*b,0); see[e]=np.where(o_,1.0,0); conf[e]=np.where(o_,1.0,0)
        if nm=='top': conf*=.72; conf*=1-ear; conf*=ss(y,.70,.92); conf*=np.where((L==HEAD)&(z>1.42)&(x>.10),.35,1.0); conf*=np.where((L==HEAD)&(x<.10)&(y>1.02)&(y<1.36)&(z>1.30),1.5,1.0); 
        if nm=='bottom':
            conf*=.80; conf*=1-ear; leg=W[:,[IX[q+'_l'] for q in ('elb','fore','car','can','ffoot','stif','shank','hock','meta','hfoot')]].sum(1); conf*=np.where((L==SF)|(L==SH_),1,(1-ss(leg,.3,.7))*ss(np.minimum(dh,df),-.01,.06)); conf*=ss(.86-y,0,.22)
            # 배 뒤쪽 가운데는 앞쪽 배의 살을 비춰 쓴다
            zz=P[:,2]; k=(zz<-.50)&(L!=SF)&(L!=SH_); Pm=P[k].copy(); Pm[:,2]=-1.0-zz[k]; Pm[:,2]=np.clip(Pm[:,2],-.5,.12); uk,_,_=v.uv(Pm,w[k]*0); uv[k]=uk; see[k]=1
            for lab,(u0,u1,v0,v1) in ((SF,(786,976,722,536)),(SH_,(1960,2119,770,585))):
                q=L==lab
                if q.any(): xa,xb=x[q].min(),x[q].max(); za,zb=z[q].min(),z[q].max(); uv[q]=np.c_[u0+(zb-z[q])/(zb-za)*(u1-u0),v0+(x[q]-xa)/(xb-xa)*(v1-v0)]; fc[q]=1; see[q]=1; conf[q]=1.0
        # 아랫입술과 턱: 아래에서 본 사진만 쓴다(앞 사진은 여기서 길게 늘어난다)
        if True:
            ji=MO.inside(x,y,z)*(L==HEAD)*ss(z,1.56,1.62)
            if nm=='bottom': fc=np.maximum(fc,.9*ji); conf=conf*(1-ji)+1.15*ji; see=np.maximum(see,ji)
            else: conf=conf*(1-ji)
        wt=conf*see*np.clip(fc,0,1)
        # 보이는 자리의 가장자리는 부드럽게 사라지게(경계의 톱니를 없앤다)
        g=np.zeros((S,S),np.uint8); g[m]=wt>.03; g2=cv2.erode(cv2.copyMakeBorder(g|(~m).astype(np.uint8),1,1,1,1,cv2.BORDER_CONSTANT,value=1),np.ones((3,3),np.uint8))[1:-1,1:-1]; dt=cv2.distanceTransform(g2,cv2.DIST_L2,3)[m]; wt=wt*np.clip(dt/14.0,.02,1)
        if nm!='side': wt[body]*=np.maximum(feather(wt,.55,.97),.004)
        a=rast.samp(im,uv); l=rast.samp(lo,uv)
        if nm in ('front','back'):
            i2,l2=prep(v.im,cv2.erode(mask.astype(np.uint8),np.ones((13,13),np.uint8))>0,9.0); q=(L==EI)|(L==EO); a[q]=rast.samp(i2,uv[q]); l[q]=rast.samp(l2,uv[q])
        if nm=='side':
            for k_,q in LEG.items(): i_,u_,w_,n_,m_=[np.concatenate(c) for c in zip(*q)]; g_=rast.samp(vl,m_)/np.maximum(rast.samp(vl,u_),1)*(np.maximum(rast.samp(lo,u_),1)/np.maximum(rast.samp(vl,u_),1))**-.55; LEG[k_]=dict(i=i_,a=(rast.samp(im,u_)*g_).clip(0,255).astype(np.float32),l=(rast.samp(lo,u_)*g_).clip(0,255).astype(np.float32),w=w_.astype(np.float32),n=n_.astype(np.float32)); print('  ',k_,'칸',len(i_))
        out[nm]=(a.astype(np.float32),l.astype(np.float32),wt.astype(np.float32),fc.astype(np.float32),see.astype(np.float32)); V_[nm]=uv.astype(np.float32); print(nm,'%.1fs'%(time.time()-t0),'쓰이는 칸 %.2f'%((wt>.05).mean()))
    # 어느 사진에도 바로 보이지 않는 벽(깊은 골의 안쪽)은 옆구리 살의 잔무늬를 세 방향에서 입힌다
    im=cv2.imread(U+VW.FILE['side']); mask=cv2.imread(O+'mask_side.png',0)>127; im,lo=prep(im,mask,12.0); an=np.abs(N); fz=an[:,2]>an[:,1]; tri=lambda q,a,b:a+np.abs((q-a)%(2*(b-a))-(b-a))*0+np.where(((q-a)//(b-a))%2==0,(q-a)%(b-a),(b-a)-(q-a)%(b-a)); du=np.where(fz,x,z)/rast.s; dv=np.where(fz,y,x)/rast.s; q=np.c_[tri(du+1300,1290,1560),tri(dv+640,640,860)]; out['donor']=(rast.samp(im,q).astype(np.float32),rast.samp(lo,q).astype(np.float32))
    np.savez(O+'../w/donor%s.npz'%tag,a=out['donor'][0],l=out['donor'][1],et=np.r_[et],e=e); out.pop('donor')
    np.savez(O+'../w/sampled%s.npz'%tag,**{k+'_a':v[0] for k,v in out.items()},**{k+'_l':v[1] for k,v in out.items()},**{k+'_w':v[2] for k,v in out.items()},**{k+'_f':v[3] for k,v in out.items()},**{k+'_uv':v for k,v in V_.items()},**{k+'_'+q:v for k,d_ in LEG.items() for q,v in d_.items()}); print('저장 %.1fs'%(time.time()-t0))
if __name__=='__main__': main()
