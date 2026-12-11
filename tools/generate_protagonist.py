import bpy
import math
from mathutils import Vector
from mathutils.kdtree import KDTree
from pathlib import Path

# Procedural source asset builder for HACKER PROTOCOL: CYBER WORLD.
# This creates a modular, rigged, animation-bearing GLB blockout.
# It is an asset-pipeline milestone, not a substitute for a hand-sculpted AAA scan.

OUT = Path(__file__).resolve().parents[1] / "build" / "protagonist"
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.armatures, bpy.data.materials, bpy.data.actions):
    pass

def mat(name, color, rough=0.7, metal=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1)
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Metallic"].default_value = metal
    return m

skin = mat("M_Skin_Base", (0.34, 0.19, 0.13), .56)
hair = mat("M_Hair_Black", (.012, .009, .014), .82)
jacket = mat("M_Tactical_Jacket", (.018, .026, .038), .78)
fabric = mat("M_Cargo_Fabric", (.035, .043, .055), .88)
shirt = mat("M_Inner_Shirt", (.10, .11, .13), .9)
rubber = mat("M_Rubber", (.009, .012, .017), .72)
red = mat("M_Signal_Red", (.48, .012, .028), .48)
lip = mat("M_Lip_Muted_Rose", (.22, .075, .065), .62)
metal = mat("M_Brushed_Metal", (.22, .25, .29), .34, .72)
white = mat("M_Eye_White", (.78, .82, .84), .25)
iris = mat("M_Iris", (.08, .25, .31), .22)
sole = mat("M_Sole", (.018, .021, .026), .86)

# Procedural micro-surface detail: subtle skin pore breakup and fabric grain.
# Kept shader-only to avoid large image textures on the Android target.
def add_micro_detail(material, scale, strength, distance):
    nodes=material.node_tree.nodes
    links=material.node_tree.links
    bs=nodes.get("Principled BSDF")
    tex=nodes.new("ShaderNodeTexNoise")
    tex.name="HP_MicroDetail_Noise"
    tex.inputs["Scale"].default_value=scale
    tex.inputs["Detail"].default_value=3.0
    tex.inputs["Roughness"].default_value=0.72
    bump=nodes.new("ShaderNodeBump")
    bump.name="HP_MicroDetail_Bump"
    bump.inputs["Strength"].default_value=strength
    bump.inputs["Distance"].default_value=distance
    links.new(tex.outputs["Fac"],bump.inputs["Height"])
    links.new(bump.outputs["Normal"],bs.inputs["Normal"])

add_micro_detail(skin,185.0,0.12,0.008)
add_micro_detail(jacket,72.0,0.08,0.012)
add_micro_detail(fabric,95.0,0.07,0.010)

def uv(name, loc, scale, material, seg=24, rings=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=rings, location=loc)
    o=bpy.context.object; o.name=name; o.scale=scale; bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material); return o

def capsule(name, a, b, radius, material):
    mid=(Vector(a)+Vector(b))*0.5
    vec=Vector(b)-Vector(a)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, location=mid)
    o=bpy.context.object; o.name=name
    o.scale=(radius, radius, vec.length*0.5+radius)
    o.rotation_mode='QUATERNION'; o.rotation_quaternion=Vector((0,0,1)).rotation_difference(vec.normalized())
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material); return o

def cube(name, loc, scale, material, bevel=.025):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o=bpy.context.object; o.name=name; o.dimensions=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        mod=o.modifiers.new("Soft_Edges","BEVEL"); mod.width=bevel; mod.segments=2
        o.modifiers.new("Weighted_Normals","WEIGHTED_NORMAL")
    o.data.materials.append(material); return o

# Coordinate convention: +Z up, character faces -Y.
# 1 unit = 1 metre; target height approximately 1.78m.
bones = [
 ("Hips",None,(0,0,.94),(0,0,1.02)),
 ("Spine","Hips",(0,0,1.02),(0,0,1.25)),
 ("Spine1","Spine",(0,0,1.25),(0,0,1.47)),
 ("Neck","Spine1",(0,0,1.47),(0,0,1.60)),
 ("Head","Neck",(0,0,1.60),(0,0,1.78)),
 ("Jaw","Head",(0,-.005,1.635),(0,-.045,1.605)),
 ("Eye_L","Head",(-.044,-.055,1.70),(-.044,-.085,1.70)),
 ("Eye_R","Head",(.044,-.055,1.70),(.044,-.085,1.70)),
 ("Eyelid_L","Head",(-.044,-.060,1.715),(-.044,-.090,1.715)),
 ("Eyelid_R","Head",(.044,-.060,1.715),(.044,-.090,1.715)),
 ("LeftShoulder","Spine1",(-.18,0,1.43),(-.29,0,1.42)),
 ("LeftArm","LeftShoulder",(-.29,0,1.42),(-.31,0,1.13)),
 ("LeftForeArm","LeftArm",(-.31,0,1.13),(-.31,0,.91)),
 ("LeftHand","LeftForeArm",(-.31,0,.91),(-.31,-.01,.82)),
 ("RightShoulder","Spine1",(.18,0,1.43),(.29,0,1.42)),
 ("RightArm","RightShoulder",(.29,0,1.42),(.31,0,1.13)),
 ("RightForeArm","RightArm",(.31,0,1.13),(.31,0,.91)),
 ("RightHand","RightForeArm",(.31,0,.91),(.31,-.01,.82)),
 ("LeftUpLeg","Hips",(-.13,0,.93),(-.14,0,.53)),
 ("LeftLeg","LeftUpLeg",(-.14,0,.53),(-.14,0,.13)),
 ("LeftFoot","LeftLeg",(-.14,0,.13),(-.14,-.15,.07)),
 ("RightUpLeg","Hips",(.13,0,.93),(.14,0,.53)),
 ("RightLeg","RightUpLeg",(.14,0,.53),(.14,0,.13)),
 ("RightFoot","RightLeg",(.14,0,.13),(.14,-.15,.07)),
]
finger_defs=[("Thumb",.060,2),("Index",.045,3),("Middle",.015,3),("Ring",-.015,3),("Pinky",-.045,3)]
for side,sign in [("Left",-1),("Right",1)]:
    for finger,xoff,count in finger_defs:
        parent=side+"Hand"
        x=.31*sign + sign*xoff
        for seg in range(1,count+1):
            z0=.82-(seg-1)*.022
            z1=.82-seg*.022
            name=side+finger+str(seg)
            bones.append((name,parent,(x,-.015,z0),(x,-.025,z1)))
            parent=name
