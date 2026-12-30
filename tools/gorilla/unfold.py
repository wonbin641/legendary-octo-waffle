"""펼치기: 곳마다 이름표를 붙여 솔기를 정하고(팔다리의 안쪽, 손가락의 옆, 목), 블렌더로 고르게 펴서 한 장에 담는다. 얼굴은 두 배 촘촘하게. (사자의 unfold.py와 같은 길)"""
from place import W, O
import numpy as np, time, bones as BN, body as B, rast, scipy.sparse as sp
from scipy.sparse.csgraph import connected_components as cc
IX=BN.IX; ss=B.ss
TOR,ARO,ARI,HEAD,EO,EI,MO,HAB,HAP,LEO,LEI,FOT,FOB=range(13); NL=13; NAME=['몸통','팔 바깥','팔 안쪽','머리','귀 앞','귀 뒤','입안','손등','손바닥','다리 바깥','다리 안쪽','발등','발바닥']
DENS=[.80,.74,.66,1.95,1.7,1.2,.80,1.45,1.05,.78,.66,1.10,.85]
def labels(V,F,N,Wt,cav):
    P=V[F].mean(1); n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12); x,y,z=P.T; w=Wt[F].mean(1); L=np.full(len(F),TOR); S=lambda *q: w[:,[IX[k] for k in q]].sum(1)
    # 팔: 살이 팔의 것이면. 안쪽(몸 쪽 뒤)과 바깥(앞과 옆)으로 가른다. 겨드랑이 위의 어깨는 몸통과 한 장
    ar=B.limbs_arm(P); to=B.torso(P); a=(ar<to-.012)&(y<1.02-.45*np.clip(.36-x,0,.2))&(z>.35)&(y>.14); wq,s,u,t=B.ARM.at(P); ang=np.degrees(np.arctan2(s,u)); ins=np.abs((ang-(-128)+180)%360-180)<72      # (s: 옆, u: 앞)
    L[a]=np.where(ins[a],ARI,ARO)
    lg=S('thigh_l','kne_l','shank_l','ank_l','foot_l','toes_l','hall_l'); k=((lg>.5)&(y<.72)|(y<.52))&(z<.05); wq,s,u,t=B.SHANK.at(P); wt,s2,u2,_=B.THIGH.at(P); s=np.where(y>.47,s2,s); u=np.where(y>.47,u2,u); ang=np.degrees(np.arctan2(s,u)); ins=np.abs((ang-(-105)+180)%360-180)<66; L[k]=np.where(ins[k],LEI,LEO)
    # 손과 손가락: 등 쪽과 바닥 쪽. 손가락은 마디마다 제 등 쪽이 어디인지로
    h=(y<.262)&(z>.72)&(x>.28); d=np.stack([q(P[h]) for q in B.FING_]+[B.THUMB_(P[h]),B.HAND_(P[h])],1); k=d.argmin(1); up=np.zeros(h.sum())
    for i,q in enumerate(B.FING_+[B.THUMB_,B.HAND_]): m=k==i; wq,s,u,t=q.at(P[h][m]); r=q.of(q.C[:,3],wq); up[m]=u/np.maximum(r,.004)
    L[h]=np.where(up>-.12,HAB,HAP)
    f=(y<.115)&(z<0)&(x>.05); L[f&(n[:,1]>-.35)]=FOT; L[f&(n[:,1]<=-.35)&(y<.05)]=FOB
    hd=S('head','jaw','lip_l','lipu','lipd','brow_l'); L[(hd>.55)&(z>.60)]=HEAD
    q=(P-np.array(B.EAR['c']))@B.EARM; e=((q/[.034,.047,.022])**2).sum(1)<1; e&=x>.160; L[e&(q[:,2]>.0005)]=EO; L[cav[F].sum(1)>=2]=MO; return L
