extends Node2D
const CN_FONT: Font = preload("res://fonts/NotoSansSC-subset.ttf")
# 美术：近景真3D精灵（Blender 渲染，blender/generate_sprites.py）
#       远景手绘贴图（art/generate_far_textures.py），掘地求生式拼贴分层
const TEX_FISH: Texture2D = preload("res://assets/fish.png")
const TEX_INITIAL_FISH: Texture2D = preload("res://assets/initial_fish.png") # 2.5D初始草鱼(设计图,Blender骨骼网格 assets/initial_fish.glb);已加深蓝灰描边(源图7px),后续鱼种可参考此画风/描边但不绑死
# 鱼骨骼建模:脊柱网格变形见 _draw_fish
const TEX_BASE: Texture2D = preload("res://assets/cannon_base.png")
const TEX_BARREL: Texture2D = preload("res://assets/cannon_barrel.png")
const TEX_REEF: Texture2D = preload("res://assets/reef.png")
const TEX_KELP: Texture2D = preload("res://assets/kelp.png")
const TEX_MOON: Texture2D = preload("res://assets/moon.png")
const TEX_SAT: Texture2D = preload("res://assets/satellite.png")
const TEX_FAR_SEA: Texture2D = preload("res://assets/far_sea.png")
const TEX_FAR_RAYS: Texture2D = preload("res://assets/far_rays.png")
const TEX_FAR_CLOUDS: Texture2D = preload("res://assets/far_clouds.png")
const TEX_FAR_STARS: Texture2D = preload("res://assets/far_stars.png")
const TEX_SAND: Texture2D = preload("res://assets/sand_tile.png")
const TEX_FUSION: Texture2D = preload("res://assets/fusion_gpt.png") # GPT道具版
const TEX_CANNON_GPT: Texture2D = preload("res://assets/cannon_gpt.png") # GPT道具版大炮
const TEX_FOG_SOFT: Texture2D = preload("res://assets/fog_soft_1024x512.png") # 夜间美术:高斯团雾气(无同心环硬边)
const TEX_SUN_GLOW: Texture2D = preload("res://assets/sun_glow_512.png")
const TEX_LIGHT_SHAFT: Texture2D = preload("res://assets/light_shaft_512x1024.png")
# ===== A清透夏日海边 + 地图整合素材(2026-12-30 Evan选A;map-swarm/art+art-next,已缩放/量化/降饱和提亮入包) =====
const TEX_BG_SEABED: Texture2D = preload("res://assets/map/bg/bg_01_seabed.jpg") # 四段定调层(低alpha交叉淡化,不整张贴死构图)
const TEX_BG_SURFACE: Texture2D = preload("res://assets/map/bg/bg_02_surface.jpg")
const TEX_BG_SKY: Texture2D = preload("res://assets/map/bg/bg_03_sky.jpg")
const TEX_BG_SPACE: Texture2D = preload("res://assets/map/bg/bg_04_space.jpg")
const TEX_L0_RIDGE: Texture2D = preload("res://assets/map/layers/L0_far_seabed_ridge.png")
const TEX_L0_HORIZON: Texture2D = preload("res://assets/map/layers/L0_far_sky_horizon.png")
const TEX_L0_STARS: Texture2D = preload("res://assets/map/layers/L0_far_space_stars_nebula.png")
const TEX_L1_FOG_SEABED: Texture2D = preload("res://assets/map/layers/L1_mid_fog_seabed.png")
const TEX_L1_FOG_SKY: Texture2D = preload("res://assets/map/layers/L1_mid_fog_sky.png")
const TEX_L1_FOG_SPACE: Texture2D = preload("res://assets/map/layers/L1_mid_fog_space.png")
const TEX_L3_FOG_SEABED: Texture2D = preload("res://assets/map/layers/L3_near_fog_seabed_edges.png")
const TEX_L3_FOG_SKY: Texture2D = preload("res://assets/map/layers/L3_near_fog_sky_edges.png")
const TEX_TRANS_WATERLINE: Texture2D = preload("res://assets/map/layers/trans_01_waterline.png")
const TEX_TRANS_FOGLINE: Texture2D = preload("res://assets/map/layers/trans_02_fogline.png")
const TEX_TRANS_ATMOSPHERE: Texture2D = preload("res://assets/map/layers/trans_03_atmosphere.png")
const TEX_LM_SHIPWRECK: Texture2D = preload("res://assets/map/landmarks/lm_shipwreck.png")
const TEX_LM_LIGHTHOUSE: Texture2D = preload("res://assets/map/landmarks/lm_lighthouse.png")
const TEX_LM_CORAL: Texture2D = preload("res://assets/map/landmarks/lm_coral.png")
const TEX_LM_REEF_ROCK: Texture2D = preload("res://assets/map/landmarks/lm_reef_rock.png")
const TEX_LM_SEAWEED: Texture2D = preload("res://assets/map/landmarks/lm_seaweed.png")
const TEX_LM_ISLAND: Texture2D = preload("res://assets/map/landmarks/lm_floating_island.png") # 浮岛晾衣绳(荒诞日常,远景不可交互)
const TEX_LM_SATELLITE: Texture2D = preload("res://assets/map/landmarks/lm_satellite.png")
const TEX_LM_MOON: Texture2D = preload("res://assets/map/landmarks/lm_moon.png")
# 视差定版(地图圣经):L0远景/L1中远雾/L2结构地标(x·y)/gameplay1.0/L3近景四角雾
const PARALLAX_L0 := 0.08
const PARALLAX_L1 := 0.28
const PARALLAX_L2 := 0.52
const PARALLAX_L2_Y := 0.85
const PARALLAX_L3 := 1.22
const LANDMARK_SPACING := 3000.0 # 地标约每3km一座,hash抖动±700m,最小间距>=1.6km不刷屏
const WORLD_SEED := 20261230
# 发射器进化(AI设计):弹弓->投石机->大炮->高科技,cannon_lv即形态等级
const LAUNCHER_FORMS := ["弹弓","投石机","大炮","磁轨炮","等离子炮","量子弹射器","星舰主炮","咸鱼飞升炮"]
const LAUNCHER_COSTS := [150,400,900,1800,3200,5500,9000] # Lv1->2 ... Lv7->8
func launcher_name(lv:int=-1)->String:
 return LAUNCHER_FORMS[clampi((cannon_lv if lv<0 else lv)-1,0,7)]
const INTERACTABLES_SCRIPT: Script = preload("res://scripts/interactables.gd")
const ANGLE_DIAL_SCRIPT: Script = preload("res://scripts/hud/angle_dial.gd") # 120°弧形角度仪表(独立组件)
const WORKBENCH_SCRIPT: Script = preload("res://scripts/hud/workbench_bar.gd") # 顶部工作台入口栏(独立组件)

const WORLD_SCALE := 10.0
const CHUNK_SIZE := 500.0 # 500m垂直分块:只画相机chunk±1 (Gemini四层方案 L3/L2, Codex代码)
const SEA_Y := 105.0 # 海平面抬高到105m:发射点在深海,水深117m,海水占画面大比例(Evan 2026-12-30)
const FLOOR_Y := -12.0 # 海床(深海发射区/回弹落点/地面道具贴合面)
# ===== 垂直八段高度表(2026-12-30深海重做;Lv1 48°/0.8蓄力实测峰值约294m进半空,高空以上靠升级/技能/陡角) =====
# 深海[-12,45) 浅海[45,105) 海面[105,150) 半空[150,320) 高空[320,500) 大气层[500,680) 月球[680,900) 宇宙[900,+)
const SEG_DEEP_TOP := 45.0
const SEG_SURFACE_TOP := 150.0
const SEG_LOWAIR_TOP := 320.0
const SEG_HIGHAIR_TOP := 500.0
const SEG_ATMO_TOP := 680.0
const SEG_MOON_TOP := 900.0
const SEGMENT_NAMES := ["深海", "浅海", "海面", "半空", "高空", "大气层", "月球", "宇宙"]
const SEGMENT_TOPS := [45.0, 105.0, 150.0, 320.0, 500.0, 680.0, 900.0, 1.0e9] # 每段上界(海面下界=SEA_Y)
# 重力锚点[高度m, m/s²]:smoothstep插值全程连续,900m旧悬崖(9.8->2.1硬跳)已消除;深海有效重力含下沉感,海面/半空9.8,高空起连续变轻
const GRAVITY_ANCHORS := [[-12.0, 13.0], [45.0, 12.2], [105.0, 9.8], [320.0, 9.8], [500.0, 9.0], [680.0, 7.4], [900.0, 5.2], [1300.0, 3.4], [2000.0, 2.4]]
# 放屁推进效率锚点:水下打折->高空加成,平滑过渡(原900m硬跳1.0->1.2一并消除)
const SKILL_EFF_ANCHORS := [[-12.0, 0.70], [105.0, 0.85], [150.0, 1.0], [500.0, 1.06], [680.0, 1.12], [900.0, 1.20]]
const GOOD_TRAITS := [
 {"n":"临门一脚","effect":"发射速度 +12%","speed":1.12}, {"n":"艺术漂浮","effect":"发射速度 +8%","speed":1.08},
 {"n":"铁饭碗","effect":"耐久 +22%","dur":1.22}, {"n":"锦鲤附体","effect":"结算金币 +18%","cash":1.18},
 {"n":"深海肺活量","effect":"放屁推力 +18%","boost":1.18}, {"n":"顺风耳","effect":"放屁推力 +16%","boost":1.16},
 {"n":"轻装上阵","effect":"质量 -10%","mass":0.90}, {"n":"稳如老狗","effect":"落地弹跳速度 +10%","bounce_power":1.10},
 {"n":"摸鱼高手","effect":"基础金币 +12%","cash":1.12}, {"n":"云层滑翔","effect":"水平发射速度 +20%","horizontal":1.20},
 {"n":"枪法在线","effect":"放屁冷却 -15%","boosts":1}, {"n":"弹性尾鳍","effect":"弹跳速度 +25%","bounce_power":1.25}
]
const BAD_TRAITS := [
 {"n":"考前焦虑","effect":"飞行轻微上下摆动","wobble":1.0,"cash":1.06}, {"n":"过劳警告","effect":"放屁后速度 -8%","boost_wear":0.08,"cash":1.08},
 {"n":"社恐闭气","effect":"放屁推力 -18%","boost":0.82,"cash":1.10}, {"n":"论文延期","effect":"发射速度 -9%","speed":0.91,"cash":1.12},
 {"n":"漏气","effect":"发射速度 -8%","speed":0.92,"cash":1.16}, {"n":"方向感差","effect":"飞行水平速度 -8%","horizontal":0.92,"cash":1.08},
 {"n":"沉甸甸","effect":"质量 +14%","mass":1.14,"cash":1.14}, {"n":"尾鳍打结","effect":"放屁推力 -14%","boost":0.86,"cash":1.12},
 {"n":"落地社死","effect":"落地弹跳能量 -25%","bounce_power":0.75,"cash":1.18}, {"n":"气泡漏光","effect":"燃料耐久 -12%","dur":0.88,"cash":1.10},
 {"n":"摸鱼过头","effect":"发射速度 -5%","speed":0.95,"cash":1.20}, {"n":"云上迷路","effect":"水平发射速度 -12%","horizontal":0.88,"cash":1.15}
]
const FISH := [
 {"name":"高考鱼","mass":0.95,"thrust":1.18,"dur":82.0,"a":Color("#e8a53a"),"b":Color("#fff0a8"),"traits":["临门一脚","考前焦虑"]},
 {"name":"艺术鱼","mass":0.82,"thrust":1.02,"dur":72.0,"a":Color("#d85da8"),"b":Color("#8de5ef"),"traits":["艺术漂浮","论文延期"]},
 {"name":"编制鱼","mass":1.18,"thrust":0.88,"dur":145.0,"a":Color("#5b9fdb"),"b":Color("#d7edff"),"traits":["铁饭碗","沉甸甸"]},
 {"name":"大厂鱼","mass":0.90,"thrust":1.42,"dur":76.0,"a":Color("#8dce63"),"b":Color("#e8ff92"),"traits":["顺风耳","过劳警告"]},
 {"name":"锦鲤","mass":1.0,"thrust":1.05,"dur":100.0,"a":Color("#f1b92e"),"b":Color("#fff6c4"),"traits":["锦鲤附体","气泡漏光"]},
 {"name":"河豚","mass":1.25,"thrust":0.85,"dur":130.0,"a":Color("#e98b55"),"b":Color("#ffe2b8"),"traits":["轻装上阵","漏气"]},
 {"name":"草鱼","mass":1.0,"thrust":1.0,"dur":100.0,"a":Color("#8fa8bd"),"b":Color("#eef4f8"),"traits":["摸鱼高手"]}
]

const GRASS_FISH_INDEX := 6 # 初始鱼唯一:普通草鱼;FISH其余仅作融合亲代池/图鉴数据,不再是初始可选(2026-12-30)
enum State { MENU, READY, CHARGING, FLYING, SETTLED, PAUSED, SETTINGS, FISH_SELECT, ACHIEVEMENTS, HELP, WORKBENCH, AQUARIUM }
var state := State.READY
var rng := RandomNumberGenerator.new()
var fish: Dictionary
var cash := 0
var best := 0.0
var best_height := 0.0
var launch_lv := 1
var boost_lv := 1
var cannon_lv := 1
var fusions := 0
var charge := 0.0
var charge_dir := 1.0
var angle := 48.0
var angle_target := 48.0
var _angle_sfx_last := -999.0 # 角度调节音效节流(每3°一声,音调随角度)
var pos := Vector2(0, FLOOR_Y)
var vel := Vector2.ZERO
var distance := 0.0
var height_peak := 0.0
var boosts := 0
var camera_world := Vector2.ZERO
var boost_cd := 0.0
# v0.2 普通鱼专属技能:放屁推进(取消三次补射,冷却制)
const SKILL_DURATION := 0.9
const SKILL_COOLDOWN := 2.6
const SKILL_THRUST := 46.0
const SKILL_MAX_USES := 3 # 技能限次框架:每炮最多释放3次(所有鱼统一,鱼dict可skill_uses覆盖)
const FISH_LEVEL_MAX := 10 # 水族馆鱼等级上限
const FISH_UPGRADE_BASE := 120.0 # 升级价=BASE*GROWTH^(lv-1),配合降打钱:典型局~500,满级总价13543
const FISH_UPGRADE_GROWTH := 1.6
var skill_time := 0.0
var skill_cd := 0.0
var skill_uses_left := SKILL_MAX_USES
var skill_uses_this_run := 0
var skill_bubble_timer := 0.0
var combo := 0
var combo_timer := 0.0
var combo_best := 0
var in_fountain := false
var cam_zoom := 1.0
var dizzy_time := 0.0
var bounce_count := 0
var bounce_apex := FLOOR_Y
var trap_stopped := false
var first_touch_x := -1.0 # 首次触地x,结算概括滑行距离
var fish_angle := 0.0 # 平滑鱼身角,落地不snap
var landing_wait := 0.0
var shake := 0.0
var muzzle := 0.0
var splash := 0.0
var particles: Array[Dictionary] = []
var trail: Array[Vector2] = []
var shot_freeze := false
var draw_offset := Vector2.ZERO
var message := "按住空格蓄力，松开发射；飞行中 J 放屁推进。"
var result_text := ""
var last_fusion_text := ""
var ui: CanvasLayer
var title_label: Label
var info_label: Label
var msg_label: Label
var charge_bar: ProgressBar
var charge_fill_style: StyleBoxFlat
var charge_zone := -1
var launch_btn: Button
var boost_btn: Button
var fusion_btn: Button
var angle_label: Label
var result_panel: PanelContainer
var result_label: Label
var upgrade_buttons: Dictionary = {}
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_streams: Dictionary = {}
var sfx_played: Array[String] = []
var bgm_players: Array[AudioStreamPlayer] = []
var bgm_weights: Dictionary = {"deep": 1.0, "sky": 0.0}
var bgm_targets: Dictionary = {"deep": 1.0, "sky": 0.0}
var bgm_update_timer := 0.0
var charge_player: AudioStreamPlayer
var fish_wiggle := 0.0
var fish_squash := 0.0 # 撞击挤压(弹簧恢复,带一次过冲)
var fish_stretch := 0.0 # 发射拉伸
var _squash_vel := 0.0
var _stretch_vel := 0.0
var flight_time := 0.0 # 确定性飞行时钟(焦虑摆动与轨迹预测同源)
var fish_collision: CollisionShape2D # 独立胶囊碰撞体,不随尾鳍动画变化
var surface_flash := 0.0
var surface_ring := 0.0
var bounce_fx_time := 0.0
var bounce_fx_pos := Vector2.ZERO
var bounce_fx_power := 0.0
var test_mode := false
var settings: Dictionary = {"volume": 0.8, "shake": true, "trajectory": true, "particles": true}
var settings_panel: PanelContainer
var settings_volume: HSlider
var settings_shake: CheckButton
var settings_trajectory: CheckButton
var settings_particles: CheckButton
var paused_from := State.READY
var result_button: Button
var aim_direction := Vector2.RIGHT
var interactables: RefCounted = INTERACTABLES_SCRIPT.new()
var floaters: Array[Dictionary] = []
const SAVE_VERSION := 2
# 经济产出(2026-12-30下调打钱速度,约改前38.5%;价格不动,已有现金不没收;微调改这里)
const ECON_DIST_BASE := 0.28 # 距离换钱/m(旧0.72)
const ECON_DIST_PER_LAUNCH_LV := 0.02 # 每炮膛等级(旧0.05)
const ECON_DIST_PER_CANNON_LV := 0.04 # 每发射器等级加成(旧0.07)
const ECON_HEIGHT_RATE := 0.03 # 高度换钱/m(旧0.08)
const ECON_STAGE_REWARD := {"深海":0,"浅海":4,"海面":10,"半空":25,"高空":55,"大气层":95,"月球":150,"宇宙":220} # 八段阶段奖;Lv1典型进半空+25,打钱仍慢
const ECON_COMBO_BONUS := 8 # 每COMBO层(旧20)
const ECON_GOAL_BASE := 40 # 里程碑奖金基数(旧100)
const ECON_GOAL_RATE := 0.14 # 里程碑奖金系数(旧0.35)
const ACHIEVEMENTS := [
 ["launch", "第一炮", "完成首次发射"], ["surface", "破海而出", "首次穿过海面"], ["cloud", "半空打卡", "首次进入半空"], ["moon", "月球签到", "首次抵达月球段"], ["space", "鱼到宇宙", "首次进入宇宙"],
 ["m1000", "千米鱼", "单次距离达到 1000 米"], ["m5000", "五千米鱼", "单次距离达到 5000 米"], ["fuse1", "鱼缸实验", "融合 1 次"], ["fuse10", "鱼缸承包商", "融合 10 次"],
 ["badcash", "坏事变现", "带坏词条结算一次"], ["maxlv", "毕业升级", "任一升级达到 Lv.8"], ["daily", "今日也上岸", "完成每日挑战"], ["record", "刷新鱼生", "打破距离纪录"]]
const GOALS := [["d100", "路还挺长", "单次距离", 100.0, "distance"], ["d500", "走出新手村", "单次距离", 500.0, "distance"], ["d1000", "千米通勤", "单次距离", 1000.0, "distance"], ["h100", "半空打卡", "最高高度", 150.0, "height"], ["h500", "大气层打卡", "最高高度", 500.0, "height"], ["h1000", "宇宙加班", "最高高度", 900.0, "height"], ["stage1", "成功出水", "抵达海面", 1.0, "surface"], ["stage2", "半空签到", "抵达半空", 1.0, "cloud"], ["stage3", "宇宙远程", "抵达宇宙", 1.0, "space"], ["fuse3", "融合三连", "融合次数", 3.0, "fusions"]]
var achievements: Array[String] = []
var claimed_goals: Array[String] = []
var daily_date := ""
var daily_active := false
var daily_done := false
var _pre_daily_fish: Dictionary = {} # 每日挑战用草鱼,融合鱼暂存结算后恢复
var game_started := false
var muted := false
var language := "中"
var toast_time := 0.0
var menu_panel: PanelContainer
var achievement_panel: PanelContainer
var toast_label: Label
var menu_buttons: Array[Button] = [] # 核心入口:开始游戏/每日挑战
var menu_icon_buttons: Array[Button] = [] # 必要功能小入口:成就/设置/说明/退出
var menu_logo: Label
var menu_tagline: Label
var menu_fish_label: Label
var hud_top: PanelContainer # 现金条:菜单态隐藏(去冗余数据)
var hud_bottom: PanelContainer # 蓄力底栏:菜单态隐藏
var skill_dots: Array[Panel] = [] # 放屁剩余次数充能点
var aquarium: Array = [{"name":"草鱼","level":1}] # 已拥有鱼(初始唯一草鱼;融合入馆)
var aquarium_panel: PanelContainer
var aquarium_list: VBoxContainer
var aquarium_cash_label: Label
var aquarium_fish_tex: TextureRect
var aquarium_name_label: Label
var aquarium_stats_label: Label
var aquarium_upgrade_info: Label
var aquarium_upgrade_btn: Button
var aquarium_selected := "草鱼"
var aquarium_from_menu := true
var help_panel: PanelContainer
var angle_dial: Control
var workbench_bar: Control
var upgrade_panel: PanelContainer
var fusion_panel: PanelContainer
var backpack_panel: PanelContainer
var fusion_info_label: Label
var backpack_label: Label
var achievement_label: Label
var workbench_from_state := State.READY
var workbench_open_id := ""

func _ready() -> void:
 rng.randomize()
 fish = make_fish(FISH[6])
 test_mode="--sfx-test" in OS.get_cmdline_user_args()
 load_save()
 message="当前武器：%s。按住空格蓄力，松开发射；飞行中 J 放屁推进。"%launcher_name()
 setup_sfx()
 setup_fish_collision()
 build_ui()
 apply_language()
 state=State.MENU # 无新手教程:打开直达简化开始界面(旧存档tutorial_seen字段忽略兼容)
 menu_panel.visible=true
 var master=AudioServer.get_bus_index("Master")
 if master>=0: AudioServer.set_bus_volume_linear(master,0.0 if muted else float(settings.volume))
 set_process(true)
 if test_mode:
  run_sfx_test()
 if "--grass" in OS.get_cmdline_user_args(): fish=make_fish(FISH[6])
 if "--launcher" in OS.get_cmdline_user_args(): # 截图/测试:指定发射器形态等级
  cannon_lv=clampi(int(_cmd_value("--launcher","1")),1,8)
  state=State.READY;menu_panel.visible=false;game_started=true
  if "--charge" in OS.get_cmdline_user_args(): state=State.CHARGING;charge=0.8;shot_freeze=true # 定点截图冻结蓄力
 if "--aquarium" in OS.get_cmdline_user_args(): # 截图:水族馆
  open_aquarium()
 if "--settled" in OS.get_cmdline_user_args(): # 截图:落地结算
  menu_panel.visible=false;game_started=true;state=State.FLYING
  pos=Vector2(860,FLOOR_Y);camera_world=Vector2(860,2);distance=860;height_peak=294;vel=Vector2.ZERO;finish()
 if "--alt" in OS.get_cmdline_user_args():
  var alt=_cmd_value("--alt","180").to_float()
  pos=Vector2(_cmd_value("--camx","140").to_float(),alt);camera_world=pos;vel=Vector2(46,26);distance=pos.x;height_peak=alt;fish_angle=-atan2(26.0,46.0);message="飞行中。J 放屁推进。";state=State.FLYING;shot_freeze=true;menu_panel.visible=false
 if "--shot" in OS.get_cmdline_user_args() and not test_mode: # sfx-test 自己截结算图,不被1.2s定时器抢先quit
  var args=OS.get_cmdline_user_args();var si=args.find("--shot")
  if si+1<args.size():
   await get_tree().create_timer(1.2).timeout
   if DisplayServer.get_name()!="headless":
    var tex=get_viewport().get_texture()
    if tex!=null:
     var image=tex.get_image()
     if image!=null: image.save_png(args[si+1])
  get_tree().quit()

func _cmd_value(flag:String,default_value:String)->String:
 var args=OS.get_cmdline_user_args();var i=args.find(flag)
 if i<0 or i+1>=args.size(): return default_value
 return args[i+1]

# ===== 物理共用参数:实飞与轨迹预测同一套(夜间物理审查 P1-4) =====
func sweet_multiplier(c:float)->float:
 # 连续甜点:0.80处1.12,0.72/0.88处1.06,<=0.64/>=0.96为1.0,smoothstep无边界悬崖
 var t=clampf(1.0-absf(c-0.80)/0.16,0.0,1.0)
 return 1.0+0.12*(t*t*(3.0-2.0*t))