arm_data=bpy.data.armatures.new("HP_Humanoid_Armature")
arm=bpy.data.objects.new("HP_Protagonist_Rig",arm_data)
bpy.context.collection.objects.link(arm)
bpy.context.view_layer.objects.active=arm; arm.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
for name,parent,head,tail in bones:
    eb=arm_data.edit_bones.new(name); eb.head=head; eb.tail=tail
    if parent: eb.parent=arm_data.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')
arm.show_in_front=True

# Bind modular meshes rigidly to the closest intended bone. These are valid
# skinned mesh parts; final deformation weights need artist review/refinement.
parts=[]
def bind(o, bone):
    o.parent=arm
    vg=o.vertex_groups.new(name=bone)
    vg.add(list(range(len(o.data.vertices))),1.0,'REPLACE')
    mod=o.modifiers.new("HP_Armature","ARMATURE"); mod.object=arm
    parts.append(o)
    return o

def add(o,b): bind(o,b); return o

def weighted_mesh(name, vertices, faces, per_vertex_weights, material):
    mesh=bpy.data.meshes.new(name+"_Mesh")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(material)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=arm
    group_names=sorted({bone for weights in per_vertex_weights for bone,weight in weights.items() if weight>0.0001})
    groups={bone:obj.vertex_groups.new(name=bone) for bone in group_names}
    for index,weights in enumerate(per_vertex_weights):
        total=sum(max(0.0,value) for value in weights.values())
        if total<=0:
            raise RuntimeError("Generated vertex has no skin weights: "+name)
        for bone,value in weights.items():
            if value>0.0001:
                groups[bone].add([index],max(0.0,value)/total,'REPLACE')
    modifier=obj.modifiers.new("HP_Armature","ARMATURE")
    modifier.object=arm
    parts.append(obj)
    return obj

def build_weighted_tube(name, points, radii, bone_names, material, sides=12):
    verts=[]; faces=[]; weights=[]
    for ring_index,point in enumerate(points):
        center=Vector(point)
        tangent=(Vector(points[min(ring_index+1,len(points)-1)])-
                 Vector(points[max(0,ring_index-1)])).normalized()
        axis_a=tangent.cross(Vector((0,1,0)))
        if axis_a.length<0.001: axis_a=tangent.cross(Vector((1,0,0)))
        axis_a.normalize()
        axis_b=tangent.cross(axis_a).normalized()
        for side_index in range(sides):
            angle=2.0*math.pi*side_index/sides
            pos=center+radii[ring_index]*(math.cos(angle)*axis_a+math.sin(angle)*axis_b)
            verts.append(tuple(pos))
            influence={bone_names[ring_index]:0.72}
            if ring_index>0:
                influence[bone_names[ring_index-1]]=influence.get(bone_names[ring_index-1],0.0)+0.14
            if ring_index<len(bone_names)-1:
                influence[bone_names[ring_index+1]]=influence.get(bone_names[ring_index+1],0.0)+0.14
            weights.append(influence)
    for ring_index in range(len(points)-1):
        for side_index in range(sides):
            a=ring_index*sides+side_index
            b=ring_index*sides+(side_index+1)%sides
            faces.append((a,b,b+sides,a+sides))
    faces.append(tuple(range(sides-1,-1,-1)))
    faces.append(tuple((len(points)-1)*sides+i for i in range(sides)))
    return weighted_mesh(name,verts,faces,weights,material)

def build_weighted_torso():
    # One continuous ring-built skin surface from pelvis through neck.
    rings=[
      (0.91,.155,.105,"Hips"),(1.00,.205,.115,"Hips"),
      (1.08,.205,.112,"Spine"),(1.20,.190,.108,"Spine"),
      (1.31,.205,.118,"Spine1"),(1.40,.190,.105,"Spine1"),
      (1.48,.070,.065,"Neck")]
    verts=[]; faces=[]; weights=[]; sides=24
    for z,rx,ry,bone in rings:
        for j in range(sides):
            angle=2*math.pi*j/sides
            verts.append((rx*math.cos(angle),ry*math.sin(angle),z))
            weights.append({bone:1.0})
    # Blend adjacent torso segments around each ring for smoother bending.
    for ring_index in range(len(rings)):
        for j in range(sides):
            idx=ring_index*sides+j
            current=rings[ring_index][3]
            blend={current:0.72}
            if ring_index>0:
                prev=rings[ring_index-1][3]
                blend[prev]=blend.get(prev,0.0)+0.14
            if ring_index<len(rings)-1:
                nxt=rings[ring_index+1][3]
                blend[nxt]=blend.get(nxt,0.0)+0.14
            weights[idx]=blend
    for r in range(len(rings)-1):
        for j in range(sides):
            a=r*sides+j; b=r*sides+(j+1)%sides
            faces.append((a,b,b+sides,a+sides))
    faces.extend([tuple(range(sides-1,-1,-1)),
                  tuple((len(rings)-1)*sides+j for j in range(sides))])
    return weighted_mesh("HP_Connected_Torso_Base",verts,faces,weights,skin)

