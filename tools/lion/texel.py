"""그림 한 장의 칸(texel)마다 모델의 어디인지: 낮은 모델의 점에서 정밀한 겉면으로 쏘아 자리와 법선을 얻는다."""
from place import W as WK
import numpy as np, time, sys, rast
SZ=int(sys.argv[1]) if len(sys.argv)>1 and __name__=='__main__' else 2048
def run(S=SZ):
    t=time.time(); d=np.load(WK+'near_uv.npz'); V,F,N,W,L,uv=[d[k] for k in ('V','F','N','W','L','uv')]; h=np.load(WK+'half.npz'); HV,HF,HN=h['V'].astype(np.float32),h['F'].astype(np.uint32),h['N']
    q=uv.reshape(-1,2)*[S,-S]+[0,S]-.5; T=np.arange(len(q)).reshape(-1,3); tid,_,bc=rast.raster(np.c_[q,np.zeros(len(q))],T,S,S)
    # 가장자리 한 칸: 덮이지 않은 이웃 칸도 가까운 삼각형으로(번짐 방지)
    m=tid>=0; f=tid[m]; b=np.c_[bc[m],1-bc[m].sum(1)].astype(np.float32); VF=V[F[f]].astype(np.float32); P=(VF*b[...,None]).sum(1); Nl=(N[F[f]]*b[...,None]).sum(1); Nl/=np.linalg.norm(Nl,axis=1,keepdims=True); Wt=(W[F[f]].astype(np.float32)*b[...,None].astype(np.float32)).sum(1); print('칸',m.sum(),'%.1fs'%(time.time()-t))
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; sc=rs.EmbreeScene(); me=TriangleMesh(sc,HV[HF.astype(np.int64)].astype(np.float32)); off=.010; o=(P+Nl*off).astype(np.float32); r=sc.run(o,(-Nl).astype(np.float32),output=1); pi,tf,uu,vv=r['primID'],r['tfar'],r['u'],r['v']; ok=(pi>=0)&(tf<.022); pi=np.where(ok,pi,0)
    hb=np.c_[1-uu-vv,uu,vv]; hf=HF[pi].astype(np.int64); Ph=(HV[hf]*hb[...,None]).sum(1); Nh=(HN[hf]*hb[...,None]).sum(1); Nh/=np.maximum(np.linalg.norm(Nh,axis=1,keepdims=True),1e-9); ok&=(Nh*Nl).sum(1)>.2; Ph=np.where(ok[:,None],Ph,P); Nh=np.where(ok[:,None],Nh,Nl); print('겉면에 닿은 비율 %.4f, 어긋남 mm 가운데 %.2f 99%% %.2f'%(ok.mean(),np.median(np.abs(tf[ok]-off))*1000,np.percentile(np.abs(tf[ok]-off),99)*1000),'%.1fs'%(time.time()-t))
    import parts; parts.layout(m); np.savez(WK+'texel_%d.npz'%S,m=m,P=Ph.astype(np.float32),Nl=Nl.astype(np.float32),Nh=Nh.astype(np.float32),W=Wt.astype(np.float16),L=L[f].astype(np.uint8),f=f.astype(np.int32)); print('저장 %.1fs'%(time.time()-t))
if __name__=='__main__': run()
