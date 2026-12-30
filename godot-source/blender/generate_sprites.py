# 《咸鱼飞升》近景真3D精灵渲染脚本 — Blender 4.x/5.x
# 用法: blender -b --python blender/generate_sprites.py
# 输出到 ../assets/*.png（透明底，正交侧视，头/炮口朝右）
# 近景资产（鱼/大炮/礁石/海草/云/月亮/卫星）走真3D渲染；
# 远景贴图（海底剪影/云海/星空/海床）见 ../art/generate_far_textures.py
import bpy, math, os
from mathutils import Vector

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
os.makedirs(OUT, exist_ok=True)

bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
for coll in list(bpy.data.collections):
    if coll.name != "Collection":
        bpy.data.collections.remove(coll)

# ---------- 材质 ----------
def mat(name, color, metal=0.0, rough=0.45, emit=0.0, alpha=1.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    bs = m.node_tree.nodes["Principled BSDF"]
    bs.inputs["Base Color"].default_value = (*color, 1)
    bs.inputs["Metallic"].default_value = metal
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Alpha"].default_value = alpha
    if emit:
        bs.inputs["Emission Color"].default_value = (*color, 1)
        bs.inputs["Emission Strength"].default_value = emit
    if alpha < 1.0:
        try: m.surface_render_method = 'DITHERED'
        except Exception: pass
    return m

def koi_mat():
    """锦鲤：噪声斑纹（橙红/金/奶白）+ Voronoi 鳞片凹凸，清漆光泽。"""
    m = bpy.data.materials.new("锦鲤斑纹"); m.use_nodes = True
    nt = m.node_tree; bs = nt.nodes["Principled BSDF"]
    bs.inputs["Roughness"].default_value = 0.32
    try: bs.inputs["Coat Weight"].default_value = 0.7
    except Exception: pass
    tc = nt.nodes.new("ShaderNodeTexCoord")
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 2.6; noise.inputs["Detail"].default_value = 5.0
    noise.inputs["Roughness"].default_value = 0.65
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.32; ramp.color_ramp.elements[0].color = (0.72, 0.10, 0.02, 1)
    ramp.color_ramp.elements[1].position = 0.58; ramp.color_ramp.elements[1].color = (0.98, 0.45, 0.05, 1)
    e = ramp.color_ramp.elements.new(0.82); e.color = (1.0, 0.78, 0.30, 1)
    vor = nt.nodes.new("ShaderNodeTexVoronoi"); vor.feature = 'DISTANCE_TO_EDGE'
    vor.inputs["Scale"].default_value = 16.0
    bump = nt.nodes.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.25; bump.inputs["Distance"].default_value = 0.02
    nt.links.new(tc.outputs["Object"], noise.inputs["Vector"])
    nt.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bs.inputs["Base Color"])
    nt.links.new(tc.outputs["Object"], vor.inputs["Vector"])
    nt.links.new(vor.outputs["Distance"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bs.inputs["Normal"])
    return m

def noisy_mat(name, c1, c2, scale=6.0, rough=0.8, metal=0.0, bump_s=0.4):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; bs = nt.nodes["Principled BSDF"]
    bs.inputs["Roughness"].default_value = rough; bs.inputs["Metallic"].default_value = metal
    tc = nt.nodes.new("ShaderNodeTexCoord")
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = scale; noise.inputs["Detail"].default_value = 6.0
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (*c1, 1); ramp.color_ramp.elements[1].color = (*c2, 1)
    bump = nt.nodes.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = bump_s; bump.inputs["Distance"].default_value = 0.05
    nt.links.new(tc.outputs["Object"], noise.inputs["Vector"])
    nt.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bs.inputs["Base Color"])
    nt.links.new(noise.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bs.inputs["Normal"])
    return m