func over_multiplier(c:float)->float:
 return 1.0-(c-0.90)*0.75 if c>0.90 else 1.0
func launch_speed(c:float)->float:
 return (40.0+112.0*c)*fish.thrust*trait_factor("speed")*(1.0+0.12*(launch_lv-1))*(1.0+0.06*(cannon_lv-1))*sweet_multiplier(c)*over_multiplier(c)
func _anchor_value(anchors:Array,y:float)->float:
 # 锚点smoothstep插值:数值与斜率全程连续,无台阶悬崖(重力/技能效率共用,可调锚点即调曲线)
 if y<=float(anchors[0][0]):return float(anchors[0][1])
 for i in range(anchors.size()-1):
  var y0:=float(anchors[i][0]);var y1:=float(anchors[i+1][0])
  if y<=y1:return lerpf(float(anchors[i][1]),float(anchors[i+1][1]),_smooth(y0,y1,y))
 return float(anchors[-1][1])
func gravity_at(y:float)->float:
 return _anchor_value(GRAVITY_ANCHORS,y) # 深海13->海面/半空9.8->宇宙2.4,900m处约5.2连续通过
const FALL_GRAVITY_MULT := 2.5
func flight_gravity(y:float,vy:float)->float:
 # 越过顶点后逐渐加强向下加速度。
 return gravity_at(y)*lerpf(1.0,FALL_GRAVITY_MULT,_smooth(0.0,12.0,-vy))
func skill_eff_at(y:float)->float:
 return _anchor_value(SKILL_EFF_ANCHORS,y)
func bounce_restitution(drop_height:float,count:int)->float:
 # 每次下落单独计算高度，较高的落差获得更高的恢复系数。
 var height_factor := 1.0 - exp(-maxf(drop_height,0.0)/65.0)
 var recovery := (0.74 + 0.22*height_factor)*exp(-0.20*float(count))
 return clampf(recovery*(1.0+0.015*float(fish_lv()-1))*trait_factor("bounce_power"),0.15,0.97)
func boost_direction()->Vector2:
 # 放屁恒向右前方:方向角钳制[-10°,52°],陡降时不再朝下推
 var ang=clampf(atan2(vel.y,maxf(vel.x,1.0)),deg_to_rad(-10.0),deg_to_rad(52.0))
 return Vector2(cos(ang),sin(ang))
func initial_velocity(c:float,ang_deg:float)->Vector2:
 var speed := launch_speed(c)
 var a := deg_to_rad(ang_deg)
 return Vector2(cos(a)*speed*trait_factor("horizontal")*1.12,sin(a)*speed)

func predict_points(c:float,ang_deg:float,steps:int=180)->Array:
 # 与 simulate 同参数同积分的轨迹预测(不含道具/放屁),返回世界坐标点列
 var pts:Array=[]
 var v=initial_velocity(c,ang_deg)
 var pp=Vector2(0,FLOOR_Y)
 var step=1.0/60.0
 var mass=maxf(0.35,fish.mass*trait_factor("mass"))
 for i in range(1,steps+1):
  v.y-=flight_gravity(pp.y,v.y)*mass*step
  if has_trait("考前焦虑"): v.y+=sin(float(i)*step*18.0)*2.5*step
  if pp.y>FLOOR_Y+1.0: v.x=maxf(v.x,6.0) # 首次触地前恒向右地板,与实飞一致
  pp+=v*step
  pts.append(pp)
  if pp.y<=FLOOR_Y and v.y<0.0 and i>12: break
 return pts

func _process(dt: float) -> void:
 angle_target=clampf(angle_target,15.0,daily_angle_limit() if daily_active else 78.0)
 angle = move_toward(angle, angle_target, 240.0 * dt) # 所见即所射,消除调角滞后
 if state == State.CHARGING and not shot_freeze:
  charge += charge_dir * dt * 0.62
  if charge >= 1.0: charge = 1.0; charge_dir = -1.0
  elif charge <= 0.12 and charge_dir < 0.0: charge_dir = 1.0
  fish_wiggle += dt * (5.0 + charge * 8.0)
  if charge_player != null and not charge_player.playing: charge_player.play()
  if charge_player != null: charge_player.pitch_scale = lerpf(0.85, 1.7, charge)
  if charge > 0.90 and settings.shake: shake = maxf(shake, 0.16 + (charge - 0.90) * 0.5)
 elif charge_player != null and charge_player.playing: charge_player.stop()
 if state == State.FLYING and not shot_freeze:
  var steps: int = clampi(int(ceil(dt / (1.0 / 120.0))), 1, 10)
  var sdt: float = minf(dt, 1.0 / 30.0) / float(steps)
  for i in range(steps):
   if state == State.FLYING: simulate(sdt)
  trail.push_front(pos);fish_wiggle += dt * (10.0 + vel.length() * 0.09) # 速度越快摆频越快(摆幅见_draw_fish减小)
  var target_angle: float = atan2(-vel.y, vel.x) if vel.length() > 3.0 else 0.0
  fish_angle = lerp_angle(fish_angle, target_angle, clampf(dt * 7.0, 0.0, 1.0))
  if trail.size()>26:trail.pop_back()
 if state == State.FLYING:
  boost_cd = maxf(0.0, boost_cd-dt); skill_cd = maxf(0.0, skill_cd-dt)
  if combo_timer>0.0:
   combo_timer-=dt
   if combo_timer<=0.0: combo=0
  dizzy_time=maxf(0.0,dizzy_time-dt)
  var zoom_target: float = clampf(1.06-vel.length()*0.0022,0.78,1.06)
  cam_zoom=lerpf(cam_zoom,zoom_target,clampf(dt*2.2,0.0,1.0))
  if skill_time>0.0: fish_wiggle += dt*34.0 # 技能时鱼尾快速摆动
 if state in [State.MENU,State.READY,State.FISH_SELECT]: fish_wiggle += dt * 3.2 # 静止小幅摆尾
 if state == State.SETTLED: fish_wiggle += dt * 2.4
 var sdt2=minf(dt,1.0/30.0) # 二阶弹簧:撞击挤压带一次过冲
 _squash_vel+=(-180.0*fish_squash-14.0*_squash_vel)*sdt2; fish_squash=clampf(fish_squash+_squash_vel*sdt2,-0.25,0.5)
 _stretch_vel+=(-180.0*fish_stretch-14.0*_stretch_vel)*sdt2; fish_stretch=clampf(fish_stretch+_stretch_vel*sdt2,-0.2,0.4)
 _update_fish_collision()
 shake = maxf(0.0, shake-dt*24.0)
 toast_time=maxf(0.0,toast_time-dt);toast_label.visible=toast_time>0.0
 muzzle = maxf(0.0,muzzle-dt*2.8)
 splash = maxf(0.0,splash-dt*1.7)
 surface_flash = maxf(0.0, surface_flash - dt * 2.4)
 surface_ring = maxf(0.0, surface_ring - dt * 1.35)
 bounce_fx_time = maxf(0.0, bounce_fx_time-dt*2.8)
 bgm_update_timer -= dt
 if bgm_update_timer <= 0.0:
  bgm_update_timer = 0.08
  _update_bgm_targets()
 for i in range(bgm_players.size()):
  var key = ["deep", "sky"][i]
  bgm_weights[key] = move_toward(float(bgm_weights[key]), float(bgm_targets[key]), dt * 0.8)
  bgm_players[i].volume_db = -14.0 + linear_to_db(maxf(0.0001, float(bgm_weights[key])))
 for i in range(particles.size()-1,-1,-1):
  var q=particles[i]; q.life-=dt; q.pos+=q.vel*dt; q.vel.y-=12.0*dt
  if q.life<=0.0: particles.remove_at(i)
  else: particles[i]=q
 for i in range(floaters.size()-1,-1,-1):
  floaters[i].life = float(floaters[i].life) - dt
  if float(floaters[i].life) <= 0.0: floaters.remove_at(i)
 if aquarium_panel!=null and aquarium_panel.visible and aquarium_fish_tex!=null:
  var at=Time.get_ticks_msec()*0.001
  aquarium_fish_tex.position=Vector2(170.0+sin(at*0.9)*22.0,42.0+sin(at*1.7)*8.0) # 游动摆幅小
  aquarium_fish_tex.rotation=sin(at*0.9+1.0)*0.03
 update_ui()
 queue_redraw()

func _input(e: InputEvent) -> void:
 var max_angle=daily_angle_limit() if daily_active else 78.0
 if e is InputEventJoypadMotion and e.axis==JOY_AXIS_LEFT_X and absf(e.axis_value)>0.2:
  if state in [State.READY,State.CHARGING,State.SETTLED]: # 状态守卫+每日上限手柄不可绕过(WB真修复)
   angle_target=clampf(angle_target-e.axis_value*55.0*get_process_delta_time(),15.0,max_angle)
   _angle_click()
 if e is InputEventJoypadButton and e.pressed:
  if e.button_index==JOY_BUTTON_START: toggle_pause();return
  if e.button_index==JOY_BUTTON_A:
   if state==State.FLYING:use_boost()
   else:start_charge()
  elif e.button_index==JOY_BUTTON_B:use_boost()
 if e is InputEventJoypadButton and not e.pressed and e.button_index==JOY_BUTTON_A:release_charge()
 if e is InputEventKey:
  if e.pressed and not e.echo:
   var step=0.5 if e.shift_pressed else 3.0 # Shift+方向/A/D 精细调角
   if state in [State.READY,State.CHARGING,State.SETTLED]:
    if e.keycode in [KEY_A,KEY_LEFT]: angle_target=clampf(angle_target+step,15.0,max_angle); _angle_click()
    if e.keycode in [KEY_D,KEY_RIGHT]: angle_target=clampf(angle_target-step,15.0,max_angle); _angle_click()
   if e.keycode in [KEY_ESCAPE,KEY_P]:
    if state==State.WORKBENCH:close_workbench();return
    if state==State.AQUARIUM:close_aquarium();return
    if state in [State.HELP,State.ACHIEVEMENTS]:back_to_menu();return
    if state==State.MENU:return
    toggle_pause(); return
   if state in [State.PAUSED,State.SETTINGS,State.WORKBENCH,State.MENU,State.FISH_SELECT,State.ACHIEVEMENTS,State.HELP,State.AQUARIUM]: return
   if e.keycode==KEY_SPACE:
    if state==State.FLYING: use_boost()
    else: start_charge()
   if e.keycode==KEY_J: use_boost()
   if e.keycode==KEY_R: reset_round()
  elif e.keycode==KEY_SPACE and not e.pressed: release_charge()

func _angle_click() -> void:
 if absf(angle_target-_angle_sfx_last)>=3.0: # 每3°一声,音调随角度
  _angle_sfx_last=angle_target
  play_sfx("click",-13.0,0.75+angle_target/78.0*0.65)

func make_fish(d: Dictionary, traits: Array=[]) -> Dictionary:
 return {"name":d.name,"mass":d.mass,"thrust":d.thrust,"dur":d.dur,"a":d.a,"b":d.b,
  "traits":traits.duplicate() if not traits.is_empty() else d.traits.duplicate(),"parents":d.get("parents",[]),"bonus_cash":1.0,"boost_bonus":1.0}

func trait_data(name: String) -> Dictionary:
 for t in GOOD_TRAITS+BAD_TRAITS:
  if t.n==name: return t
 return {}

func trait_factor(key: String) -> float:
 var value:=1.0
 for name in fish.traits: value*=float(trait_data(str(name)).get(key,1.0))
 return value

func has_trait(key: String) -> bool:
 for name in fish.traits:
  if str(name)==key or trait_data(str(name)).has(key): return true
 return false

func trait_add(key: String) -> float:
 var total:=0.0
 for name in fish.traits: total+=float(trait_data(str(name)).get(key,0.0))
 return total

func start_charge() -> void:
 if state not in [State.READY,State.SETTLED]: return
 state=State.CHARGING; charge=0.0; charge_dir=1.0; result_panel.visible=false
 pos=Vector2(0,FLOOR_Y); vel=Vector2.ZERO; camera_world=Vector2.ZERO
 message="蓄力中：甜点在 0.72–0.88；蓄满会回摆，过载区抖动扣速。"

func release_charge() -> void:
 if state!=State.CHARGING: return
 state=State.FLYING
 var over=over_multiplier(charge)
 if charge>0.90:
  shake=maxf(shake, (charge-0.90)*22.0 if settings.shake else 0.0)
 pos=Vector2(0,FLOOR_Y)
 vel=initial_velocity(charge,angle)
 bounce_apex=FLOOR_Y
 distance=0.0; height_peak=FLOOR_Y; bounce_count=0; trap_stopped=false; landing_wait=0.0; overwork=0; first_touch_x=-1.0; flight_time=0.0; fish_angle=-deg_to_rad(angle)
 boosts=0; skill_time=0.0; skill_cd=0.0; skill_uses_left=skill_max_uses(); skill_uses_this_run=0; combo=0; combo_timer=0.0; combo_best=0; in_fountain=false; cam_zoom=1.0; camera_world=Vector2.ZERO
 interactables.reset_run();floaters.clear()
 bounce_fx_time=0.0
 trail.clear();fish_stretch=0.22;fish_squash=0.0;muzzle=1.0; splash=1.0; shake=maxf(shake,6.0 if settings.shake else 0.0)
 burst(Vector2(2,-2),44,Color("#b8f5ff"),Vector2(22,25))
 play_sfx("launch",0.0,0.85+charge*0.45)
 message=("甜点区，速度加成拉满。" if charge>=0.72 and charge<=0.88 else ("过载，速度扣 %.0f%%。"%[(1.0-over)*100.0] if charge>0.90 else "鱼已出膛。"))+" J 放屁推进。"
 charge=0.0

func simulate(dt: float) -> void:
 var old=pos
 flight_time+=dt
 var gravity:=flight_gravity(pos.y,vel.y)
 var mass=maxf(0.35,fish.mass*trait_factor("mass"))
 vel.y-=gravity*mass*dt
 if has_trait("考前焦虑"): vel.y+=sin(flight_time*18.0)*2.5*dt # 确定性摆动,与预测同源
 if skill_time>0.0:
  skill_time-=dt
  var dir_skill: Vector2 = boost_direction() # 恒右前方[-10°,52°],陡降不朝下推
  var eff: float = skill_eff_at(pos.y) # 水下0.70->半空1.0->宇宙1.20平滑
  vel += dir_skill * SKILL_THRUST*skill_thrust_factor()*(1.0+0.13*(boost_lv-1))*trait_factor("boost")*eff*dt # 沿当前运动方向持续推力,非瞬移
  skill_bubble_timer-=dt
  if skill_bubble_timer<=0.0:
   skill_bubble_timer=0.03
   particles.append({"pos":pos-dir_skill*3.2+Vector2(randf_range(-0.7,0.7),randf_range(-0.7,0.7)),"vel":-dir_skill*randf_range(9.0,16.0)+Vector2(0,randf_range(2.0,6.0)),"life":randf_range(0.7,1.3),"max":1.3,"r":randf_range(2.5,5.5),"color":Color(0.75,0.95,1.0,0.75)})
 if pos.y>FLOOR_Y+1.0: vel.x=maxf(vel.x,6.0 if first_touch_x<0.0 else 0.0) # 恒向右;6m/s地板仅首次触地前,弹弧不注能
 pos+=vel*dt
 bounce_apex=maxf(bounce_apex,pos.y)
 _check_interactables()
 if pos.y>FLOOR_Y+1.0: vel.x=maxf(vel.x,6.0 if first_touch_x<0.0 else 0.0)
 if old.y<SEA_Y and pos.y>=SEA_Y: # 出水:克制震屏
  splash=1.0; surface_flash=1.0; surface_ring=1.0
  shake=maxf(shake,3.0 if settings.shake else 0.0)
  burst(Vector2(pos.x,SEA_Y),24,Color("#c4f8ff"),Vector2(11.0,18.0))
  play_sfx("splash",-1.5,0.92+minf(0.25,vel.length()*0.002))
 elif old.y>=SEA_Y and pos.y<SEA_Y: # 入水:小水花+低音调,不抢发射;落点继续沉向海床回弹,结算口径不变
  splash=maxf(splash,0.6)
  if height_peak>SEA_Y and vel.y<-8.0: message="入水了，往海床沉，落地还能弹。"
  shake=maxf(shake,2.0 if settings.shake else 0.0)
  burst(Vector2(pos.x,SEA_Y),14,Color("#a8e8f8"),Vector2(8.0,10.0))
  play_sfx("splash",-4.0,0.8)
 var pending_finish := false
 if pos.y>FLOOR_Y+0.05:
  landing_wait=0.0 # 离地清滑行计时,被救起后重新落地不被旧计时偷结算
 if pos.y<=FLOOR_Y and vel.y<0.0:
  pos.y=FLOOR_Y
  if first_touch_x<0.0: first_touch_x=pos.x
  var impact: float = absf(vel.y)
  var bounce_mult=trait_factor("bounce_power")
  var drop_height := maxf(0.0,bounce_apex-FLOOR_Y)
  var restitution: float = minf(0.97,bounce_restitution(drop_height,bounce_count)*bounce_mult)
  if not trap_stopped and impact>5.0 and impact*restitution>4.0:
   # 越高弹越高但恒耗能(e<0.88*词条),无最小弹速下限,低能量终会滑行结算
   var retain: float = lerpf(0.99,0.96,clampf(impact/maxf(1.0,vel.length()),0.0,1.0))
   vel.y=impact*restitution/sqrt(FALL_GRAVITY_MULT); vel.x=maxf(vel.x*retain,0.0); bounce_count+=1; bounce_apex=FLOOR_Y; landing_wait=0.0; fish_stretch=0.18
   fish_squash=clampf(impact*0.016,0.12,0.38)
   bounce_fx_pos=pos; bounce_fx_time=1.0
   bounce_fx_power=clampf(impact/65.0,0.2,1.0)
   shake=maxf(shake,clampf(impact*0.12,0.0,6.0) if settings.shake else 0.0)
   burst(Vector2(pos.x,FLOOR_Y),int(clampf(impact*0.9,10.0,38.0)),Color("#8ee8ff"),Vector2(6.5,7.5)); play_sfx("spring",-3.0,clampf(0.65+impact*0.014,0.65,1.25))
   message="落地弹起第 %d 次，动能衰减中。"%bounce_count
  else:
   # 贴地滑行:库仑+指数混合摩擦,按速度停稳才结算,不再0.38秒硬切冻结
   vel.y=0.0
   vel.x=move_toward(vel.x,0.0,(14.0+0.45*absf(vel.x))*dt)
   landing_wait+=dt
   if (absf(vel.x)<2.5 and landing_wait>0.25) or landing_wait>3.2: pending_finish=true
 distance=maxf(distance,pos.x); height_peak=maxf(height_peak,pos.y)
 if pending_finish: finish()
 # 先随角色位移，再平滑前视，避免高速时角色跑出画面。
 camera_world+=pos-old
 var lead=Vector2(clampf(vel.x*0.045,-3.0,9.0),clampf(vel.y*0.035,-5.0,5.0))
 camera_world.x=lerpf(camera_world.x,pos.x+lead.x,1.0-exp(-4.2*dt))
 camera_world.y=lerpf(camera_world.y,pos.y+lead.y,1.0-exp(-3.2*dt))

func _check_interactables() -> void:
 var event: Dictionary = interactables.check(pos, vel, Time.get_ticks_msec() * 0.001)
 if event.is_empty(): return
 var event_kind: String = str(event.get("kind", ""))
 vel = Vector2(event.get("vel", vel))
 if vel.y>1.0: landing_wait=0.0
 var gained_cash: int = int(event.get("cash", 0))
 cash += gained_cash
 message = str(event.get("message", ""))
 if event_kind in ["urchin","launcher","spring","booster","coin","breakable"]: _combo_hit(event_kind)
 if event_kind=="trap": trap_stopped=true; landing_wait=0.0
 if event_kind in ["trap"] or (event_kind=="breakable" and gained_cash==0): dizzy_time=1.2; fish_squash=0.3
 if event_kind=="urchin": fish_squash=0.28
 shake = maxf(shake, float(event.get("shake", 0.0)) if settings.shake else 0.0)
 var event_color: Color = Color(event.get("color", Color.WHITE))
 burst(pos, int(event.get("burst_count", 0)), event_color, Vector2(9, 9))
 var sfx_name: String = "boost"; var pitch: float = 1.0
 match event_kind:
  "launcher": sfx_name = "launch"; pitch = 1.15
  "spring": sfx_name = "spring"; pitch = 1.0
  "booster": pitch = 1.45
  "urchin": sfx_name = "spring"; pitch = 0.8
  "coin": sfx_name = "coin"; pitch = 1.0
  "trap": sfx_name = "trap"; pitch = 0.82
  "breakable": sfx_name = "break" if gained_cash > 0 else "trap"; pitch = 1.0
 play_sfx(sfx_name, -4.0, pitch)
 if gained_cash > 0: floaters.append({"pos": pos, "text": "+$%d" % gained_cash, "color": event_color, "life": 1.2}) # 途中道具不显示名称

func _combo_hit(_kind: String) -> void:
 combo+=1; combo_timer=4.0; combo_best=maxi(combo_best,combo)
 if combo>=2: floaters.append({"pos":pos+Vector2(0,6),"text":"COMBO x%d"%combo,"color":Color(1.0,0.75,0.25),"life":1.4})

func use_boost() -> void:
 # 放屁推进:每炮限3次(2026-12-30),冷却防连点保留;次数硬上限
 if state!=State.FLYING or skill_cd>0.0 or skill_time>0.0: return
 if trap_stopped or pos.y<=FLOOR_Y+1.0: return # 贴地滑行/踩陷阱后不可放屁,不扣次数
 if skill_uses_left<=0:
  message="放屁次数用完了（0/%d），落地再来。"%skill_max_uses(); play_sfx("click",-8.0,0.6); return
 skill_uses_left-=1; skill_uses_this_run+=1
 skill_time=skill_duration_now(); skill_cd=SKILL_COOLDOWN; skill_bubble_timer=0.0; overwork+=1
 fish_squash=0.22
 play_sfx("boost",-2.0,0.55) # 低沉屁声
 burst(pos-boost_direction()*3.0,14,Color(0.75,0.95,1.0),Vector2(6,6))
 message="放屁推进！剩余 %d/%d 次。"%[skill_uses_left,skill_max_uses()]

var overwork:=0
func finish() -> void:
 if state!=State.FLYING:return
 state=State.SETTLED
 var meters=distance
 var distance_income=int(maxf(5.0,meters*(ECON_DIST_BASE+ECON_DIST_PER_LAUNCH_LV*launch_lv)*(1.0+ECON_DIST_PER_CANNON_LV*(cannon_lv-1))))
 var height_reward=int(maxf(0.0,height_peak)*ECON_HEIGHT_RATE)
 var stage_reward=int(ECON_STAGE_REWARD.get(phase_at(height_peak),0))
 var subtotal=distance_income+height_reward+stage_reward
 var trait_bonus=int(subtotal*(trait_factor("cash")*(1.0+0.02*float(fish_lv()-1))-1.0));var earned=subtotal+trait_bonus # 鱼等级收益+2%/级
 if daily_active and angle<=daily_angle_limit(): earned*=2
 var record=meters>best;var height_record=height_peak>best_height
 best=maxf(best,meters);best_height=maxf(best_height,height_peak);cash+=earned
 evaluate_progress(meters,height_peak,record)
 var record_text=("距离新纪录！" if record else "")+("高度新纪录！" if height_record else "")
 result_text="本炮结算\n飞行：%.2f 公里（%.1f 米）｜最高高度：%.1f 米｜阶段：%s\n距离收入：$%d｜高度奖励：$%d｜阶段奖励：$%d\n词条金币加成：$%d｜总收入：$%d\n最佳距离：%.1f 米｜最佳高度：%.1f 米 %s\n现金：$%d"%[meters/1000.0,meters,height_peak,phase_at(height_peak),distance_income,height_reward,stage_reward,trait_bonus,earned,best,best_height,record_text,cash]
 var combo_bonus: int = maxi(0,combo_best-1)*ECON_COMBO_BONUS
 if combo_bonus>0: cash+=combo_bonus
 result_text += "\n本炮道具收入：$%d｜最高 COMBO x%d 奖励 $%d" % [interactables.run_coin_cash,combo_best,combo_bonus]
 var slide_m: float = maxf(0.0,distance-first_touch_x) if first_touch_x>=0.0 else 0.0
 result_text += "\n落地惯性：弹跳 %d 次，触地后滑行 %.1f 米" % [bounce_count,slide_m]
 result_text += "\n放屁推进：用了 %d/%d 次" % [skill_uses_this_run,skill_max_uses()]
 result_label.text=result_text; result_panel.visible=true
 result_label.text += "\n评级：%s" % rating_for(meters,height_peak)
 if daily_active:
  daily_done=true;unlock_achievement("daily");result_label.text += "\n每日挑战奖励已翻倍。"
 daily_active=false
 if not _pre_daily_fish.is_empty():fish=_pre_daily_fish;_pre_daily_fish={} # 每日挑战结束恢复融合鱼
 play_sfx("settle",-1.0,1.0)
 message="鱼已落地，账单已到。按 R 或点再来一发。"
 save_game()