def build_anatomy_base():
    build_weighted_torso()
    for sign,side in [(-1,"Left"),(1,"Right")]:
        # Continuous tapered upper/lower arm surface with a shared elbow transition.
        arm_points=[(sign*.205,0,1.425),(sign*.265,0,1.405),
                    (sign*.305,0,1.28),(sign*.315,0,1.14),
                    (sign*.315,0,1.02),(sign*.315,0,.91)]
        build_weighted_tube("HP_"+side+"_Arm_Skin",arm_points,
          [.065,.073,.061,.052,.043,.035],
          [side+"Shoulder",side+"Arm",side+"Arm",side+"ForeArm",side+"ForeArm",side+"Hand"],skin)
        # Continuous thigh-to-ankle base with explicit knee ring.
        leg_points=[(sign*.14,0,.94),(sign*.14,0,.80),
                    (sign*.14,0,.66),(sign*.14,0,.53),
                    (sign*.14,0,.39),(sign*.14,0,.24),(sign*.14,0,.13)]
        build_weighted_tube("HP_"+side+"_Leg_Skin",leg_points,
          [.085,.092,.078,.069,.061,.050,.040],
          [side+"UpLeg",side+"UpLeg",side+"UpLeg",side+"Leg",side+"Leg",side+"Leg",side+"Foot"],skin)
        # Palm and five individually weighted finger chains, including all segments.
        palm=uv("HP_"+side+"_Palm_Base",(sign*.315,-.012,.82),(.052,.027,.068),skin,20,12)
        bind(palm,side+"Hand")
        for finger,xoff,count in finger_defs:
            x=sign*.315+sign*xoff
            finger_points=[]
            finger_bones=[]
            for seg in range(1,count+1):
                finger_points.append((x,-.025,.82-seg*.022))
                finger_bones.append(side+finger+str(seg))
            if len(finger_points)>=2:
                points=[(x,-.02,.82)]+finger_points
                names=[side+"Hand"]+finger_bones
                build_weighted_tube("HP_"+side+"_"+finger+"_Skin",points,
                  [.010]+[.009]*(len(points)-1),names,skin,sides=8)
    # Smooth quad-dominant head shell with denser facial rings; facial features remain separate details.
    head=uv("HP_Realistic_Face_Topology",(0,0,1.68),(.112,.102,.142),skin,64,48)
    # Taper lower jaw toward the chin and subtly broaden the upper cheek/temple region.
    for vertex in head.data.vertices:
        z=vertex.co.z
        taper=0.78+0.22*max(0.0,min(1.0,(z+0.142)/0.284))
        vertex.co.x*=taper
        if vertex.co.y < 0:
            vertex.co.y*=1.035
    head.shape_key_add(name="Basis")
    jaw_key=head.shape_key_add(name="HP_Face_Jaw_Open")
    blink_l=head.shape_key_add(name="HP_Face_Blink_L")
    blink_r=head.shape_key_add(name="HP_Face_Blink_R")
    for vertex in head.data.vertices:
        co=vertex.co
        if co.z < -0.035 and co.y < 0:
            jaw_key.data[vertex.index].co.z -= 0.012
            jaw_key.data[vertex.index].co.y -= 0.006
        if co.y < -0.065 and 0.005 < abs(co.x) < 0.075 and 0.015 < co.z < 0.055:
            if co.x < 0:
                blink_l.data[vertex.index].co.z -= 0.008
            else:
                blink_r.data[vertex.index].co.z -= 0.008

    # Quad-dominant concentric facial edge-loop patches for eyelid and mouth regions.
    # These are explicit deformation loops layered onto the head shell, not a full
    # production facial retopology of the entire skull.
    facial_vertices=[]
    facial_faces=[]
    facial_regions=[]
    def add_quad_loop_patch(cx, cz, rx, rz, region, rings=4, segments=16):
        base=len(facial_vertices)
        for ring in range(rings):
            scale=1.0 + ring*0.22
            for step in range(segments):
                angle=(2.0*math.pi*step)/segments
                x=cx + math.cos(angle)*rx*scale
                z=cz + math.sin(angle)*rz*scale
                y=-0.102 - 0.002*math.cos(angle)
                facial_vertices.append((x,y,z))
                facial_regions.append((region,ring,step))
        for ring in range(rings-1):
            for step in range(segments):
                a=base+ring*segments+step
                b=base+ring*segments+(step+1)%segments
                c=base+(ring+1)*segments+(step+1)%segments
                d=base+(ring+1)*segments+step
                facial_faces.append((a,b,c,d))
    add_quad_loop_patch(-.044,1.70,.018,.010,"eye_l")
    add_quad_loop_patch(.044,1.70,.018,.010,"eye_r")
    add_quad_loop_patch(0,1.635,.027,.008,"mouth")
    facial_weights=[{"Head":1.0} for _ in facial_vertices]
    facial=weighted_mesh("HP_Facial_Quad_Loop_Patches",facial_vertices,facial_faces,facial_weights,skin)
    facial.shape_key_add(name="Basis")
    blink_left=facial.shape_key_add(name="HP_Face_Blink_L")
    blink_right=facial.shape_key_add(name="HP_Face_Blink_R")
    mouth_open=facial.shape_key_add(name="HP_Face_Mouth_Open")
    for index,(region,ring,step) in enumerate(facial_regions):
        if region=="eye_l":
            blink_left.data[index].co.z -= 0.004*(1.0 if ring < 2 else 0.55)
        elif region=="eye_r":
            blink_right.data[index].co.z -= 0.004*(1.0 if ring < 2 else 0.55)
        elif region=="mouth":
            mouth_open.data[index].co.z -= 0.006*(1.0 if ring < 2 else 0.35)
            mouth_open.data[index].co.y -= 0.003
    for polygon in facial.data.polygons:
        polygon.use_smooth=True

    bind(head,"Head")
    for poly in head.data.polygons: poly.use_smooth=True


def validate_mesh_bindings(mesh_objects):
    known_bones = {bone.name for bone in arm_data.bones}
    for obj in mesh_objects:
        if obj.type != 'MESH' or len(obj.data.vertices) == 0:
            raise RuntimeError("Invalid or empty protagonist mesh: " + obj.name)
        armature_modifiers = [
            mod for mod in obj.modifiers
            if mod.type == 'ARMATURE' and mod.object == arm
        ]
        if not armature_modifiers:
            raise RuntimeError("Mesh has no protagonist armature modifier: " + obj.name)
        group_names = {group.name for group in obj.vertex_groups}
        if not group_names or not group_names.issubset(known_bones):
            invalid = sorted(group_names - known_bones)
            raise RuntimeError(
                "Mesh has missing/unknown bone groups: " + obj.name +
                (" (" + ", ".join(invalid) + ")" if invalid else "")
            )
        for vertex in obj.data.vertices:
            if not vertex.groups:
                raise RuntimeError(
                    "Unweighted vertex in protagonist mesh: " +
                    obj.name + " vertex " + str(vertex.index)
                )
            total_weight = sum(entry.weight for entry in vertex.groups)
            if abs(total_weight - 1.0) > 0.001:
                raise RuntimeError(
                    "Vertex weights must sum to 1.0: " + obj.name +
                    " vertex " + str(vertex.index) +
                    " has " + str(round(total_weight, 5))
                )

