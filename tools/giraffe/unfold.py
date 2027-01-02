"""펼치기: 곳마다 이름표를 붙여 솔기를 정하고(다리의 안쪽, 목덜미, 배), 블렌더로 고르게 펴서 한 장에 담는다. 얼굴은 더 촘촘하게.
   왼쪽 반만 펴서 오른쪽은 거울로 함께 쓴다. 다만 목의 앞쪽은 사진의 무늬가 좌우로 어긋나 있어서, 그 띠만 왼쪽과 오른쪽이 제 자리를 따로 갖는다(STRIP: 가운데 선에서 거울로 이어 붙인 한 조각).
   (사자, 고릴라의 unfold.py와 같은 길)"""
from place import W, O
import numpy as np, time, bones as BN, body as B, rast, scipy.sparse as sp
from scipy.sparse.csgraph import connected_components as cc
IX=BN.IX; ss=B.ss
TOR,NEK,STR,HEAD,EO,EI,MO,FLO,FLI,HLO,HLI,HOF,SOL,TAI,BEL=range(15); NL=15; NAME=['몸통','목 옆','목 앞','머리','귀 안','귀 뒤','입안','앞다리 바깥','앞다리 안쪽','뒷다리 바깥','뒷다리 안쪽','발굽','발바닥','꼬리','배']
DENS=[.98,1.0,1.0,1.95,1.5,1.2,.60,1.0,.80,1.0,.80,1.05,.5,.72,.70]
def labels(V,F,N,Wt,cav):
    """면마다의 조각. 갈라지는 줄은 low.py가 면을 미리 그 줄을 따라 갈라 두었다(line)"""
    from low import line, TAILBOX
    P=V[F].mean(1); n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12); x,y,z=P.T; L=np.full(len(F),TOR); g=lambda k: line(k,V,Wt)[F].mean(1)>0; tb=TAILBOX(P)
    L[g('neck')&(y>2.70)&(z>.1)]=NEK; L[g('strip')&(y>2.66)&(y<4.2)&(z>.55)&(L==NEK)]=STR; L[g('head')&(y>3.9)]=HEAD; L[g('belly')&(y<2.25)&(y>1.78)&(n[:,1]<-.2)]=BEL
    leg=g('leg')&~tb&((z>.18)|(z<-.20)); out=g('in'); L[leg&(z>.05)]=np.where(out,FLO,FLI)[leg&(z>.05)]; L[leg&(z<.05)]=np.where(out,HLO,HLI)[leg&(z<.05)]; L[tb&g('tail')]=TAI
    q=np.where(y<.150)[0]; k=B.HOOF; top=np.where(z[q]>0,B.hoof_top(B.hoof_loc(P[q],k['fore'])[1],k['fore']),B.hoof_top(B.hoof_loc(P[q],k['hind'])[1],k['hind'])); L[q[y[q]<top+.006]]=HOF; L[(y<.03)&(n[:,1]<-.55)]=SOL
    q=np.where(g('ear'))[0]; s,k,hh,ee=B.ear_loc(P[q]); o=B._earax()[3]; L[q]=np.where((s>-.02)&((hh>0)|(n[q]@o>.35)),EO,EI); L[cav[F].sum(1)>=2]=MO; return L
def clean(F,L,it=3):
    """섬처럼 떨어진 조각은 이웃 이름표로, 가장자리는 다수결로 매끄럽게"""
    m=len(F); E=np.sort(np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]],1); t=np.tile(np.arange(m),3); o=np.lexsort((E[:,1],E[:,0])); E=E[o]; t=t[o]; q=np.where((E[1:]==E[:-1]).all(1))[0]; a,b=t[q],t[q+1]; A=sp.coo_matrix((np.ones(2*len(a)),(np.r_[a,b],np.r_[b,a])),(m,m)).tocsr(); L=L.copy(); fix=~np.isin(L,(EO,EI,HOF,SOL))
    for k in range(it): H=np.zeros((m,NL)); H[np.arange(m),L]=1; S=A@H+H*.9; L=np.where(fix,L,S.argmax(1))
    for k in range(20):
        same=L[a]==L[b]; g=sp.coo_matrix((np.ones(same.sum()),(a[same],b[same])),(m,m)); n,l=cc(g,directed=False); c=np.bincount(l); big={}
        for i in range(n): lab=L[np.argmax(l==i)]; big.setdefault(lab,[]).append((c[i],i))
        keep=np.zeros(n,bool)
        for lab,q in big.items():
            q.sort(reverse=True)
            for cn,i in q[:4 if lab in(HOF,SOL) else 2 if lab in(FLO,FLI,HLO,HLI) else 1]: keep[i]=cn>12
        bad=~keep[l]
        if not bad.any(): break
        H=np.zeros((m,NL)); H[np.where(~bad)[0],L[~bad]]=1; S=A@H; ch=bad&(S.sum(1)>0); L[ch]=S[ch].argmax(1)
    return L
