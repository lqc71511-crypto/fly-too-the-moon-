# Blender 3.6+ / 4.x. Run from Scripting workspace.
import bpy, math
from mathutils import Vector
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
def mat(n,c,metal=0,rough=.4,em=0):
 m=bpy.data.materials.new(n); m.diffuse_color=(*c,1); m.use_nodes=True
 bs=m.node_tree.nodes.get("Principled BSDF")
 bs.inputs["Base Color"].default_value=(*c,1); bs.inputs["Metallic"].default_value=metal; bs.inputs["Roughness"].default_value=rough
 if em: bs.inputs["Emission Color"].default_value=(*c,1); bs.inputs["Emission Strength"].default_value=em
 return m
steel=mat("炮身旧钢",(.18,.25,.31),.8,.3); gold=mat("警示黄铜",(.95,.48,.08),.6,.28)
fish=mat("锦鲤橙红",(.9,.18,.045),.1,.3); belly=mat("鱼腹奶白",(.95,.72,.4)); dark=mat("眼睛",(.008,.012,.018)); cyan=mat("海光青",(.03,.62,.85),.2,.2,1)
sand=mat("海床",(.12,.23,.25),0,.9)
def uv(n,loc,scale,ma):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=40,ring_count=24,location=loc); o=bpy.context.object;o.name=n;o.scale=scale;o.data.materials.append(ma)
 for p in o.data.polygons:p.use_smooth=True
 return o
def cube(n,loc,scale,ma):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.name=n;o.dimensions=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(ma)
 bevel=o.modifiers.new("倒角","BEVEL");bevel.width=.08;bevel.segments=3;o.modifiers.new("加权法线","WEIGHTED_NORMAL");return o
def rod(n,a,b,r1,r2,ma):
 d=Vector(b)-Vector(a);bpy.ops.mesh.primitive_cone_add(vertices=32,radius1=r1,radius2=r2,depth=d.length,location=(Vector(a)+Vector(b))/2)
 o=bpy.context.object;o.name=n;o.rotation_mode='QUATERNION';o.rotation_quaternion=d.to_track_quat('Z','Y');o.data.materials.append(ma)
 for p in o.data.polygons:p.use_smooth=True
 return o
# Fish
uv("锦鲤主体",(0,0,1.2),(1.55,.62,.72),fish);uv("鱼腹",(.18,-.02,.82),(1.08,.55,.29),belly)
rod("尾柄",(-1.25,0,1.2),(-1.72,0,1.2),.28,.18,fish)
mesh=bpy.data.meshes.new("扇形尾鳍");mesh.from_pydata([(-1.62,0,1.2),(-2.45,0,1.85),(-2.22,0,1.2),(-2.45,0,.55)],[],[(0,1,2,3)]);mesh.materials.append(gold)
o=bpy.data.objects.new("大尾鳍",mesh);bpy.context.collection.objects.link(o)
uv("鱼眼",(1.05,-.53,1.48),(.14,.09,.14),dark);uv("眼睛高光",(1.09,-.61,1.53),(.045,.025,.045),belly)
rod("背鳍",(-.35,0,1.75),(.25,0,2.28),.35,.02,gold);rod("腹鳍",(-.2,0,.72),(.35,0,.25),.24,.015,gold)
# Cannon platform
cube("发射平台",(0,0,-.25),(8,4,.5),steel);cube("炮座底盘",(-.5,0,.55),(3.2,2.2,.45),steel)
rod("主炮管",(-1.5,0,1.1),(2.2,0,2.55),.72,.48,steel)
rod("炮口加固环",(1.78,0,2.42),(2.25,0,2.58),.83,.72,gold)
rod("炮口内衬",(2.2,0,2.58),(2.34,0,2.63),.62,.62,dark)
uv("俯仰转轴",(-.45,0,1),(.55,.55,.55),gold)
rod("液压杆",(-.8,-.65,.5),(.1,-.65,1.45),.12,.09,cyan)
# Seabed and props
cube("海床",(0,0,-.75),(28,14,.6),sand)
for i in range(13): uv("海底礁石",(-12+i*2,2+math.sin(i)*1.2,-.35),(.65,.8,.45),steel)
for x in (-8,-5,5,8): rod("海草",(x,1,-.4),(x+.25,1,1.3+abs(math.sin(x))*.8),.12,.015,cyan)
for i in range(18): uv("气泡",(-10+(i%6)*3.6,-2,.5+(i//6)*1.5),(.12,.12,.12),cyan)
# Lighting, camera, world
world=bpy.data.worlds.new("深海世界");world.use_nodes=True;world.node_tree.nodes["Background"].inputs[0].default_value=(.012,.035,.075,1);world.node_tree.nodes["Background"].inputs[1].default_value=.35;bpy.context.scene.world=world
bpy.ops.object.light_add(type='AREA',location=(1,-7,9));key=bpy.context.object;key.data.energy=1800;key.data.shape='DISK';key.data.size=9;key.rotation_euler=(math.radians(22),0,math.radians(8))
bpy.ops.object.light_add(type='POINT',location=(2,-1,3));rim=bpy.context.object;rim.data.energy=260;rim.data.color=(.08,.55,1);rim.data.shadow_soft_size=2
bpy.ops.object.camera_add(location=(8,-18,8));cam=bpy.context.object;target=Vector((0,0,.7));cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=22;bpy.context.scene.camera=cam
scene=bpy.context.scene;scene.render.engine='BLENDER_EEVEE_NEXT';scene.render.resolution_x=1600;scene.render.resolution_y=900
scene.render.filepath="//上岸_鱼炮资产预览.png";bpy.ops.wm.save_as_mainfile(filepath="//fish_cannon_assets.blend")
print("完成：锦鲤、大炮、海底场景、灯光与相机")