# Core body and clothing layers
build_anatomy_base()

def voxel_weld_deformable_body():
    """
    Fuse torso, both arms and both legs into one watertight voxel-remeshed
    skin surface, then transfer normalized deform weights from the source
    surfaces using four-neighbour inverse-distance interpolation.
    """
    body_names = {
        "HP_Connected_Torso_Base", "HP_Left_Arm_Skin", "HP_Right_Arm_Skin",
        "HP_Left_Leg_Skin", "HP_Right_Leg_Skin"
    }
    sources = [obj for obj in parts if obj.name in body_names]
    if len(sources) != 5:
        raise RuntimeError("Expected five connected body source meshes; found " + str(len(sources)))

    # Snapshot source positions and weights before voxel remeshing.
    parts[:] = [obj for obj in parts if obj.name not in body_names]
    samples = []
    deform_names = set()
    for obj in sources:
        group_by_index = {g.index: g.name for g in obj.vertex_groups}
        for vertex in obj.data.vertices:
            weights = {}
            for assignment in vertex.groups:
                bone_name = group_by_index.get(assignment.group)
                if bone_name and assignment.weight > 0.0001:
                    weights[bone_name] = weights.get(bone_name, 0.0) + assignment.weight
                    deform_names.add(bone_name)
            if weights:
                samples.append((obj.matrix_world @ vertex.co, weights))
    if not samples:
        raise RuntimeError("Cannot voxel-weld body: no source skin weights")

    # Join the overlapping torso/limb shells, then voxel-remesh their union.
    bpy.ops.object.select_all(action='DESELECT')
    for obj in sources:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = sources[0]
    if len(sources) > 1:
        bpy.ops.object.join()
    body = sources[0]
    body.name = "HP_Welded_Deformable_Body"
    body.data.remesh_voxel_size = 0.012
    body.data.remesh_voxel_adaptivity = 0.0
    bpy.ops.object.voxel_remesh()

    # Voxel remeshing changes vertex positions/topology. Rebuild the vertex
    # groups from nearby original weighted samples instead of keeping stale data.
    tree = KDTree(len(samples))
    for index, (position, weights) in enumerate(samples):
        tree.insert(position, index)
    tree.balance()
    while body.vertex_groups:
        body.vertex_groups.remove(body.vertex_groups[0])
    groups = {name: body.vertex_groups.new(name=name) for name in sorted(deform_names)}
    for vertex in body.data.vertices:
        world_position = body.matrix_world @ vertex.co
        nearest = tree.find_n(world_position, 4)
        blended = {}
        weight_sum = 0.0
        for _co, sample_index, distance in nearest:
            influence = 1.0 / max(distance, 0.002) ** 2
            for bone_name, value in samples[sample_index][1].items():
                blended[bone_name] = blended.get(bone_name, 0.0) + value * influence
            weight_sum += influence
        if weight_sum <= 0.0 or not blended:
            raise RuntimeError("Weight transfer failed on welded body vertex " + str(vertex.index))
        total = sum(blended.values())
        for bone_name, value in blended.items():
            if value / total > 0.0001:
                groups[bone_name].add([vertex.index], value / total, 'REPLACE')

    body.parent = arm
    body_mod = body.modifiers.new("HP_Armature", "ARMATURE")
    body_mod.object = arm
    parts.append(body)
    return body

welded_body = voxel_weld_deformable_body()
# Replaced by the higher-density tapered face shell built in build_anatomy_base().
add(uv("Hair_Crown",(0,.008,1.775),(.12,.112,.065),hair,24,16),"Head")
add(uv("Hair_Front",(0,-.092,1.735),(.105,.035,.055),hair,20,12),"Head")
# Fine, low-profile hair-card strands add visible strand direction without heavy transparency.
for strand_index in range(64):
    x=-.105+(strand_index/63.0)*.21
    curve_data=bpy.data.curves.new("HairStrandCurve","CURVE")
    curve_data.dimensions='3D'
    curve_data.resolution_u=3
    curve_data.bevel_depth=.0016
    curve_data.bevel_resolution=1
    spline=curve_data.splines.new('BEZIER')
    spline.bezier_points.add(3)
    points=[
        (x,-.073,1.805+0.012*(1.0-abs(x)/.105)),
        (x*.92,-.020,1.833+0.006*(1.0-abs(x)/.105)),
        (x*.68,.040,1.835-0.008*abs(x)/.105),
        (x*.42,.088,1.805-0.012*abs(x)/.105)
    ]
    for bp,co in zip(spline.bezier_points,points):
        bp.co=co
        bp.handle_left_type='AUTO'
        bp.handle_right_type='AUTO'
    curve_obj=bpy.data.objects.new("Hair_Strand_%02d"%strand_index,curve_data)
    bpy.context.collection.objects.link(curve_obj)
    curve_data.materials.append(hair)
    bpy.ops.object.select_all(action='DESELECT')
    curve_obj.select_set(True)
    bpy.context.view_layer.objects.active=curve_obj
    bpy.ops.object.convert(target='MESH')
    add(bpy.context.object,"Head")
for s,side in [(-1,"L"),(1,"R")]:
    add(uv("Ear_"+side,(s*.116,0,1.67),(.027,.035,.045),skin,16,10),"Head")
    add(uv("Eye_"+side,(s*.044,-.098,1.70),(.022,.012,.012),white,16,10),"Head")
    add(uv("Iris_"+side,(s*.044,-.109,1.70),(.009,.006,.009),iris,12,8),"Head")
    add(capsule("Upper_Eyelid_"+side,(s*.022,-.105,1.706),(s*.066,-.105,1.706),.0045,skin),"Head")
    add(capsule("Lower_Eyelid_"+side,(s*.022,-.104,1.694),(s*.066,-.104,1.694),.0035,skin),"Head")
    add(cube("Brow_"+side,(s*.044,-.103,1.724),(.045,.014,.009),hair,.006),"Head")
