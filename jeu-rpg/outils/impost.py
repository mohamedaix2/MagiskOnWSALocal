# rendu des imposteurs d'arbres (atlas 4 colonnes)
from cardlib import *
import sys; sys.argv=['x']
G='/root/w/game/veg/'; T='/root/w/game/tex/'
info={}
for i,k in enumerate(('oak','oak2','fir','pine')):
    s=reset(); bpy.ops.import_scene.gltf(filepath=G+k+'.glb')
    for o in [o for o in bpy.data.objects if o.type=='MESH']:
        for n,m in enumerate(o.data.materials):
            nm=m.name.split('.')[0]
            if nm=='bark' or nm=='bark2': q=emat('x',T+('trunk_a.jpg' if nm=='bark' else 'branch_a.jpg'),None,ao=.7,dist=.8)
            elif nm=='barkfir': q=emat('x',T+'barkfir_a.jpg',None,ao=.7,dist=.8)
            else:
                f=G+dict(leaf='leaf_atlas',leaffir='fir_atlas',leafpine='pine')[nm]+'.png'; q=emat('x',f,None,ao=.0,dist=1.,bri=1.); nt=q.node_tree; t=next(x for x in nt.nodes if x.type=='TEX_IMAGE'); e=next(x for x in nt.nodes if x.type=='EMISSION'); out=next(x for x in nt.nodes if x.type=='OUTPUT_MATERIAL'); tr=nt.nodes.new('ShaderNodeBsdfTransparent'); mx=nt.nodes.new('ShaderNodeMixShader'); g=nt.nodes.new('ShaderNodeMath'); g.operation='GREATER_THAN'; g.inputs[1].default_value=.42; nt.links.new(t.outputs['Alpha'],g.inputs[0]); nt.links.new(g.outputs[0],mx.inputs[0]); nt.links.new(tr.outputs[0],mx.inputs[1]); nt.links.new(e.outputs[0],mx.inputs[2]); nt.links.new(mx.outputs[0],out.inputs[0])
            o.data.materials[n]=q
    P=[o.matrix_world@Vector(c) for o in bpy.data.objects if o.type=='MESH' for c in o.bound_box]; w=max(max(abs(p.x),abs(p.y)) for p in P)*2.02; h=max(p.z for p in P)*1.01; info[k]=(w,h)
    if k[:3]=='oak': pass
    ortho(s,(0,0,h/2),(0,-1,0),w,h,512,W+f'cards/i_{k}.png',12); bleed(W+f'cards/i_{k}.png'); print('IMP',k,round(w,2),round(h,2))
from PIL import Image
A=Image.new('RGBA',(1024,512))
for i,k in enumerate(info): A.paste(Image.open(W+f'cards/i_{k}.png').convert('RGBA').resize((256,512),Image.LANCZOS),(i*256,0))
A.save(G+'impostor.png'); json.dump(info,open(G+'impostor.json','w'))
