import trimesh, pymeshlab, numpy as np, sys
from PIL import Image
sc=trimesh.load('/downloads/trellis2_character_mobile-381ede4a.glb')
g=list(sc.geometry.values())[0]
tex=np.asarray(g.visual.material.baseColorTexture.convert('RGB')).astype(float)/255
H,W,_=tex.shape
uv=g.visual.uv
px=np.clip(uv[:,0]*W-0.5,0,W-1.001);py=np.clip((1-uv[:,1])*H-0.5,0,H-1.001)
x0=px.astype(int);y0=py.astype(int);fx=(px-x0)[:,None];fy=(py-y0)[:,None]
col=(tex[y0,x0]*(1-fx)*(1-fy)+tex[y0,x0+1]*fx*(1-fy)+tex[y0+1,x0]*(1-fx)*fy+tex[y0+1,x0+1]*fx*fy)
V=np.round(g.vertices,5)
u,inv=np.unique(V,axis=0,return_inverse=True)
inv=inv.reshape(-1)
cs=np.zeros((len(u),3));cn=np.zeros(len(u))
np.add.at(cs,inv,col);np.add.at(cn,inv,1);cs/=cn[:,None]
F=inv[g.faces]
F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]
print(len(u),len(F))
vc=np.hstack([cs,np.ones((len(u),1))])
ms=pymeshlab.MeshSet()
ms.add_mesh(pymeshlab.Mesh(vertex_matrix=u,face_matrix=F,v_color_matrix=vc))
T=int(sys.argv[1])
ms.meshing_decimation_quadric_edge_collapse(targetfacenum=T,preservenormal=True,optimalplacement=True,preservetopology=False,qualitythr=0.3)
m=ms.current_mesh()
print('dec',m.vertex_number(),m.face_number(),m.has_vertex_color())
np.savez('dec.npz',v=m.vertex_matrix(),f=m.face_matrix(),c=m.vertex_color_matrix()[:,:3])