def clean(F,L,it=10):
    """섬처럼 떨어진 조각은 이웃 이름표로, 가장자리는 다수결로 매끄럽게"""
    m=len(F); E=np.sort(np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]],1); t=np.tile(np.arange(m),3); o=np.lexsort((E[:,1],E[:,0])); E=E[o]; t=t[o]; q=np.where((E[1:]==E[:-1]).all(1))[0]; a,b=t[q],t[q+1]; A=sp.coo_matrix((np.ones(2*len(a)),(np.r_[a,b],np.r_[b,a])),(m,m)).tocsr(); L=L.copy(); fix=np.isin(L,(MO,))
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
SHEET=(560,330)      # 눈·이빨·혀·손톱의 작은 그림들이 들어갈 네모(칸, parts.py)
def unwrap(V,F,L,margin=.0028,iters=40):
    n0=len(F); V=np.r_[V,[(5,0,0),(6,0,0),(6,1,0),(5,1,0)]]; k=len(V)-4; F=np.r_[F,[(k,k+1,k+2),(k,k+2,k+3)]]; L=np.r_[L,[NL,NL]]
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); me=bpy.data.meshes.new('r'); me.from_pydata(V.tolist(),[],F.tolist()); me.update(); ob=bpy.data.objects.new('r',me); bpy.context.collection.objects.link(ob); bpy.context.view_layer.objects.active=ob; ob.select_set(True)
    E=np.zeros(len(me.edges)*2,int); me.edges.foreach_get('vertices',E); E=np.sort(E.reshape(-1,2),1); k_=E[:,0]*len(V)+E[:,1]; lo=np.full(len(E),99); hi=np.full(len(E),-1); srt=np.argsort(k_)
    for a,b in ((0,1),(1,2),(2,0)): e=np.sort(F[:,[a,b]],1); i=srt[np.searchsorted(k_[srt],e[:,0]*len(V)+e[:,1])]; np.minimum.at(lo,i,L); np.maximum.at(hi,i,L)
    me.edges.foreach_set('use_seam',lo!=hi); me.uv_layers.new(name='uv'); me.polygons.foreach_set('use_smooth',np.ones(len(F),bool)); me.update(); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); t=time.time()
    bpy.ops.uv.unwrap(method='ANGLE_BASED',fill_holes=True,margin=.001); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH',fill_holes=True,iterations=iters,margin=.001,no_flip=True); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT'); print('펴기 %.1fs'%(time.time()-t)); q=np.zeros(len(F)*6); me.uv_layers[0].data.foreach_get('uv',q); q=q.reshape(-1,3,2)
    for l in range(NL):
        m=L==l
        if m.any(): c=q[m].reshape(-1,2).mean(0); q[m]=c+(q[m]-c)*DENS[l]
    a3=np.linalg.norm(np.cross(V[F[:n0,1]]-V[F[:n0,0]],V[F[:n0,2]]-V[F[:n0,0]]),axis=1)/2; m=L[:n0]==HEAD; d1,d2=q[:n0][m][:,1]-q[:n0][m][:,0],q[:n0][m][:,2]-q[:n0][m][:,0]; un=np.sqrt(np.abs(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]).sum()/2/a3[m].sum())/1850.0; w,h=SHEET[0]*un,SHEET[1]*un; q[n0:]=np.array([[(0,0),(w,0),(w,h)],[(0,0),(w,h),(0,h)]])+[9,9]      # (머리가 1,850칸/m일 때 이 네모가 SHEET만큼)
    me.uv_layers[0].data.foreach_set('uv',q.ravel()); pin=np.zeros(len(F)*3,bool); pin[n0*3:]=True; me.uv_layers[0].pin.foreach_set('value',pin) if len(me.uv_layers[0].pin) else [setattr(me.uv_layers[0].data[i],'pin_uv',True) for i in range(n0*3,len(F)*3)]; best=None
    for how in (dict(shape_method='CONCAVE',rotate_method='ANY'),):
        me.uv_layers[0].data.foreach_set('uv',q.ravel()); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=margin,pin=True,pin_method='ROTATION',**how); bpy.ops.object.mode_set(mode='OBJECT'); g=np.zeros(len(F)*6); me.uv_layers[0].data.foreach_get('uv',g); g=g.reshape(-1,3,2); d1,d2=g[:,1]-g[:,0],g[:,2]-g[:,0]; c=np.abs(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]).sum()/2; print('담기',how,'%.3f %.1fs'%(c,time.time()-t))
        if g.min()>-1e-4 and g.max()<1.0001 and (best is None or c>best[0]): best=(c,g)
    g=best[1]; r=g[n0:].reshape(-1,2); print('작은 그림의 네모(칸)',np.round((r.max(0)-r.min(0))*2048)); return g[:n0],np.r_[r.min(0),r.max(0)]