add(uv("Nose",(0,-.112,1.67),(.022,.035,.038),skin,16,10),"Head")
add(uv("Upper_Lip",(0,-.107,1.635),(.038,.012,.010),lip,20,10),"Head")
add(uv("Lower_Lip",(0,-.106,1.621),(.032,.011,.010),lip,20,10),"Head")
add(uv("Chin",(0,-.084,1.608),(.052,.025,.025),skin,20,12),"Head")
add(cube("Earpiece",( -.145,.0,1.67),(.035,.045,.045),metal,.01),"Head")
add(capsule("Neck_Mesh",(0,0,1.48),(0,0,1.61),.065,skin),"Neck")
add(uv("Inner_TShirt",(0,.005,1.31),(.205,.12,.22),shirt,24,16),"Spine")
add(uv("Jacket_Torso",(0,0,1.31),(.235,.145,.25),jacket,24,16),"Spine")
add(cube("Jacket_Zip",(0,-.148,1.32),(.012,.014,.35),red,.004),"Spine")
for s,side in [(-1,"L"),(1,"R")]:
    add(cube("Chest_Pocket_"+side,(s*.145,-.14,1.39),(.105,.025,.12),rubber,.012),"Spine1")
    add(cube("Pocket_Flap_"+side,(s*.145,-.158,1.455),(.11,.018,.025),red,.005),"Spine1")
add(uv("Cargo_Pelvis",(0,0,.94),(.205,.12,.16),fabric,24,16),"Hips")
add(cube("Utility_Belt",(0,-.012,1.00),(.43,.25,.055),rubber,.015),"Hips")
add(cube("Belt_Buckle",(0,-.145,1.00),(.07,.018,.045),metal,.006),"Hips")
# Backpack on back (+Y)
add(cube("Backpack_Main",(0,.18,1.34),(.31,.14,.36),rubber,.045),"Spine1")
add(cube("Backpack_Top",(0,.18,1.54),(.25,.13,.08),jacket,.025),"Spine1")
add(cube("Backpack_Stripe",(0,.255,1.34),(.19,.012,.018),red,.004),"Spine1")

# Arms, sleeves, gloves and five visible finger segments per hand.
for s,side,sh,el,wr,hand in [
 (-1,"L",(-.29,0,1.42),(-.31,0,1.13),(-.31,0,.91),(-.31,-.01,.82)),
 (1,"R",(.29,0,1.42),(.31,0,1.13),(.31,0,.91),(.31,-.01,.82))]:
    add(capsule("Jacket_Sleeve_"+side,sh,el,.088,jacket),"LeftArm" if s<0 else "RightArm")
    add(capsule("Forearm_Sleeve_"+side,el,wr,.074,jacket),"LeftForeArm" if s<0 else "RightForeArm")
    add(uv("Glove_Palm_"+side,hand,(.065,.05,.075),rubber,16,10),"LeftHand" if s<0 else "RightHand")
    finger_names=["Index","Middle","Ring","Pinky"]
    for i,finger in enumerate(finger_names):
        x=hand[0]+s*(.045-i*.027)
        parent=("Left" if s<0 else "Right")+finger
        for seg in range(1,4):
            z_top=.80-(seg-1)*.015
            z_bottom=.785-(seg-1)*.015
            add(capsule("Glove_"+finger+"_"+side+str(seg),(x,-.015,z_top),(x,-.025,z_bottom),.012,rubber),parent+str(seg))
    thumb_parent=("Left" if s<0 else "Right")+"Thumb"
    add(capsule("Glove_Thumb_"+side,(hand[0]+s*.06,-.02,.83),(hand[0]+s*.075,-.03,.805),.014,rubber),thumb_parent+"1")
    add(capsule("Glove_Thumb_Tip_"+side,(hand[0]+s*.075,-.03,.805),(hand[0]+s*.085,-.035,.785),.012,rubber),thumb_parent+"2")
    add(cube("Wrist_Device_"+side,(wr[0],-.085,.91),(.07,.035,.08),metal,.01),"LeftForeArm" if s<0 else "RightForeArm")
    add(cube("Sleeve_Patch_"+side,(sh[0]+s*.05,-.09,1.30),(.075,.02,.055),red,.008),"LeftArm" if s<0 else "RightArm")

# Cargo trousers, articulated legs and boots.
for s,side in [(-1,"L"),(1,"R")]:
    hip=(s*.14,0,.91); knee=(s*.14,0,.53); ankle=(s*.14,0,.13)
    add(capsule("Cargo_Thigh_"+side,hip,knee,.105,fabric),"LeftUpLeg" if s<0 else "RightUpLeg")
    add(cube("Cargo_Pocket_"+side,(s*.19,-.105,.70),(.12,.035,.14),rubber,.012),"LeftUpLeg" if s<0 else "RightUpLeg")
    add(capsule("Cargo_Calf_"+side,knee,ankle,.078,fabric),"LeftLeg" if s<0 else "RightLeg")
    add(cube("Knee_Pad_"+side,(s*.14,-.09,.53),(.14,.035,.12),rubber,.02),"LeftLeg" if s<0 else "RightLeg")
    add(cube("Tactical_Boot_"+side,(s*.14,-.075,.075),(.15,.29,.13),rubber,.025),"LeftFoot" if s<0 else "RightFoot")
    add(cube("Boot_Sole_"+side,(s*.14,-.075,.012),(.155,.30,.025),sole,.008),"LeftFoot" if s<0 else "RightFoot")

# Action creation helper: keyed bone rotations; clips export as independent GLB actions.
def action(name, frames, poses):
    bpy.context.scene.frame_start=frames[0]; bpy.context.scene.frame_end=frames[-1]
    bpy.context.view_layer.objects.active=arm
    arm.animation_data_create()
    arm.animation_data.action=bpy.data.actions.new(name)
    bpy.ops.object.mode_set(mode='POSE')
    for bone_name, keys in poses.items():
        pb=arm.pose.bones.get(bone_name)
        if not pb: continue
        pb.rotation_mode='XYZ'
        for frame,rot in keys:
            pb.rotation_euler=rot
            pb.keyframe_insert(data_path="rotation_euler",frame=frame,group=bone_name)
    bpy.ops.object.mode_set(mode='OBJECT')
    act=arm.animation_data.action
    for fc in act.fcurves:
        for kp in fc.keyframe_points: kp.interpolation='BEZIER'
    return act

