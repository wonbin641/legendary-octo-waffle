"""만든 메시를 읽고(load: 가장 큰 덩이만) 눈알을 끼운다(eyeball). 그냥 돌리면 머리를 사진과 나란히 그린다."""
import numpy as np, cv2, rast, sys
from place import O, U
def eyeball(V,F,n=28,m=48):
    import body as B; c=B.eye_c(); r=B.EYE['r']; th=np.linspace(0,np.pi,n); ph=np.linspace(0,2*np.pi,m,endpoint=False)
    P=np.array([[np.cos(a),np.sin(a)*np.cos(b),np.sin(a)*np.sin(b)] for a in th for b in ph])*r; f=[]
    for i in range(n-1):
        for j in range(m): a,b=i*m+j,i*m+(j+1)%m; f+=[(a,a+m,b),(b,a+m,b+m)]
    f=np.array(f); o=[V]; g=[F]; k=len(V)
    for sx in (1,-1):
        q=P+c; q=q*[sx,1,1]; h=f if sx>0 else f[:,::-1]
        if np.einsum('ij,ij->i',(q-c*[sx,1,1])[h[:,0]],np.cross(q[h[:,1]]-q[h[:,0]],q[h[:,2]]-q[h[:,0]])).sum()<0: h=h[:,::-1]
        o.append(q); g.append(h+k); k+=len(q)
    return np.concatenate(o),np.concatenate(g),len(V)
def load(p='draft'):
    d=np.load(O+'../w/%s.npz'%p); V,F=d['V'],d['F']; from scipy.sparse.csgraph import connected_components as cc; import scipy.sparse as sp
    g=sp.coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),(len(V),)*2); n,l=cc(g,directed=False); c=np.bincount(l); F=F[l[F[:,0]]==np.argmax(c)]
    if np.einsum('ij,ij->i',V[F[:,0]],np.cross(V[F[:,1]],V[F[:,2]])).sum()<0: F=F[:,::-1]
    return V,F
if __name__=='__main__':
    V,F=load(); N=rast.normals(V,F); im=cv2.imread(U+'side.png'); col=rast.samp(im,rast.project(V,'side')[:,:2])
    a=rast.view3(V,F,(0,.92,9.6),tgt=(0,1.02,1.4),fov=8.4,w=640,h=760,N=N); b=cv2.imread(U+'front.png')[120:1240,690:1636]; b=cv2.resize(b,(640,int(640*b.shape[0]/b.shape[1])))[:760]
    c=rast.view3(V,F,(3.2,1.25,4.4),tgt=(0,.95,1.3),fov=22,w=760,h=760,N=N); d=rast.view3(V,F,(3.2,1.25,4.4),tgt=(0,.95,1.3),fov=22,w=760,h=760,N=N,col=col*1.15,amb=.6)
    if b.shape[0]<760: b=cv2.copyMakeBorder(b,0,760-b.shape[0],0,0,cv2.BORDER_CONSTANT,value=(255,255,255))
    cv2.imwrite(O+'h.jpg',np.hstack([a,b,c,d]),[1,88])