def stats(V,F,q,L,size=2048):
    a3=np.linalg.norm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),axis=1)/2; d1=q[:,1]-q[:,0]; d2=q[:,2]-q[:,0]; a2=(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0])/2; print('덮은 비율 %.3f'%np.abs(a2).sum(),'뒤집힌 면',(np.sign(a2)!=np.sign(np.median(a2))).sum())
    for l in range(NL):
        m=L==l
        if m.any(): d=np.sqrt(np.abs(a2[m])/np.maximum(a3[m],1e-12))*size; k=np.argsort(d); c=np.cumsum(a3[m][k]); f=lambda p:d[k][min(np.searchsorted(c,p*c[-1]),len(c)-1)]; print('  %s: 면 %d 넓이 %.2f m2, 촘촘함 px/m 5%% %.0f 가운데 %.0f 95%% %.0f'%(NAME[l],m.sum(),a3[m].sum(),f(.05),f(.5),f(.95)))
if __name__=='__main__':
    import cv2, sys; d=np.load(W+'near.npz'); V,F,N,Wt=[d[k] for k in 'VFNW']; L=clean(F,labels(V,F,N,Wt,d['cav'])); col=np.random.RandomState(11).randint(80,240,(NL,3)); im=np.full((1300,1300,3),250,np.uint8)
    if len(sys.argv)<2:
        q,sh=unwrap(V,F,L); stats(V,F,q,L); np.savez(W+'near_uv.npz',V=V,F=F,N=N,W=Wt,U=d['U'],L=L,uv=q,cav=d['cav'],sheet=sh); cv2.rectangle(im,tuple(int(c) for c in (sh[0]*1300,1300-sh[3]*1300)),tuple(int(c) for c in (sh[2]*1300,1300-sh[1]*1300)),(90,90,90),2)
        for t in range(len(F)): cv2.fillPoly(im,[(q[t]*[1300,-1300]+[0,1300]).astype(np.int32)],col[L[t]].tolist())
        cv2.polylines(im,[(q[t]*[1300,-1300]+[0,1300]).astype(np.int32) for t in range(len(F))],True,(70,70,70),1)
    c=np.repeat(col[L],3,0).astype(float); VV=V[F].reshape(-1,3); FF=np.arange(len(VV)).reshape(-1,3); NN=N[F].reshape(-1,3); s=dict(col=c,N=NN,amb=.8); a=[rast.view3(VV,FF,(5.2,1.0,2.4),tgt=(0,.80,.1),fov=26,w=700,h=650,**s),rast.view3(VV,FF,(-2.4,.3,2.6),tgt=(.1,.70,.2),fov=36,w=700,h=650,**s),rast.view3(VV,FF,(1.3,.5,3.2),tgt=(.45,.12,.95),fov=9,w=700,h=650,**s),rast.view3(VV,FF,(1.0,.15,-2.2),tgt=(.40,.12,.92),fov=11,w=700,h=650,**s)]; cv2.imwrite(O+'uv.jpg',np.hstack([im,np.vstack([np.hstack(a[:2]),np.hstack(a[2:])])]),[1,88])