def cyc(name, frames, stride, arm_swing, crouch=0):
    p={}
    for b,sign in [("LeftUpLeg",1),("RightUpLeg",-1)]:
        p[b]=[(frames[0],(stride*sign,0,0)),(frames[1],(-stride*sign,0,0)),(frames[2],(stride*sign,0,0))]
    for b,sign in [("LeftArm",-1),("RightArm",1)]:
        p[b]=[(frames[0],(arm_swing*sign,0,0)),(frames[1],(-arm_swing*sign,0,0)),(frames[2],(arm_swing*sign,0,0))]
    for b in ["LeftLeg","RightLeg"]:
        p[b]=[(frames[0],(0,0,0)),(frames[1],(.22,0,0)),(frames[2],(0,0,0))]
    p["Spine"]=[(frames[0],(crouch,0,0)),(frames[1],(crouch+.035,0,0)),(frames[2],(crouch,0,0))]
    return action(name,frames,p)

scene=bpy.context.scene
scene.frame_set(1)
actions=[]
actions.append(cyc("HP_Idle",(1,16,32),.025,.025))
actions.append(cyc("HP_Walk",(1,8,16),.42,.32))
actions.append(cyc("HP_Run",(1,6,12),.68,.52))
actions.append(cyc("HP_Sprint",(1,5,10),.82,.66,.08))
actions.append(cyc("HP_Crouch_Walk",(1,8,16),.24,.16,.48))
actions.append(cyc("HP_Sneak",(1,9,18),.18,.10,.40))
actions.append(action("HP_Jump",(1,12,24),{
 "LeftUpLeg":[(1,(0,0,0)),(12,(.42,0,0)),(24,(0,0,0))],
 "RightUpLeg":[(1,(0,0,0)),(12,(.42,0,0)),(24,(0,0,0))],
 "LeftArm":[(1,(0,0,0)),(12,(-1.0,0,0)),(24,(0,0,0))],
 "RightArm":[(1,(0,0,0)),(12,(-1.0,0,0)),(24,(0,0,0))]}))
actions.append(action("HP_Fall",(1,12,24),{"Spine":[(1,(0,0,0)),(12,(.22,0,0)),(24,(.22,0,0))],"LeftArm":[(1,(0,0,0)),(12,(-.7,0,0)),(24,(-.7,0,0))],"RightArm":[(1,(0,0,0)),(12,(-.7,0,0)),(24,(-.7,0,0))]}))
actions.append(action("HP_Landing",(1,6,12),{"Spine":[(1,(0,0,0)),(6,(.32,0,0)),(12,(0,0,0))],"LeftUpLeg":[(1,(0,0,0)),(6,(.45,0,0)),(12,(0,0,0))],"RightUpLeg":[(1,(0,0,0)),(6,(.45,0,0)),(12,(0,0,0))]}))
actions.append(action("HP_Turn_Left",(1,8,16),{"Spine":[(1,(0,0,0)),(8,(0,0,-.5)),(16,(0,0,0))]}))
actions.append(action("HP_Turn_Right",(1,8,16),{"Spine":[(1,(0,0,0)),(8,(0,0,.5)),(16,(0,0,0))]}))
actions.append(cyc("HP_Move_Backward",(1,8,16),-.32,-.22))
actions.append(cyc("HP_Strafe_Left",(1,8,16),.25,.20))
actions.append(cyc("HP_Strafe_Right",(1,8,16),-.25,-.20))
actions.append(action("HP_Climb",(1,8,16),{"LeftArm":[(1,(-.9,0,0)),(8,(-.25,0,0)),(16,(-.9,0,0))],"RightArm":[(1,(-.25,0,0)),(8,(-.9,0,0)),(16,(-.25,0,0))],"LeftUpLeg":[(1,(.4,0,0)),(8,(0,0,0)),(16,(.4,0,0))],"RightUpLeg":[(1,(0,0,0)),(8,(.4,0,0)),(16,(0,0,0))]}))
actions.append(action("HP_Sit",(1,12,24),{"LeftUpLeg":[(1,(0,0,0)),(12,(1.15,0,0)),(24,(1.15,0,0))],"RightUpLeg":[(1,(0,0,0)),(12,(1.15,0,0)),(24,(1.15,0,0))],"LeftLeg":[(1,(0,0,0)),(12,(-1.25,0,0)),(24,(-1.25,0,0))],"RightLeg":[(1,(0,0,0)),(12,(-1.25,0,0)),(24,(-1.25,0,0))]}))
actions.append(action("HP_Interact",(1,12,24),{"LeftArm":[(1,(0,0,0)),(12,(-1.15,0,0)),(24,(0,0,0))],"LeftForeArm":[(1,(0,0,0)),(12,(-.55,0,0)),(24,(0,0,0))]}))
actions.append(action("HP_Damage",(1,5,12),{"Spine":[(1,(0,0,0)),(5,(.45,0,0)),(12,(0,0,0))],"Head":[(1,(0,0,0)),(5,(.2,0,0)),(12,(0,0,0))]}))
actions.append(action("HP_Death",(1,12,30),{"Spine":[(1,(0,0,0)),(12,(1.2,0,0)),(30,(1.55,0,0))],"LeftUpLeg":[(1,(0,0,0)),(12,(.6,0,0)),(30,(1.2,0,0))],"RightUpLeg":[(1,(0,0,0)),(12,(.6,0,0)),(30,(1.2,0,0))]}))

# Fail the asset build early if a required clip or humanoid control bone is missing.
required_clips = {
    "HP_Idle", "HP_Walk", "HP_Run", "HP_Sprint", "HP_Crouch_Walk",
    "HP_Sneak", "HP_Jump", "HP_Fall", "HP_Landing", "HP_Turn_Left",
    "HP_Turn_Right", "HP_Move_Backward", "HP_Strafe_Left",
    "HP_Strafe_Right", "HP_Climb", "HP_Sit", "HP_Interact",
    "HP_Damage", "HP_Death",
}
generated_clips = {act.name for act in actions}
missing_clips = required_clips - generated_clips
if missing_clips:
    raise RuntimeError("Missing required protagonist animation clips: " + ", ".join(sorted(missing_clips)))