func reset_round() -> void:
 if state not in [State.READY,State.SETTLED,State.CHARGING]:return
 state=State.READY; charge=0; pos=Vector2(0,FLOOR_Y);vel=Vector2.ZERO;camera_world=Vector2.ZERO;skill_uses_left=skill_max_uses();skill_uses_this_run=0;skill_time=0.0;skill_cd=0.0
 result_panel.visible=false; message="准备好了。调节角度并蓄力，看看这次能飞多高。"

func upgrade(kind: String) -> void:
 if state==State.FLYING or state==State.CHARGING:return
 if state==State.WORKBENCH and workbench_from_state in [State.FLYING,State.CHARGING]:return
 var level=launch_lv if kind=="launch" else boost_lv if kind=="boost" else cannon_lv
 var cost=upgrade_cost(kind,level)
 if level>=8:return
 if level>=8 or cash<cost:return
 cash-=cost
 if kind=="launch":launch_lv+=1
 elif kind=="boost":boost_lv+=1
 else:cannon_lv+=1
 message=("发射器进化：%s！发射速度与奖励提升。"%launcher_name()) if kind=="cannon" else "升级完成：%s Lv.%d。"%[kind,level+1];save_game()

func upgrade_cost(kind:String,level:int)->int:
 if level>=8:return 0
 if kind=="launch":return 60*level*level
 if kind=="boost":return 80*level
 return LAUNCHER_COSTS[clampi(level-1,0,6)] # 发射器进化价

func fusion_cost()->int:
 return int(120.0*pow(1.55,fusions))

func fuse() -> void:
 if state==State.FLYING or state==State.CHARGING:return
 if state==State.WORKBENCH and workbench_from_state in [State.FLYING,State.CHARGING]:return
 var price=fusion_cost()
 if cash<price:message="融合要 $%d，鱼缸不接受分期。"%price;return
 cash-=price
 var a:Dictionary=fish.duplicate(true)
 var b:Dictionary=FISH[rng.randi_range(0,FISH.size()-1)]
 var traits:Array=[]; var inherited:Array=[]
 inherited.append_array(a.traits);inherited.append_array(b.traits);inherited.shuffle()
 for t in inherited:
  if traits.size()<2 and not traits.has(t):traits.append(t)
 var added_good="无";var added_bad="无"
 if rng.randf()<0.72:
  for attempt in range(8):
   added_good=GOOD_TRAITS.pick_random().n
   if not traits.has(added_good): break
  if not traits.has(added_good): traits.append(added_good)
  else: added_good="无"
 if rng.randf()<0.48:
  for attempt in range(8):
   added_bad=BAD_TRAITS.pick_random().n
   if not traits.has(added_bad): break
  if not traits.has(added_bad): traits.append(added_bad)
  else: added_bad="无"
 var child={"name":"合成鱼 #%d"%(fusions+1),"mass":(a.mass+b.mass)*0.5,"thrust":(a.thrust+b.thrust)*0.5,"dur":(a.dur+b.dur)*0.5,
  "a":a.a,"b":b.b,"parents":[a.name,b.name]}
 var prior=fish
 while traits.size()>6: traits.pop_back()
 fish=make_fish(child,traits)
 fusions+=1
 aquarium.append({"name":fish.name,"level":1,"mass":fish.mass,"thrust":fish.thrust,"dur":fish.dur,"traits":fish.traits.duplicate(),"a":fish.a.to_html(),"b":fish.b.to_html()}) # 融合鱼入馆
 unlock_achievement("fuse1")
 if fusions>=10:unlock_achievement("fuse10")
 var delta="质量 %.2f→%.2f｜推力 %.2f→%.2f｜耐久 %.0f→%.0f"%[prior.mass,fish.mass,prior.thrust,fish.thrust,prior.dur,fish.dur]
 var effects=[]
 for trait_name in traits: effects.append("%s：%s"%[trait_name,str(trait_data(str(trait_name)).get("effect","效果未知"))])
 last_fusion_text="亲代：%s + %s\n双色继承：父色 + 母色\n继承/新增词条：%s\n%s\n%s\n下次融合 $%d"%[a.name,b.name,"；".join(effects),delta,"新增：好词条 %s（72%%），坏词条 %s（48%%）"%[added_good,added_bad],fusion_cost()]
 message=last_fusion_text;play_sfx("fusion",-1.0,1.0);save_game()

func phase_at(h:float)->String:
 # 八段:深海/浅海/海面/半空/高空/大气层/月球/宇宙(高度表见SEGMENT_TOPS)
 for i in range(SEGMENT_TOPS.size()):
  if h<float(SEGMENT_TOPS[i]):return SEGMENT_NAMES[i]
 return "宇宙"
func phase()->String:return phase_at(pos.y)

func burst(at:Vector2,count:int,color:Color,spread:Vector2)->void:
 if not settings.particles:return
 count=mini(count,8) if not settings.particles else count
 for i in range(count):
  var v=Vector2(rng.randf_range(-spread.x,spread.x),rng.randf_range(-spread.y,spread.y))
  particles.append({"pos":at,"vel":v,"life":rng.randf_range(0.3,0.9),"max":0.9,"color":color,"r":rng.randf_range(2,6)})

func _saved_number(data:Dictionary,key:String,default_value:float,min_value:float,max_value:float)->float:
 var value=data.get(key,default_value)
 if typeof(value) not in [TYPE_INT,TYPE_FLOAT]:return default_value
 return clampf(float(value),min_value,max_value)

func load_save()->void:
 var f=FileAccess.open("user://save.cfg",FileAccess.READ)
 if f==null:return
 var parsed=JSON.parse_string(f.get_as_text())
 if typeof(parsed)!=TYPE_DICTIONARY:
  var backup=FileAccess.open("user://save.corrupt-%d.cfg"%Time.get_unix_time_from_system(),FileAccess.WRITE) # user://非绝对路径,FileAccess读写备份(WB真修复)
  if backup: backup.store_string(f.get_as_text())
  return
 var d:Dictionary=parsed
 if int(d.get("version",1))>SAVE_VERSION:return
 cash=int(_saved_number(d,"cash",0.0,0.0,1.0e12));best=_saved_number(d,"best",0.0,0.0,1.0e9);best_height=_saved_number(d,"best_height",0.0,0.0,1.0e9)
 launch_lv=int(_saved_number(d,"launch",1.0,1.0,8.0));boost_lv=int(_saved_number(d,"boost",1.0,1.0,8.0));cannon_lv=int(_saved_number(d,"cannon",1.0,1.0,8.0));fusions=int(_saved_number(d,"fusions",0.0,0.0,1.0e9))
 var sd=d.get("settings",{})
 if typeof(sd)==TYPE_DICTIONARY:
  settings.volume=_saved_number(sd,"volume",0.8,0.0,1.0)
  settings.shake=sd.get("shake",true) is bool and bool(sd.get("shake",true))
  settings.trajectory=sd.get("trajectory",true) is bool and bool(sd.get("trajectory",true))
  settings.particles=sd.get("particles",true) is bool and bool(sd.get("particles",true))
  settings.muted=sd.get("muted",false) is bool and bool(sd.get("muted",false))
  settings.fullscreen=sd.get("fullscreen",false) is bool and bool(sd.get("fullscreen",false))
  settings.language=str(sd.get("language","中"))
  # 旧存档 tutorial_seen 直接忽略:教程已删,不崩不回写
 muted=bool(settings.muted);language=str(settings.language)
 achievements=[]
 for aid in d.get("achievements",[]):
  if typeof(aid)==TYPE_STRING and not achievements.has(aid):achievements.append(aid)
 claimed_goals=[]
 for gid in d.get("goals",[]):
  if typeof(gid)==TYPE_STRING and not claimed_goals.has(gid):claimed_goals.append(gid)
 daily_date=str(d.get("daily_date",""));daily_done=bool(d.get("daily_done",false));game_started=bool(d.get("started",false))
 var fd=d.get("fish",{})
 if typeof(fd)==TYPE_DICTIONARY and fd.has("name"):
  var safe_traits:Array=[];var raw_traits=fd.get("traits",[])
  if typeof(raw_traits)==TYPE_ARRAY:
   for trait_name in raw_traits:
    if typeof(trait_name)==TYPE_STRING and not trait_data(trait_name).is_empty() and safe_traits.size()<6 and not safe_traits.has(trait_name):safe_traits.append(trait_name)
  var safe_parents:Array=[];var raw_parents=fd.get("parents",[])
  if typeof(raw_parents)==TYPE_ARRAY:
   for parent_name in raw_parents:
    if typeof(parent_name)==TYPE_STRING and safe_parents.size()<2:safe_parents.append(parent_name.left(40))
  var color_a=fd.get("a","#f1b92e");var color_b=fd.get("b","#fff6c4")
  if typeof(color_a)!=TYPE_STRING:color_a="#f1b92e"
  if typeof(color_b)!=TYPE_STRING:color_b="#fff6c4"
  fish=make_fish({"name":str(fd.name).left(32),"mass":_saved_number(fd,"mass",1.0,0.35,5.0),"thrust":_saved_number(fd,"thrust",1.0,0.1,5.0),"dur":_saved_number(fd,"dur",100.0,1.0,10000.0),"a":Color.html(color_a),"b":Color.html(color_b),"traits":safe_traits,"parents":safe_parents},safe_traits)
 _ensure_initial_fish() # 迁移:旧存档其他基础鱼->草鱼(现金/升级/记录不动);融合鱼保留
 aquarium=[{"name":"草鱼","level":1}]
 var aq=d.get("aquarium",[])
 if typeof(aq)==TYPE_ARRAY:
  var aq_parsed:Array=[]
  for e in aq:
   if typeof(e)==TYPE_DICTIONARY and str(e.get("name",""))!="":
    var entry:Dictionary={"name":str(e.name).left(32),"level":int(_saved_number(e,"level",1.0,1.0,float(FISH_LEVEL_MAX)))}
    for k in ["mass","thrust","dur"]:
     if e.has(k):entry[k]=_saved_number(e,k,1.0,0.01,10000.0)
    if typeof(e.get("traits",[]))==TYPE_ARRAY:entry["traits"]=e.get("traits",[])
    if typeof(e.get("a",""))==TYPE_STRING and e.has("a"):entry["a"]=e.get("a")
    if typeof(e.get("b",""))==TYPE_STRING and e.has("b"):entry["b"]=e.get("b")
    if not aq_parsed.any(func(x):return str(x.name)==str(entry.name)):aq_parsed.append(entry)
  if not aq_parsed.is_empty():aquarium=aq_parsed
 _ensure_aquarium() # 旧存档无水族馆:草鱼Lv.1默认,融合鱼补入馆,现金不动
func save_game()->void:
 if test_mode:return
 var f=FileAccess.open("user://save.cfg",FileAccess.WRITE)
 if f:f.store_string(JSON.stringify({"version":SAVE_VERSION,"cash":cash,"best":best,"best_height":best_height,"launch":launch_lv,"boost":boost_lv,"cannon":cannon_lv,"fusions":fusions,"settings":settings,"achievements":achievements,"goals":claimed_goals,"daily_date":daily_date,"daily_done":daily_done,"started":game_started,"aquarium":aquarium,"fish":{"name":fish.name,"mass":fish.mass,"thrust":fish.thrust,"dur":fish.dur,"a":fish.a.to_html(),"b":fish.b.to_html(),"traits":fish.traits,"parents":fish.parents}}))

func toggle_pause()->void:
 if state==State.SETTINGS:
  settings_panel.visible=false;state=paused_from
  if state==State.MENU:menu_panel.visible=true
  return
 if state==State.PAUSED:
  state=paused_from;settings_panel.visible=false;return
 if state in [State.CHARGING,State.FLYING]:
  paused_from=state;state=State.SETTINGS;settings_panel.visible=true
 elif state in [State.READY,State.SETTLED]:
  paused_from=state;state=State.SETTINGS;settings_panel.visible=true

func confirm_reset_save()->void:
 var dialog=ConfirmationDialog.new();dialog.title="重置存档";dialog.dialog_text="现金、鱼和升级都会清空。确定重置吗？";add_child(dialog);dialog.confirmed.connect(func():
  cash=0;best=0;best_height=0;launch_lv=1;boost_lv=1;cannon_lv=1;fusions=0;achievements.clear();claimed_goals.clear();game_started=false;daily_done=false;_pre_daily_fish={};aquarium=[{"name":"草鱼","level":1}];fish=make_fish(FISH[GRASS_FISH_INDEX]);save_game();message="存档重置完成：草鱼，现金清零。"
 );dialog.popup_centered()

func set_setting(key:String,value:Variant)->void:
 settings[key]=value
 if key=="muted":
  muted=bool(value);var mute_bus=AudioServer.get_bus_index("Master")
  if mute_bus>=0:AudioServer.set_bus_volume_linear(mute_bus,0.0 if muted else float(settings.volume))
 if key=="language":language=str(value)
 if key=="fullscreen":DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if bool(value) else DisplayServer.WINDOW_MODE_WINDOWED)
 if key=="volume":
  var bus=AudioServer.get_bus_index("Master")
  if bus>=0: AudioServer.set_bus_volume_linear(bus,0.0 if muted else float(value))
 save_game()
 if key=="language":apply_language()

func apply_language()->void:
 if language=="EN":
  title_label.text="Cash $%d | Best %.1fm | Fish %s | %s"%[cash,best,fish.name,phase()]
  msg_label.text="Hold Space to charge, release to launch. J boosts in flight."
  launch_btn.text="Hold to charge / release to launch"
  boost_btn.text="Fart [J]"
  menu_logo.text="Fish Goes Up"
  menu_tagline.text="The fish is still underwater. The résumé is in orbit."
  var en=["Start","Daily Challenge"]
  for i in range(mini(en.size(),menu_buttons.size())):menu_buttons[i].text=en[i]
  var en_icons=["Aquarium","Medals","Settings","Help","Quit"]
  for i in range(mini(en_icons.size(),menu_icon_buttons.size())):menu_icon_buttons[i].text=en_icons[i]
 else:
  title_label.text="现金 $%d    最高 %.0fm    目标 %d/%d"%[cash,best_height,claimed_goals.size(),GOALS.size()]
  launch_btn.text="按住蓄力 / 松开发射";boost_btn.text="放屁推进 [J]"
  menu_logo.text="咸鱼飞升";menu_tagline.text="鱼还在水里，简历已经到星际了。"
  var zh=["开始游戏","每日挑战"]
  for i in range(mini(zh.size(),menu_buttons.size())):menu_buttons[i].text=zh[i]
  var zh_icons=["水族馆","成就","设置","说明","退出"]
  for i in range(mini(zh_icons.size(),menu_icon_buttons.size())):menu_icon_buttons[i].text=zh_icons[i]

func _is_base_fish(n:String)->bool:
 for d in FISH:
  if str(d.name)==n:return true
 return false
func _ensure_initial_fish()->void:
 # 初始鱼只保留草鱼:基础鱼非草鱼一律回草鱼;合成鱼是融合成长,不动
 if _is_base_fish(str(fish.get("name",""))) and str(fish.name)!="草鱼":fish=make_fish(FISH[GRASS_FISH_INDEX])
func begin_run()->void:
 # 开始游戏直达待发:无选鱼界面,初始鱼只有草鱼(融合鱼为成长保留)
 daily_active=false;_ensure_initial_fish();game_started=true;menu_panel.visible=false;state=State.READY;reset_round();save_game()
func choose_fish(index:int)->void:
 # 兼容旧调用:只接受草鱼,其余初始可选入口已删(拒绝不换鱼)
 if index!=GRASS_FISH_INDEX:return
 fish=make_fish(FISH[GRASS_FISH_INDEX]);menu_panel.visible=false;state=State.READY;reset_round();game_started=true;save_game()
func daily_angle_limit()->float:return float(28+int(_daily_seed()%25))
func _daily_seed()->int:return int(Time.get_date_dict_from_system().year)*10000+int(Time.get_date_dict_from_system().month)*100+int(Time.get_date_dict_from_system().day)
func start_daily()->void:
 var today=str(_daily_seed())
 if daily_date!=today:daily_date=today;daily_done=false
 daily_active=true;game_started=true;state=State.READY;menu_panel.visible=false
 save_game() # 先存(此时仍是原鱼),再换草鱼:中途退出不丢融合鱼
 _pre_daily_fish=fish.duplicate(true) if not _is_base_fish(str(fish.name)) else {}
 fish=make_fish(FISH[GRASS_FISH_INDEX]) # 每日挑战回退默认草鱼,不再随机其他鱼
 angle_target=minf(angle_target,daily_angle_limit());reset_round();message="每日挑战：草鱼，角度不得超过 %.0f°，本次金币翻倍。"%daily_angle_limit()
func rating_for(m:float,h:float)->String:
 var score=m+h*0.6
 return "S" if score>=5000.0 else ("A" if score>=1500.0 else ("B" if score>=350.0 else "C"))
func unlock_achievement(id:String)->void:
 if achievements.has(id):return
 achievements.append(id)
 for a in ACHIEVEMENTS:
  if a[0]==id:toast_label.text="成就解锁：%s"%a[1];toast_time=3.0;toast_label.visible=true;play_sfx("settle",0.0,1.3);break
 save_game()
func evaluate_progress(m:float,h:float,record:bool)->void:
 if not game_started:return
 unlock_achievement("launch")
 if h>=SEA_Y:unlock_achievement("surface")
 if h>=SEG_SURFACE_TOP:unlock_achievement("cloud")
 if h>=SEG_ATMO_TOP:unlock_achievement("moon")
 if h>=SEG_MOON_TOP:unlock_achievement("space")
 if m>=1000:unlock_achievement("m1000")
 if m>=5000:unlock_achievement("m5000")
 if record:unlock_achievement("record")
 if launch_lv>=8 or boost_lv>=8 or cannon_lv>=8:unlock_achievement("maxlv")
 for tr in fish.traits:
  if BAD_TRAITS.any(func(x):return x.n==tr):unlock_achievement("badcash");break
 for g in GOALS:
  var id=str(g[0]);var value=0.0;var key=str(g[4])
  if key=="distance":value=m
  elif key=="height":value=h
  elif key=="surface":value=1.0 if h>=SEA_Y else 0.0
  elif key=="cloud":value=1.0 if h>=SEG_SURFACE_TOP else 0.0
  elif key=="space":value=1.0 if h>=SEG_MOON_TOP else 0.0
  elif key=="fusions":value=float(fusions)
  if value>=float(g[3]) and not claimed_goals.has(id):
   claimed_goals.append(id);var reward=ECON_GOAL_BASE+int(float(g[3])*ECON_GOAL_RATE);cash+=reward;toast_label.text="目标完成：%s，奖金 $%d"%[g[1],reward];toast_time=3.2;toast_label.visible=true
 save_game()
func refresh_achievements()->void:
 var lines=PackedStringArray(["成就（本地模拟；可在此接入 GodotSteam 成就 API）："])
 for a in ACHIEVEMENTS:lines.append(("[完成] " if achievements.has(a[0]) else "[未完成] ")+a[1]+" — "+a[2])
 lines.append("\n里程碑 / 已领取：")
 for g in GOALS:lines.append(("[完成] " if claimed_goals.has(g[0]) else "[未完成] ")+g[1]+" — "+g[2]+" "+str(int(g[3]))+"（奖金 40 起）")
 achievement_label.text="\n".join(lines)
func show_achievements()->void:
 menu_panel.visible=false;refresh_achievements();achievement_panel.visible=true;state=State.ACHIEVEMENTS
func open_workbench(id:String)->void:
 if state in [State.MENU,State.FISH_SELECT,State.HELP,State.SETTINGS,State.PAUSED,State.ACHIEVEMENTS,State.AQUARIUM]:return
 if state==State.WORKBENCH and workbench_open_id==id:close_workbench();return
 if state!=State.WORKBENCH:workbench_from_state=state
 state=State.WORKBENCH;workbench_open_id=id
 fusion_panel.visible=id=="fusion";upgrade_panel.visible=id=="upgrade";backpack_panel.visible=id=="backpack";achievement_panel.visible=id=="achievement";aquarium_panel.visible=id=="aquarium"
 if id=="achievement":refresh_achievements()
 if id=="aquarium":aquarium_from_menu=false;aquarium_selected=str(fish.name) if not aquarium_entry(str(fish.name)).is_empty() else "草鱼";refresh_aquarium()
 workbench_bar.active_id=id;workbench_bar.queue_redraw()
func close_workbench()->void:
 fusion_panel.visible=false;upgrade_panel.visible=false;backpack_panel.visible=false;achievement_panel.visible=false;aquarium_panel.visible=false
 workbench_open_id="";workbench_bar.active_id="";workbench_bar.queue_redraw()
 state=workbench_from_state # 回到游戏:不重置角度/蓄力/状态
 if state==State.CHARGING and not Input.is_key_pressed(KEY_SPACE) and not launch_btn.button_pressed:release_charge()
func close_achievements()->void:
 if state==State.WORKBENCH:close_workbench()
 else:back_to_menu()
func back_to_menu()->void:
 achievement_panel.visible=false;help_panel.visible=false;aquarium_panel.visible=false;menu_panel.visible=true;state=State.MENU

# ===== 水族馆:查看已拥有鱼+花现金升级(初始唯一草鱼,未拥有锁定剪影不作初始可选) =====
func aquarium_entry(n:String)->Dictionary:
 for e in aquarium:
  if str(e.get("name",""))==n:return e
 return {}
func _ensure_aquarium()->void:
 if aquarium_entry("草鱼").is_empty():aquarium.insert(0,{"name":"草鱼","level":1})
 var fn=str(fish.get("name",""))
 if fn!="" and not _is_base_fish(fn) and aquarium_entry(fn).is_empty():
  aquarium.append({"name":fn,"level":1,"mass":fish.mass,"thrust":fish.thrust,"dur":fish.dur,"traits":fish.traits.duplicate(),"a":fish.a.to_html(),"b":fish.b.to_html()})
func fish_lv(n:String="")->int:
 var e=aquarium_entry(n if n!="" else str(fish.get("name","草鱼")))
 return int(e.get("level",1)) if not e.is_empty() else 1
func skill_max_uses()->int:
 return clampi(int(fish.get("skill_uses",SKILL_MAX_USES)),1,9)
func skill_duration_now()->float:
 return SKILL_DURATION+0.05*float(fish_lv()-1) # 等级持续+0.05s/级
func skill_thrust_factor()->float:
 return 1.0+0.04*float(fish_lv()-1) # 等级推力+4%/级
func fish_upgrade_cost(level:int)->int:
 return int(round(FISH_UPGRADE_BASE*pow(FISH_UPGRADE_GROWTH,float(level-1)))) if level<FISH_LEVEL_MAX else 0
func upgrade_fish(n:String)->bool:
 var e=aquarium_entry(n)
 if e.is_empty():return false
 var lv=int(e.get("level",1))
 if lv>=FISH_LEVEL_MAX:return false
 var cost=fish_upgrade_cost(lv)
 if cash<cost:return false # 钱不够不误扣,界面上方说明缺多少
 cash-=cost;e["level"]=lv+1;save_game();play_sfx("fusion",-2.0,1.2)
 message="%s 升级到 Lv.%d。"%[n,lv+1]
 if aquarium_panel!=null and aquarium_panel.visible:refresh_aquarium()
 return true
func open_aquarium()->void:
 aquarium_from_menu=true;menu_panel.visible=false;state=State.AQUARIUM
 aquarium_selected=str(fish.name) if not aquarium_entry(str(fish.name)).is_empty() else "草鱼"
 refresh_aquarium();aquarium_panel.visible=true
func close_aquarium()->void:
 aquarium_panel.visible=false
 if aquarium_from_menu:state=State.MENU;menu_panel.visible=true
 else:close_workbench()
