import numpy as np, json, struct, sys
from PIL import Image
AXE = True
z=np.load('dec.npz');pos=z['v'];idx=z['f'];col=z['c']
uv=np.zeros((len(pos),2))
# remove baked axe faces
c=pos[idx].mean(1)
if AXE:
    axe=(c[:,2]>0.075)&(c[:,1]>-0.42)&(c[:,1]<-0.08)
    print('axe faces',axe.sum())
    idx=idx[~axe]
used=np.unique(idx);remap=-np.ones(len(pos),int);remap[used]=np.arange(len(used))
pos=pos[used];uv=uv[used];col=col[used];idx=remap[idx]
# warp to rig space
ym=[-0.5,-0.44,-0.31,-0.03,0.02,0.12,0.20,0.215,0.23,0.5]
yr=[0.0,0.104,0.532,0.932,1.05,1.315,1.458,1.488,1.569,2.07]
q=pos.copy()
q[:,1]=np.interp(pos[:,1],ym,yr)
q[:,0]=pos[:,0]*1.45
q[:,2]=pos[:,2]*1.2
# rig
rig=json.load(open('rig.json'));n=len(rig)
G=[];name={}
for i,b in enumerate(rig):
    t=b['t'];M=np.eye(4)
    M[:3,0]=t[0:3];M[:3,1]=t[3:6];M[:3,2]=t[6:9];M[:3,3]=t[9:12];G.append(M);name[b['n']]=i
par=[b['p'] for b in rig]
def desc(i):
    out=[i]
    for j in range(n):
        if par[j]==i: out+=desc(j)
    return out
def rotz(a):
    c,s=np.cos(a),np.sin(a);R=np.eye(4);R[0,0]=c;R[0,1]=-s;R[1,0]=s;R[1,1]=c;return R
Gp=[g.copy() for g in G]
for side,ang in (('L',-np.pi/2),('R',np.pi/2)):
    root_i=name['DEF-upper_arm.'+side];o=G[root_i][:3,3]
    Tm=np.eye(4);Tm[:3,3]=o;Ti=np.eye(4);Ti[:3,3]=-o
    X=Tm@rotz(ang)@Ti
    for j in desc(root_i): Gp[j]=X@G[j]
# also shoulder bone fine (unchanged)
def o_(nm): return Gp[name[nm]][:3,3]
def ext(nm,L):
    g=Gp[name[nm]];return g[:3,3]+g[:3,1]*L
segs=[];sb=[]
def add(b,a,c): segs.append((a,c));sb.append(name[b])
add('DEF-hips',o_('DEF-hips'),o_('DEF-spine.001'))
add('DEF-spine.001',o_('DEF-spine.001'),o_('DEF-spine.002'))
add('DEF-spine.002',o_('DEF-spine.002'),o_('DEF-spine.003'))
add('DEF-spine.003',o_('DEF-spine.003'),o_('DEF-neck'))
add('DEF-neck',o_('DEF-neck'),o_('DEF-head'))
add('DEF-head',o_('DEF-head'),o_('DEF-head')+np.array([0,0.4,0]))
for s in 'LR':
    add('DEF-upper_arm.'+s,o_('DEF-upper_arm.'+s),o_('DEF-forearm.'+s))
    add('DEF-forearm.'+s,o_('DEF-forearm.'+s),o_('DEF-hand.'+s))
    add('DEF-hand.'+s,o_('DEF-hand.'+s),ext('DEF-hand.'+s,0.14))
    add('DEF-thigh.'+s,o_('DEF-thigh.'+s),o_('DEF-shin.'+s))
    add('DEF-shin.'+s,o_('DEF-shin.'+s),o_('DEF-foot.'+s))
    add('DEF-foot.'+s,o_('DEF-foot.'+s),o_('DEF-toe.'+s))
    add('DEF-toe.'+s,o_('DEF-toe.'+s),o_('DEF-toe.'+s)+np.array([0,0,0.1]))
segs=[(np.array(a),np.array(b)) for a,b in segs]
def dist(p,a,b):
    ab=b-a;t=np.clip(((p-a)@ab)/(ab@ab),0,1);return np.linalg.norm(p-(a+t[:,None]*ab),axis=1)
D=np.stack([dist(q,a,b) for a,b in segs],1)
names=[rig[i]['n'] for i in sb]
# side constraint: left bones need x>-0.03, right bones x<0.03 (L is +x)
for k,nm in enumerate(names):
    if nm.endswith('.L'): D[q[:,0]<-0.04,k]+=1.0
    if nm.endswith('.R'): D[q[:,0]>0.04,k]+=1.0
# arms: only vertices beyond torso edge may use arm bones strongly
W=1.0/(D+0.012)**5
top=np.argsort(-W,1)[:,:4]
bones=np.zeros((len(q),4),np.int32);wts=np.zeros((len(q),4),np.float32)
for r in range(len(q)):
    ww=W[r,top[r]];ww=ww/ww.sum();wts[r]=ww;bones[r]=[sb[k] for k in top[r]]
# face recolour: grey mask area on the head becomes white (the generated texture lost the mask)
mx=col.max(1);mn=col.min(1)
face=(q[:,1]>1.5)&(q[:,1]<2.0)&(q[:,2]>0.0)&((mx-mn)<0.12)
col=col.copy();col[face]=np.array([0.88,0.88,0.9])
print('face verts',face.sum())
# normals
fn=np.cross(q[idx[:,1]]-q[idx[:,0]],q[idx[:,2]]-q[idx[:,0]])
# orientation check: outward vs centroid
cen=q[idx].mean(1);cc=np.array([0,1.0,0])
if (np.einsum('ij,ij->i',fn,cen-cc)>0).mean()<0.5:
    idx=idx[:,::-1];fn=-fn
nrm=np.zeros_like(q)
# weld by position for smooth normals
pk={}
for i,p in enumerate(np.round(q,4)): pk.setdefault(tuple(p),[]).append(i)
acc=np.zeros_like(q)
for k in range(3): np.add.at(acc,idx[:,k],fn)
for ids in pk.values():
    s=acc[ids].sum(0)
    for i in ids: nrm[i]=s
nrm/=np.maximum(np.linalg.norm(nrm,axis=1,keepdims=True),1e-9)
with open('mesh.bin','wb') as f:
    f.write(struct.pack('<II',len(q),len(idx)))
    f.write(q.astype('<f4').tobytes());f.write(nrm.astype('<f4').tobytes());f.write(np.clip(col**0.6*1.1,0,1).astype('<f4').tobytes())
    f.write(idx.astype('<u4').tobytes());f.write(bones.astype('<i4').tobytes());f.write(wts.astype('<f4').tobytes())
    f.write(np.array([Gp[i][:3,:].T.flatten() for i in range(n)],'<f4').tobytes())
# texture brighten
im=np.asarray(Image.open('tex.png').convert('RGB')).astype(float)/255
GAIN=float(sys.argv[1]) if len(sys.argv)>1 else 1.0
im=np.clip((im**0.55)*GAIN,0,1)
Image.fromarray((im*255).astype(np.uint8)).save('tex_bright.png')
print('ok',q.min(0),q.max(0))
