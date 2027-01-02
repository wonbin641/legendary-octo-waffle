"""게임에 넣을 파일: 가죽 그림(hide), 살의 기울기와 그늘(bump), 짧은 털의 무늬(pile), 긴 털의 무늬(strands), 몸과 긴 털의 메시를 Godot의 것으로 바꾼다. (고릴라의 game.py와 같은 길)
   python game.py [나올 폴더]   (기본은 godot/art/giraffe; GODOT=godot)"""
from place import W, O
import numpy as np, cv2, sys, os, struct, subprocess, final as FN
R=os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../..')); OUT=sys.argv[1] if len(sys.argv)>1 else R+'/godot/art/giraffe'
def hair():
    d=np.load(W+'hair.npz'); out=[]
    for lv in range(3):
        D={k:d['%s%d'%(k,lv)].astype(float) for k in('V','N','U','S','W','M')}; F=d['F%d'%lv]; F=FN.order(F,len(D['V'])); u,i=np.unique(F.ravel(),return_index=True); od=u[np.argsort(i)]; mp=np.full(len(D['V']),-1); mp[od]=np.arange(len(od)); D={k:v[od] for k,v in D.items()}; F=mp[F]; ix,q=FN.quant(FN.four(D['W'])); out.append((D,ix,q,F))
    b=struct.pack('<4sI',b'LHR1',len(out))
    for D,ix,q,F in out:
        flip=lambda a,k: FN.grid(np.c_[a[:,0],1-a[:,1]],k).astype('<f4').tobytes(); b+=struct.pack('<II',len(D['V']),len(F)*3)+FN.grid(D['V'],2048).astype('<f4').tobytes()+FN.octo(FN.nz(D['N'])).astype('<f4').tobytes()+flip(D['U'].clip(0,1),4096)+flip(D['S'],4096)+(D['M'].clip(0,1)*255+.5).astype(np.uint8).tobytes()+ix.astype(np.uint8).tobytes()+q.astype(np.uint8).tobytes()+F[:,::-1].astype('<i4').tobytes()
    open(W+'hair.bin','wb').write(b); print('긴 털','%.0f KB'%(len(b)/1024),[(len(D['V']),len(F)) for D,_,_,F in out])
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); w=lambda n,a,q: (cv2.imwrite(OUT+'/giraffe_%s.webp'%n,a,[cv2.IMWRITE_WEBP_QUALITY,q]),print(n,a.shape,'%.0f KB'%(os.path.getsize(OUT+'/giraffe_%s.webp'%n)/1024)))
    w('coat',cv2.imread(W+'hide.png'),92); w('bump',cv2.imread(W+'bump.png'),92); w('pile',cv2.imread(W+'pile.png'),96); w('strands',cv2.imread(W+'strands.png'),94); hair()
    if len(sys.argv)<2:
        gd=os.environ.get('GODOT','godot'); run=lambda *a: subprocess.run([gd,'--headless','--path',R+'/godot',*a],check=True,stdout=subprocess.PIPE).stdout.decode(); print(run('-s','../tools/giraffe/pack.gd','--',W+'giraffe.bin','res://art/giraffe/giraffe').strip()); print(run('-s','../tools/lion/pack.gd','--',W+'hair.bin','res://art/giraffe/hair').strip())
        for n,q in (('coat',.94),('bump',.94),('pile',.97),('strands',.94)):      # 들여오는 설정: 손실 압축, 작은 그림들(mipmap)과 함께
            p=OUT+'/giraffe_%s.webp.import'%n
            if not os.path.exists(p): open(p,'w').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://art/giraffe/giraffe_%s.webp"\n\n[params]\n\ncompress/mode=1\ncompress/high_quality=false\ncompress/lossy_quality=%s\ncompress/normal_map=0\nmipmaps/generate=true\nmipmaps/limit=-1\nroughness/mode=0\nprocess/fix_alpha_border=true\nprocess/premult_alpha=false\nprocess/size_limit=0\ndetect_3d/compress_to=0\n'%(n,q))
        run('--import'); print(subprocess.run([R+'/tools/pack_res.sh',*[OUT+'/%s_%d.res'%(n,i) for n in('giraffe','hair') for i in range(3)]],check=True,stdout=subprocess.PIPE).stdout.decode()[-600:])