func refresh_aquarium()->void:
 if aquarium_list==null:return
 aquarium_cash_label.text="现金 $%d"%cash
 for c in aquarium_list.get_children():c.queue_free()
 for e in aquarium:
  var en=str(e.name)
  var b=_button(aquarium_list,"%s Lv.%d%s"%[en,int(e.get("level",1))," · 出战" if en==str(fish.name) else ""],func():aquarium_selected=en;refresh_aquarium())
  b.custom_minimum_size=Vector2(318,52);b.alignment=HORIZONTAL_ALIGNMENT_LEFT
  if en==aquarium_selected:b.modulate=Color(1.25,1.25,1.25)
 for d in FISH:
  var dn=str(d.name)
  if dn=="草鱼" or not aquarium_entry(dn).is_empty():continue
  var lb=_button(aquarium_list,"？？？ · 未拥有",func():aquarium_selected=dn;refresh_aquarium())
  lb.custom_minimum_size=Vector2(318,52);lb.alignment=HORIZONTAL_ALIGNMENT_LEFT;lb.modulate=Color(0.75,0.82,0.88,0.8)
 var e=aquarium_entry(aquarium_selected)
 if e.is_empty(): # 未拥有:锁定剪影,不变成初始可选
  aquarium_fish_tex.texture=TEX_FISH;aquarium_fish_tex.modulate=Color(0.05,0.10,0.14,0.88)
  aquarium_name_label.text="？？？"
  aquarium_stats_label.text="状态：未拥有\n融合出新鱼后入馆查看/升级；未拥有鱼不能出战，初始鱼只有草鱼。"
  aquarium_upgrade_info.text="";aquarium_upgrade_btn.text="未拥有";aquarium_upgrade_btn.disabled=true
  return
 var lv=int(e.get("level",1))
 var stats:Dictionary=FISH[GRASS_FISH_INDEX] if aquarium_selected=="草鱼" else e
 if aquarium_selected==str(fish.name):stats=fish
 aquarium_fish_tex.texture=TEX_INITIAL_FISH if aquarium_selected=="草鱼" else TEX_FISH
 aquarium_fish_tex.modulate=Color.WHITE if aquarium_selected=="草鱼" else Color.WHITE.lerp(Color.html(str(e.get("a","8fa8bd"))),0.35)
 aquarium_name_label.text="%s Lv.%d%s"%[aquarium_selected,lv," · 出战中" if aquarium_selected==str(fish.name) else ""]
 var traits:Array=stats.get("traits",e.get("traits",[]))
 aquarium_stats_label.text="状态：已拥有\n推力 %.2f｜质量 %.2f｜耐久 %.0f\n词条：%s\n等级加成：放屁推力 +%d%%｜持续 +%.2fs｜回弹 +%.1f%%｜收益 +%d%%"%[float(stats.get("thrust",1.0)),float(stats.get("mass",1.0)),float(stats.get("dur",100.0)),"、".join(traits),(lv-1)*4,0.05*float(lv-1),1.5*float(lv-1),(lv-1)*2]
 if lv>=FISH_LEVEL_MAX:
  aquarium_upgrade_info.text="已满级。";aquarium_upgrade_btn.text="已满级 Lv.%d"%FISH_LEVEL_MAX;aquarium_upgrade_btn.disabled=true
 else:
  var cost=fish_upgrade_cost(lv)
  aquarium_upgrade_btn.text="升级 Lv.%d → Lv.%d · $%d"%[lv,lv+1,cost]
  if cash<cost:
   aquarium_upgrade_info.text="现金 $%d，还差 $%d 才能升级（不会扣钱）。"%[cash,cost-cash]
   aquarium_upgrade_btn.disabled=true
  else:
   aquarium_upgrade_info.text="下一级：推力+4%%｜持续+0.05s｜回弹+1.5%%｜收益+2%%"
   aquarium_upgrade_btn.disabled=false

func build_ui()->void:
 ui=CanvasLayer.new();add_child(ui)
 var root=Control.new();var th=Theme.new();th.default_font=CN_FONT;th.default_font_size=15;root.theme=th;root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);ui.add_child(root)
 var sb=StyleBoxFlat.new();sb.bg_color=Color(0.03,0.30,0.40,0.30);sb.set_border_width_all(0);sb.set_corner_radius_all(16);sb.set_content_margin_all(14);sb.shadow_color=Color(0,0,0,0.12);sb.shadow_size=6;sb.shadow_offset=Vector2(0,3) # 深色玻璃:白雾/天空上白字可读,仍透明无边框
 th.set_stylebox("panel","PanelContainer",sb)
 var bn=StyleBoxFlat.new();bn.bg_color=Color(0.03,0.30,0.40,0.32);bn.set_border_width_all(0);bn.set_corner_radius_all(16);bn.set_content_margin_all(8);bn.shadow_color=Color(0,0,0,0.12);bn.shadow_size=6;bn.shadow_offset=Vector2(0,3)
 var bh=bn.duplicate() as StyleBoxFlat;bh.bg_color=Color(0.03,0.34,0.44,0.45)
 var bp=bn.duplicate() as StyleBoxFlat;bp.bg_color=Color(0.16,0.45,0.95,0.55)
 var bd=bn.duplicate() as StyleBoxFlat;bd.bg_color=Color(0.03,0.30,0.40,0.16)
 th.set_stylebox("normal","Button",bn);th.set_stylebox("hover","Button",bh);th.set_stylebox("pressed","Button",bp);th.set_stylebox("disabled","Button",bd);th.set_stylebox("focus","Button",StyleBoxEmpty.new())
 th.set_color("font_color","Button",Color(0.94,0.97,1));th.set_color("font_disabled_color","Button",Color(0.78,0.85,0.90,0.55))
 th.set_color("font_color","Label",Color(0.93,0.97,1))
 th.set_color("font_shadow_color","Label",Color(0.02,0.10,0.16,0.80));th.set_constant("shadow_offset_x","Label",0);th.set_constant("shadow_offset_y","Label",1)
 th.set_color("font_shadow_color","Button",Color(0.02,0.10,0.16,0.80));th.set_constant("shadow_offset_x","Button",0);th.set_constant("shadow_offset_y","Button",1)
 var panel=PanelContainer.new();hud_top=panel;panel.position=Vector2(14,12);panel.size=Vector2(300,50);root.add_child(panel)
 var col=VBoxContainer.new();panel.add_child(col)
 var heading=Label.new();heading.visible=false;col.add_child(heading)
 title_label=Label.new();title_label.add_theme_font_size_override("font_size",17);col.add_child(title_label);info_label=Label.new();info_label.visible=false;col.add_child(info_label)
 upgrade_panel=PanelContainer.new();upgrade_panel.position=Vector2(792,92);upgrade_panel.size=Vector2(386,330);root.add_child(upgrade_panel)
 var right_col=VBoxContainer.new();upgrade_panel.add_child(right_col)
 var uh=Label.new();uh.text="发射器进化";uh.add_theme_font_size_override("font_size",23);right_col.add_child(uh)
 upgrade_buttons.launch=_button(right_col,"",func():upgrade("launch"));upgrade_buttons.boost=_button(right_col,"",func():upgrade("boost"));upgrade_buttons.cannon=_button(right_col,"",func():upgrade("cannon"))
 _button(right_col,"设置 / 暂停 [Esc/P]",func():close_workbench();toggle_pause())
 _button(right_col,"关闭（返回游戏）",close_workbench);upgrade_panel.visible=false
 fusion_panel=PanelContainer.new();fusion_panel.position=Vector2(778,92);fusion_panel.size=Vector2(400,420);root.add_child(fusion_panel)
 var fusion_col=VBoxContainer.new();fusion_panel.add_child(fusion_col)
 var fh2=Label.new();fh2.text="鱼类融合";fh2.add_theme_font_size_override("font_size",23);fusion_col.add_child(fh2)
 var fusion_scroll=ScrollContainer.new();fusion_scroll.custom_minimum_size=Vector2(360,250);fusion_col.add_child(fusion_scroll)
 fusion_info_label=Label.new();fusion_info_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;fusion_info_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;fusion_scroll.add_child(fusion_info_label)
 fusion_btn=_button(fusion_col,"融合",fuse)
 _button(fusion_col,"关闭（返回游戏）",close_workbench);fusion_panel.visible=false
 backpack_panel=PanelContainer.new();backpack_panel.position=Vector2(778,92);backpack_panel.size=Vector2(400,420);root.add_child(backpack_panel)
 var backpack_col=VBoxContainer.new();backpack_panel.add_child(backpack_col)
 var bh2=Label.new();bh2.text="背包";bh2.add_theme_font_size_override("font_size",23);backpack_col.add_child(bh2)
 var backpack_scroll=ScrollContainer.new();backpack_scroll.custom_minimum_size=Vector2(360,280);backpack_col.add_child(backpack_scroll)
 backpack_label=Label.new();backpack_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;backpack_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;backpack_scroll.add_child(backpack_label)
 _button(backpack_col,"关闭（返回游戏）",close_workbench);backpack_panel.visible=false
 var bottom=PanelContainer.new();hud_bottom=bottom;bottom.position=Vector2(14,604);bottom.size=Vector2(1252,104);root.add_child(bottom)
 var bc=VBoxContainer.new();bc.add_theme_constant_override("separation",4);bottom.add_child(bc);msg_label=Label.new();msg_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;msg_label.add_theme_font_size_override("font_size",14);msg_label.modulate=Color(1,1,1,0.88);bc.add_child(msg_label)
 var row=HBoxContainer.new();bc.add_child(row);angle_label=Label.new();angle_label.custom_minimum_size=Vector2(130,34);row.add_child(angle_label)
 charge_bar=ProgressBar.new();charge_bar.max_value=1;charge_bar.show_percentage=false;charge_bar.custom_minimum_size=Vector2(300,26);row.add_child(charge_bar)
 var charge_bg=StyleBoxFlat.new();charge_bg.bg_color=Color(1,1,1,0.18);charge_bg.set_corner_radius_all(10);charge_bar.add_theme_stylebox_override("background",charge_bg)
 charge_fill_style=StyleBoxFlat.new();charge_fill_style.bg_color=Color("#e8b557");charge_fill_style.set_corner_radius_all(10);charge_bar.add_theme_stylebox_override("fill",charge_fill_style)
 launch_btn=Button.new();launch_btn.text="按住蓄力 / 松开发射";launch_btn.custom_minimum_size=Vector2(210,40);launch_btn.button_down.connect(start_charge);launch_btn.button_up.connect(release_charge);row.add_child(launch_btn)
 boost_btn=Button.new();boost_btn.text="放屁推进 [J] 剩3次";boost_btn.custom_minimum_size=Vector2(180,40);boost_btn.pressed.connect(use_boost);row.add_child(boost_btn)
 for i in range(SKILL_MAX_USES): # 剩余次数充能点:透明无边框
  var dot=Panel.new();dot.custom_minimum_size=Vector2(14,14);dot.size_flags_vertical=Control.SIZE_SHRINK_CENTER
  var ds=StyleBoxFlat.new();ds.bg_color=Color(0.35,0.90,0.80,0.95);ds.set_border_width_all(0);ds.set_corner_radius_all(7)
  dot.add_theme_stylebox_override("panel",ds);row.add_child(dot);skill_dots.append(dot)
 _button(row,"再来一发 [R]",reset_round) # 角度改由弧形仪表拖动,删除角度+/-大按钮
 var help=Label.new();help.text="拖左侧直条调角 · 空格蓄力 · J 放屁推进";help.position=Vector2(18,548);help.add_theme_font_size_override("font_size",13);help.visible=false;root.add_child(help)
 angle_dial=ANGLE_DIAL_SCRIPT.new();angle_dial.font=CN_FONT;root.add_child(angle_dial)
 angle_dial.angle_changed.connect(func(v:float):
  angle_target=v
  if absf(v-_angle_sfx_last)>=3.0: _angle_sfx_last=v; play_sfx("click",-13.0,0.75+v/78.0*0.65))
 workbench_bar=WORKBENCH_SCRIPT.new();workbench_bar.font=CN_FONT;workbench_bar.position=Vector2(1196,12);root.add_child(workbench_bar)
 workbench_bar.entry_pressed.connect(open_workbench)
 result_panel=PanelContainer.new();result_panel.position=Vector2(340,170);result_panel.size=Vector2(600,272);root.add_child(result_panel)
 var result_box=VBoxContainer.new();result_panel.add_child(result_box);result_label=Label.new();result_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;result_box.add_child(result_label)
 result_button=_button(result_box,"再来一发",reset_round);result_button.visible=false;result_panel.visible=false # P2删重复再来一发,只留底部[R]
 settings_panel=PanelContainer.new();settings_panel.position=Vector2(430,96);settings_panel.size=Vector2(420,460);root.add_child(settings_panel)
 var sc=VBoxContainer.new();settings_panel.add_child(sc);var st=Label.new();st.text="设置 / 暂停";st.add_theme_font_size_override("font_size",24);sc.add_child(st)
 var vol_label=Label.new();vol_label.text="音量（Master 总线）";sc.add_child(vol_label)
 settings_volume=HSlider.new();settings_volume.min_value=0;settings_volume.max_value=1;settings_volume.step=0.01;settings_volume.value=float(settings.volume);settings_volume.value_changed.connect(func(v):set_setting("volume",v));sc.add_child(settings_volume)
 settings_shake=CheckButton.new();settings_shake.text="震屏反馈";settings_shake.button_pressed=bool(settings.shake);settings_shake.toggled.connect(func(v):set_setting("shake",v));sc.add_child(settings_shake)
 settings_trajectory=CheckButton.new();settings_trajectory.text="轨迹预测";settings_trajectory.button_pressed=bool(settings.trajectory);settings_trajectory.toggled.connect(func(v):set_setting("trajectory",v));sc.add_child(settings_trajectory)
 settings_particles=CheckButton.new();settings_particles.text="粒子效果";settings_particles.button_pressed=bool(settings.particles);settings_particles.toggled.connect(func(v):set_setting("particles",v));sc.add_child(settings_particles)
 var mute_button=CheckButton.new();mute_button.text="静音";mute_button.button_pressed=muted;mute_button.toggled.connect(func(v):set_setting("muted",v));sc.add_child(mute_button)
 var fs_button=CheckButton.new();fs_button.text="全屏";fs_button.button_pressed=bool(settings.get("fullscreen",false));fs_button.toggled.connect(func(v):set_setting("fullscreen",v));sc.add_child(fs_button)
 var lang_button=OptionButton.new();lang_button.add_item("中文预留",0);lang_button.add_item("English UI",1);lang_button.select(1 if language=="EN" else 0);lang_button.item_selected.connect(func(i):set_setting("language","EN" if i==1 else "中"));sc.add_child(lang_button)
 var instructions=Label.new();instructions.text="放屁推进水下推力低、半空标准、高空更高，冷却 2.6 秒。词条会改变飞行、金币与弹跳。";instructions.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(instructions)
 _button(sc,"继续游戏 / 关闭设置",toggle_pause)
 _button(sc,"重置存档…",confirm_reset_save)
 settings_panel.visible=false
 # 简化开始界面(2026-12-30):无大面板/透明无边框/右侧留白,左草鱼+弹弓展示;
 # 只留核心入口(开始游戏+每日挑战)+必要功能小入口(成就/设置/说明/退出),删继续/选鱼/冗余数据
 menu_panel=PanelContainer.new();menu_panel.position=Vector2(716,70);menu_panel.size=Vector2(420,380);menu_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new());root.add_child(menu_panel) # QA P1:y118->70,底排按钮不再半埋沙面
 var mc=VBoxContainer.new();mc.add_theme_constant_override("separation",11);menu_panel.add_child(mc)
 menu_logo=Label.new();menu_logo.text="咸鱼飞升";menu_logo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;menu_logo.add_theme_font_size_override("font_size",58);menu_logo.add_theme_color_override("font_color",Color(0.92,0.99,1.0));menu_logo.add_theme_color_override("font_shadow_color",Color(0.02,0.20,0.28,0.9));mc.add_child(menu_logo) # 深海底浅字
 menu_tagline=Label.new();menu_tagline.text="鱼还在水里，简历已经到星际了。";menu_tagline.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;menu_tagline.modulate=Color(0.82,0.95,0.98,0.95);menu_tagline.add_theme_font_size_override("font_size",16);mc.add_child(menu_tagline) # 副标题在深海里,浅青字
 var menu_spacer=Control.new();menu_spacer.custom_minimum_size=Vector2(1,8);mc.add_child(menu_spacer)
 var start_btn=_button(mc,"开始游戏",begin_run);start_btn.custom_minimum_size=Vector2(340,64);start_btn.add_theme_font_size_override("font_size",24);start_btn.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
 var start_style=StyleBoxFlat.new();start_style.bg_color=Color(0.08,0.60,0.62,0.72);start_style.set_border_width_all(0);start_style.set_corner_radius_all(18);start_style.shadow_color=Color(0,0,0,0.18);start_style.shadow_size=8;start_style.shadow_offset=Vector2(0,3)
 start_btn.add_theme_stylebox_override("normal",start_style)
 var start_hover=start_style.duplicate() as StyleBoxFlat;start_hover.bg_color=Color(0.10,0.68,0.68,0.85);start_btn.add_theme_stylebox_override("hover",start_hover)
 menu_buttons.append(start_btn)
 var daily_btn=_button(mc,"每日挑战",start_daily);daily_btn.custom_minimum_size=Vector2(340,48)
 var daily_style=StyleBoxFlat.new();daily_style.bg_color=Color(0.03,0.32,0.42,0.45);daily_style.set_border_width_all(0);daily_style.set_corner_radius_all(16);daily_btn.add_theme_stylebox_override("normal",daily_style);daily_btn.add_theme_font_size_override("font_size",18);daily_btn.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
 menu_buttons.append(daily_btn)
 menu_fish_label=Label.new();menu_fish_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;menu_fish_label.modulate=Color(1,1,1,0.88);menu_fish_label.add_theme_font_size_override("font_size",14);mc.add_child(menu_fish_label)
 var icon_row=HBoxContainer.new();icon_row.alignment=BoxContainer.ALIGNMENT_CENTER;icon_row.add_theme_constant_override("separation",8);mc.add_child(icon_row)
 menu_icon_buttons.append(_button(icon_row,"水族馆",open_aquarium))
 menu_icon_buttons.append(_button(icon_row,"成就",show_achievements))
 menu_icon_buttons.append(_button(icon_row,"设置",func():menu_panel.visible=false;paused_from=State.MENU;state=State.SETTINGS;settings_panel.visible=true))
 menu_icon_buttons.append(_button(icon_row,"说明",func():menu_panel.visible=false;state=State.HELP;help_panel.visible=true))
 menu_icon_buttons.append(_button(icon_row,"退出",func():get_tree().quit()))
 for ib in menu_icon_buttons:ib.custom_minimum_size=Vector2(72,42);ib.add_theme_font_size_override("font_size",15)
 achievement_panel=PanelContainer.new();achievement_panel.position=Vector2(270,72);achievement_panel.size=Vector2(740,500);root.add_child(achievement_panel)
 var ac=VBoxContainer.new();achievement_panel.add_child(ac);var ah=Label.new();ah.text="成就与里程碑目标";ah.add_theme_font_size_override("font_size",24);ac.add_child(ah)
 var ach_scroll=ScrollContainer.new();ach_scroll.custom_minimum_size=Vector2(700,400);ac.add_child(ach_scroll)
 achievement_label=Label.new();achievement_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;achievement_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;ach_scroll.add_child(achievement_label)
 _button(ac,"关闭（返回游戏 / 主菜单）",close_achievements);achievement_panel.visible=false
 help_panel=PanelContainer.new();help_panel.position=Vector2(350,230);help_panel.size=Vector2(580,250);root.add_child(help_panel)
 var hc=VBoxContainer.new();help_panel.add_child(hc);var hl=Label.new();hl.text="操作说明\n键盘：←/→或 A/D 调角度，按住 Space 蓄力，松开发射；飞行中 J 放屁推进；P/Esc 暂停。\n手柄：左摇杆调角度，A 蓄力/发射，B 放屁推进，Start 暂停。\n触屏：拖动左侧垂直角度条调角度，底部蓄力/放屁推进，顶部工作台开菜单。";hl.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;hc.add_child(hl);_button(hc,"返回",func():help_panel.visible=false;menu_panel.visible=true;state=State.MENU);help_panel.visible=false
 # 水族馆面板:横版水槽(雾/水光/海草礁石,无3D云),左鱼卡右详情,透明无边框
 aquarium_panel=PanelContainer.new();aquarium_panel.position=Vector2(90,52);aquarium_panel.size=Vector2(1100,616)
 var aq_style=StyleBoxFlat.new();aq_style.bg_color=Color(0.04,0.34,0.44,0.78);aq_style.set_border_width_all(0);aq_style.set_corner_radius_all(20);aq_style.set_content_margin_all(18)
 aquarium_panel.add_theme_stylebox_override("panel",aq_style);root.add_child(aquarium_panel)
 var aq_row=HBoxContainer.new();aq_row.add_theme_constant_override("separation",18);aquarium_panel.add_child(aq_row)
 var aq_left=VBoxContainer.new();aq_left.custom_minimum_size=Vector2(330,0);aq_left.add_theme_constant_override("separation",10);aq_row.add_child(aq_left)
 var aq_title=Label.new();aq_title.text="水族馆";aq_title.add_theme_font_size_override("font_size",30);aq_left.add_child(aq_title)
 aquarium_cash_label=Label.new();aquarium_cash_label.add_theme_font_size_override("font_size",17);aq_left.add_child(aquarium_cash_label)
 var aq_scroll=ScrollContainer.new();aq_scroll.custom_minimum_size=Vector2(330,400);aq_left.add_child(aq_scroll)
 aq_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 aq_scroll.get_v_scroll_bar().modulate=Color(1,1,1,0.32) # P2滚动条弱化
 aquarium_list=VBoxContainer.new();aquarium_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;aquarium_list.add_theme_constant_override("separation",8);aq_scroll.add_child(aquarium_list)
 _button(aq_left,"返回",close_aquarium)
 var aq_right=VBoxContainer.new();aq_right.size_flags_horizontal=Control.SIZE_EXPAND_FILL;aq_right.add_theme_constant_override("separation",8);aq_row.add_child(aq_right)
 var tank=Control.new();tank.custom_minimum_size=Vector2(680,292);tank.clip_contents=true;aq_right.add_child(tank)
 var tank_bg=Panel.new();tank_bg.position=Vector2.ZERO;tank_bg.size=Vector2(680,292)
 var tank_style=StyleBoxFlat.new();tank_style.bg_color=Color(0.22,0.66,0.72,0.42);tank_style.set_border_width_all(0);tank_style.set_corner_radius_all(18)
 tank_bg.add_theme_stylebox_override("panel",tank_style);tank.add_child(tank_bg)
 var tank_fog=TextureRect.new();tank_fog.texture=TEX_FOG_SOFT;tank_fog.position=Vector2(0,-40);tank_fog.size=Vector2(680,300);tank_fog.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;tank_fog.stretch_mode=TextureRect.STRETCH_SCALE;tank_fog.modulate=Color(1,1,1,0.45);tank.add_child(tank_fog)
 var tank_kelp=TextureRect.new();tank_kelp.texture=TEX_KELP;tank_kelp.position=Vector2(26,104);tank_kelp.size=Vector2(104,188);tank_kelp.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;tank_kelp.stretch_mode=TextureRect.STRETCH_SCALE;tank_kelp.modulate=Color(0.55,0.78,0.74,0.50);tank.add_child(tank_kelp)
 var tank_reef=TextureRect.new();tank_reef.texture=TEX_REEF;tank_reef.position=Vector2(496,178);tank_reef.size=Vector2(176,122);tank_reef.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;tank_reef.stretch_mode=TextureRect.STRETCH_SCALE;tank_reef.modulate=Color(1,1,1,0.60);tank.add_child(tank_reef)
 var tank_kelp2=TextureRect.new();tank_kelp2.texture=TEX_KELP;tank_kelp2.position=Vector2(596,84);tank_kelp2.size=Vector2(84,208);tank_kelp2.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;tank_kelp2.stretch_mode=TextureRect.STRETCH_SCALE;tank_kelp2.modulate=Color(0.55,0.78,0.74,0.36);tank.add_child(tank_kelp2)
 aquarium_fish_tex=TextureRect.new();aquarium_fish_tex.texture=TEX_INITIAL_FISH;aquarium_fish_tex.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;aquarium_fish_tex.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;aquarium_fish_tex.position=Vector2(170,42);aquarium_fish_tex.size=Vector2(340,200);aquarium_fish_tex.pivot_offset=Vector2(170,100);tank.add_child(aquarium_fish_tex)
 aquarium_name_label=Label.new();aquarium_name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;aquarium_name_label.add_theme_font_size_override("font_size",28);aq_right.add_child(aquarium_name_label)
 aquarium_stats_label=Label.new();aquarium_stats_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;aquarium_stats_label.add_theme_font_size_override("font_size",16);aq_right.add_child(aquarium_stats_label)
 aquarium_upgrade_info=Label.new();aquarium_upgrade_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;aquarium_upgrade_info.modulate=Color(1,0.88,0.60);aq_right.add_child(aquarium_upgrade_info)
 aquarium_upgrade_btn=_button(aq_right,"升级",func():upgrade_fish(aquarium_selected));aquarium_upgrade_btn.custom_minimum_size=Vector2(340,52);aquarium_upgrade_btn.add_theme_font_size_override("font_size",19);aquarium_upgrade_btn.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
 aquarium_panel.visible=false
 toast_label=Label.new();toast_label.position=Vector2(430,80);toast_label.size=Vector2(420,52);toast_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;toast_label.add_theme_font_size_override("font_size",19);toast_label.add_theme_color_override("font_shadow_color",Color(0.02,0.10,0.16,0.85));toast_label.visible=false;root.add_child(toast_label)

