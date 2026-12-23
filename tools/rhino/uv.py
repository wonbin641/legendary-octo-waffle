"""펼치기: 곳마다 이름표를 붙여 솔기를 정하고(눈에 덜 띄는 다리 안쪽·배·목의 골), 블렌더로 고르게 펴서 한 장에 담는다."""
import numpy as np, time, sys, bones as BN, body as B, shape as SH, rast
from head import O; from scipy.sparse.csgraph import connected_components as cc; import scipy.sparse as sp
s,U0,V0=SH.s,SH.U0,SH.V0; IX=BN.IX
OUT,IN,HEAD,H1,H2,EO,EI,TL,SF,SH_,LF=range(11); NL=11; NAME=['바깥','안쪽','머리','앞뿔','뒷뿔','귀 겉','귀 속','꼬리','앞발바닥','뒷발바닥','앞다리']
DENS=[1.0,.74,1.42,1.45,1.45,1.35,1.35,1.0,.85,.85,1.05]
def labels(V,F,N,W):
    P=V[F].mean(1); n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12); x,y,z=P.T; w=W[F].mean(1); L=np.full(len(F),OUT)
    mid=V[V[:,0]<1e-6]; zb=np.linspace(-1.2,1.15,48); low=np.array([mid[(np.abs(mid[:,2]-q)<.05)&(mid[:,1]<1.1),1].min() if ((np.abs(mid[:,2]-q)<.05)&(mid[:,1]<1.1)).any() else np.nan for q in zb]); ok=~np.isnan(low); yb=np.interp(z,zb[ok],low[ok])+np.interp(z,[-1.2,-1.0,-.6,.0,.35,.7,1.15],[.03,.05,.075,.075,.06,.06,.055])
    g=(y-yb)/.1
    for T,zc_,rg in ((B.FORE,.53,(.15,.92)),(B.HIND,-1.1,(-1.45,-.62))):
        T=np.array(T,float); ty=(V0-T[:,0])*s; o=np.argsort(ty); xi=np.interp(y,ty[o],T[o,3]); xo=np.interp(y,ty[o],T[o,4]); xc=(xi+xo)/2; b=(xo-xi)/2; gl=(x-xc)/b+.42; k=(z>rg[0])&(z<rg[1]); top=.60 if zc_>0 else .66; h=np.clip((top+.05-y)/.10,0,1)*k; g=g*(1-h)+gl*h
        ins=k&(y>top-.05)&(x<xi+.05); g=np.where(ins&(y<yb+.18),np.minimum(g,-.01),g)      # 다리 안쪽 위는 배와 이어짐
    L[g<0]=IN; lf=w[:,[IX[q+'_l'] for q in('hum','elb','fore','car','can','ffoot')]].sum(1); L[(L==OUT)&(lf>.5)]=LF       # 앞다리는 치마 살의 골에서 자른다
    hd=w[:,IX['head']]+w[:,IX['jaw']]; L[hd>.5]=HEAD
    pr=[]
    for i in range(0,len(P),200000): q=P[i:i+200000].astype(np.float32); pr.append((B.horn(q[:,0],q[:,1],q[:,2],B.HORN1),B.horn(q[:,0],q[:,1],q[:,2],B.HORN2)))
    h1=np.concatenate([a for a,_ in pr]); h2=np.concatenate([b for _,b in pr]); L[np.abs(h1)<.0028]=H1; L[np.abs(h2)<.0028]=H2
    e=w[:,IX['ear_l']]>.5; Pe,Ue=B.ear_surface(); from scipy.spatial import cKDTree; d,i=cKDTree(Pe).query(P[e]); q=P[e]-Pe[i]; ne=n[e]; tn=np.cross(Pe[np.minimum(i+420,len(Pe)-1)]-Pe[i],Pe[np.minimum(i+1,len(Pe)-1)]-Pe[i]); inner=(ne*tn).sum(1); 
    c=np.array([(Pe[Ue[:,0]==u]).mean(0) for u in np.unique(Ue[:,0])]); uu=np.unique(Ue[:,0]); cen=c[np.searchsorted(uu,Ue[i,0]).clip(0,len(uu)-1)]; inn=((cen-P[e])*ne).sum(1)>0; L[np.where(e)[0][inn]]=EI; L[np.where(e)[0][~inn]]=EO
    t=w[:,[IX['tail1'],IX['tail2'],IX['tail3'],IX['tail4']]].sum(1)>.5; L[t]=TL
    so=(n[:,1]<-.50)&(y<.05); L[so&(z>0)]=SF; L[so&(z<0)]=SH_
    return L
def clean(F,L,it=12,minf=40):
    """섬처럼 떨어진 조각은 이웃 이름표로, 가장자리는 다수결로 매끄럽게"""
    m=len(F); E=np.sort(np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]],1); t=np.tile(np.arange(m),3); o=np.lexsort((E[:,1],E[:,0])); E=E[o]; t=t[o]; q=np.where((E[1:]==E[:-1]).all(1))[0]; a,b=t[q],t[q+1]; A=sp.coo_matrix((np.ones(2*len(a)),(np.r_[a,b],np.r_[b,a])),(m,m)).tocsr(); L=L.copy()
    for k in range(it):
        H=np.zeros((m,NL)); H[np.arange(m),L]=1; S=A@H+H*.9; L=S.argmax(1)
    for k in range(20):
        same=L[a]==L[b]; g=sp.coo_matrix((np.ones(same.sum()),(a[same],b[same])),(m,m)); n,l=cc(g,directed=False); c=np.bincount(l); big={}
        for i in range(n): lab=L[np.argmax(l==i)]; big[lab]=max(big.get(lab,(0,-1)),(c[i],i))
        keep=np.zeros(n,bool); 
        for lab,(cn,i) in big.items(): keep[i]=True
        bad=~keep[l]; 
        if not bad.any(): break
        H=np.zeros((m,NL)); g=~bad; H[np.where(g)[0],L[g]]=1; S=A@H; ch=bad&(S.sum(1)>0); L[ch]=S[ch].argmax(1)
    return L,(a,b)
