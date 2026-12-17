"""Blender background asset builder. Work in metres, Y up, front facing +Z."""
import bpy, bmesh, math, random, sys
from mathutils import Vector as V, Matrix
from math import pi, cos, sin
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2] / 'assets'
random.seed(55)
r = random.uniform
pick = random.choice
white='fff4da'; cream='ffd899'; gold='ffb51a'; red='eb3f30'; mint='19beb0'
ink='18223a'; black='181928'; steel='85a3b2'; glass='204261'; sky='67d9ed'
brown='854128'; green='459e44'; leaf='93d62d'; orange='f7661b'; violet='8d298c'
bpy.ops.wm.read_factory_settings(use_empty=True)
mat=bpy.data.materials.new('Paint')
mat.use_nodes=True
nodes=mat.node_tree.nodes
bs=nodes.get('Principled BSDF')
bs.inputs['Roughness'].default_value=.79
attr=nodes.new('ShaderNodeVertexColor')
attr.layer_name='Color'
mat.node_tree.links.new(attr.outputs['Color'],bs.inputs['Base Color'])
def clear():
    global verts, faces, shades, smooth, groups, joint, rig
    verts=[]; faces=[]; shades=[]; smooth=[]; groups={}; joint='hips'; rig={}
clear()
def xyz(p): return (p[0],-p[2],p[1])
def color(c,light):
    return tuple(min(1,(int(c[i:i+2],16)/255)**2.2*light) for i in (0,2,4))+(1,)
def vertex(p,c,l=1):
    groups.setdefault(joint,[]).append(len(verts))
    verts.append(xyz(p)); shades.append(color(c,l))
    return len(verts)-1
def face(indices,s=False):
    faces.append(indices); smooth.append(s)