func _button(parent:Node,text_value:String,callback:Callable)->Button:
 var b=Button.new();b.text=text_value;b.custom_minimum_size=Vector2(130,38);b.pressed.connect(callback);parent.add_child(b);return b
func update_ui()->void:
 title_label.text=("Cash $%d   Best %.0fm"%[cash,best_height] if language=="EN" else "现金 $%d    最高 %.0fm"%[cash,best_height]) # 距离只留中央km一处
 info_label.text="载荷：%s｜炮膛 Lv.%d 屁力 Lv.%d %s Lv.%d\n质量 %.2f 推力 %.2f 耐久 %.0f\n词条：%s\n目标：%d / %d 已完成"%[fish.name,launch_lv,boost_lv,launcher_name(),cannon_lv,fish.mass,fish.thrust,fish.dur,"、".join(fish.traits),claimed_goals.size(),GOALS.size()]
 msg_label.text=message;angle_label.text="放屁 剩%d次%s"%[skill_uses_left," 推进中!" if skill_time>0.0 else (" 冷却%.0fs"%ceilf(skill_cd) if skill_cd>0.0 else (" 用完" if skill_uses_left<=0 else " 就绪"))];charge_bar.value=charge # 角度只留左侧条一处
 charge_bar.tooltip_text="弱 0–72%｜甜点 72–88%（+12%）｜过载 90%+（速度惩罚）"
 var zone=2 if charge>0.90 else (1 if charge>=0.72 and charge<=0.88 else 0)
 if zone!=charge_zone:
  charge_zone=zone
  charge_fill_style.bg_color=Color("#47d8a5") if zone==1 else (Color("#ee6969") if zone==2 else Color("#e8b557"))
 var names={"launch":"炮膛","boost":"屁力","cannon":launcher_name()}
 for k in ["launch","boost","cannon"]:
  var level=launch_lv if k=="launch" else boost_lv if k=="boost" else cannon_lv;var cost=upgrade_cost(k,level)
  var preview=["发射速度 +12%/级","放屁推力 +13%/级",("进化→%s 速度+6%% 奖励+7%%"%launcher_name(cannon_lv+1)) if cannon_lv<8 else "最终形态"][ ["launch","boost","cannon"].find(k) ]
  upgrade_buttons[k].text="%s Lv.%d  %s"%[names[k],level,"MAX" if level>=8 else ("$%d → %s"%[cost,preview])];upgrade_buttons[k].disabled=level>=8 or cash<cost or state in [State.FLYING,State.CHARGING,State.PAUSED,State.SETTINGS] or (state==State.WORKBENCH and workbench_from_state in [State.FLYING,State.CHARGING])
 fusion_btn.text="融合鱼类 $%d"%fusion_cost();fusion_btn.disabled=cash<fusion_cost() or state in [State.FLYING,State.CHARGING,State.PAUSED,State.SETTINGS] or (state==State.WORKBENCH and workbench_from_state in [State.FLYING,State.CHARGING])
 launch_btn.disabled=state in [State.FLYING,State.PAUSED,State.SETTINGS,State.MENU,State.FISH_SELECT,State.ACHIEVEMENTS,State.HELP,State.WORKBENCH,State.AQUARIUM];boost_btn.text="放屁推进 %s"%("推进中!" if skill_time>0.0 else ("冷却 %.1fs"%skill_cd if skill_cd>0.0 else ("用完 0次" if skill_uses_left<=0 else "[J] 剩%d次"%skill_uses_left)));boost_btn.disabled=state!=State.FLYING or skill_cd>0.0 or skill_time>0.0 or skill_uses_left<=0 or trap_stopped or pos.y<=FLOOR_Y+1.0
 for i in range(skill_dots.size()):(skill_dots[i].get_theme_stylebox("panel") as StyleBoxFlat).bg_color=Color(0.35,0.90,0.80,0.95) if i<skill_uses_left else Color(1,1,1,0.15)
 result_button.disabled=state!=State.SETTLED
 settings_panel.visible=state in [State.PAUSED,State.SETTINGS]
 if state==State.PAUSED: msg_label.text="已暂停。"
 hud_top.visible=state in [State.READY,State.CHARGING,State.FLYING,State.SETTLED,State.WORKBENCH]
 hud_bottom.visible=hud_top.visible # 菜单/说明/成就态不露现金条与蓄力底栏
 if menu_fish_label!=null:menu_fish_label.text=("出战：%s Lv.%d"%[fish.name,fish_lv()] if language!="EN" else "Fish: %s Lv.%d"%[fish.name,fish_lv()])
 if state==State.MENU:menu_panel.visible=true
 angle_dial.visible=state in [State.READY,State.CHARGING,State.WORKBENCH] # P2结算时隐藏角度条
 angle_dial.interactive=state in [State.READY,State.CHARGING]
 if cannon_lv<=2: # 弹弓/投石机:转盘以叉柄轴心为圆心,弧带在叉外一圈,随瞄准扇区适配
  angle_dial.pivot_screen=screen_point(Vector2(0,FLOOR_Y))+Vector2(0,-58);angle_dial.radius=154.0 if cannon_lv==1 else 144.0
 else: # 大炮/高科技:转盘外移至炮身右侧外侧,不贴炮管不遮主体
  angle_dial.pivot_screen=screen_point(Vector2(0,FLOOR_Y))+Vector2(185,8);angle_dial.radius=86.0
 angle_dial.angle_deg=angle;angle_dial.max_angle=daily_angle_limit() if daily_active else 78.0;angle_dial.queue_redraw()
 workbench_bar.visible=state in [State.READY,State.CHARGING,State.FLYING,State.SETTLED,State.WORKBENCH]
 workbench_bar.modulate=Color(1,1,1,0.78) if state==State.FLYING else Color.WHITE # P1飞行中右栏仍可读(原0.35白字发飘)
 toast_label.add_theme_color_override("font_color",Color(0.03,0.27,0.36) if camera_world.y<540.0 else Color(1,1,1)) # P1结算目标行浅天可读
 toast_label.add_theme_color_override("font_shadow_color",Color(1,1,1,0.75) if camera_world.y<540.0 else Color(0.02,0.10,0.16,0.85))
 if fusion_panel.visible:fusion_info_label.text="当前载荷：%s\n词条：%s\n融合次数：%d｜下次融合 $%d\n两条鱼融合，随机继承/新增好坏词条，直接改变飞行。%s"%[fish.name,"、".join(fish.traits),fusions,fusion_cost(),("\n"+last_fusion_text) if last_fusion_text!="" else ""]
 if backpack_panel.visible:backpack_label.text="现金 $%d\n载荷鱼：%s Lv.%d（质量 %.2f 推力 %.2f 耐久 %.0f）\n词条：%s\n技能：放屁推进（冷却 %.1fs）\n炮膛 Lv.%d｜屁力 Lv.%d｜%s Lv.%d\n融合次数：%d｜最远 %.1fm｜最高 %.1fm"%[cash,fish.name,fish_lv(),fish.mass,fish.thrust,fish.dur,"、".join(fish.traits),skill_cd,launch_lv,boost_lv,launcher_name(),cannon_lv,fusions,best,best_height]

func screen_point(world:Vector2)->Vector2:
 return Vector2(255+(world.x-camera_world.x)*WORLD_SCALE*cam_zoom,360-(world.y-camera_world.y)*WORLD_SCALE*cam_zoom)
func _smooth(a:float,b:float,x:float)->float:
 var t=clampf((x-a)/(b-a),0.0,1.0);return t*t*(3.0-2.0*t)
func _alt_color(h:float)->Color:
 # 八段连续渐变:A清透夏日海边保留,深海段幽暗蓝绿->浅海明亮蓝绿->海面清透->半空浅天柔雾->高空深蓝->大气层蓝紫->月球暗蓝->宇宙深空
 var stops=[[-60.0,Color("#062f42")],[-12.0,Color("#0d4a5e")],[20.0,Color("#116173")],[45.0,Color("#177a94")],
  [75.0,Color("#2b9db0")],[100.0,Color("#4fbcc4")],[105.0,Color("#63c6cf")],[112.0,Color("#d8f0f0")],
  [150.0,Color("#b9e6f2")],[220.0,Color("#8fd0ec")],[320.0,Color("#6fb6e4")],[420.0,Color("#4f96d4")],
  [500.0,Color("#3d7cc0")],[590.0,Color("#33549c")],[680.0,Color("#2a3a7e")],[790.0,Color("#1c2a5e")],
  [900.0,Color("#101a3d")],[1100.0,Color("#070d24")],[1500.0,Color("#04060f")]]
 if h<=stops[0][0]:return stops[0][1]
 for i in range(stops.size()-1):
  if h<=stops[i+1][0]:
   var t=(h-stops[i][0])/(stops[i+1][0]-stops[i][0])
   return (stops[i][1] as Color).lerp(stops[i+1][1],t)
 return stops[-1][1]
func _draw_smooth_background(cam_y: float) -> void:
 var bands := 180
 var band_h := 720.0 / float(bands)
 for i in range(bands):
  var y0 := float(i) * band_h
  draw_rect(Rect2(0.0, y0, 1280.0, band_h + 0.8), _alt_color(cam_y + (360.0 - y0 - band_h * 0.5) / WORLD_SCALE))
func _tile(tex:Texture2D,y_top:float,height:float,parallax:float,alpha:float)->void:
 if alpha<=0.01 or y_top>740.0 or y_top+height<-20.0:return
 var w=height*float(tex.get_width())/float(tex.get_height())
 var off=-fposmod(camera_world.x*WORLD_SCALE*parallax,w)
 var x=off-w
 var tile_i:=0
 while x<1280.0:
  if tile_i%2==1: # 镜像平铺:雾/过渡贴图左右边不硬切
   draw_set_transform(Vector2(x+w,y_top),0.0,Vector2(-1,1))
   draw_texture_rect(tex,Rect2(0,0,w,height),false,Color(1,1,1,alpha))
   draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
  else:
   draw_texture_rect(tex,Rect2(x,y_top,w,height),false,Color(1,1,1,alpha))
  x+=w;tile_i+=1
func _tile_below(tex:Texture2D,y_top:float,height:float,parallax:float,alpha:float,clip_y:float)->void:
 # 只绘制 clip_y 以下部分（海底剪影不得冒出海面）
 var bottom=y_top+height
 if alpha<=0.01 or bottom<=clip_y or clip_y>740.0:return
 var w=height*float(tex.get_width())/float(tex.get_height())
 var src_y=float(tex.get_height())*clampf((clip_y-y_top)/height,0.0,1.0)
 var off=-fposmod(camera_world.x*WORLD_SCALE*parallax,w)
 var x=off-w
 while x<1280.0:
  draw_texture_rect_region(tex,Rect2(x,clip_y,w,bottom-clip_y),Rect2(0,src_y,float(tex.get_width()),float(tex.get_height())-src_y),Color(1,1,1,alpha))
  x+=w
func _sprite(tex:Texture2D,center:Vector2,size:Vector2,pivot:Vector2,rot:float,tint:Color)->void:
 draw_set_transform(center+draw_offset,rot,Vector2.ONE)
 draw_texture_rect(tex,Rect2(-pivot.x*size.x,-pivot.y*size.y,size.x,size.y),false,tint)
 draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

# ===== 大地图四层: L4远景贴图(_tile慢视差crossfade) / L3中景chunk道具(0.55视差) / L1近景真3D精灵(1:1) / L2前景碎片(1.2视差) =====
func chunk_index(h: float) -> int:
 return int(floor(h / CHUNK_SIZE))
func visible_chunks() -> Array[int]:
 var cam_chunk: int = chunk_index(camera_world.y)
 var chunks: Array[int] = []
 for offset: int in range(-1, 2):
  chunks.append(cam_chunk + offset)
 return chunks
func _hash01(a: int, b: int) -> float:
 var value: float = sin(float(a) * 127.1 + float(b) * 311.7) * 43758.5453123
 return value - floor(value)
func biome_weights(h: float) -> Dictionary:
 # 八段Biome权重(深海/浅海/海面/半空/高空/大气层/月球/宇宙),边界居中平滑混合,权重和恒=1无硬切
 var s1 := _smooth(SEG_DEEP_TOP - 18.0, SEG_DEEP_TOP + 18.0, h) # 深海->浅海 45m
 var s2 := _smooth(SEA_Y - 16.0, SEA_Y + 16.0, h) # 浅海->海面 105m
 var s3 := _smooth(SEG_SURFACE_TOP - 28.0, SEG_SURFACE_TOP + 28.0, h) # 海面->半空 150m
 var s4 := _smooth(SEG_LOWAIR_TOP - 55.0, SEG_LOWAIR_TOP + 55.0, h) # 半空->高空 320m
 var s5 := _smooth(SEG_HIGHAIR_TOP - 60.0, SEG_HIGHAIR_TOP + 60.0, h) # 高空->大气层 500m
 var s6 := _smooth(SEG_ATMO_TOP - 70.0, SEG_ATMO_TOP + 70.0, h) # 大气层->月球 680m
 var s7 := _smooth(SEG_MOON_TOP - 80.0, SEG_MOON_TOP + 80.0, h) # 月球->宇宙 900m
 return {"deep": 1.0 - s1, "shallow": s1 * (1.0 - s2), "surface": s2 * (1.0 - s3),
  "lowair": s3 * (1.0 - s4), "highair": s4 * (1.0 - s5), "atmo": s5 * (1.0 - s6),
  "moon": s6 * (1.0 - s7), "space": s7}
func transition_alpha(kind: String, h: float) -> float:
 # 过渡带峰值alpha锚定段界/段心,离带渐隐
 match kind:
  "shallows": return clampf(1.0 - absf(h - SEG_DEEP_TOP) / 70.0, 0.0, 1.0) * 0.45
  "waterline": return clampf(1.0 - absf(h - SEA_Y) / 34.0, 0.0, 1.0) * 0.55
  "fogline": return clampf(1.0 - absf(h - SEG_LOWAIR_TOP) / 130.0, 0.0, 1.0) * 0.45
  "atmosphere": return clampf(1.0 - absf(h - 590.0) / 150.0, 0.0, 1.0) * 0.50
  "moon": return clampf(1.0 - absf(h - 790.0) / 160.0, 0.0, 1.0) * 0.40
  "space": return clampf(1.0 - absf(h - SEG_MOON_TOP) / 170.0, 0.0, 1.0) * 0.45
 return 0.0
const LANDMARK_KINDS := ["shipwreck", "lighthouse", "coral", "island", "reef_rock", "satellite", "seaweed", "moon"]
func landmark_at(index: int) -> Dictionary:
 # 确定性hash放置:每3km一槽,种类轮换+hash抖动,同index永远同地标(掉回来原位)
 var kind: String = LANDMARK_KINDS[(index * 3 + 2) % LANDMARK_KINDS.size()] # 轮换保证8槽内种类全覆盖不扎堆,hash只抖动位置/缩放
 var jitter := (_hash01(index + 31, 7) - 0.5) * 1400.0
 var x := 2400.0 + float(index) * LANDMARK_SPACING + jitter
 var y := FLOOR_Y
 match kind:
  "lighthouse": y = SEA_Y # 灯塔立海面礁上
  "island": y = 210.0 + _hash01(index, 23) * 180.0 # 浮岛晾衣绳:半空/高空雾带远景
  "satellite": y = 960.0 + _hash01(index, 29) * 320.0 # 卫星:宇宙段地标
  "moon": y = 560.0 + _hash01(index, 37) * 110.0 # 月亮:大气层远望(月球段只画月面弧线+地球,不双绘月亮)
 return {"index": index, "kind": kind, "x": x, "y": y, "scale": 0.85 + _hash01(index, 41) * 0.4}
func landmarks_near(center_x: float) -> Array:
 var out: Array = []
 var first := maxi(0, int(floor((center_x - 3600.0 - 2400.0) / LANDMARK_SPACING)))
 for i in range(first, first + 4):
  var lm := landmark_at(i)
  if absf(float(lm.x) - center_x) < 3600.0: out.append(lm)
 return out
func ground_height(_x: float) -> float:
 # 地形P0方案(地图圣经):平坦碰撞恒=FLOOR_Y,不破坏night物理/回弹/道具贴地;视觉起伏只做沙丘罩层
 return FLOOR_Y
func visual_dune_offset(x: float) -> float:
 # 视觉沙丘起伏0..0.6m(只向上隆起,鱼/道具贴地不悬空,落地陷沙<=6px);炮位附近压平
 var amp := _smooth(25.0, 90.0, absf(x))
 return amp * (0.30 + 0.18 * sin(x * 0.021 + 1.7) + 0.12 * sin(x * 0.0073)) # 0..0.60
func _landmark_tex(kind: String) -> Texture2D:
 match kind:
  "shipwreck": return TEX_LM_SHIPWRECK
  "lighthouse": return TEX_LM_LIGHTHOUSE
  "coral": return TEX_LM_CORAL
  "reef_rock": return TEX_LM_REEF_ROCK
  "seaweed": return TEX_LM_SEAWEED
  "island": return TEX_LM_ISLAND
  "satellite": return TEX_LM_SATELLITE
  "moon": return TEX_LM_MOON
 return TEX_LM_REEF_ROCK
func _draw_landmarks(t: float, floor_y: float, sea_y: float) -> void:
 # L2结构层地标(0.52x视差):地面类底边锚海床/海面,空中类远景不可交互不暗示道具
 for lm in landmarks_near(camera_world.x):
  var kind := str(lm.kind)
  var sx := 255.0 + (float(lm.x) - camera_world.x) * WORLD_SCALE * PARALLAX_L2
  if sx < -420.0 or sx > 1700.0: continue
  var tex := _landmark_tex(kind)
  var w := 250.0 * float(lm.scale) # P1:地标限尺寸不抢草鱼(浮岛330->250)
  if kind == "lighthouse": w = 150.0 * float(lm.scale)
  elif kind == "seaweed": w = 170.0 * float(lm.scale)
  elif kind == "moon": w = 185.0 * float(lm.scale)
  elif kind == "satellite": w = 205.0 * float(lm.scale)
  var h := w * float(tex.get_height()) / float(tex.get_width())
  if kind in ["coral", "shipwreck", "reef_rock", "seaweed"] and h > 235.0: # 地面地标不冒出海面且限高
   w *= 235.0 / h; h = 235.0
  var base_y := floor_y
  var alpha := 0.90 # P1:地标alpha统一口径(远景降饱和但轮廓清晰,无水印/无实心压主体)
  if kind == "lighthouse": base_y = sea_y + 26.0
  elif kind in ["island", "satellite", "moon"]:
   base_y = 360.0 - (float(lm.y) - camera_world.y) * WORLD_SCALE * PARALLAX_L2_Y + h * 0.5
   alpha = 0.84
  if base_y - h > 760.0 or base_y < -80.0: continue
  var bob := sin(t * 0.6 + float(lm.index) * 2.1) * 3.0 if kind in ["island", "satellite"] else 0.0
  alpha *= clampf((1240.0 - (sx + w * 0.5)) / 130.0, 0.10, 1.0) # P1:右栏UI安全区(x>=1196)地标淡出不遮图标
  draw_texture_rect(tex, Rect2(sx - w * 0.5, base_y - h + bob, w, h), false, Color(0.92, 0.95, 0.96, alpha)) # 克制描边/降饱和
func _draw_biome_layers(cam_y: float, sea_y: float, floor_y: float) -> void:
 # L0定调+远景 / L1中远雾 / 过渡带,按八段Biome权重交叉淡化(定调图复用四张+段色调,地标仍唯一来源不烘焙)
 var bw := biome_weights(cam_y)
 var layers := [
  [TEX_BG_SEABED, float(bw.deep) * 0.65, Color(0.50, 0.72, 0.82)], # 深海:幽暗蓝绿压暗
  [TEX_BG_SEABED, float(bw.shallow) * 0.38, Color(0.92, 1.02, 1.0)], # 浅海:明亮蓝绿
  [TEX_BG_SURFACE, float(bw.surface), Color(1, 1, 1)],
  [TEX_BG_SKY, float(bw.lowair), Color(1, 1, 1)],
  [TEX_BG_SKY, float(bw.highair), Color(0.72, 0.84, 1.0)], # 高空:深蓝
  [TEX_BG_SPACE, float(bw.atmo), Color(0.78, 0.72, 1.0)], # 大气层:蓝紫
  [TEX_BG_SPACE, float(bw.moon), Color(0.88, 0.90, 1.0)],
  [TEX_BG_SPACE, float(bw.space), Color(1, 1, 1)]]
 var off := -fposmod(camera_world.x * WORLD_SCALE * PARALLAX_L0, 1280.0)
 for layer in layers:
  var w := float(layer[1])
  if w > 0.02:
   var tint: Color = layer[2]
   tint.a = 0.15 * w
   draw_texture_rect(layer[0], Rect2(off, 0, 1280, 720), false, tint)
   draw_set_transform(Vector2(off + 2560.0, 0), 0.0, Vector2(-1, 1)) # 镜像平铺消接缝竖线
   draw_texture_rect(layer[0], Rect2(0, 0, 1280, 720), false, tint)
   draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
 # L0远景剪影
 var water_w := float(bw.deep) + float(bw.shallow)
 if water_w > 0.02:
  _tile_below(TEX_L0_RIDGE, floor_y - 380.0, 380.0, PARALLAX_L0, 0.35 * (float(bw.deep) + 0.5 * float(bw.shallow)), sea_y)
 if float(bw.surface) + float(bw.lowair) > 0.02 and sea_y > -260.0:
  _tile(TEX_L0_HORIZON, sea_y - 210.0, 210.0, PARALLAX_L0, 0.60 * (float(bw.surface) + float(bw.lowair)))
 var star_w := float(bw.atmo) * 0.5 + float(bw.moon) + float(bw.space)
 if star_w > 0.02:
  _tile(TEX_L0_STARS, -60.0, 840.0, PARALLAX_L0, 0.55 * star_w)
 # L1中远雾气体积(云只雾气,无3D云);浅海海床在画外时补全屏水雾
 _tile(TEX_L1_FOG_SEABED, floor_y - 430.0, 430.0, PARALLAX_L1, 0.42 * float(bw.deep))
 if float(bw.shallow) > 0.02:
  _tile(TEX_L1_FOG_SEABED, 40.0, 640.0, PARALLAX_L1, 0.22 * float(bw.shallow))
 _tile(TEX_L1_FOG_SKY, 60.0, 520.0, PARALLAX_L1, 0.50 * (float(bw.surface) * 0.6 + float(bw.lowair) + float(bw.highair) * 0.55))
 _tile(TEX_L1_FOG_SPACE, 40.0, 560.0, PARALLAX_L1, 0.45 * (float(bw.atmo) * 0.30 + float(bw.moon) + float(bw.space)))
 # 过渡带:锚定真实高度,鱼接近时alpha峰值
 var wa := transition_alpha("waterline", cam_y)
 if wa > 0.01: _tile(TEX_TRANS_WATERLINE, sea_y - 170.0, 340.0, PARALLAX_L1, wa * (0.15 + 0.85 * _smooth(64.0, 150.0, sea_y))) # QA P1:水面线进顶栏区(sea_y<150)渐隐,不切现金/km/右栏字
 var fa := transition_alpha("fogline", cam_y)
 if fa > 0.01: _tile(TEX_TRANS_FOGLINE, 360.0 - (SEG_LOWAIR_TOP - cam_y) * WORLD_SCALE - 170.0, 340.0, PARALLAX_L1, fa)
 var aa := transition_alpha("atmosphere", cam_y)
 if aa > 0.01: _tile(TEX_TRANS_ATMOSPHERE, 360.0 - (590.0 - cam_y) * WORLD_SCALE - 190.0, 380.0, PARALLAX_L1, aa * 0.5) # 贴图内雾带边降alpha不显矩形
