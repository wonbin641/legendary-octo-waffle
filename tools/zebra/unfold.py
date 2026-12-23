"""펼치기: 곳마다 이름표를 붙여 솔기를 정하고(눈에 덜 띄는 다리 안쪽·배 옆·목 뒤), 블렌더로 고르게 펴서 한 장에 담는다."""
from place import W, O, zy, uv as px
import numpy as np, time, bones as BN, body as B, rast, scipy.sparse as sp
from scipy.sparse.csgraph import connected_components as cc; from scipy.spatial import cKDTree
IX=BN.IX; ss=B.ss
OUT,IN,HEAD,EO,EI,TL,HF,HH,MN,LF,LH=range(11); NL=11; NAME=['몸 바깥','배와 다리 안쪽','머리','귀 겉','귀 속','꼬리','앞발굽','뒷발굽','갈기 밑동','앞다리','뒷다리']
DENS=[1.0,.86,1.42,1.30,1.25,.95,.85,.85,1.15,1.05,1.05]
def labels(V,F,N,Wt):
    P=V[F].mean(1); n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12); x,y,z=P.T; w=Wt[F].mean(1); L=np.full(len(F),OUT)
    mid=V[V[:,0]<1e-6]; zb=np.linspace(-.86,.90,40); low=np.array([(lambda q: q.min() if len(q) else np.nan)(mid[(np.abs(mid[:,2]-q)<.04)&(mid[:,1]<1.25),1]) for q in zb]); ok=~np.isnan(low); yb=np.interp(z,zb[ok],low[ok])+np.interp(z,[-.9,-.7,-.4,.2,.5,.7,.9],[.02,.05,.085,.085,.07,.055,.03]); g=(y-yb)/.1
    for T,rg in ((B.FORE,(.30,.80)),(B.HIND,(-1.02,-.50))):
        T=np.array(T,float); o=np.argsort(T[:,0]); xi=np.interp(y,T[o,0],T[o,3]); xo=np.interp(y,T[o,0],T[o,4]); xc=(xi+xo)/2; b=(xo-xi)/2; gl=(x-xc)/b+.40; k=(z>rg[0])&(z<rg[1]); top=.86 if rg[0]>0 else .92; h=np.clip((top+.06-y)/.12,0,1)*k; g=g*(1-h)+gl*h; ins=k&(y>top-.05)&(x<xi+.03); g=np.where(ins&(y<yb+.20),np.minimum(g,-.01),g)
    L[g<0]=IN; lf=w[:,[IX[q+'_l'] for q in('elb','fore','car','can','past')]].sum(1); L[(L==OUT)&(lf>.5)]=LF; lf=w[:,[IX[q+'_l'] for q in('shank','hock','meta','hpast')]].sum(1); L[(L==OUT)&(lf>.5)]=LH
    hd=w[:,IX['head']]+w[:,IX['jaw']]; L[hd>.5]=HEAD; m=(y>B.mane_lo(np.clip(z,*B.MZ))+.004)&(z>B.MZ[0]-.005)&(z<B.MZ[1]+.005)&(x<.045)&(w[:,IX['ear_l']]<.3); L[m]=MN
    e=w[:,IX['ear_l']]>.42; Pe,Ue=B.ear_surface(); _,i=cKDTree(Pe).query(P[e]); uu=np.unique(Ue[:,0]); c=np.array([Pe[Ue[:,0]==u].mean(0) for u in uu]); cen=c[np.searchsorted(uu,Ue[i,0]).clip(0,len(uu)-1)]; inn=((cen-P[e])*n[e]).sum(1)>0; q=np.where(e)[0]; L[q[inn]]=EI; L[q[~inn]]=EO
    L[w[:,[IX['tail%d'%k] for k in range(1,6)]].sum(1)>.5]=TL
    for h,l in ((B.HOOF['f'],HF),(B.HOOF['h'],HH)): s=np.clip((z-h['heel'])/(h['toe']-h['heel']),0,1); L[(y<.030+.044*s**1.2)&((z>0)==(h['toe']>0))]=l
    return L
def clean(F,L,it=10):
    """섬처럼 떨어진 조각은 이웃 이름표로, 가장자리는 다수결로 매끄럽게"""
    m=len(F); E=np.sort(np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]],1); t=np.tile(np.arange(m),3); o=np.lexsort((E[:,1],E[:,0])); E=E[o]; t=t[o]; q=np.where((E[1:]==E[:-1]).all(1))[0]; a,b=t[q],t[q+1]; A=sp.coo_matrix((np.ones(2*len(a)),(np.r_[a,b],np.r_[b,a])),(m,m)).tocsr(); L=L.copy(); fix=(L==HF)|(L==HH)|(L==MN)|(L==EO)|(L==EI)
    for k in range(it): H=np.zeros((m,NL)); H[np.arange(m),L]=1; S=A@H+H*.9; L=np.where(fix,L,S.argmax(1))
    for k in range(20):
        same=L[a]==L[b]; g=sp.coo_matrix((np.ones(same.sum()),(a[same],b[same])),(m,m)); n,l=cc(g,directed=False); c=np.bincount(l); big={}
        for i in range(n): lab=L[np.argmax(l==i)]; big[lab]=max(big.get(lab,(0,-1)),(c[i],i))
        keep=np.zeros(n,bool)
        for cn,i in big.values(): keep[i]=True
        bad=~keep[l]
        if not bad.any(): break
        H=np.zeros((m,NL)); H[np.where(~bad)[0],L[~bad]]=1; S=A@H; ch=bad&(S.sum(1)>0); L[ch]=S[ch].argmax(1)
    return L