SHEET=(600,340)      # 눈·이빨·혀의 작은 그림들이 들어갈 네모(칸, parts.py)
def unwrap(V,F,L,margin=.0026,iters=40):
    """왼쪽 반을 편다. 목 앞의 띠는 오른쪽 짝까지 함께 편다. 돌려주는 것: 왼쪽 면의 자리, 오른쪽 면의 자리(띠가 아니면 왼쪽과 같다), 작은 그림의 네모"""
    n0=len(F); R=V*[-1,1,1]; mid=V[:,0]<1e-7; s=np.where(L==STR)[0]; nv=len(V); map_=np.where(mid,np.arange(nv),nv+np.arange(nv)); V=np.r_[V,R]; F=np.r_[F,map_[F[s]][:,::-1]]; L=np.r_[L,np.full(len(s),STR)]; n1=len(F)
    V=np.r_[V,[(5,0,0),(6,0,0),(6,1,0),(5,1,0)]]; k=len(V)-4; F=np.r_[F,[(k,k+1,k+2),(k,k+2,k+3)]]; L=np.r_[L,[NL,NL]]; u_=np.unique(F); r_=-np.ones(len(V),int); r_[u_]=np.arange(len(u_)); V=V[u_]; F=r_[F]
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); me=bpy.data.meshes.new('r'); me.from_pydata(V.tolist(),[],F.tolist()); me.update(); ob=bpy.data.objects.new('r',me); bpy.context.collection.objects.link(ob); bpy.context.view_layer.objects.active=ob; ob.select_set(True)
    E=np.zeros(len(me.edges)*2,int); me.edges.foreach_get('vertices',E); E=np.sort(E.reshape(-1,2),1); k_=E[:,0]*len(V)+E[:,1]; lo=np.full(len(E),99); hi=np.full(len(E),-1); srt=np.argsort(k_)
    for a,b in ((0,1),(1,2),(2,0)): e=np.sort(F[:,[a,b]],1); i=srt[np.searchsorted(k_[srt],e[:,0]*len(V)+e[:,1])]; np.minimum.at(lo,i,L); np.maximum.at(hi,i,L)
    me.edges.foreach_set('use_seam',lo!=hi); me.uv_layers.new(name='uv'); me.polygons.foreach_set('use_smooth',np.ones(len(F),bool)); me.update(); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); t=time.time()
    bpy.ops.uv.unwrap(method='ANGLE_BASED',fill_holes=True,margin=.001); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH',fill_holes=True,iterations=iters,margin=.001,no_flip=True); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT'); print('펴기 %.1fs'%(time.time()-t)); q=np.zeros(len(F)*6); me.uv_layers[0].data.foreach_get('uv',q); q=q.reshape(-1,3,2)
    for l in range(NL):
        m=L==l
        if m.any(): c=q[m].reshape(-1,2).mean(0); q[m]=c+(q[m]-c)*DENS[l]
    a3=np.linalg.norm(np.cross(V[F[:n1,1]]-V[F[:n1,0]],V[F[:n1,2]]-V[F[:n1,0]]),axis=1)/2; m=L[:n1]==HEAD; d1,d2=q[:n1][m][:,1]-q[:n1][m][:,0],q[:n1][m][:,2]-q[:n1][m][:,0]; un=np.sqrt(np.abs(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]).sum()/2/a3[m].sum())/1150.0; w,h=SHEET[0]*un,SHEET[1]*un; q[n1:]=np.array([[(0,0),(w,0),(w,h)],[(0,0),(w,h),(0,h)]])+[9,9]      # (머리가 1,150칸/m일 때 이 네모가 SHEET만큼)
    me.uv_layers[0].data.foreach_set('uv',q.ravel()); [setattr(me.uv_layers[0].data[i],'pin_uv',True) for i in range(n1*3,len(F)*3)]
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=margin,pin=True,pin_method='ROTATION',shape_method='CONCAVE',rotate_method='ANY'); bpy.ops.object.mode_set(mode='OBJECT'); g=np.zeros(len(F)*6); me.uv_layers[0].data.foreach_get('uv',g); g=g.reshape(-1,3,2); d1,d2=g[:,1]-g[:,0],g[:,2]-g[:,0]; c=np.abs(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]).sum()/2; print('담기 %.3f %.1fs'%(c,time.time()-t)); assert g.min()>-1e-4 and g.max()<1.0001
    r=g[n1:].reshape(-1,2); print('작은 그림의 네모(칸)',np.round((r.max(0)-r.min(0))*2048)); a=g[:n0]; b=a[:,::-1].copy(); b[s]=g[n0:n1]; return a,b,np.r_[r.min(0),r.max(0)]      # 오른쪽 면은 점의 차례가 거꾸로다