func _draw_segment_decor(t: float, cam_y: float, sea_y: float, floor_y: float) -> void:
 # 八段标志物(程序剪影,远景不可交互,非空中道具):深海鲸影/浮游光点、浅海礁柱海草、海面远岛、大气层弧光、月球月面+地球、宇宙星云
 var bw := biome_weights(cam_y)
 var deep_w := float(bw.deep)
 if deep_w > 0.03: # 深海生物剪影:大鱼/鲸影缓慢横移+浮游光点
  var wx := fposmod(300.0 + t * 14.0 - camera_world.x * WORLD_SCALE * PARALLAX_L1, 1750.0) - 260.0
  var wy := 210.0 + sin(t * 0.35) * 22.0
  var wc := Color(0.03, 0.20, 0.28, 0.38 * deep_w)
  draw_set_transform(Vector2(wx, wy), 0.0, Vector2(1.0, 0.30))
  draw_circle(Vector2.ZERO, 185.0, wc) # 椭圆鲸身
  draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
  draw_colored_polygon(PackedVector2Array([Vector2(wx - 168, wy - 4), Vector2(wx - 242, wy - 54), Vector2(wx - 224, wy + 0), Vector2(wx - 244, wy + 50)]), wc) # 尾鳍
  draw_colored_polygon(PackedVector2Array([Vector2(wx + 30, wy + 34), Vector2(wx - 16, wy + 78), Vector2(wx + 66, wy + 44)]), wc) # 胸鳍
  draw_circle(Vector2(wx + 138, wy - 10), 4.0, Color(0.75, 0.95, 1.0, 0.5 * deep_w))
  for i in range(26): # 浮游光点
   var px := fposmod(float(i) * 173.0 - camera_world.x * 3.0 + sin(t * 0.7 + float(i)) * 12.0, 1340.0) - 30.0
   var py := fposmod(float(i) * 97.0 + t * (4.0 + float(i % 4) * 2.0), 700.0) + 10.0
   draw_circle(Vector2(px, py), 1.4 + float(i % 3) * 0.7, Color(0.65, 0.92, 0.95, (0.16 + 0.14 * _hash01(i, 91)) * deep_w))
 var shallow_w := float(bw.shallow)
 if shallow_w > 0.03: # 浅海:礁柱+海草从画面下方升起(海床在画外,远景剪影不冒海面)
  for i in range(6):
   var rx := fposmod(float(i) * 263.0 - camera_world.x * WORLD_SCALE * PARALLAX_L2, 1500.0) - 110.0
   var rh := 150.0 + _hash01(i, 53) * 170.0
   var rc := Color(0.08, 0.42, 0.46, 0.34 * shallow_w)
   draw_colored_polygon(PackedVector2Array([Vector2(rx - 52, 730), Vector2(rx - 26, 730 - rh), Vector2(rx + 8, 716 - rh), Vector2(rx + 44, 730)]), rc)
   for k in range(3): # 海草漂摇:弯茎+叶片,不做直杆
    var gx := rx - 24.0 + float(k) * 24.0
    var sway := sin(t * 1.4 + float(i * 3 + k) * 1.9) * 16.0
    var pts := PackedVector2Array()
    for seg in range(6):
     var ft := float(seg) / 5.0
     pts.append(Vector2(gx + sway * ft * ft + sin(ft * 5.0 + t * 1.4 + float(k)) * 5.0, 730.0 - (rh + 46.0) * ft))
    draw_polyline(pts, Color(0.12, 0.55, 0.42, 0.42 * shallow_w), 5.0)
    for leaf in range(3):
     var lp: Vector2 = pts[2 + leaf]
     draw_set_transform(lp, 0.7 if leaf % 2 == 0 else -0.7, Vector2(1.0, 0.38))
     draw_circle(Vector2(14, 0), 15.0, Color(0.16, 0.62, 0.46, 0.36 * shallow_w))
     draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
   for cdot in range(4): # 珊瑚簇小点
    draw_circle(Vector2(rx + 22 + cdot * 9, 726 - rh * 0.35 - float(cdot % 2) * 8.0), 6.0, Color(0.95, 0.55, 0.45, 0.32 * shallow_w))
 var surf_w := float(bw.surface) + float(bw.lowair) * 0.45
 if surf_w > 0.03 and sea_y > -80.0 and sea_y < 760.0: # 海面远岛剪影(不上岸陆地主体,只远景)
  var ix := fposmod(820.0 - camera_world.x * WORLD_SCALE * PARALLAX_L0, 1700.0) - 220.0
  var ic := Color(0.10, 0.42, 0.50, 0.55 * surf_w)
  draw_colored_polygon(PackedVector2Array([Vector2(ix - 210, sea_y + 4), Vector2(ix - 120, sea_y - 44), Vector2(ix - 30, sea_y - 58), Vector2(ix + 70, sea_y - 34), Vector2(ix + 190, sea_y + 4)]), ic)
  draw_line(Vector2(ix - 42, sea_y - 54), Vector2(ix - 36, sea_y - 92), ic, 6.0) # 椰子树干
  for a in range(5): # 椰子叶下垂弧线
   var dirx := -1.0 + float(a) * 0.5
   draw_polyline(PackedVector2Array([Vector2(ix - 36, sea_y - 92), Vector2(ix - 36 + dirx * 26.0, sea_y - 108), Vector2(ix - 36 + dirx * 46.0, sea_y - 92 + absf(dirx) * 14.0)]), ic, 4.0)
 var atmo_w := float(bw.atmo)
 if atmo_w > 0.03: # 大气层弧光:画面下方地球边缘辉光
  for i in range(3):
   draw_arc(Vector2(640, 720.0 + 430.0 - float(i) * 16.0), 640.0, PI * 1.18, PI * 1.82, 64, Color(0.45, 0.65, 1.0, (0.30 - float(i) * 0.08) * atmo_w), 10.0 - float(i) * 2.5)
 var moon_w := float(bw.moon)
 if moon_w > 0.03: # 月球:月面弧线+环形山剪影(下)+地球远景(右上,避右栏)
  var mx := -fposmod(camera_world.x * WORLD_SCALE * PARALLAX_L1, 420.0)
  draw_circle(Vector2(640, 720.0 + 360.0), 640.0, Color(0.42, 0.46, 0.56, 0.92 * moon_w)) # 月面弧顶约440px,底栏上方可见
  draw_arc(Vector2(640, 720.0 + 360.0), 640.0, PI * 1.15, PI * 1.85, 72, Color(0.78, 0.82, 0.92, 0.8 * moon_w), 3.0)
  for i in range(9): # 环形山
   var cx := mx + float(i) * 170.0 + _hash01(i, 61) * 70.0
   var cy := 520.0 + _hash01(i, 67) * 78.0
   var cr := 13.0 + _hash01(i, 71) * 24.0
   if Vector2(cx, cy).distance_to(Vector2(640, 1080)) > 640.0 - cr: continue # QA P1:环形山只画月面弧内,两侧不再飘太空圆环
   draw_circle(Vector2(cx, cy), cr, Color(0.36, 0.40, 0.50, 0.55 * moon_w)) # 坑底填充,去靶环感
   draw_arc(Vector2(cx, cy), cr, 0, TAU, 28, Color(0.26, 0.30, 0.40, 0.75 * moon_w), 4.0)
   draw_arc(Vector2(cx, cy), cr * 0.62, 0, TAU, 24, Color(0.55, 0.60, 0.70, 0.6 * moon_w), 3.0)
  var earth := Vector2(968, 148)
  draw_circle(earth, 52.0, Color(0.35, 0.65, 1.0, 0.22 * moon_w)) # 地球辉光
  draw_circle(earth, 44.0, Color(0.16, 0.48, 0.88, 0.95 * moon_w))
  var land := Color(0.25, 0.72, 0.45, 0.9 * moon_w)
  draw_colored_polygon(PackedVector2Array([earth + Vector2(-30, -18), earth + Vector2(-12, -30), earth + Vector2(2, -20), earth + Vector2(-4, -6), earth + Vector2(-20, -2), earth + Vector2(-32, -8)]), land)
  draw_colored_polygon(PackedVector2Array([earth + Vector2(8, 2), earth + Vector2(26, -4), earth + Vector2(34, 10), earth + Vector2(20, 24), earth + Vector2(6, 16)]), land)
  draw_colored_polygon(PackedVector2Array([earth + Vector2(-14, 16), earth + Vector2(0, 12), earth + Vector2(2, 26), earth + Vector2(-10, 32)]), land)
  for i in range(4): # 云带
   draw_arc(earth + Vector2(-8 + i * 6, -18 + i * 13), 26.0 - float(i) * 3.0, PI * 0.15, PI * 0.75, 20, Color(1, 1, 1, 0.55 * moon_w), 4.0)
 var space_w := float(bw.space)
 if space_w > 0.03: # 宇宙星云:雾气体积染色(非3D云)
  for i in range(3):
   var nx := fposmod(float(i) * 520.0 - camera_world.x * WORLD_SCALE * PARALLAX_L0, 1600.0) - 180.0
   var ny := 90.0 + float(i) * 190.0
   var nc: Color = [Color(0.45, 0.35, 0.85), Color(0.20, 0.65, 0.75), Color(0.85, 0.45, 0.65)][i]
   for ring in range(9): # QA P2:9层细步进椭圆渐隐,消同心环带边
    nc.a = 0.020 * space_w
    draw_set_transform(Vector2(nx + 310 + float(ring) * 12.0, ny + 150 - float(ring) * 6.0), 0.0, Vector2(1.0, 0.48))
    draw_circle(Vector2.ZERO, 300.0 - float(ring) * 28.0, nc)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
func _draw_near_fog(cam_y: float) -> void:
 # L3近景四角雾(1.22视差,中轴挖空,alpha<=0.22不遮鱼)
 var bw := biome_weights(cam_y)
 _tile(TEX_L3_FOG_SEABED, 0.0, 720.0, PARALLAX_L3, 0.20 * (float(bw.deep) + float(bw.shallow) * 0.6))
 _tile(TEX_L3_FOG_SKY, 0.0, 720.0, PARALLAX_L3, 0.18 * (float(bw.surface) + float(bw.lowair) + float(bw.highair) * 0.6) + 0.10 * (float(bw.atmo) + float(bw.moon) + float(bw.space)))
func _draw_midground_chunks(t: float) -> void:
 # L3: 每chunk确定性6道具(hash种子,掉回来原位),只画可见3 chunk,绘制量上界18
 for chunk: int in visible_chunks():
  var base_h: float = float(chunk) * CHUNK_SIZE
  for i: int in range(6):
   var r0: float = _hash01(chunk, i)
   var r1: float = _hash01(chunk + 7919, i + 17)
   var r2: float = _hash01(chunk + 104729, i + 31)
   var world_y: float = base_h + r0 * CHUNK_SIZE
   var screen_y: float = 360.0 - (world_y - camera_world.y) * WORLD_SCALE * PARALLAX_L2_Y # L2 y视差0.85
   var screen_x: float = fposmod(r1 * 1700.0 - camera_world.x * WORLD_SCALE * PARALLAX_L2 + t * (4.0 + r2 * 6.0), 1700.0) - 210.0 # L2 x视差0.52
   var alpha: float = 0.45 + r2 * 0.35
   var size: Vector2 = Vector2(190.0 + r2 * 230.0, 95.0 + r1 * 115.0)
   var tint: Color = Color(1.0, 1.0, 1.0, alpha)
   var tex: Texture2D = null # 云层只用雾气体积，禁止3D云贴图
   if world_y < SEA_Y:
    if world_y < FLOOR_Y - 4.0 or world_y > 24.0: continue # 礁石/海草只在近海床深海段露面,不悬浮浅海/冒海面
    tex = TEX_REEF if r2 < 0.5 else TEX_KELP
    tint = Color(0.45, 0.72, 0.72, alpha * 0.8) # A明亮蓝绿
    size = Vector2(170.0 + r2 * 160.0, 115.0 + r1 * 120.0) if tex == TEX_REEF else Vector2(110.0 + r2 * 70.0, 210.0 + r1 * 110.0) # 海草竖长不压扁
   # P1:中景chunk不再刷卫星/月亮(与地标层重复=重影),只留雾气体积
   if screen_y < -size.y or screen_y > 720.0 + size.y:
    continue
   if tex == null:
    var fog_tint := Color(0.62, 0.86, 0.90, 0.30 * alpha) if world_y < SEA_Y else Color(1, 1, 1, 0.5 * alpha) # 水下雾=水雾不发白
    draw_texture_rect(TEX_FOG_SOFT,Rect2(screen_x-size.x*0.5,screen_y-size.y*0.5,size.x,size.y),false,fog_tint)
   else:
    _sprite(tex, Vector2(screen_x, screen_y), size, Vector2(0.5, 0.5), 0.0, tint)
func _draw_foreground(t: float) -> void:
 # 速度归一化：8 m/s 以下为低速环境层，120 m/s 达到高速上限。
 var speed: float = vel.length()
 var speed_norm: float = clampf((speed - 8.0) / 112.0, 0.0, 1.0)
 var parallax: float = PARALLAX_L3 + 0.78 * speed_norm # L3近景1.22起
 var fish_screen: Vector2 = screen_point(pos)

 # 前景碎片权重直接取八段biome(边界交叉淡化与背景同源)
 var fbw := biome_weights(camera_world.y)
 var bottom_weight: float = float(fbw.deep) + float(fbw.shallow)
 var surface_weight: float = float(fbw.surface)
 var cloud_weight: float = float(fbw.lowair)
 var strato_weight: float = float(fbw.highair) + float(fbw.atmo)
 var space_weight: float = float(fbw.moon) + float(fbw.space)

 # 海底：3 组气泡，每组弧线与高光点；2 片边缘海草。
 for i: int in range(3):
  var r0: float = _hash01(i, 431)
  var r1: float = _hash01(i, 433)
  var r2: float = _hash01(i, 435)
  var bubble_x: float = fposmod(r0 * 1450.0 - camera_world.x * WORLD_SCALE * parallax + sin(t * 1.4 + r1 * TAU) * 18.0, 1450.0) - 85.0
  var bubble_y: float = fposmod(r1 * 720.0 + camera_world.y * WORLD_SCALE * 0.18 - t * (12.0 + r2 * 10.0), 740.0) - 10.0
  var bubble_center: Vector2 = Vector2(bubble_x, bubble_y)
  var bubble_distance: float = bubble_center.distance_to(fish_screen)
  var bubble_protect: float = _smooth(48.0, 150.0, bubble_distance)
  var bubble_alpha: float = minf(0.18, (0.045 + r2 * 0.035 + speed_norm * 0.025) * bottom_weight * bubble_protect)
  draw_arc(bubble_center, 3.0 + r1 * 5.0, 0.0, TAU, 12, Color(0.48, 0.86, 0.9, bubble_alpha), 1.2 + speed_norm * 1.0)
  draw_circle(bubble_center + Vector2(-1.0, -1.0), 1.0 + r2, Color(0.82, 0.98, 1.0, minf(0.18, bubble_alpha * 0.8)))

 for i: int in range(2):
  var r0: float = _hash01(i, 441)
  var r1: float = _hash01(i, 443)
  var edge_x: float = fposmod(r0 * 1420.0 - camera_world.x * WORLD_SCALE * parallax + t * (42.0 + r1 * 30.0), 1420.0) - 70.0
  var grass_y: float = 650.0 + r1 * 36.0
  var grass_center: Vector2 = Vector2(edge_x, grass_y - 22.0)
  var grass_distance: float = grass_center.distance_to(fish_screen)
  var grass_edge: float = minf(_smooth(190.0, 370.0, edge_x), _smooth(190.0, 370.0, 1280.0 - edge_x))
  var grass_protect: float = _smooth(110.0, 230.0, grass_distance)
  var grass_alpha: float = minf(0.18, 0.055 * bottom_weight * grass_edge * grass_protect)
  var grass_points: PackedVector2Array = PackedVector2Array([
   Vector2(edge_x - 22.0, grass_y),
   Vector2(edge_x - 4.0, grass_y - 42.0 - r0 * 22.0),
   Vector2(edge_x + 3.0, grass_y - 4.0),
   Vector2(edge_x + 18.0, grass_y - 35.0 - r1 * 20.0),
   Vector2(edge_x + 27.0, grass_y)
  ])
  draw_colored_polygon(grass_points, Color(0.035, 0.24, 0.25, grass_alpha))

 # 海面：5 组水滴与短线，随时间轻微抛物起伏。
 for i: int in range(5):
  var r0: float = _hash01(i, 451)
  var r1: float = _hash01(i, 453)
  var r2: float = _hash01(i, 455)
  var drop_x: float = fposmod(r0 * 1420.0 - camera_world.x * WORLD_SCALE * parallax + t * (22.0 + r2 * 30.0), 1420.0) - 70.0
  var drop_y: float = fposmod(r1 * 660.0 + sin(t * (1.5 + r2) + r0 * TAU) * (12.0 + r1 * 14.0) - camera_world.y * WORLD_SCALE * 0.22, 700.0) + 10.0
  var drop_center: Vector2 = Vector2(drop_x, drop_y)
  var drop_distance: float = drop_center.distance_to(fish_screen)
  var drop_protect: float = _smooth(55.0, 155.0, drop_distance)
  var drop_alpha: float = minf(0.18, (0.05 + speed_norm * 0.035) * surface_weight * drop_protect)
  var velocity_screen: Vector2 = Vector2(vel.x, -vel.y)
  var velocity_dir: Vector2 = velocity_screen.normalized() if velocity_screen.length_squared() > 0.001 else Vector2.RIGHT
  var drop_tail: Vector2 = -velocity_dir * (2.0 + speed_norm * 10.0)
  draw_circle(drop_center, 1.2 + r2 * 1.5, Color(0.78, 0.96, 1.0, drop_alpha))
  draw_line(drop_center, drop_center + drop_tail, Color(0.62, 0.88, 0.96, drop_alpha), 1.0 + speed_norm * 0.7)

 # 半空：4 组低透明度雾团，每组 3 个圆。
 for i: int in range(4):
  var r0: float = _hash01(i, 461)
  var r1: float = _hash01(i, 463)
  var r2: float = _hash01(i, 465)
  var cloud_x: float = fposmod(r0 * 1500.0 - camera_world.x * WORLD_SCALE * parallax + t * (8.0 + r2 * 13.0), 1500.0) - 110.0
  var cloud_y: float = fposmod(r1 * 760.0 - camera_world.y * WORLD_SCALE * 0.2, 760.0) - 20.0
  var cloud_center: Vector2 = Vector2(cloud_x, cloud_y)
  var cloud_distance: float = cloud_center.distance_to(fish_screen)
  var cloud_edge: float = (1.0 - _smooth(90.0, 360.0, minf(cloud_x, 1280.0 - cloud_x)))
  var cloud_protect: float = _smooth(135.0, 260.0, cloud_distance)
  var cloud_alpha: float = minf(0.18, (0.026 + speed_norm * 0.018) * cloud_weight * cloud_edge * cloud_protect)
  draw_circle(cloud_center, 14.0 + r1 * 12.0, Color(0.82, 0.9, 1.0, cloud_alpha))
  draw_circle(cloud_center + Vector2(16.0 + r2 * 10.0, -3.0), 11.0 + r0 * 10.0, Color(0.88, 0.94, 1.0, cloud_alpha))
  draw_circle(cloud_center + Vector2(-13.0 - r0 * 8.0, 2.0), 9.0 + r2 * 8.0, Color(0.76, 0.87, 0.98, cloud_alpha))

 # 高空/大气层：5 组冰晶，每组菱形与冰针线。
 for i: int in range(5):
  var r0: float = _hash01(i, 471)
  var r1: float = _hash01(i, 473)
  var r2: float = _hash01(i, 475)
  var ice_x: float = fposmod(r0 * 1450.0 - camera_world.x * WORLD_SCALE * parallax + t * (10.0 + r2 * 16.0), 1450.0) - 85.0
  var ice_y: float = fposmod(r1 * 740.0 - camera_world.y * WORLD_SCALE * 0.16 + t * (5.0 + r0 * 8.0), 740.0) - 10.0
  var ice_center: Vector2 = Vector2(ice_x, ice_y)
  var ice_distance: float = ice_center.distance_to(fish_screen)
  var ice_protect: float = _smooth(55.0, 165.0, ice_distance)
  var ice_alpha: float = minf(0.18, (0.045 + speed_norm * 0.04) * strato_weight * ice_protect)
  var ice_size: float = 2.0 + r1 * 3.0
  var ice_points: PackedVector2Array = PackedVector2Array([
   ice_center + Vector2(0.0, -ice_size),
   ice_center + Vector2(ice_size, 0.0),
   ice_center + Vector2(0.0, ice_size),
   ice_center + Vector2(-ice_size, 0.0)
  ])
  var velocity_screen: Vector2 = Vector2(vel.x, -vel.y)
  var velocity_dir: Vector2 = velocity_screen.normalized() if velocity_screen.length_squared() > 0.001 else Vector2.RIGHT
  draw_colored_polygon(ice_points, Color(0.65, 0.88, 1.0, ice_alpha))
  draw_line(ice_center - velocity_dir * (3.0 + speed_norm * 9.0), ice_center + velocity_dir * (3.0 + speed_norm * 9.0), Color(0.82, 0.96, 1.0, ice_alpha), 1.0)

 # 月球/宇宙：3 组流星（头与尾线）及 3 块碎片（多边形、面板线、闪灯）。
 for i: int in range(3):
  var r0: float = _hash01(i, 481)
  var r1: float = _hash01(i, 483)
  var r2: float = _hash01(i, 485)
  var meteor_x: float = fposmod(r0 * 1500.0 - camera_world.x * WORLD_SCALE * parallax + t * (24.0 + r2 * 26.0), 1500.0) - 110.0
  var meteor_y: float = fposmod(r1 * 760.0 - camera_world.y * WORLD_SCALE * 0.12 + t * (12.0 + r0 * 18.0), 760.0) - 20.0
  var meteor_center: Vector2 = Vector2(meteor_x, meteor_y)
  var meteor_distance: float = meteor_center.distance_to(fish_screen)
  var meteor_protect: float = _smooth(60.0, 170.0, meteor_distance)
  var meteor_alpha: float = minf(0.18, (0.055 + speed_norm * 0.04) * space_weight * meteor_protect)
  var screen_velocity: Vector2 = Vector2(vel.x, -vel.y)
  var meteor_dir: Vector2 = screen_velocity.normalized() if screen_velocity.length_squared() > 0.001 else Vector2(0.7, -0.7)
  var meteor_tail: Vector2 = -meteor_dir * (12.0 + r2 * 12.0 + speed_norm * 24.0)
  draw_line(meteor_center, meteor_center + meteor_tail, Color(0.48, 0.72, 1.0, meteor_alpha * 0.7), 1.0 + speed_norm * 1.2)
  draw_circle(meteor_center, 1.5 + r1 * 1.5, Color(0.9, 0.97, 1.0, meteor_alpha))

  var fragment_x: float = fposmod(r2 * 1420.0 - camera_world.x * WORLD_SCALE * parallax + t * (4.0 + r1 * 5.0), 1420.0) - 70.0
  var fragment_y: float = fposmod(r0 * 680.0 - camera_world.y * WORLD_SCALE * 0.14 + t * (3.0 + r2 * 4.0), 700.0) + 10.0
  var fragment_center: Vector2 = Vector2(fragment_x, fragment_y)
  var fragment_distance: float = fragment_center.distance_to(fish_screen)
  var fragment_edge: float = minf(_smooth(170.0, 340.0, fragment_x), _smooth(170.0, 340.0, 1280.0 - fragment_x))
  var fragment_protect: float = _smooth(100.0, 205.0, fragment_distance)
  var fragment_alpha: float = minf(0.18, 0.045 * space_weight * fragment_edge * fragment_protect)
  var spin: float = t * (0.35 + r1 * 0.35) + r0 * TAU
  var spin_dir: Vector2 = Vector2(cos(spin), sin(spin))
  var spin_side: Vector2 = Vector2(-spin_dir.y, spin_dir.x)
  var fragment_points: PackedVector2Array = PackedVector2Array([
   fragment_center + spin_dir * (7.0 + r1 * 3.0),
   fragment_center + spin_side * 3.0,
   fragment_center - spin_dir * 5.0,
   fragment_center - spin_side * 2.0
  ])
  draw_colored_polygon(fragment_points, Color(0.42, 0.55, 0.72, fragment_alpha))
  draw_line(fragment_center - spin_side * 2.0, fragment_center + spin_side * 2.0, Color(0.68, 0.82, 0.98, fragment_alpha), 1.0)
  var blink: float = 0.5 + 0.5 * sin(t * 3.0 + r2 * TAU)
  var light_alpha: float = minf(0.18, fragment_alpha * blink)
  draw_circle(fragment_center + spin_dir * 4.0, 1.0, Color(0.95, 0.72, 0.38, light_alpha))