required_bones = {"Hips", "Spine", "Spine1", "Neck", "Head", "Jaw", "Eye_L", "Eye_R", "Eyelid_L", "Eyelid_R",
                  "LeftHand", "RightHand", "LeftFoot", "RightFoot"}
bone_lookup = {bone.name: bone for bone in arm_data.bones}
missing_bones = required_bones - set(bone_lookup)
if missing_bones:
    raise RuntimeError("Missing required humanoid bones: " + ", ".join(sorted(missing_bones)))

# Validate the core humanoid hierarchy, not just the presence of bone names.
required_parents = {
    "Spine": "Hips", "Spine1": "Spine", "Neck": "Spine1",
    "Head": "Neck", "LeftHand": "LeftForeArm",
    "RightHand": "RightForeArm", "LeftFoot": "LeftLeg",
    "RightFoot": "RightLeg",
}
for child_name, parent_name in required_parents.items():
    child = bone_lookup.get(child_name)
    if child is None or child.parent is None or child.parent.name != parent_name:
        actual = child.parent.name if child and child.parent else "None"
        raise RuntimeError(
            "Invalid humanoid hierarchy: " + child_name +
            " must be parented to " + parent_name + " (found " + actual + ")"
        )

# Reject empty animation actions that would otherwise export as named but unusable clips.
for act in actions:
    curves = list(act.fcurves)
    keyed_curves = [curve for curve in curves if len(curve.keyframe_points) > 0]
    if not keyed_curves:
        raise RuntimeError("Animation clip has no keyed channels: " + act.name)
    if not any("pose.bones[" in curve.data_path for curve in keyed_curves):
        raise RuntimeError("Animation clip has no bone pose keys: " + act.name)


def validate_weight_paint_data(mesh_objects):
    """Blender-side weight-paint data audit for deformation-critical regions."""
    required_region_bones = {
        "shoulder": {"LeftShoulder", "RightShoulder", "LeftArm", "RightArm", "Spine1"},
        "elbow": {"LeftArm", "RightArm", "LeftForeArm", "RightForeArm"},
        "hip": {"Hips", "LeftUpLeg", "RightUpLeg"},
        "knee": {"LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"},
        "fingers": {
            "LeftThumb1", "LeftIndex1", "LeftMiddle1", "LeftRing1", "LeftPinky1",
            "RightThumb1", "RightIndex1", "RightMiddle1", "RightRing1", "RightPinky1"
        },
    }
    body = next((obj for obj in mesh_objects if obj.name == "HP_Welded_Deformable_Body"), None)
    if body is None:
        raise RuntimeError("Welded body mesh is missing")
    available = {group.name for group in body.vertex_groups}
    for region, expected in required_region_bones.items():
        if not expected.issubset(available):
            raise RuntimeError("Weight-paint groups missing for " + region + ": " +
                               ", ".join(sorted(expected - available)))

    # Audit normalized weights and ensure the welded mesh has connected topology.
    if not body.data.vertices or not body.data.polygons:
        raise RuntimeError("Welded body mesh is empty")
    for vertex in body.data.vertices:
        if not vertex.groups:
            raise RuntimeError("Unweighted welded-body vertex: " + str(vertex.index))
        total = sum(item.weight for item in vertex.groups)
        if abs(total - 1.0) > 0.001:
            raise RuntimeError("Non-normalized weight-paint data at body vertex " + str(vertex.index))
    # Count connected components using mesh edge adjacency.
    adjacency = [[] for _ in body.data.vertices]
    for edge in body.data.edges:
        a, b = edge.vertices
        adjacency[a].append(b)
        adjacency[b].append(a)
    visited = set()
    components = 0
    for start in range(len(adjacency)):
        if start in visited:
            continue
        components += 1
        stack = [start]
        visited.add(start)
        while stack:
            current = stack.pop()
            for neighbour in adjacency[current]:
                if neighbour not in visited:
                    visited.add(neighbour)
                    stack.append(neighbour)
    if components != 1:
        raise RuntimeError("Welded body must be one connected component; found " + str(components))
    print("Weight-paint audit: welded body, normalized weights, connected components:", components)

def validate_pose_deformation(mesh_objects):
    body = next((obj for obj in mesh_objects if obj.name == "HP_Welded_Deformable_Body"), None)
    if body is None:
        raise RuntimeError("Missing welded body for pose QA")
    bpy.context.view_layer.update()
    ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    base = ev.to_mesh()
    neutral = [body.matrix_world @ v.co.copy() for v in base.vertices]
    ev.to_mesh_clear()
    tests = {"shoulder": ("LeftShoulder", (0,0,-0.55)), "elbow": ("LeftForeArm", (0,0,-0.75)), "hip": ("LeftUpLeg", (0.55,0,0)), "knee": ("LeftLeg", (-0.65,0,0))}
    for region, data in tests.items():
        bone, rotation = data
        pb = arm.pose.bones.get(bone)
        if pb is None: raise RuntimeError("Missing pose QA bone: "+bone)
        pb.rotation_mode="XYZ"; pb.rotation_euler=rotation
        bpy.context.view_layer.update()
        ev=body.evaluated_get(bpy.context.evaluated_depsgraph_get()); mesh=ev.to_mesh()
        moved=sum(1 for i,v in enumerate(mesh.vertices) if (body.matrix_world @ v.co-neutral[i]).length>1e-5)
        ev.to_mesh_clear()
        if moved<5: raise RuntimeError("No meaningful "+region+" deformation detected")
        print("Pose QA",region,"moved vertices",moved)
        pb.rotation_euler=(0,0,0); bpy.context.view_layer.update()
    for pb in arm.pose.bones: pb.rotation_mode="XYZ"; pb.rotation_euler=(0,0,0)
    bpy.context.view_layer.update()


