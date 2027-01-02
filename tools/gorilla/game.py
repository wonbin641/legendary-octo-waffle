"""게임에 넣을 파일: 가죽 그림(coat), 살의 기울기와 그늘(bump), 털 묶음의 무늬(strands)와 긴 털의 메시(hair.bin)를 쓰고 Godot의 메시로 바꾼다. (사자의 game.py와 같은 길)
   python game.py [나올 폴더]   (기본은 godot/art/gorilla; GODOT=godot)"""
from place import W, O
import numpy as np, cv2, sys, os, struct, subprocess, rast, final as FN, bake as BK
from scipy.ndimage import distance_transform_edt as edt
R=os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../..')); OUT=sys.argv[1] if len(sys.argv)>1 else R+'/godot/art/gorilla'
def bump(S=2048):
    """정밀한 겉면의 법선을 낮은 메시의 접선 좌표로(빨강·초록), 파랑은 그늘. 맨살에는 사진의 잔주름을 얕은 골로 더한다"""
    T=np.load(W+'texel_%d.npz'%S); m,f,Nh=T['m'],T['f'],T['Nh'].astype(float); D,G=FN.load(); U=D['U'][G].reshape(-1,2)*[S,-S]+[0,S]-.5; tid,_,bc=rast.raster(np.c_[U,np.zeros(len(U))],np.arange(len(U)).reshape(-1,3),S,S); assert (tid[m]==f).mean()>.999,(tid[m]==f).mean(); b=np.c_[bc[m],1-bc[m].sum(1)]; g=lambda k:(D[k][G[f]]*b[...,None]).sum(1); N=FN.nz(g('N')); t=g('T'); t=FN.nz(t-N*(t*N).sum(1,keepdims=True)); B=np.cross(N,t)*np.sign((D['w'][G[f]]*b).sum(1))[:,None]
    mv=np.load(W+'mid.npz'); A=BK.ao(T['P'].astype(float),T['Nl'].astype(float),mv['V'].astype(float),mv['F'],14,.09); fur=np.clip(g('M')[:,1],0,1)
    d=np.load(W+'coat_hi.npz'); H=d['H'].astype(np.float32); H=cv2.GaussianBlur(H,(0,0),1.1)-cv2.GaussianBlur(H,(0,0),9.0); gx=cv2.Sobel(H,cv2.CV_32F,1,0,ksize=3)/8; gy=-cv2.Sobel(H,cv2.CV_32F,0,1,ksize=3)/8; k=(1.15*np.clip(d['best'][m].astype(float)*2.5,0,1)*(1-fur))[:,None]      # (어두운 줄이 골: 그림의 밝기를 높이로 본다. 그림의 v는 위로)
    q=np.zeros((S,S,3),np.float32); q[m]=np.c_[np.clip((Nh*t).sum(1)-k[:,0]*np.clip(gx[m],-.35,.35),-1,1),np.clip((Nh*B).sum(1)-k[:,0]*np.clip(gy[m],-.35,.35),-1,1),A]; i=edt(~m,return_distances=False,return_indices=True); q=q[i[0],i[1]]; q[...,2]=cv2.GaussianBlur(q[...,2],(0,0),2.2); return (np.dstack([q[...,2],q[...,1]*.5+.5,q[...,0]*.5+.5]).clip(0,1)*255+.5).astype(np.uint8)      # (OpenCV는 BGR)
def octo(N):
    """법선을 팔면체 좌표의 8비트 칸에(0.5도쯤): Godot가 16비트로 적을 때 두 바이트가 같아져 잘 줄어든다"""
    q=N/np.abs(N).sum(1,keepdims=True); f=q[:,2]<0; p=q[:,:2].copy(); p[f]=((1-np.abs(q[:,[1,0]]))*np.where(p>=0,1,-1))[f]; p=np.round((p*.5+.5)*255)/255*2-1
    z=1-np.abs(p).sum(1); t=np.maximum(-z,0)[:,None]; return FN.nz(np.c_[p-np.where(p>=0,1,-1)*t,z])
def hair():
    d=np.load(W+'hair.npz'); out=[]
    for lv in range(3):
        D={k:d['%s%d'%(k,lv)].astype(float) for k in('V','N','U','S','W','M')}; F=d['F%d'%lv]; F=FN.order(F,len(D['V'])); u,i=np.unique(F.ravel(),return_index=True); od=u[np.argsort(i)]; mp=np.full(len(D['V']),-1); mp[od]=np.arange(len(od)); D={k:v[od] for k,v in D.items()}; F=mp[F]; ix,q=FN.quant(FN.four(D['W'])); out.append((D,ix,q,F))
    b=struct.pack('<4sI',b'LHR1',len(out))
    for D,ix,q,F in out:
        flip=lambda a,k: FN.grid(np.c_[a[:,0],1-a[:,1]],k).astype('<f4').tobytes(); b+=struct.pack('<II',len(D['V']),len(F)*3)+FN.grid(D['V'],4096).astype('<f4').tobytes()+octo(D['N']).astype('<f4').tobytes()+flip(D['U'].clip(0,1),2048)+flip(D['S'],4096)+(D['M'].clip(0,1)*255+.5).astype(np.uint8).tobytes()+ix.astype(np.uint8).tobytes()+q.astype(np.uint8).tobytes()+F[:,::-1].astype('<i4').tobytes()
    open(W+'hair.bin','wb').write(b); print('긴 털','%.0f KB'%(len(b)/1024),[(len(D['V']),len(F)) for D,_,_,F in out])
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); w=lambda n,a,q: (cv2.imwrite(OUT+'/gorilla_%s.webp'%n,a,[cv2.IMWRITE_WEBP_QUALITY,q]),print(n,a.shape,'%.0f KB'%(os.path.getsize(OUT+'/gorilla_%s.webp'%n)/1024)))
    w('coat',cv2.imread(W+'coat.png'),92); w('bump',bump(),92); w('strands',cv2.imread(W+'strands.png'),94); hair()
    if len(sys.argv)<2:
        gd=os.environ.get('GODOT','godot'); run=lambda *a: subprocess.run([gd,'--headless','--path',R+'/godot',*a],check=True,stdout=subprocess.PIPE).stdout.decode(); print(run('-s','../tools/rhino/pack.gd','--',W+'gorilla.bin','res://art/gorilla/gorilla').strip()); print(run('-s','../tools/lion/pack.gd','--',W+'hair.bin','res://art/gorilla/hair').strip()); run('--import'); print(subprocess.run([R+'/tools/pack_res.sh'],check=True,stdout=subprocess.PIPE).stdout.decode()[-300:])