def loft(p,rows,c,n=12,rot=None,soft=True,square=0):
    rings=[]
    for h,a,b,*offset in rows:
        ring=[]
        for i in range(n):
            if square:
                k=n//4; t=(i//k+(i%k)/(k-1))*pi/2
                rad=min(square,a*.98,b*.98)
                x=(a-rad)*(1 if i//k in (0,3) else -1)+rad*cos(t)
                z=(b-rad)*(1 if i//k in (0,1) else -1)+rad*sin(t)
            else:
                t=2*pi*i/n
                x,z=a*cos(t),b*sin(t)
            v=V((x+(offset[1] if len(offset)>1 else 0), h, z+(offset[0] if offset else 0)))
            if rot: v=rot@v
            ring.append(vertex(V(p)+v,c,.72+.32*len(rings)/(len(rows)-1)))
        if rings:
            last=rings[-1]
            for i in range(n): face((last[i-1],ring[i-1],ring[i],last[i]),soft)
        rings.append(ring)
    face(rings[0]);face(rings[-1][::-1])
def box(p,d,c,b=0,tilt=0,axis='X'):
    x,y,z=[a/2 for a in d]
    rot=Matrix.Rotation(tilt,3,axis) if tilt else None
    if b:
        v=min(b*.45,y*.65,x*.5,z*.5)
        loft(p,[(-y,x-v,z-v),(-y+v,x,z),(y-v,x,z),(y,x-v,z-v)],c,12,rot,False,b)
    else:
        cube(p,x,y,z,c,rot)
def cube(p,x,y,z,c,rot):
    i=len(verts)
    for a in (-1,1):
        for u,v in [(-1,-1),(-1,1),(1,1),(1,-1)]:
            d=V((u*x,a*y,v*z))
            vertex(V(p)+(rot@d if rot else d),c,1 if a==1 else .82)
    for quad in [(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]:
        face([i+j for j in quad])
def oval(p,d,c,n=12,tilt=0,axis='Z',flat=False):
    x,y,z=d
    rings=max(4,n//2)
    loft(p,[(y*sin(t),x*cos(t),z*cos(t)) for t in [-1.55+3.1*i/rings for i in range(rings+1)]],c,n,Matrix.Rotation(tilt,3,axis) if tilt else None,not flat)
def rod(a,b,rad,c,end=None,n=10):
    a,b=V(a),V(b)
    delta=b-a; t=end if end is not None else rad
    loft(a,[(0,rad,rad),(delta.length,t,t)],c,n,V((0,1,0)).rotation_difference(delta.normalized()).to_matrix())
def line(points,rad,c,n=8):
    for a,b in zip(points,points[1:]): rod(a,b,rad,c,n=n)
def export(name):
    global joint
    path=ROOT/(name+'.glb')
    mesh=bpy.data.meshes.new(path.stem)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    for p,s in zip(mesh.polygons,smooth): p.use_smooth=s
    cols=mesh.color_attributes.new('Color','FLOAT_COLOR','POINT')
    for v,d in zip(shades,cols.data): d.color=v
    bm=bmesh.new(); bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.to_mesh(mesh);bm.free()
    mesh.materials.append(mat)
    obj=bpy.data.objects.new(path.stem,mesh)
    bpy.context.collection.objects.link(obj)
    if rig:
        arm=bpy.data.armatures.new('Commuter')
        base=bpy.data.objects.new('Rig',arm)
        bpy.context.collection.objects.link(base)
        bpy.context.view_layer.objects.active=base
        bpy.ops.object.mode_set(mode='EDIT')
        for j,(pos,parent) in rig.items():
            bone=arm.edit_bones.new(j)
            bone.head=xyz(pos); bone.tail=bone.head+V((0,0,.1))
            if parent: bone.parent=arm.edit_bones[parent]
        bpy.ops.object.mode_set(mode='OBJECT')
        for j,ids in groups.items():
            obj.vertex_groups.new(name=j).add(ids,1,'REPLACE')
        obj.parent=base
        obj.modifiers.new('Skin','ARMATURE').object=base
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_animations=False,export_yup=True)
    print('BUILT',name,len(verts))
    for ob in list(bpy.context.scene.objects): bpy.data.objects.remove(ob,do_unlink=True)
    clear()
def bone(name,p,parent):
    global joint
    rig[name]=(p,parent);joint=name
def commuter(style):
    global joint
    skin=['bd603d','974632','e38c58','9d4f35'][style]
    hair=['241828','211829','402027','231931'][style]
    shirt=['67bcfb','f05642','27b593','ffb319'][style]
    pants=['24325a','34315f','1b3551','323853'][style]
    hero=style==0
    bone('hips',(0,.84,0),None)
    oval((0,.84,0),(.197,.139,.142),pants)
    bone('spine',(0,.91,0),'hips')
    loft((0,0,0),[(.85,.177,.119),(.9,.203,.149),(.97,.188,.133),(1.15,.214,.145),(1.29,.258,.146),(1.335,.225,.12),(1.37,.1,.09)],shirt,20)
    loft((0,0,0),[(.866,.192,.136),(.91,.198,.143)],'402237',20)
    box((0,.89,.144),(.082,.055,.02),steel,.01)
    rod((0,1.31,0),(0,1.54,0),.101,skin)
    for s in (-1,1):
        box((s*.074,1.333,.108),(.122,.105,.041),'b5e4ff' if hero else shirt,.012,s*.51,'Z')
    if hero:
        for i in range(4): oval((0,1.24-i*.08,.146),(.013,.013,.006),white,8)
        for s in (-1,1):
            line([(s*.095,1.36,.122),(s*.079,1.27,.158),(0,1.094,.177)],.013,'1e4386')
            line([(s*.15,1.11,-.17),(s*.203,1.32,-.09),(s*.169,1.345,.067),(s*.193,1.26,.104),(s*.185,1.07,.075),(s*.153,.986,-.145)],.034,ink)
        bone('badge',(0,1.103,.18),'spine')
        box((0,1.045,.18),(.108,.139,.018),white,.012)
        box((0,1.1,.193),(.101,.029,.012),'1966bf')
        box((-.02,1.049,.193),(.043,.046,.012),sky)
        box((.023,1.048,.194),(.029,.012,.012),steel)
        bone('pack',(0,1.31,-.185),'spine')
        line([(-.078,1.32,-.18),(-.07,1.413,-.2),(.07,1.413,-.2),(.078,1.32,-.18)],.022,ink)
        box((0,1.137,-.21),(.454,.52,.23),ink,.108)
        box((0,1.135,-.267),(.438,.478,.199),'314a79',.091)
        box((0,1.136,-.316),(.402,.441,.151),'193164',.064)
        box((0,1.025,-.4),(.359,.192,.085),'365280',.041)
        box((0,1.081,-.448),(.336,.023,.01),orange,.004)
        box((.111,1.053,-.458),(.023,.061,.012),gold,.005)
        box((0,1.241,-.402),(.097,.097,.019),'ff8f27',.008,.785,'Z')
        box((0,1.241,-.414),(.048,.048,.013),white,.006,.785,'Z')
        for s in [-1,1]:
            box((s*.218,1.023,-.243),(.067,.174,.131),ink,.025)
            box((s*.218,1.044,-.31),(.04,.049,.014),gold,.003)
    bone('head',(0,1.424,0),'spine')
    loft((0,0,0),[(1.405,.061,.075,.069),(1.435,.139,.149,.052),(1.5,.207,.198,.026),(1.593,.236,.213,.014),(1.73,.242,.219,.003),(1.84,.203,.181),(1.924,.076,.088)],skin,24)
    for s in [-1,1]:
        oval((s*.23,1.577,0),(.058,.084,.053),skin)
        oval((s*.252,1.576,.04),(.024,.043,.015),'9b4032')
        bone('eye'+('L' if s<0 else 'R'),(s*.095,1.62,.213),'head')
        oval((s*.098,1.62,.207),(.065,.083,.029),white,16)
        oval((s*.094,1.614,.229),(.043,.063,.018),'592b20',16)
        oval((s*.094,1.619,.24),(.034,.052,.014),black,16)
        oval((s*.094-.012,1.643,.255),(.013,.017,.006),'ffffff',10)
        bone('brow'+('L' if s<0 else 'R'),(s*.104,1.72,.206),'head')
        oval((s*.104,1.72,.206),(.074,.021,.02),hair,12,-s*.13)
        joint='head'
        oval((s*.203,1.72,.062),(.043,.109,.102),hair)
    oval((0,1.56,.231),(.038,.032,.039),skin)
    for s in [-1,1]:
        bone('smile'+('L' if s<0 else 'R'),(0,1.495,.231),'head')
        line([(0,1.495,.231),(s*.031,1.499,.229),(s*.058,1.51,.221),(s*.073,1.525,.214)],.009,'602126')
    joint='head'
    oval((0,1.768,-.035),(.264,.211,.243),hair,20)
    oval((0,1.635,-.128),(.224,.164,.126),hair,18)
    for i in range(5):
        oval((-.161+.071*i,1.814+.021*i,.134),(.124,.081,.123),hair,16,.36)
    oval((-.079,1.909,.104),(.205,.111,.158),hair,16,.31)
    if style==1: oval((0,1.75,-.242),(.145,.157,.145),hair)
    for s,side in [(-1,'L'),(1,'R')]:
        x=.246*s
        bone('arm'+side,(x,1.27,0),'spine')
        rod((x,1.284,0),(s*.29,.975,0),.074,skin,.06)
        oval((x,1.25,0),(.087,.093,.101),shirt)
        rod((x,1.258,0),(.276*s,1.095,0),.092,shirt,.079,14)
        rod((.272*s,1.136,0),(.276*s,1.09,0),.089,'a5d9ff' if hero else shirt,.087)
        bone('elbow'+side,(s*.29,.977,0),'arm'+side)
        oval((s*.29,.982,0),(.061,.065,.063),skin)
        rod((s*.29,.98,0),(s*.298,.747,0),.064,skin,.044,12)
        oval((s*.3,.697,.016),(.061,.093,.072),skin)
        oval((s*.263,.711,.066),(.033,.061,.031),skin)
        if s<0:
            rod((s*.295,.823,0),(s*.298,.773,0),.058,ink)
            oval((s*.351,.801,0),(.018,.047,.046),steel)
        x=.107*s
        bone('leg'+side,(x,.825,0),'hips')
        rod((x,.841,0),(x,.468,0),.099,pants,.078,14)
        oval((x,.463,0),(.079,.081,.083),pants)
        bone('knee'+side,(x,.456,0),'leg'+side)
        loft((x,0,0),[(.105,.073,.076),(.146,.082,.086),(.206,.072,.069),(.341,.08,.082,-.015),(.46,.078,.08)],pants,14)
        bone('shoe'+side,(x,.125,0),'knee'+side)
        box((x,.034,.059),(.17,.056,.315),'10162c',.063)
        oval((x,.082,.065),(.09,.071,.166),black,16)
        oval((x,.111,0),(.089,.076,.108),black,14)
        for i in range(3): box((x,.156-i*.008,.071+i*.023),(.098,.014,.013),'414054')
    export('characters/'+['arjun','meera','sahil','dev'][style])
for style in range(4): commuter(style)
for script in ('transport','district','extras','commute'):
    path=Path(__file__).with_name(script+'.py')
    if path.exists(): exec(compile(path.read_text(encoding='utf8'),str(path),'exec'))