def stats(V,F,q,L,size=2048):
    a3=np.linalg.norm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),axis=1)/2; d1=q[:,1]-q[:,0]; d2=q[:,2]-q[:,0]; a2=(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0])/2; print('덮은 비율 %.3f'%np.abs(a2).sum(),'뒤집힌 면',(np.sign(a2)!=np.sign(np.median(a2))).sum())
    for l in range(NL):
        m=L==l
        if m.any(): d=np.sqrt(np.abs(a2[m])/np.maximum(a3[m],1e-12))*size; k=np.argsort(d); c=np.cumsum(a3[m][k]); f=lambda p:d[k][min(np.searchsorted(c,p*c[-1]),len(c)-1)]; print('  %s: 면 %d 넓이 %.2f m2, 촘촘함 px/m 5%% %.0f 가운데 %.0f 95%% %.0f'%(NAME[l],m.sum(),a3[m].sum(),f(.05),f(.5),f(.95)))
if __name__=='__main__':
    import cv2, sys; d=np.load(W+'near.npz'); V,F,N,Wt=[d[k] for k in 'VFNW']; L=clean(F,labels(V,F,N,Wt,d['cav'])); col=np.random.RandomState(11).randint(80,240,(NL,3)); im=np.full((1300,1300,3),250,np.uint8)
    if len(sys.argv)<2:
        q,qr,sh=unwrap(V,F,L); stats(V,F,q,L); np.savez(W+'near_uv.npz',V=V,F=F,N=N,W=Wt,U=d['U'],L=L,uv=q,uvr=qr,cav=d['cav'],sheet=sh); cv2.rectangle(im,tuple(int(c) for c in (sh[0]*1300,1300-sh[3]*1300)),tuple(int(c) for c in (sh[2]*1300,1300-sh[1]*1300)),(90,90,90),2)
        for t in range(len(F)): cv2.fillPoly(im,[(q[t]*[1300,-1300]+[0,1300]).astype(np.int32)],col[L[t]].tolist()); cv2.fillPoly(im,[(qr[t]*[1300,-1300]+[0,1300]).astype(np.int32)],col[L[t]].tolist()) if L[t]==STR else None
        cv2.polylines(im,[(q[t]*[1300,-1300]+[0,1300]).astype(np.int32) for t in range(len(F))],True,(70,70,70),1)
    c=np.repeat(col[L],3,0).astype(float); VV=V[F].reshape(-1,3); FF=np.arange(len(VV)).reshape(-1,3); NN=N[F].reshape(-1,3); s=dict(col=c,N=NN,amb=.8); a=[rast.view3(VV,FF,(12,2.8,4.6),tgt=(0,2.5,.5),fov=24,w=650,h=650,**s),rast.view3(VV,FF,(-7,1.2,7),tgt=(.1,2.3,.3),fov=30,w=650,h=650,**s),rast.view3(VV,FF,(3.6,4.9,4.4),tgt=(.1,4.5,1.85),fov=17,w=650,h=650,**s),rast.view3(VV,FF,(-1.5,4.6,-1.6),tgt=(.15,4.5,1.7),fov=20,w=650,h=650,**s)]; cv2.imwrite(O+'uv.jpg',np.hstack([im,np.vstack([np.hstack(a[:2]),np.hstack(a[2:])])]),[1,88])