func _draw_chunk_label() -> void:
 var chunk: int = chunk_index(camera_world.y)
 var start_h: int = chunk * int(CHUNK_SIZE)
 pass

func _draw_sea_life(t:float,sea_y:float,floor_y:float)->void:
 # 光照:光柱从上方洒下(深海弱/浅海强);海水流动流线;背景生物剪影;只画可见水体范围
 var water_top:=maxf(sea_y,0.0)
 var water_bottom:=minf(floor_y,720.0)
 if water_bottom-water_top<30.0: return
 var bw2:=biome_weights(camera_world.y)
 var shaft_a:=0.24*float(bw2.deep)+0.34*float(bw2.shallow)+0.30*float(bw2.surface)
 for i in range(5): # 丁达尔光柱:羽化贴图,底端止于海床不穿沙
  var lx=140.0+float(i)*260.0+sin(t*0.4+float(i)*1.7)*36.0-camera_world.x*2.0+(_hash01(i,77)-0.5)*120.0
  lx=fposmod(lx,1500.0)-110.0
  var shaft_h=minf(560.0,maxf(0.0,floor_y-water_top))
  if shaft_h>10.0 and shaft_a>0.02: draw_texture_rect(TEX_LIGHT_SHAFT,Rect2(lx-80.0,water_top,300.0,shaft_h),false,Color(1,1,0.96,shaft_a*(0.75+0.45*_hash01(i,78)))) # A柔光柱克制
 for i in range(16): # 海水流动流线(向右流,波浪起伏)
  var fy=water_top+18.0+fposmod(float(i)*61.0,maxf(60.0,water_bottom-water_top-36.0))
  if fy>715.0 or fy>floor_y-12.0: continue
  var fx=fposmod(float(i)*197.0+t*(46.0+float(i%4)*16.0)-camera_world.x*6.0,1420.0)-70.0
  var pts=PackedVector2Array()
  for k in range(5): pts.append(Vector2(fx+float(k)*16.0,fy+sin(t*2.2+float(i)+float(k)*0.9)*3.0))
  draw_polyline(pts,Color(0.75,0.97,1.0,0.12),1.5)
 for i in range(14): # 背景小鱼群剪影游动(两层视差)
  var dirn=1.0 if i%3!=0 else -1.0
  var fx2=fposmod(float(i)*311.0+t*(28.0+float(i%5)*9.0)*dirn-camera_world.x*4.0,1500.0)-110.0
  var fy2=water_top+40.0+fposmod(float(i)*83.0,maxf(60.0,water_bottom-water_top-80.0))+sin(t*1.6+float(i)*2.1)*7.0
  if fy2>700.0 or fy2>floor_y-26.0: continue
  var sc2=0.7+float(i%4)*0.22
  var wag=sin(t*7.0+float(i)*1.9)*4.0*sc2
  var body=PackedVector2Array([Vector2(fx2+17*sc2*dirn,fy2),Vector2(fx2+8*sc2*dirn,fy2-6*sc2),Vector2(fx2-6*sc2*dirn,fy2-5*sc2),Vector2(fx2-14*sc2*dirn,fy2+wag*0.3),Vector2(fx2-6*sc2*dirn,fy2+5*sc2),Vector2(fx2+8*sc2*dirn,fy2+6*sc2)])
  draw_colored_polygon(body,Color(0.10,0.42,0.52,0.22)) # A背景鱼剪影低对比
  draw_colored_polygon(PackedVector2Array([Vector2(fx2-13*sc2*dirn,fy2),Vector2(fx2-24*sc2*dirn,fy2-8*sc2+wag),Vector2(fx2-24*sc2*dirn,fy2+8*sc2+wag)]),Color(0.10,0.42,0.52,0.26)) # A背景鱼剪影低对比
 for i in range(5): # 背景水母:去饱和青灰+更淡,与地面紫水母陷阱明确区分
  var jx=fposmod(float(i)*401.0+t*12.0-camera_world.x*3.0,1450.0)-85.0
  var jy=water_top+60.0+fposmod(float(i)*127.0+sin(t*0.7+float(i))*22.0,maxf(60.0,water_bottom-water_top-120.0))
  if jy>690.0 or jy>floor_y-56.0: continue
  draw_arc(Vector2(jx,jy),11.0,PI,TAU,18,Color(0.70,0.86,0.92,0.20),5.0)
  for k in range(4):
   var tx=jx-9.0+float(k)*6.0
   draw_line(Vector2(tx,jy),Vector2(tx+sin(t*2.4+float(k)+float(i))*5.0,jy+30.0),Color(0.62,0.78,0.88,0.20),2.0)
func _draw()->void:
 var t=Time.get_ticks_msec()*0.001
 var cam_y=camera_world.y
 var sea_y=360.0-(SEA_Y-cam_y)*WORLD_SCALE
 var floor_y=360.0-(FLOOR_Y-cam_y)*WORLD_SCALE
 draw_offset=Vector2(randf_range(-shake,shake),randf_range(-shake,shake))*0.55 if shake>0.01 else Vector2.ZERO
 if shake>0.01: draw_set_transform(draw_offset,0.0,Vector2.ONE)
 # 1) 高度连续渐变底色
 _draw_smooth_background(cam_y)
 # 1.5) 地图整合:L0定调/远景+L1雾+三过渡带(Biome权重混合)
 _draw_biome_layers(cam_y,sea_y,floor_y)
 _draw_segment_decor(t,cam_y,sea_y,floor_y) # 八段标志物剪影(深海鲸影/远岛/月面地球/星云)
 # 2) 星点补充：大气层起渐显（L0星云为主,此层降alpha防过密）
 var star_a=_smooth(460.0,660.0,cam_y)
 if star_a>0.01:
  var sy_off=-fposmod(cam_y*1.4,512.0)
  for row in range(3):
   _tile(TEX_FAR_STARS,sy_off+float(row)*512.0,512.0,PARALLAX_L0,star_a*0.18)
 # 3) 太阳 / 月亮 / 卫星（远景，真3D渲染贴图）
 var sun_a=(1.0-_smooth(170.0,330.0,cam_y))
 if sun_a>0.02 and sea_y<720.0:
  var sun=Vector2(872,sea_y-305.0)  # 锚定海面上方，升空后自然落出画面
  draw_texture_rect(TEX_SUN_GLOW,Rect2(sun-Vector2(190,190),Vector2(380,380)),false,Color(1,1,1,0.9*sun_a))
  draw_circle(sun,44,Color(1,0.95,0.76,0.95*sun_a))
 # P1重影修复:月亮/卫星只由地标层(_draw_landmarks)绘制;原环境月亮/卫星精灵+bg烘焙图三重绘制=幽灵重影,已删
 # 4) 远景雾海两层 + 中景雾气体积（无3D云）
 var air_w:=float(biome_weights(cam_y).surface)+float(biome_weights(cam_y).lowair)+float(biome_weights(cam_y).highair)*0.6
 _tile(TEX_FAR_CLOUDS,360.0-(260.0-cam_y)*WORLD_SCALE-380.0,380.0,PARALLAX_L1,0.16*air_w)
 _tile(TEX_FAR_CLOUDS,360.0-(130.0-cam_y)*WORLD_SCALE-430.0,430.0,PARALLAX_L1,0.24*air_w)
 _draw_midground_chunks(t) # L2中景chunk层(0.52视差)
 _draw_landmarks(t,floor_y,sea_y) # L2地标:约每3km,确定性hash
 var cloud_fade:=float(biome_weights(cam_y).lowair)+float(biome_weights(cam_y).highair)*0.75+float(biome_weights(cam_y).surface)*0.5
 if cloud_fade>0.02:
  # 普通雾气体积:高斯团雾贴图两层平铺,无同心环硬边/无3D云
  for band in [[210.0,PARALLAX_L1,340.0,0.34],[410.0,0.42,300.0,0.36]]: # A柔雾:半空浓/高空稀薄雾带
   var by=360.0-(band[0]-cam_y)*WORLD_SCALE
   if by<-220.0 or by>860.0:continue
   _tile(TEX_FOG_SOFT,by-band[2]*0.5+sin(t*0.3+band[0])*4.0,band[2],band[1],band[3]*cloud_fade)
 # 5) 海底远景：岩柱剪影 + 丁达尔光束 + 海床沙岩
 _tile_below(TEX_FAR_SEA,floor_y-468.0,468.0,PARALLAX_L0,0.30,sea_y) # L0岩山剪影降对比(A清透)
 if sea_y<760.0 and sea_y>-420.0:
  _tile(TEX_FAR_RAYS,sea_y,560.0,PARALLAX_L1,0.26*(float(biome_weights(cam_y).shallow)+float(biome_weights(cam_y).surface)))
 if floor_y<760.0:
  draw_rect(Rect2(0,floor_y+250.0,1280,720.0-floor_y),Color("#dec08a")) # P1奶油暖沙底
  _tile(TEX_SAND,floor_y-4.0,260.0,1.0,1.0)
  # 视觉沙丘罩层(P0:碰撞恒平坦FLOOR_Y,起伏只向上<=0.6m,道具/鱼贴地一致)
  var dune=PackedVector2Array()
  for dx in range(-40,1321,40):
   var wx2=camera_world.x+(float(dx)-255.0)/WORLD_SCALE
   dune.append(Vector2(float(dx),floor_y-visual_dune_offset(wx2)*WORLD_SCALE))
  var dune_poly=PackedVector2Array(dune)
  dune_poly.append(Vector2(1320,floor_y+30.0));dune_poly.append(Vector2(-40,floor_y+30.0))
  draw_colored_polygon(dune_poly,Color(0.97,0.91,0.73,0.35)) # P1奶油沙丘罩(起伏保留不误读陷阱)
  draw_polyline(dune,Color(0.98,0.94,0.78,0.65),2.0)
  # 近景真3D道具：礁石珊瑚 / 海草簇（世界坐标锚定，避开炮位）
  for i in range(-3,64):
   var wx=float(i)*43.0+sin(float(i)*12.9898)*9.0
   if absf(wx)<17.0:continue
   var sx=255.0+(wx-camera_world.x)*WORLD_SCALE
   if sx<-300.0 or sx>1580.0:continue
   var sc=0.65+0.30*absf(sin(float(i)*7.31))
   if i%2==0:
    _sprite(TEX_REEF,Vector2(sx,floor_y-52.0*sc),Vector2(262,183)*sc,Vector2(0.5,0.5),0.0,Color(0.66,0.79,0.80,0.88))
   else:
    var sway=sin(t*1.3+float(i)*2.3)*0.11+sin(t*2.7+float(i))*0.03 # 海草漂摇加大
    _sprite(TEX_KELP,Vector2(sx,floor_y-88.0*sc),Vector2(138,197)*sc,Vector2(0.5,0.5),sway,Color(0.62,0.80,0.70,0.90)) # A薄荷海草
 # 6) 海面：波浪泡沫线 + 水下青色罩（统一远景，水面以下）
 if sea_y>-30.0 and sea_y<750.0:
  draw_rect(Rect2(0,maxf(sea_y,0.0),1280,720.0-maxf(sea_y,0.0)),Color(0.10,0.55,0.62,0.10)) # A清透海水罩
  var wave=PackedVector2Array();var wave2=PackedVector2Array()
  for x in range(-16,1297,16):
   var wy=sea_y+sin(float(x)*0.030+t*2.3)*2.6+sin(float(x)*0.011-t*1.35)*2.1
   wave.append(Vector2(x,wy));wave2.append(Vector2(x,wy+7.0))
  var wave_a:=0.15+0.85*_smooth(64.0,150.0,sea_y) # QA P1:泡沫线进顶栏区同步渐隐,不切km/右栏
  draw_polyline(wave2,Color(0.55,0.90,0.96,0.35*wave_a),5.0)
  draw_polyline(wave,Color(0.88,0.99,1.0,0.95*wave_a),3.5)
  # 环境气泡
  for i in range(24):
   var bx=fposmod(float(i)*173.0-camera_world.x*7.0,1400.0)-60.0
   var btop:=maxf(sea_y,0.0)
   var span=maxf(60.0,minf(floor_y,720.0)-btop)
   var by=btop+14.0+fposmod(float(i)*97.0-t*(13.0+float(i%5)*4.5),span)
   if by<floor_y-6.0 and by<720.0:
    var br=1.6+float(i%4)*1.1
    draw_arc(Vector2(bx+sin(t*2.0+float(i))*3.0,by),br,0,TAU,14,Color(0.75,0.96,1,0.32),1.4)
 _draw_sea_life(t,sea_y,floor_y)
 # 天空飞鸟剪影(背景生物,不可交互):A夏日海边点缀
 var sky_w=float(biome_weights(cam_y).lowair)+float(biome_weights(cam_y).surface) # 飞鸟只在海面/半空
 if sky_w>0.05:
  # P1远景雾带:扁平柔雾横带三层视差(雾气体积,非3D云/非空中道具),地标过境后天空不空
  for band_i in range(3):
   var band_y=fposmod(float(band_i)*230.0-cam_y*WORLD_SCALE*(0.16+0.07*float(band_i))+90.0,780.0)-60.0
   var band_x=-fposmod(camera_world.x*WORLD_SCALE*(0.10+0.06*float(band_i))+float(band_i)*420.0,1600.0)
   var band_a=(0.16+0.04*float(band_i))*sky_w
   draw_texture_rect(TEX_FOG_SOFT,Rect2(band_x,band_y,1600.0,150.0),false,Color(1,1,1,band_a))
   draw_texture_rect(TEX_FOG_SOFT,Rect2(band_x+1600.0,band_y,1600.0,150.0),false,Color(1,1,1,band_a))
  # P1鸟群:两群编队剪影,比原7只散鸟存在感强
  for flock in range(2):
   var fx0=fposmod(float(flock)*760.0+t*(16.0+float(flock)*5.0)-camera_world.x*WORLD_SCALE*PARALLAX_L1,1600.0)-160.0
   var fy0=95.0+float(flock)*120.0
   for i in range(7):
    var bx2=fx0+float(i%4)*34.0+float(i/4)*17.0
    var by2=fy0+absf(float(i%4)-1.5)*13.0+float(i/4)*22.0+sin(t*1.8+float(i)*2.4)*4.0
    var flap=sin(t*6.0+float(i)*1.7+float(flock)*2.0)*3.5
    var bc=Color(0.08,0.28,0.38,0.55*sky_w)
    draw_arc(Vector2(bx2-8,by2+flap*0.4),8.5,PI*1.12,PI*1.88,10,bc,2.0)
    draw_arc(Vector2(bx2+8,by2+flap*0.4),8.5,PI*1.12,PI*1.88,10,bc,2.0)
 if surface_ring > 0.01:
  var ring_pos := screen_point(Vector2(pos.x, SEA_Y))
  var ring_t := 1.0 - surface_ring
  var ring_radius := 20.0 + ring_t * 180.0
  var ring_alpha := surface_ring * 0.72
  draw_arc(ring_pos, ring_radius, 0.0, TAU, 64, Color(0.72, 0.96, 1.0, ring_alpha), 5.0)
  draw_arc(ring_pos, ring_radius * 0.72, 0.0, TAU, 56, Color(1.0, 1.0, 1.0, ring_alpha * 0.72), 2.5)
  for i in range(12):
   var ra := TAU * float(i) / 12.0
   draw_circle(ring_pos + Vector2(cos(ra) * ring_radius, sin(ra) * ring_radius * 0.35), 2.0 + surface_ring * 2.0, Color(0.78, 0.96, 1.0, ring_alpha))
 if surface_flash > 0.01:
  draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.78, 0.95, 1.0, surface_flash * 0.12))
 # 7) 高度标尺（虚线 + 标签）;开始界面不画(去杂乱)
 for mark in ([[45.0,"浅海"],[105.0,"海面"],[150.0,"半空"],[320.0,"高空"],[500.0,"大气层"],[680.0,"月球"],[900.0,"宇宙"]] if state not in [State.MENU,State.HELP,State.ACHIEVEMENTS,State.AQUARIUM] else []):
  var m:=float(mark[0])
  var sy=360.0-(m-cam_y)*WORLD_SCALE
  if sy>150.0 and sy<540.0:
   var x=190.0
   while x<1120.0:
    draw_line(Vector2(x,sy),Vector2(x+22.0,sy),Color(1,1,1,0.16),1.5);x+=44.0
   draw_string(CN_FONT,Vector2(69,sy+6),"%dm %s"%[int(m),str(mark[1])],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color(0.02,0.12,0.18,0.75))
   draw_string(CN_FONT,Vector2(68,sy+5),"%dm %s"%[int(m),str(mark[1])],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color(0.95,0.98,1,0.95))
 if state not in [State.MENU,State.HELP,State.ACHIEVEMENTS,State.AQUARIUM]:
  var phase_col=Color(0.04,0.30,0.38,0.85) if cam_y<540.0 else Color(1,1,1,0.80) # A浅天上深字可读
  draw_string(CN_FONT,Vector2(461,37),"%s %.0fm"%[phase_at(cam_y),cam_y],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color(1,1,1,0.45))
  draw_string(CN_FONT,Vector2(460,36),"%s %.0fm"%[phase_at(cam_y),cam_y],HORIZONTAL_ALIGNMENT_LEFT,-1,13,phase_col)
 interactables.draw_items(self, camera_world, Callable(self, "screen_point"), CN_FONT, t)
 # 8) 近景主角：大炮（底座+可旋转炮管，真3D精灵）与鱼
 var cannon=screen_point(Vector2(0,FLOOR_Y))
 var pivot=cannon+Vector2(0,-58)
 var dir=Vector2(cos(deg_to_rad(angle)),-sin(deg_to_rad(angle)))
 var recoil=dir*-11.0*muzzle
 if cannon.x>-420.0 and cannon.x<1700.0 and floor_y>-160.0:
  _draw_launcher(cannon,pivot,dir,recoil,t)
  if state not in [State.MENU,State.HELP,State.ACHIEVEMENTS,State.AQUARIUM]:
   draw_set_transform(cannon+Vector2(-128,2),0.0,Vector2(1.0,0.32));draw_circle(Vector2.ZERO,44.0,Color(0.55,0.35,0.95,0.20));draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE) # P2融合装置地面光晕,明确贴地非空中道具
   _sprite(TEX_FUSION,cannon+Vector2(-128,-24),Vector2(76,76),Vector2(0.5,0.5),0.0,Color(1,1,1,0.75 if state==State.CHARGING else 0.92))
  # 形态名牌(开始界面隐藏,只留草鱼+弹弓)
  if state not in [State.MENU,State.HELP,State.ACHIEVEMENTS,State.AQUARIUM]:
   draw_string(CN_FONT,cannon+Vector2(1,39),"%s Lv.%d"%[launcher_name(),cannon_lv],HORIZONTAL_ALIGNMENT_CENTER,-1,16,Color(0.02,0.10,0.16,0.6))
   draw_string(CN_FONT,cannon+Vector2(0,38),"%s Lv.%d"%[launcher_name(),cannon_lv],HORIZONTAL_ALIGNMENT_CENTER,-1,16,Color(1.0,0.85,0.45))
 var muzzle_pos=pivot+recoil+dir*(106.0 if cannon_lv==1 else (70.0 if cannon_lv==2 else 188.0))
 if muzzle>0.0 or state==State.CHARGING:
  var charge_glow := charge if state==State.CHARGING else 0.0
  var pulse := 0.78 + 0.22 * sin(t * 18.0)
  var glow_scale := maxf(muzzle, 0.22 + charge_glow * 0.9) * pulse
  draw_circle(muzzle_pos,42.0*glow_scale,Color(1.0,0.48,0.12,0.16*glow_scale))
  draw_circle(muzzle_pos,27.0*glow_scale,Color(1.0,0.72,0.22,0.38*glow_scale))
  draw_circle(muzzle_pos+dir*16.0,15.0*glow_scale,Color(0.85,0.97,1.0,0.55*glow_scale))
  draw_circle(muzzle_pos,9.0*glow_scale,Color(1.0,0.98,0.82,0.92*glow_scale))
  if state==State.CHARGING and charge>0.65:
   for i in range(3):
    var arc_radius := 34.0 + float(i) * 9.0 + sin(t * 9.0 + float(i)) * 2.0
    draw_arc(muzzle_pos,arc_radius,t*1.5+float(i),t*1.5+float(i)+PI*1.35,28,Color(1.0,0.76,0.3,0.42*charge),2.0)
 # 发射水环沿炮口方向扩张，落地水环随撞击速度变化。
 if settings.particles and muzzle>0.0 and state==State.FLYING:
  var progress := 1.0-muzzle
  var center: Vector2 = muzzle_pos+dir*(progress*72.0)
  var side := Vector2(-dir.y,dir.x)
  var ring := PackedVector2Array()
  for j in range(33):
   var a := TAU*float(j)/32.0
   ring.append(center+side*cos(a)*(12.0+progress*44.0)+dir*sin(a)*(5.0+progress*10.0))
  draw_polyline(ring,Color(0.68,0.95,1.0,0.8*muzzle),2.5,true)
  for j in range(7):
   var offset := (float(j)-3.0)/3.0
   var tip: Vector2 = muzzle_pos+dir*(18.0+progress*95.0)+side*offset*(12.0+progress*35.0)
   draw_line(tip-dir*(8.0+12.0*muzzle),tip,Color(0.8,0.97,1.0,0.65*muzzle),2.0,true)
 if settings.particles and bounce_fx_time>0.0:
  var origin := screen_point(bounce_fx_pos)
  var spread := (1.0-bounce_fx_time)*(25.0+55.0*bounce_fx_power)+12.0
  var ring := PackedVector2Array()
  for j in range(33):
   var a := TAU*float(j)/32.0
   ring.append(origin+Vector2(cos(a)*spread,sin(a)*spread*0.22))
  draw_polyline(ring,Color(0.65,0.94,1.0,bounce_fx_time*0.75),2.0,true)
 var tint=Color.WHITE.lerp(fish.a,0.36)
 if state==State.FLYING:
  var fp=screen_point(pos)
  if settings.particles and vel.y < -12.0:
   var fall_strength := clampf((-vel.y-12.0)/65.0,0.0,1.0)
   for i in range(12):
    var phase := fposmod(float(i)*0.173+flight_time*(0.8+fall_strength),1.0)
    var streak_pos: Vector2 = fp+Vector2(-155.0+float(i%6)*63.0,-150.0+phase*300.0)
    draw_line(streak_pos,streak_pos+Vector2(-4.0,-18.0-35.0*fall_strength),Color(0.75,0.94,1.0,0.32*fall_strength*sin(phase*PI)),1.8,true)
  for i in range(trail.size()):
   var f=1.0-float(i)/26.0
   var tc=Color(0.65,0.93,1,0.30*f) if pos.y<SEA_Y else Color(1,0.80,0.42,0.34*f)
   var tail_a: Vector2 = screen_point(trail[i])
   var tail_b: Vector2 = screen_point(trail[i+1]) if i+1<trail.size() else tail_a
   draw_line(tail_a,tail_b,Color(0.02,0.08,0.13,tc.a*0.45),2.0+9.0*f,true)
   draw_line(tail_a,tail_b,tc,1.0+5.0*f,true)
  _draw_fish(fp,tint,fish.b,fish_angle+(sin(t*14.0)*0.35 if dizzy_time>0.0 else 0.0))
 elif state==State.SETTLED:
  _draw_fish(screen_point(pos)+Vector2(0,-16),tint,fish.b,0.15)
 else:
  var bob=sin(t*2.2)*3.0
  var squash=1.0-charge*0.10 if state==State.CHARGING else 1.0
  var pull := charge*58.0 if state==State.CHARGING else 0.0
  var load_pos: Vector2
  var pouch_pos := Vector2.ZERO
  if cannon_lv==1: # 弹弓:鱼坐皮兜,蓄力沿瞄准反方向拉开,皮筋随之绷紧
   var geo=_sling_geo(pivot,dir)
   pouch_pos=geo.pouch-dir*pull+Vector2(0,bob*0.4)
   load_pos=pouch_pos+dir*44.0+Vector2(0,bob)
   var perp=Vector2(dir.y,-dir.x)
   for tip in [geo.tip_a,geo.tip_b]: # 双股皮筋:深描边+红筋+高光
    var anchor=pouch_pos+perp*(20.0 if tip==geo.tip_a else -20.0)
    draw_line(tip,anchor,Color(0.30,0.08,0.06),7.0)
    draw_line(tip,anchor,Color(0.72,0.26,0.19),4.5)
    draw_line(tip+Vector2(-1.5,-1.5),anchor+Vector2(-1.5,-1.5),Color(1.0,0.55,0.42,0.55),2.0)
   # 皮兜后片(鱼身后)
   draw_colored_polygon(PackedVector2Array([pouch_pos+perp*26.0,pouch_pos+dir*16.0+perp*15.0,pouch_pos+dir*19.0,pouch_pos+dir*16.0-perp*15.0,pouch_pos-perp*26.0,pouch_pos-dir*12.0]),Color(0.42,0.26,0.14))
  elif cannon_lv==2: # 投石机勺斗:蓄力往后拉
   load_pos=pivot+Vector2(6,-6)-dir*pull+Vector2(0,bob)
  else: # 大炮/高科技:塞在炮底海水里探头,不卡管口
   load_pos=pivot+dir*50.0+Vector2(dir.y,-dir.x)*46.0+Vector2(0,bob)
   draw_circle(pivot+dir*46.0,34.0,Color(0.35,0.75,0.95,0.35))
   draw_arc(pivot+dir*46.0,34.0,0,TAU,32,Color(0.75,0.95,1,0.5),2.0)
  _draw_fish(load_pos,tint,fish.b,-deg_to_rad(angle),squash,0.74 if cannon_lv==1 else 1.0)
  if cannon_lv==1: # 皮兜前带压住鱼尾侧,兜住不僵硬
   var perp2=Vector2(dir.y,-dir.x)
   var strap=PackedVector2Array([pouch_pos+perp2*26.0,pouch_pos+dir*17.0+perp2*13.0,pouch_pos+dir*20.0,pouch_pos+dir*17.0-perp2*13.0,pouch_pos-perp2*26.0,pouch_pos+dir*2.0])
   draw_colored_polygon(strap,Color(0.55,0.36,0.19))
   draw_polyline(PackedVector2Array([strap[0],strap[1],strap[2],strap[3],strap[4]]),Color(0.30,0.18,0.09),2.5)
  if cannon_lv==3: # GPT大炮前层遮鱼下半身
   _sprite(TEX_CANNON_GPT,pivot+Vector2(26,18)+recoil,Vector2(300,300),Vector2(0.5,0.62),-deg_to_rad(angle-34.0),Color(1,1,1,0.92))
 if state in [State.FLYING,State.SETTLED]:
  var dist_light=cam_y<540.0 # P1浅天深青字+白影/太空白字+深影
  draw_string(CN_FONT,Vector2(642,60),"%.2f km"%[distance/1000.0],HORIZONTAL_ALIGNMENT_CENTER,-1,30,Color(1,1,1,0.65) if dist_light else Color(0.02,0.10,0.16,0.75))
  draw_string(CN_FONT,Vector2(640,58),"%.2f km"%[distance/1000.0],HORIZONTAL_ALIGNMENT_CENTER,-1,30,Color(0.03,0.27,0.36,0.95) if dist_light else Color(1,1,1,0.95))
 if combo>=2 and state==State.FLYING:
  var combo_scale: float = 1.0+minf(float(combo),8.0)*0.06
  draw_string(CN_FONT,Vector2(560,118),"COMBO x%d"%combo,HORIZONTAL_ALIGNMENT_CENTER,-1,int(34.0*combo_scale),Color(1.0,0.72,0.2,clampf(combo_timer,0.0,1.0)))
 for floater in floaters:
  var life: float = float(floater.life)
  var fc: Color = Color(floater.color); fc.a = clampf(life / 1.2, 0.0, 1.0)
  draw_string(CN_FONT, screen_point(Vector2(floater.pos) + Vector2(0.0, (1.2 - life) * 14.0)), str(floater.text), HORIZONTAL_ALIGNMENT_CENTER, -1, 18, fc)
 # 9) 轨迹预测（保留原物理）+ 粒子
 if state in [State.READY,State.CHARGING] and bool(settings.trajectory):
  var pred_charge=charge if state==State.CHARGING else 0.80 # 待发预览甜点抛物线
  var pts=predict_points(pred_charge,angle)
  for i in range(pts.size()):
   if i%2==1:
    var sp=screen_point(pts[i]);var fade=1.0-float(i)/200.0
    draw_circle(sp,4.2,Color(0.02,0.14,0.22,0.35*fade));draw_circle(sp,3.2,Color(0.80,0.97,1.0,0.85*fade));draw_arc(sp,5.4,0,TAU,16,Color(0.80,0.97,1.0,0.35*fade),1.2)
 for q in particles:
  var qc=q.color as Color;qc.a*=clampf(float(q.life)/float(q.max),0.0,1.0)
  draw_circle(screen_point(q.pos),maxf(0.6,float(q.r)*float(q.life)/float(q.max)),qc)
 _draw_foreground(t) # L3前景碎片(鱼之后,1.22视差)
 _draw_near_fog(cam_y) # L3四角雾
 draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _sling_geo(pivot:Vector2,dir:Vector2)->Dictionary:
 # 弹弓几何:叉心沿瞄准方向前探,双叉尖分居瞄准轴两侧,皮兜在叉心后方
 var perp=Vector2(dir.y,-dir.x)
 var fc=pivot+dir*16.0
 return {"fork":fc,"tip_a":fc+dir*96.0+perp*58.0,"tip_b":fc+dir*96.0-perp*58.0,"pouch":fc-dir*34.0}