def unwrap(V,F,L,margin=.0032,iters=40,seed=0):
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); me=bpy.data.meshes.new('r'); me.from_pydata(V.tolist(),[],F.tolist()); me.update(); ob=bpy.data.objects.new('r',me); bpy.context.collection.objects.link(ob); bpy.context.view_layer.objects.active=ob; ob.select_set(True)
    E=np.zeros(len(me.edges)*2,int); me.edges.foreach_get('vertices',E); E=np.sort(E.reshape(-1,2),1); K=E[:,0]*len(V)+E[:,1]; sm=np.zeros(len(E),bool); lo=np.full(len(E),99); hi=np.full(len(E),-1); srt=np.argsort(K)
    for a,b in ((0,1),(1,2),(2,0)): e=np.sort(F[:,[a,b]],1); i=srt[np.searchsorted(K[srt],e[:,0]*len(V)+e[:,1])]; np.minimum.at(lo,i,L); np.maximum.at(hi,i,L)
    sm=lo!=hi; me.edges.foreach_set('use_seam',sm); me.uv_layers.new(name='uv'); me.polygons.foreach_set('use_smooth',np.ones(len(F),bool)); me.update()
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); t=time.time()
    bpy.ops.uv.unwrap(method='ANGLE_BASED',fill_holes=True,margin=.001); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH',fill_holes=True,iterations=iters,margin=.001,no_flip=True); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT'); print('펴기 %.1fs'%(time.time()-t))
    uv=np.zeros(len(F)*6); me.uv_layers[0].data.foreach_get('uv',uv); uv=uv.reshape(-1,3,2)
    for l in range(NL):
        m=L==l
        if m.any(): c=uv[m].reshape(-1,2).mean(0); uv[m]=c+(uv[m]-c)*DENS[l]
    me.uv_layers[0].data.foreach_set('uv',uv.ravel()); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,rotate_method='ANY',scale=True,margin_method='FRACTION',margin=margin,shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
    me.uv_layers[0].data.foreach_get('uv',(q:=np.zeros(len(F)*6))); print('담기 %.1fs'%(time.time()-t)); return q.reshape(-1,3,2)
def stats(V,F,uv,L,size=2048):
    a3=np.linalg.norm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),axis=1)/2; d1=uv[:,1]-uv[:,0]; d2=uv[:,2]-uv[:,0]; a2=(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0])/2
    print('덮은 비율 %.3f'%np.abs(a2).sum(),'뒤집힌 면',(np.sign(a2)!=np.sign(np.median(a2))).sum())
    for l in range(NL):
        m=L==l
        if m.any(): d=np.sqrt(np.abs(a2[m])/np.maximum(a3[m],1e-12))*size; k=np.argsort(d); c=np.cumsum(a3[m][k]); q=lambda p:d[k][np.searchsorted(c,p*c[-1])]; print('  %s: 면 %d 넓이 %.2f m2, 촘촘함 px/m 5%% %.0f 가운데 %.0f 95%% %.0f'%(NAME[l],m.sum(),a3[m].sum(),q(.05),q(.5),q(.95)))
if __name__=='__main__':
    import cv2; d=np.load(O+'../w/near.npz'); V,F,N,W=[d[k] for k in 'VFNW']; L=labels(V,F,N,W); L,_=clean(F,L); uv=unwrap(V,F,L); stats(V,F,uv,L); np.savez(O+'../w/near_uv.npz',V=V,F=F,N=N,W=W,U=d['U'],L=L,uv=uv)
    im=np.full((1400,1400,3),250,np.uint8); col=np.random.RandomState(2).randint(90,235,(NL,3))
    for t in range(len(F)): cv2.fillPoly(im,[(uv[t]*[1400,-1400]+[0,1400]).astype(np.int32)],col[L[t]].tolist()); 
    for t in range(len(F)): cv2.polylines(im,[(uv[t]*[1400,-1400]+[0,1400]).astype(np.int32)],True,(70,70,70),1)
    c=np.repeat(col[L],3,0).astype(float); VV=V[F].reshape(-1,3); FF=np.arange(len(VV)).reshape(-1,3); NN=N[F].reshape(-1,3); a=rast.view3(VV,FF,(5.6,.9,2.2),tgt=(0,.86,.38),fov=30,w=900,h=700,col=c,N=NN,amb=.8); b=rast.view3(VV,FF,(3.0,-1.6,3.0),tgt=(0,.8,.38),fov=38,w=900,h=700,col=c,N=NN,amb=.8); cv2.imwrite(O+'uv.jpg',np.hstack([im,np.vstack([a,b])]),[1,88])