def validate_facial_morph_targets(mesh_objects):
    """Ensure blink and mouth shape keys produce evaluated vertex movement."""
    required = {
        "HP_Realistic_Face_Topology": ("HP_Face_Jaw_Open", "HP_Face_Blink_L", "HP_Face_Blink_R"),
        "HP_Facial_Quad_Loop_Patches": ("HP_Face_Blink_L", "HP_Face_Blink_R", "HP_Face_Mouth_Open"),
    }
    for object_name, key_names in required.items():
        obj = next((item for item in mesh_objects if item.name == object_name), None)
        if obj is None or obj.data.shape_keys is None:
            raise RuntimeError("Facial morph mesh or shape keys missing: " + object_name)
        keys = obj.data.shape_keys.key_blocks
        for key_name in key_names:
            key = keys.get(key_name)
            if key is None:
                raise RuntimeError("Missing facial morph target: " + key_name)
            neutral = [point.co.copy() for point in obj.data.vertices]
            key.value = 1.0
            bpy.context.view_layer.update()
            evaluated = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
            evaluated_mesh = evaluated.to_mesh()
            moved = sum(
                1 for index, vertex in enumerate(evaluated_mesh.vertices)
                if (vertex.co - neutral[index]).length > 1e-6
            )
            evaluated.to_mesh_clear()
            key.value = 0.0
            bpy.context.view_layer.update()
            if moved < 1:
                raise RuntimeError("Facial morph target does not deform mesh: " + key_name)
            print("Facial morph QA", object_name, key_name, "moved vertices", moved)

# Verify all source components are validly attached before any GLB export.
validate_mesh_bindings(parts)
validate_weight_paint_data(parts)
validate_pose_deformation(parts)
validate_facial_morph_targets(parts)
print("Validated skinned mesh components:", len(parts))

# Export base model and all named clips. Blender GLB exporter writes skinning and actions.
scene.frame_start=1; scene.frame_end=32
arm.animation_data_create()
for act in actions:
    track=arm.animation_data.nla_tracks.new()
    track.name=act.name
    track.strips.new(act.name, 1, act)
arm.animation_data.action=None

def export_selected(path, selected):
    bpy.ops.object.select_all(action='DESELECT')
    for o in selected: o.select_set(True)
    bpy.context.view_layer.objects.active=arm
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB',
        use_selection=True, export_apply=False, export_animations=True,
        export_skins=True, export_morph=True, export_yup=True,
        export_materials='EXPORT', export_image_format='AUTO',
        export_nla_strips=True, export_force_sampling=True)

def apply_non_armature_modifiers(obj):
    for mod in list(obj.modifiers):
        if mod.type == 'ARMATURE':
            continue
        bpy.ops.object.select_all(action='DESELECT')
        obj.select_set(True)
        bpy.context.view_layer.objects.active=obj
        bpy.ops.object.modifier_apply(modifier=mod.name)

def join_by_material(source_parts, name_prefix):
    groups={}
    for obj in source_parts:
        apply_non_armature_modifiers(obj)
        material_name=obj.data.materials[0].name if obj.data.materials else "Unassigned"
        groups.setdefault(material_name,[]).append(obj)
    joined=[]
    for material_name,objects in groups.items():
        bpy.ops.object.select_all(action='DESELECT')
        for obj in objects: obj.select_set(True)
        active=objects[0]
        bpy.context.view_layer.objects.active=active
        if len(objects)>1:
            bpy.ops.object.join()
        active.name=name_prefix+material_name
        joined.append(active)
    return joined

# Export a camera-relative arms-only viewmodel before batching the full character.
fp_prefixes=[
    "Jacket_Sleeve_L","Forearm_Sleeve_L","Glove_Palm_L","Glove_Index_L","Glove_Middle_L","Glove_Ring_L","Glove_Pinky_L","Glove_Thumb_L","Wrist_Device_L","Sleeve_Patch_L",
    "Jacket_Sleeve_R","Forearm_Sleeve_R","Glove_Palm_R","Glove_Index_R","Glove_Middle_R","Glove_Ring_R","Glove_Pinky_R","Glove_Thumb_R","Wrist_Device_R","Sleeve_Patch_R"
]
fp_sources=[obj for obj in parts if any(obj.name.startswith(prefix) for prefix in fp_prefixes)]
fp_duplicates=[]
for src in fp_sources:
    dup=src.copy()
    dup.data=src.data.copy()
    bpy.context.collection.objects.link(dup)
    dup.parent=arm
    fp_duplicates.append(dup)
fp_joined=join_by_material(fp_duplicates,"HP_FP_")
export_selected(OUT/"HP_Protagonist_FP_Arms.glb",[arm]+fp_joined)
for obj in fp_joined: bpy.data.objects.remove(obj,do_unlink=True)

source_part_count=len(parts)
parts=join_by_material(parts,"HP_")
print("Batched runtime meshes:",len(parts),"from source components:",source_part_count)
export_selected(OUT/"HP_Protagonist_LOD0.glb",[arm]+parts)

for label,ratio in [("LOD1",.58),("LOD2",.28)]:
    reduced=[]
    for src in parts:
        dup=src.copy()
        dup.data=src.data.copy()
        dup.name=src.name+"_"+label
        bpy.context.collection.objects.link(dup)
        dup.parent=arm
        dec=dup.modifiers.new("HP_"+label+"_Decimate","DECIMATE")
        dec.ratio=ratio
        bpy.context.view_layer.objects.active=dup
        bpy.ops.object.select_all(action='DESELECT')
        dup.select_set(True)
        bpy.ops.object.modifier_apply(modifier=dec.name)
        reduced.append(dup)
    export_selected(OUT/("HP_Protagonist_"+label+".glb"),[arm]+reduced)
    tri_count=sum(sum(max(0,len(poly.vertices)-2) for poly in obj.data.polygons) for obj in reduced)
    print(label,"triangles:",tri_count)
    for dup in reduced: bpy.data.objects.remove(dup,do_unlink=True)

lod0_triangles=sum(sum(max(0,len(poly.vertices)-2) for poly in obj.data.polygons) for obj in parts)
print("Generated LOD0/LOD1/LOD2 and first-person arms GLB exports in",OUT)
print("LOD0 triangles:",lod0_triangles)
print("Runtime mesh batches:",len(parts),"Source components:",source_part_count,"Actions:",len(actions),"Bones:",len(arm_data.bones))
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/"HP_Protagonist_Source.blend"))