func _taper(a:Vector2,b:Vector2,wa:float,wb:float,col:Color)->void:
 # 锥形杆件(带深描边):替代等宽线条,木柄/叉臂有体积感
 var d=(b-a).normalized(); var n=Vector2(d.y,-d.x)
 var pts=PackedVector2Array([a+n*wa*0.5,b+n*wb*0.5,b-n*wb*0.5,a-n*wa*0.5])
 draw_colored_polygon(pts,col)
 draw_polyline(PackedVector2Array([pts[0],pts[1],pts[2],pts[3],pts[0]]),Color(0.16,0.09,0.04,0.85),2.5)
func _draw_launcher(cannon:Vector2,pivot:Vector2,dir:Vector2,recoil:Vector2,t:float)->void:
 # 发射器形态(AI设计,横版2D侧面):1弹弓 2投石机 3GPT大炮 4-8高科技
 var perp=Vector2(dir.y,-dir.x)
 if cannon_lv==1: # 弹弓重做:珊瑚礁底座+木柄+随瞄准角倾斜的Y叉(叉口朝发射方向)
  var geo=_sling_geo(pivot,dir)
  var fc:Vector2=geo.fork
  # 礁石底座:三块叠石+珊瑚枝+藤壶
  draw_circle(cannon+Vector2(-38,-2),27.0,Color(0.23,0.30,0.33)); draw_circle(cannon+Vector2(40,0),31.0,Color(0.20,0.27,0.30))
  draw_circle(cannon+Vector2(0,-4),35.0,Color(0.27,0.35,0.38))
  draw_arc(cannon+Vector2(0,-4),35.0,PI*1.05,PI*1.95,20,Color(0.45,0.58,0.60),4.0)
  for bx in [-44.0,-18.0,22.0,48.0]: draw_circle(cannon+Vector2(bx,2.0-absf(bx)*0.12),4.5,Color(0.85,0.80,0.70))
  draw_line(cannon+Vector2(-52,8),cannon+Vector2(-66,-22),Color(0.95,0.50,0.42),7.0)
  draw_line(cannon+Vector2(-60,-8),cannon+Vector2(-78,-20),Color(0.95,0.50,0.42),5.0)
  draw_line(cannon+Vector2(54,10),cannon+Vector2(64,-16),Color(0.98,0.62,0.45),6.0)
  # 木柄:锥形+木纹+皮绳缠绕+黄铜箍
  _taper(cannon+Vector2(0,4),fc,36.0,25.0,Color(0.40,0.24,0.12))
  _taper(cannon+Vector2(-5,2),fc+Vector2(-4,0),13.0,9.0,Color(0.55,0.36,0.19))
  for i in range(3):
   var gp=cannon.lerp(fc,0.25+float(i)*0.22)
   draw_arc(gp,15.0-float(i)*1.5,PI*0.15,PI*0.85,14,Color(0.28,0.16,0.08,0.7),2.0)
  var collar=cannon.lerp(fc,0.78)
  draw_line(collar+Vector2(-15,3),collar+Vector2(15,-3),Color(0.85,0.62,0.25),9.0)
  draw_line(collar+Vector2(-15,0),collar+Vector2(15,-6),Color(1.0,0.82,0.42),3.0)
  # Y叉双臂:锥形木臂+高光面+叉尖皮革缠头(蓄力时叉尖微弯向皮兜)
  var flex=dir*-charge*9.0 if state==State.CHARGING else Vector2.ZERO
  for tip in [geo.tip_a+flex,geo.tip_b+flex]:
   _taper(fc,tip,24.0,15.0,Color(0.45,0.28,0.14))
   _taper(fc+Vector2(-4,-2),tip+Vector2(-3,-2),9.0,6.0,Color(0.62,0.42,0.22))
   draw_circle(tip,10.0,Color(0.52,0.33,0.17))
   draw_arc(tip,10.0,0,TAU,20,Color(0.30,0.18,0.09),2.5)
   var wrap=tip-dir*13.0
   draw_line(wrap+perp*9.0,wrap-perp*9.0,Color(0.62,0.20,0.15),7.0) # 皮筋固定缠头
  draw_circle(fc,15.0,Color(0.50,0.32,0.16)); draw_arc(fc,15.0,0,TAU,24,Color(0.30,0.18,0.09),2.5)
 elif cannon_lv==2: # 投石机:木架+轮+勺斗臂(随角度)
  for wx in [-52.0,52.0]:
   draw_circle(cannon+Vector2(wx,-6),24.0,Color(0.32,0.20,0.11)); draw_circle(cannon+Vector2(wx,-6),10.0,Color(0.72,0.52,0.28))
  draw_line(cannon+Vector2(-66,-24),cannon+Vector2(66,-24),Color(0.42,0.26,0.13),16.0)
  draw_line(cannon+Vector2(-46,-24),pivot,Color(0.42,0.26,0.13),14.0)
  draw_line(cannon+Vector2(46,-24),pivot,Color(0.42,0.26,0.13),14.0)
  var arm_end=pivot+dir*128.0+recoil
  draw_line(pivot-dir*44.0,arm_end,Color(0.52,0.33,0.16),15.0)
  draw_arc(arm_end,30.0,-deg_to_rad(angle)-2.4,-deg_to_rad(angle)+0.6,18,Color(0.62,0.40,0.20),11.0) # 勺斗
  draw_circle(pivot,13.0,Color(0.80,0.62,0.30))
 elif cannon_lv==3: # 大炮:GPT道具版整炮
  _sprite(TEX_CANNON_GPT,pivot+Vector2(26,18)+recoil,Vector2(300,300),Vector2(0.5,0.62),-deg_to_rad(angle-34.0),Color.WHITE)
 else: # 高科技:磁轨/等离子/量子/星舰/飞升炮,等级越高环越多越亮
  var glow=[Color(0.35,0.85,1.0),Color(0.75,0.45,1.0),Color(0.45,1.0,0.85),Color(1.0,0.75,0.30),Color(1.0,0.45,0.75)][clampi(cannon_lv-4,0,4)]
  draw_circle(cannon+Vector2(0,4),44.0,Color(0.10,0.16,0.24)); draw_arc(cannon+Vector2(0,4),44.0,PI,TAU,24,glow,4.0)
  draw_line(cannon+Vector2(-30,-16),pivot,Color(0.16,0.24,0.36),18.0)
  draw_line(cannon+Vector2(30,-16),pivot,Color(0.16,0.24,0.36),18.0)
  var breech=pivot-dir*36.0+recoil; var tip=pivot+dir*196.0+recoil
  draw_line(breech+perp*17.0,tip+perp*13.0,Color(0.20,0.30,0.45),13.0) # 双轨
  draw_line(breech-perp*17.0,tip-perp*13.0,Color(0.20,0.30,0.45),13.0)
  draw_line(breech,tip,Color(glow,0.35+0.10*sin(t*6.0)),7.0) # 能量芯
  var rings=cannon_lv-2 # Lv4=2环 ... Lv8=6环
  for i in range(rings):
   var c=pivot+dir*(18.0+float(i)*30.0)+recoil
   draw_arc(c,30.0,0,TAU,28,Color(glow,0.85),5.0)
   draw_circle(c+perp*30.0,5.0,glow); draw_circle(c-perp*30.0,5.0,glow)
  draw_circle(breech,26.0,Color(0.14,0.22,0.34)); draw_arc(breech,26.0,0,TAU,24,glow,4.0)
  if cannon_lv>=7: # 星舰/飞升:翼片
   draw_colored_polygon(PackedVector2Array([pivot+Vector2(-16,-6),pivot+Vector2(-86,26),pivot+Vector2(-20,30)]),Color(0.20,0.30,0.48))
   draw_colored_polygon(PackedVector2Array([pivot+Vector2(16,-6),pivot+Vector2(86,26),pivot+Vector2(20,30)]),Color(0.20,0.30,0.48))

func setup_fish_collision() -> void:
 # 视觉与物理分离:固定胶囊跟随鱼主体,尾巴/鱼鳍动画不改变碰撞体
 var area := Area2D.new(); area.name = "FishCollision"; add_child(area)
 fish_collision = CollisionShape2D.new()
 var capsule := CapsuleShape2D.new(); capsule.radius = 30.0; capsule.height = 148.0
 fish_collision.shape = capsule; fish_collision.rotation = PI * 0.5
 area.add_child(fish_collision)
func _update_fish_collision() -> void:
 if fish_collision == null: return
 var area := fish_collision.get_parent() as Node2D
 if area == null: return
 if state == State.FLYING or state == State.SETTLED:
  area.position = screen_point(pos); area.rotation = fish_angle
 else:
  var cannon := screen_point(Vector2(0, FLOOR_Y)); var pivot := cannon + Vector2(0, -58)
  var dir := Vector2(cos(deg_to_rad(angle)), -sin(deg_to_rad(angle)))
  area.position = pivot + dir * 54.0; area.rotation = -deg_to_rad(angle)
func _draw_fish(c:Vector2,tint:Color,_b:Color,r:float,squash:float=1.0,scale_f:float=1.0)->void:
 # 鱼骨骼建模:脊柱网格变形(24x4网格+行波),尾端摆幅最大、头端近乎不动,无接缝
 # 摆幅随速度:飞得快摆得大;待发/结算小幅 idle 摆尾
 var is_initial: bool = str(fish.get("name","")) == "草鱼"
 var tex: Texture2D = TEX_INITIAL_FISH if is_initial else TEX_FISH
 var draw_tint: Color = Color.WHITE if is_initial else tint
 var base_size := Vector2(178.0, 99.0) if is_initial else Vector2(152.0, 95.0)
 var size=Vector2(base_size.x*squash*(1.0+fish_stretch-fish_squash*0.55),base_size.y/maxf(0.7,squash)*(1.0+fish_squash-fish_stretch*0.45))*scale_f
 var amp_px: float = 2.5 # 摆动幅度减少(频率随速度加快)
 if state==State.FLYING: amp_px=6.0 if skill_time>0.0 else 4.5 # 摆幅小恒定,摆频随速度(Evan)
 elif state==State.CHARGING: amp_px=4.0+charge*3.0
 elif state==State.SETTLED: amp_px=2.0
 var rect_pos=Vector2(-0.551*size.x,-0.5*size.y)
 var nx: int = 24
 var ny: int = 4
 var points:=PackedVector2Array()
 var uvs:=PackedVector2Array()
 var colors:=PackedColorArray()
 var grid: Array[Vector2] = []
 for iy in range(ny+1):
  for ix in range(nx+1):
   var u: float = float(ix)/float(nx) # 0=尾 1=头
   var v: float = float(iy)/float(ny)
   var bend: float = sin(fish_wiggle-u*4.2)*amp_px*pow(1.0-u,1.5)
   bend += sin(fish_wiggle+0.9)*amp_px*0.16*pow(u,2.0) # 鱼身反向扭动(头端小幅)
   var fin_zone: float = exp(-pow((u-0.62)*5.0,2.0)-pow((v-0.64)*4.0,2.0)) + exp(-pow((u-0.46)*5.0,2.0)-pow((v-0.14)*4.0,2.0))
   var fin_flutter: float = sin(fish_wiggle*2.0+u*3.0)*1.4*fin_zone # 鱼鳍细微活动
   grid.append(rect_pos+Vector2(u*size.x+fin_flutter*0.4,v*size.y+bend+fin_flutter))
 draw_set_transform(c+draw_offset,r,Vector2.ONE)
 for iy in range(ny):
  for ix in range(nx):
   var a: int = iy*(nx+1)+ix
   var b: int = a+1
   var d: int = a+nx+1
   var e: int = d+1
   points.clear(); uvs.clear(); colors.clear()
   for idx in [a,b,e,d]: # draw_primitive最多4点,一格一个四边形
    points.append(grid[idx])
    var gu: float = float(idx%(nx+1))/float(nx)
    var gv: float = float(idx/(nx+1))/float(ny)
    uvs.append(Vector2(gu,gv))
    colors.append(draw_tint)
   draw_primitive(points,colors,uvs,tex)
 draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

# ===== 程序化音效：运行时合成 AudioStreamWAV，无外部音频文件 =====
func setup_sfx() -> void:
 for i in range(8):
  var player:=AudioStreamPlayer.new()
  player.bus="Master"
  add_child(player)
  sfx_players.append(player)
 sfx_streams["launch"]=_synth(0.75,func(t:float,i:int)->float:
  var boom=sin(TAU*(40.0*t+40.0*(1.0-exp(-4.0*t))))*exp(-3.2*t)
  var splash=_noise(i)*exp(-9.0*t)*0.55
  var whistle=sin(TAU*(620.0*t+700.0*t*t))*exp(-4.5*t)*0.16
  return boom*0.85+splash+whistle)
 sfx_streams["boost"]=_synth(0.45,func(t:float,i:int)->float:
  var env=sin(PI*clampf(t/0.45,0.0,1.0))
  var sweep=sin(TAU*(300.0*t+650.0*t*t))*0.45
  return (sweep+_noise(i)*0.35)*env)
 sfx_streams["settle"]=_synth(0.85,func(t:float,i:int)->float:
  var notes=[659.25,783.99,987.77,1318.51]
  var v:=0.0
  for n in range(notes.size()):
   var lt=t-float(n)*0.13
   if lt>=0.0: v+=(sin(TAU*notes[n]*lt)+0.35*sin(TAU*notes[n]*2.0*lt))*exp(-5.5*lt)*0.32
  return v)
 sfx_streams["fusion"]=_synth(1.05,func(t:float,i:int)->float:
  var notes=[523.25,659.25,783.99,1046.5,1318.51,1567.98]
  var v:=0.0
  for n in range(notes.size()):
   var lt=t-float(n)*0.11
   if lt>=0.0: v+=(sin(TAU*notes[n]*lt)+0.25*sin(TAU*notes[n]*3.0*lt))*exp(-4.2*lt)*0.26
  v+=sin(TAU*(900.0*t+900.0*t*t))*exp(-3.0*t)*0.10
  return v)

 # 美术音效大更新：文件音效（audio-new合成）+ BGM高度crossfade + 蓄力循环
 for pair in [["splash","res://audio/splash.wav"],["coin","res://audio/coin.wav"],["spring","res://audio/spring.wav"],["trap","res://audio/trap.wav"],["break","res://audio/break.wav"],["click","res://audio/click.wav"]]:
  var stream = load(pair[1])
  if stream != null: sfx_streams[pair[0]] = stream
 charge_player = AudioStreamPlayer.new()
 charge_player.bus = "Master"
 var charge_stream = load("res://audio/charge_loop.ogg")
 if charge_stream is AudioStreamOggVorbis: charge_stream.loop = true
 charge_player.stream = charge_stream
 charge_player.volume_db = -10.0
 add_child(charge_player)
 for bgm_path in ["res://audio/bgm_sea.ogg", "res://audio/bgm_sky.ogg"]:
  var bgm_player := AudioStreamPlayer.new()
  bgm_player.bus = "Master"
  var bgm_stream = load(bgm_path)
  if bgm_stream is AudioStreamOggVorbis: bgm_stream.loop = true
  bgm_player.stream = bgm_stream
  bgm_player.volume_db = -50.0
  add_child(bgm_player)
  bgm_players.append(bgm_player)
  bgm_player.play()

func _update_bgm_targets() -> void:
 var sky := _smooth(SEA_Y - 10.0, SEA_Y + 80.0, camera_world.y) # BGM:水下深海轨->出水天空轨
 bgm_targets["sky"] = sky
 bgm_targets["deep"] = 1.0 - sky

func _noise(i:int) -> float:
 var x=sin(float(i)*12.9898)*43758.5453
 return (x-floor(x))*2.0-1.0

func _synth(duration:float,fn:Callable) -> AudioStreamWAV:
 var rate:=22050
 var frames:=int(duration*float(rate))
 var data:=PackedByteArray()
 data.resize(frames*2)
 for i in range(frames):
  var v=clampf(float(fn.call(float(i)/float(rate),i)),-1.0,1.0)
  data.encode_s16(i*2,int(v*32767.0*0.9))
 var stream:=AudioStreamWAV.new()
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate=rate
 stream.stereo=false
 stream.data=data
 return stream

func play_sfx(sfx_name:String,volume_db:float=0.0,pitch:float=1.0) -> void:
 var stream=sfx_streams.get(sfx_name)
 if stream==null:return
 for player in sfx_players:
  if not player.playing:
   player.stream=stream
   player.volume_db=volume_db+linear_to_db(maxf(0.001,float(settings.volume)))
   player.pitch_scale=pitch
   player.play()
   sfx_played.append(sfx_name)
   return
 # 全忙时抢占第一个，避免关键音效丢失
 var first=sfx_players[0]
 first.stream=stream;first.volume_db=volume_db+linear_to_db(maxf(0.001,float(settings.volume)));first.pitch_scale=pitch;first.play()
 sfx_played.append(sfx_name)

# ===== 实机自测：--sfx-test [--shot 路径]，走完 融合→蓄力发射→助推→落地结算 全流程 =====
func run_sfx_test() -> void:
 await get_tree().create_timer(0.3).timeout
 state=State.READY; menu_panel.visible=false; sfx_played.clear()
 cash=1000
 fuse()
 await get_tree().create_timer(0.4).timeout
 start_charge()
 charge=0.80
 release_charge()
 await get_tree().create_timer(0.6).timeout
 use_boost()
 await get_tree().create_timer(0.5).timeout
 # 送到海底低速落地，走真实 simulate 的结算路径（弹跳次数耗尽）
 skill_time=0.0; skill_cd=0.0 # 推进结束再落地,右前方推力不再把鱼抬起
 pos=Vector2(maxf(pos.x,120.0),FLOOR_Y+0.5)
 vel=Vector2(2.0,-2.0)
 bounce_count=99
 landing_wait=0.0
 await get_tree().create_timer(2.0).timeout
 var args=OS.get_cmdline_user_args()
 if "--shot" in args:
  get_viewport().get_texture().get_image().save_png(args[args.find("--shot")+1])
 var ok=state==State.SETTLED and sfx_played.has("fusion") and sfx_played.has("launch") and sfx_played.has("boost") and sfx_played.has("settle") and sfx_streams.has("splash") and sfx_streams.has("coin") and bgm_players.size()==2
 var peaks={}
 for k in ["launch","boost","settle","fusion"]:
  var st=sfx_streams.get(k)
  if st==null or st.data.size()<1000: ok=false;continue
  var peak:=0;var energy:=0.0
  for i in range(0,st.data.size(),2):
   var v=absf(float(st.data.decode_s16(i)))
   peak=maxi(peak,int(v));energy+=v*v
  var rms=sqrt(energy/float(st.data.size()/2))/32768.0
  peaks[k]="%.2f/%.3f"%[float(peak)/32768.0,rms]
  if peak<8000 or peak>32767 or rms<0.02: ok=false
 print("SFX_PEAK_RMS ",peaks)
 print("SFX_TEST ", "OK" if ok else "FAIL", " played=", sfx_played, " state=", state, " cash=", cash, " fish=", fish.name, " traits=", fish.traits)
 get_tree().quit(0 if ok else 1)