STEEL  = noisy_mat("旧钢", (0.10,0.14,0.18), (0.28,0.36,0.42), 5.0, 0.42, 0.85, 0.25)
STEEL_D= noisy_mat("深钢", (0.05,0.07,0.10), (0.16,0.20,0.26), 6.0, 0.5, 0.8, 0.25)
BRASS  = mat("黄铜", (0.85,0.48,0.10), 0.9, 0.28)
GOLD   = mat("金环", (1.0,0.68,0.16), 0.9, 0.22)
DARK   = mat("近黑", (0.01,0.015,0.02), 0.2, 0.35)
CYAN_E = mat("海光青", (0.05,0.75,0.95), 0.1, 0.2, emit=2.2)
WARN   = mat("警示黄", (0.98,0.72,0.05), 0.3, 0.5)
KOI    = koi_mat()
BELLY  = mat("鱼腹奶白", (1.0,0.86,0.60), 0.0, 0.4)
FIN    = mat("鱼鳍半透", (0.98,0.42,0.08), 0.0, 0.35, alpha=0.82)
FIN_G  = mat("金鳍半透", (1.0,0.72,0.20), 0.0, 0.35, alpha=0.85)
ROCK   = noisy_mat("礁石", (0.08,0.13,0.15), (0.30,0.38,0.36), 4.0, 0.95, 0.0, 0.7)
CORAL  = mat("珊瑚粉", (0.95,0.35,0.42), 0.0, 0.55)
CORAL2 = mat("珊瑚橙", (0.98,0.52,0.16), 0.0, 0.55)
KELP   = mat("海草绿", (0.05,0.42,0.28), 0.0, 0.5)
KELP_L = mat("海草亮", (0.12,0.62,0.36), 0.0, 0.45)
CLOUD  = noisy_mat("云", (0.82,0.88,0.95), (1.0,1.0,1.0), 3.0, 1.0, 0.0, 0.15)
MOON   = noisy_mat("月面", (0.45,0.50,0.60), (0.85,0.88,0.94), 5.0, 0.95, 0.0, 0.6)
PANEL  = mat("太阳板", (0.08,0.22,0.55), 0.6, 0.3)
FOIL   = noisy_mat("金箔", (0.72,0.42,0.05), (1.0,0.75,0.25), 9.0, 0.35, 0.9, 0.5)

# ---------- 集合管理 ----------
COLLS = {}
def coll(name):
    c = bpy.data.collections.new(name); bpy.context.scene.collection.children.link(c)
    COLLS[name] = c; return c
CUR = [None]
def use(name): CUR[0] = COLLS[name]
def link(o):
    for c in list(o.users_collection): c.objects.unlink(o)
    CUR[0].objects.link(o); return o