def unwrap(V,F,L,margin=.0030,iters=40):
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); me=bpy.data.meshes.new('r'); me.from_pydata(V.tolist(),[],F.tolist()); me.update(); ob=bpy.data.objects.new('r',me); bpy.context.collection.objects.link(ob); bpy.context.view_layer.objects.active=ob; ob.select_set(True)
    E=np.zeros(len(me.edges)*2,int); me.edges.foreach_get('vertices',E); E=np.sort(E.reshape(-1,2),1); k_=E[:,0]*len(V)+E[:,1]; lo=np.full(len(E),99); hi=np.full(len(E),-1); srt=np.argsort(k_)
    for a,b in ((0,1),(1,2),(2,0)): e=np.sort(F[:,[a,b]],1); i=srt[np.searchsorted(k_[srt],e[:,0]*len(V)+e[:,1])]; np.minimum.at(lo,i,L); np.maximum.at(hi,i,L)
    # 꼬리와 발굽은 대롱이라 뒤쪽(가운데 선)을 따라 튼다: 반쪽이라 꼬리는 이미 열려 있다
    me.edges.foreach_set('use_seam',lo!=hi); me.uv_layers.new(name='uv'); me.polygons.foreach_set('use_smooth',np.ones(len(F),bool)); me.update(); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); t=time.time()
    bpy.ops.uv.unwrap(method='ANGLE_BASED',fill_holes=True,margin=.001); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH',fill_holes=True,iterations=iters,margin=.001,no_flip=True); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT'); print('펴기 %.1fs'%(time.time()-t)); q=np.zeros(len(F)*6); me.uv_layers[0].data.foreach_get('uv',q); q=q.reshape(-1,3,2)
    for l in range(NL):
        m=L==l
        if m.any(): c=q[m].reshape(-1,2).mean(0); q[m]=c+(q[m]-c)*DENS[l]
    me.uv_layers[0].data.foreach_set('uv',q.ravel()); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,rotate_method='ANY',scale=True,margin_method='FRACTION',margin=margin,shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT'); q=np.zeros(len(F)*6); me.uv_layers[0].data.foreach_get('uv',q); print('담기 %.1fs'%(time.time()-t)); return q.reshape(-1,3,2)
def stats(V,F,q,L,size=2048):
    a3=np.linalg.norm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),axis=1)/2; d1=q[:,1]-q[:,0]; d2=q[:,2]-q[:,0]; a2=(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0])/2; print('덮은 비율 %.3f'%np.abs(a2).sum(),'뒤집힌 면',(np.sign(a2)!=np.sign(np.median(a2))).sum())
    for l in range(NL):
        m=L==l
        if m.any(): d=np.sqrt(np.abs(a2[m])/np.maximum(a3[m],1e-12))*size; k=np.argsort(d); c=np.cumsum(a3[m][k]); f=lambda p:d[k][min(np.searchsorted(c,p*c[-1]),len(c)-1)]; print('  %s: 면 %d 넓이 %.2f m2, 촘촘함 px/m 5%% %.0f 가운데 %.0f 95%% %.0f'%(NAME[l],m.sum(),a3[m].sum(),f(.05),f(.5),f(.95)))
if __name__=='__main__':
    import cv2; d=np.load(W+'near.npz'); V,F,N,Wt=[d[k] for k in 'VFNW']; L=clean(F,labels(V,F,N,Wt)); q=unwrap(V,F,L); stats(V,F,q,L); np.savez(W+'near_uv.npz',V=V,F=F,N=N,W=Wt,U=d['U'],L=L,uv=q)
    im=np.full((1300,1300,3),250,np.uint8); col=np.random.RandomState(5).randint(90,235,(NL,3))
    for t in range(len(F)): cv2.fillPoly(im,[(q[t]*[1300,-1300]+[0,1300]).astype(np.int32)],col[L[t]].tolist())
    cv2.polylines(im,[(q[t]*[1300,-1300]+[0,1300]).astype(np.int32) for t in range(len(F))],True,(70,70,70),1)
    c=np.repeat(col[L],3,0).astype(float); VV=V[F].reshape(-1,3); FF=np.arange(len(VV)).reshape(-1,3); NN=N[F].reshape(-1,3); a=rast.view3(VV,FF,(5.6,1.1,2.2),tgt=(0,.95,.2),fov=26,w=800,h=650,col=c,N=NN,amb=.8); b=rast.view3(VV,FF,(-2.4,-.3,3.2),tgt=(.1,.95,.3),fov=32,w=800,h=650,col=c,N=NN,amb=.8); cv2.imwrite(O+'uv.jpg',np.hstack([im,np.vstack([a,b])]),[1,88])