# ---------- 基础造型 ----------
def sphere(name, loc, scale, material, seg=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=max(12, seg//2), location=loc)
    o = bpy.context.object; o.name = name; o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    return link(o)

def box(name, loc, dims, material, bevel=0.04, rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object; o.name = name; o.dimensions = dims; o.rotation_euler = rot
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material)
    if bevel:
        b = o.modifiers.new("倒角", "BEVEL"); b.width = bevel; b.segments = 3
        o.modifiers.new("加权法线", "WEIGHTED_NORMAL")
    return link(o)

def rod(name, a, b, r1, r2, material, verts=32):
    a, b = Vector(a), Vector(b); d = b - a
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r1, radius2=r2, depth=d.length, location=(a+b)/2)
    o = bpy.context.object; o.name = name; o.rotation_mode = 'QUATERNION'
    o.rotation_quaternion = d.to_track_quat('Z', 'Y')
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    return link(o)

def torus(name, loc, major, minor, material, rot=(0,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor,
        major_segments=48, minor_segments=16, location=loc, rotation=rot)
    o = bpy.context.object; o.name = name; o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    return link(o)

def fin_mesh(name, pts, material, thick=0.035):
    """pts: [(x,z),...] 平面扇形鳍，实体化增厚。"""
    verts = [(x, 0, z) for x, z in pts]
    mesh = bpy.data.meshes.new(name); mesh.from_pydata(verts, [], [tuple(range(len(pts)))])
    mesh.materials.append(material)
    o = bpy.data.objects.new(name, mesh); CUR[0].objects.link(o)
    s = o.modifiers.new("厚度", "SOLIDIFY"); s.thickness = thick
    sub = o.modifiers.new("细分", "SUBSURF"); sub.levels = 1; sub.render_levels = 1
    for p in mesh.polygons: p.use_smooth = True
    return o

def curve_tube(name, pts, radius, material):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'
    cu.bevel_depth = radius; cu.bevel_resolution = 4
    sp = cu.splines.new('BEZIER'); sp.bezier_points.add(len(pts)-1)
    for bp, p in zip(sp.bezier_points, pts):
        bp.co = p; bp.handle_left_type = bp.handle_right_type = 'AUTO'
    o = bpy.data.objects.new(name, cu); CUR[0].objects.link(o)
    cu.materials.append(material); return o

# ================= 鱼 =================
coll("fish"); use("fish")
body = sphere("锦鲤主体", (0,0,0), (1.55,0.52,0.66), KOI, 64)
# 收尾 + 圆头：按 x 位置缩放截面
for v in body.data.vertices:
    t = v.co.x / 1.55  # -1..1
    if t < 0:  # 尾部收窄
        f = 1.0 - 0.55 * (-t) ** 1.6
    else:      # 头部略收
        f = 1.0 - 0.18 * t ** 2
    v.co.y *= f; v.co.z *= f
    v.co.z += 0.06 * math.sin(t * 1.2)  # 微微弓背
sphere("鱼腹", (0.28,-0.06,-0.34), (1.02,0.44,0.34), BELLY)
rod("尾柄", (-1.25,0,0.02), (-1.72,0,0.05), 0.30, 0.16, KOI)
fin_mesh("大尾鳍", [(-1.60,0.05),(-2.30,0.78),(-2.48,0.72),(-2.18,0.10),(-2.30,-0.05),
                    (-2.18,-0.20),(-2.48,-0.66),(-2.28,-0.72),(-1.60,-0.02)], FIN, 0.04)
fin_mesh("背鳍", [(-0.85,0.48),(-0.30,0.95),(0.35,0.88),(0.62,0.55),(0.1,0.62),(-0.5,0.58)], FIN_G)
fin_mesh("臀鳍", [(-0.95,-0.42),(-0.55,-0.82),(-0.05,-0.72),(0.15,-0.48),(-0.45,-0.52)], FIN_G)
pect = fin_mesh("胸鳍", [(0.55,-0.18),(0.05,-0.72),(-0.28,-0.78),(0.18,-0.28),(0.45,-0.42)], FIN)
pect.location.y = -0.42; pect.rotation_euler = (math.radians(18), 0, 0)
# 眼睛（朝相机一侧 y-）
sphere("眼白", (1.02,-0.40,0.20), (0.16,0.10,0.16), BELLY, 32)
sphere("瞳孔", (1.06,-0.48,0.20), (0.10,0.06,0.10), DARK, 32)
sphere("眼睛高光", (1.10,-0.53,0.26), (0.035,0.02,0.035), mat("高光",(1,1,1),0,0.1,emit=1.5), 16)
torus("眼圈", (1.02,-0.44,0.20), 0.165, 0.028, GOLD, rot=(math.radians(90),0,0))
# 鳃盖弧线 / 嘴 / 须
curve_tube("鳃盖", [(0.72,-0.47,0.42),(0.58,-0.52,0.0),(0.72,-0.47,-0.42)], 0.022, mat("鳃线",(0.55,0.16,0.03),0,0.5))
torus("嘴", (1.48,-0.05,-0.05), 0.13, 0.045, mat("唇",(0.75,0.22,0.08),0,0.4), rot=(0,math.radians(90),0))
curve_tube("鱼须上", [(1.42,-0.30,-0.12),(1.72,-0.42,-0.30),(1.88,-0.44,-0.55)], 0.02, BELLY)
curve_tube("鱼须下", [(1.40,-0.28,-0.20),(1.64,-0.40,-0.48),(1.72,-0.42,-0.72)], 0.016, BELLY)
sphere("鼻孔", (1.34,-0.36,0.14), (0.035,0.02,0.035), DARK, 16)

# ================= 大炮底座（转轴在原点） =================
coll("cannon_base"); use("cannon_base")
box("发射平台", (0,0,-1.55), (4.6,1.9,0.42), STEEL_D, 0.08)
box("平台面甲", (0,0,-1.28), (4.2,1.7,0.16), STEEL, 0.05)
for i in range(7):  # 警示条纹
    box("警示条", (-1.95+i*0.65, -0.97, -1.55), (0.34,0.06,0.40), WARN if i%2==0 else DARK, 0.01)
for x in (-2.0,-1.0,0.0,1.0,2.0):
    rod("平台铆钉", (x,-0.92,-1.24), (x,-1.0,-1.24), 0.07, 0.07, BRASS, 16)
box("炮座左颊", (-0.15,-0.62,-0.62), (1.5,0.28,1.35), STEEL, 0.07)
box("炮座右颊", (-0.15, 0.62,-0.62), (1.5,0.28,1.35), STEEL_D, 0.07)
box("炮座横梁", (-0.55,0,-1.05), (1.1,1.5,0.5), STEEL_D, 0.06)
# 大齿轮（侧面，掘地求生式拼贴机械感）
torus("大齿轮圈", (-0.15,-0.85,0), 0.78, 0.13, BRASS, rot=(math.radians(90),0,0))
for i in range(12):
    a = i * math.pi / 6
    box("齿轮齿", (-0.15+math.cos(a)*0.92, -0.85, math.sin(a)*0.92), (0.20,0.16,0.20), BRASS, 0.02,
        rot=(0,-a,0))
for i in range(5):
    a = i * math.pi*2/5 + 0.4
    rod("齿轮辐条", (-0.15,-0.85,0), (-0.15+math.cos(a)*0.72,-0.85,math.sin(a)*0.72), 0.07, 0.07, STEEL, 16)
sphere("转轴盖", (-0.15,-0.88,0), (0.30,0.16,0.30), GOLD, 32)
sphere("转轴心", (-0.15,-1.0,0), (0.13,0.08,0.13), DARK, 24)
rod("液压杆外", (-1.25,-0.55,-1.15), (-0.55,-0.55,-0.35), 0.13, 0.13, STEEL_D)
rod("液压杆芯", (-0.55,-0.55,-0.35), (-0.05,-0.55,0.18), 0.075, 0.075, CYAN_E)
box("配重块", (-1.65,0,-0.85), (0.8,1.3,0.95), STEEL_D, 0.06)
torus("配重环", (-1.65,-0.7,-0.85), 0.30, 0.06, BRASS, rot=(math.radians(90),0,0))
rod("侧管", (0.6,-0.8,-1.2), (1.5,-0.8,-1.2), 0.09, 0.09, BRASS)
sphere("压力表", (1.05,-0.88,-0.92), (0.20,0.08,0.20), BELLY, 32)
torus("压力表圈", (1.05,-0.92,-0.92), 0.20, 0.04, BRASS, rot=(math.radians(90),0,0))
rod("表针", (1.05,-0.97,-0.92), (1.18,-0.97,-0.80), 0.02, 0.008, CORAL, 8)

# ================= 炮管（转轴原点，沿 +X） =================
coll("cannon_barrel"); use("cannon_barrel")
rod("炮管主体", (-0.75,0,0), (2.55,0,0), 0.46, 0.34, STEEL, 48)
sphere("炮闩", (-0.85,0,0), (0.52,0.50,0.50), STEEL_D, 40)
rod("炮闩柄", (-1.25,0,0.25), (-1.55,0,0.55), 0.07, 0.05, BRASS)
sphere("炮闩柄球", (-1.58,0,0.58), (0.11,0.11,0.11), CORAL2, 24)
for x, r in [( -0.25,0.55),(0.85,0.50),(1.85,0.45)]:
    torus("加强环", (x,0,0), r, 0.10, BRASS, rot=(0,math.radians(90),0))
    for i in range(8):
        a = i*math.pi/4
        sphere("环铆钉", (x, math.cos(a)*(r+0.06), math.sin(a)*(r+0.06)), (0.045,0.045,0.045), GOLD, 12)
rod("炮口制退器", (2.45,0,0), (3.05,0,0), 0.50, 0.54, STEEL_D, 48)
for x in (2.62, 2.85):
    torus("制退器槽", (x,0,0), 0.53, 0.055, DARK, rot=(0,math.radians(90),0))
rod("炮口内膛", (3.02,0,0), (3.10,0,0), 0.34, 0.34, DARK, 40)
torus("炮口金边", (3.08,0,0), 0.44, 0.07, GOLD, rot=(0,math.radians(90),0))
rod("瞄具柱", (1.55,0,0.42), (1.55,0,0.72), 0.05, 0.05, BRASS)
torus("瞄具环", (1.55,0,0.85), 0.14, 0.035, GOLD, rot=(0,math.radians(90),0))
rod("发光导管", (-0.4,-0.42,-0.18), (2.2,-0.36,-0.14), 0.045, 0.045, CYAN_E, 16)
for x in (0.2, 1.1, 2.0):
    sphere("导管节点", (x,-0.40,-0.16), (0.08,0.08,0.08), CYAN_E, 16)

# ================= 礁石珊瑚簇 =================
coll("reef"); use("reef")
import random; random.seed(7)
for i, (x,z,s) in enumerate([(-1.3,0.25,0.85),(-0.4,0.45,1.1),(0.6,0.35,0.95),(1.4,0.2,0.7),(0.1,0.75,0.8)]):
    r = sphere("礁石", (x, random.uniform(-0.2,0.3), z), (s, s*0.7, s*0.62), ROCK, 32)
    for v in r.data.vertices:
        n = 1 + 0.16*math.sin(v.co.x*7+i) * math.cos(v.co.z*6)
        v.co.x *= n; v.co.z *= n
def coral_branch(base, direction, length, radius, material, depth=0):
    end = Vector(base) + Vector(direction).normalized()*length
    rod("珊瑚枝", tuple(base), tuple(end), radius, radius*0.62, material, 12)
    sphere("珊瑚尖", tuple(end), (radius*0.8,)*3, material, 16)
    if depth < 2:
        for s in (-1, 1):
            d = Vector(direction); d.x += s*0.55; d.z += 0.25
            coral_branch(tuple(end), tuple(d), length*0.68, radius*0.68, material, depth+1)
coral_branch((-0.9,0.1,0.55), (-0.25,0,1), 0.85, 0.11, CORAL)
coral_branch((0.95,-0.1,0.5), (0.3,0,1), 0.75, 0.10, CORAL2)
for i in range(9):  # 海葵
    x = -0.15 + (i%3-1)*0.22; z = 1.05 + (i//3)*0.1
    rod("海葵触手", (x,0.25,0.95), (x+(i%3-1)*0.14, 0.25, z+0.28), 0.045, 0.02, CORAL, 8)
for i in range(5):  # 海星
    a = i*math.pi*2/5
    rod("海星臂", (1.55,-0.45,0.32), (1.55+math.cos(a)*0.34,-0.45,0.32+math.sin(a)*0.34), 0.09, 0.03, CORAL2, 10)
sphere("海星心", (1.55,-0.45,0.32), (0.13,0.07,0.13), CORAL2, 20)

# ================= 海草簇 =================
coll("kelp"); use("kelp")
for k, x0 in enumerate((-0.8,-0.35,0.1,0.55,0.95)):
    h = 2.2 + 0.5*math.sin(k*2.1)
    pts = [(x0 + 0.28*math.sin(t*2.4+k), 0, t*h) for t in (0,0.33,0.66,1.0)]
    curve_tube("海草茎", pts, 0.055, KELP)
    for j in range(5):
        t = 0.2 + j*0.18
        leaf = sphere("海草叶", (x0+0.28*math.sin(t*2.4+k)+(0.3 if j%2 else -0.3), 0, t*h),
                      (0.34,0.05,0.13), KELP_L if j%2 else KELP, 20)
        leaf.rotation_euler = (0, math.radians(35 if j%2 else -35), 0)

# ================= 云 =================
coll("cloud"); use("cloud")
for x,z,s in [(-1.5,0,0.85),(-0.7,0.32,1.15),(0.25,0.45,1.35),(1.15,0.28,1.05),(1.85,-0.05,0.75),(0.2,-0.25,1.2)]:
    sphere("云团", (x,0,z), (s,s*0.62,s*0.55), CLOUD, 40)

# ================= 月亮 / 卫星 =================
coll("moon"); use("moon")
sphere("月球", (0,0,0), (1.5,1.5,1.5), MOON, 64)
for x,z,r in [(-0.55,0.45,0.34),(0.42,-0.30,0.26),(0.15,0.75,0.20),(-0.25,-0.72,0.24),(0.78,0.38,0.17)]:
    y = -math.sqrt(max(0.05, 1.5**2 - x*x - z*z)) + 0.03
    sphere("陨石坑", (x,y,z), (r,r*0.35,r), noisy_mat("坑",(0.36,0.40,0.50),(0.55,0.58,0.66),8,1,0,0.3), 28)

coll("satellite"); use("satellite")
box("卫星舱", (0,0,0), (0.95,0.8,0.95), FOIL, 0.06)
box("左太阳板", (-1.55,0,0), (1.9,0.06,0.85), PANEL, 0.02)
box("右太阳板", (1.55,0,0), (1.9,0.06,0.85), PANEL, 0.02)
for sx in (-1,1):
    for i in range(4):
        box("太阳板格", (sx*(0.85+i*0.47),-0.05,0), (0.40,0.03,0.78), mat("板格",(0.14,0.34,0.75),0.5,0.25), 0.005)
    rod("板支架", (sx*0.45,0,0), (sx*0.65,0,0), 0.06, 0.06, STEEL)
rod("天线杆", (0,0,0.45), (0.25,0,1.15), 0.035, 0.02, STEEL)
sphere("天线球", (0.27,0,1.2), (0.09,0.09,0.09), CYAN_E, 16)
rod("碟形天线", (0.1,-0.35,-0.55), (0.35,-0.75,-0.95), 0.42, 0.06, BELLY, 32)
sphere("舱窗", (0.2,-0.42,0.15), (0.16,0.05,0.16), CYAN_E, 24)

# ---------- 灯光 / 相机 / 渲染 ----------
scene = bpy.context.scene
world = bpy.data.worlds.new("W"); world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.05,0.12,0.20,1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.55
scene.world = world

def light(name, typ, loc, energy, color=(1,1,1), size=6):
    bpy.ops.object.light_add(type=typ, location=loc)
    o = bpy.context.object; o.name = name; o.data.energy = energy; o.data.color = color
    if typ == 'AREA':
        o.data.shape = 'DISK'; o.data.size = size
        o.rotation_euler = (Vector((0,0,0))-Vector(loc)).to_track_quat('-Z','Y').to_euler()
    return o
light("主光", 'AREA', (3,-9,7), 1400, (1.0,0.96,0.88), 9)
light("青色轮廓光", 'POINT', (-6,-3,3), 220, (0.15,0.65,1.0))
light("暖补光", 'POINT', (6,-5,-3), 120, (1.0,0.62,0.30))

bpy.ops.object.camera_add(location=(0,-14,0))
cam = bpy.context.object; cam.rotation_euler = (math.radians(90),0,0)
cam.data.type = 'ORTHO'; scene.camera = cam

try:
    scene.render.engine = 'BLENDER_EEVEE_NEXT'
except Exception:
    scene.render.engine = 'CYCLES'; scene.cycles.samples = 32
scene.render.film_transparent = True
scene.view_settings.view_transform = 'Standard'
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'

# name: (集合, 相机中心x, 相机中心z, ortho_scale=画面宽, 分辨率x, 分辨率y)
SHOTS = {
    "fish":          ("fish",          -0.25, 0.0,  4.9, 768, 480),
    "cannon_base":   ("cannon_base",    0.0, -0.55, 5.4, 768, 512),
    "cannon_barrel": ("cannon_barrel",  0.85, 0.05, 5.0, 768, 384),
    "reef":          ("reef",           0.1,  0.75, 4.4, 640, 448),
    "kelp":          ("kelp",           0.05, 1.35, 3.2, 448, 640),
    "cloud":         ("cloud",          0.15, 0.05, 5.6, 640, 320),
    "moon":          ("moon",           0.0,  0.0,  3.4, 448, 448),
    "satellite":     ("satellite",      0.0,  0.05, 5.6, 640, 320),
}
for name, (cname, cx, cz, ortho, rx, ry) in SHOTS.items():
    for n, c in COLLS.items():
        c.hide_render = (n != cname)
    cam.location = (cx, -14, cz); cam.data.ortho_scale = ortho
    scene.render.resolution_x = rx; scene.render.resolution_y = ry
    scene.render.resolution_percentage = 100
    scene.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("RENDERED", name)
print("ALL_SPRITES_DONE", OUT)
