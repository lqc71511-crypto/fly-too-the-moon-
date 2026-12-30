extends Node
# 第一阶段实机回归测试：真实按键事件驱动主场景
# 运行: Godot --path . res://tests/stage1_test.tscn (需显示器/Xvfb 才能截图)
var game: Node
var failures: Array[String] = []

func check(cond: bool, label: String) -> void:
	if cond:
		print("PASS: ", label)
	else:
		failures.append(label)
		print("FAIL: ", label)

func key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	game._input(e)

func shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		return
	var img := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://") + "../" + name
	img.save_png(path)
	print("SHOT: ", path)

func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true # 测试不写真实存档(防污染)
	await get_tree().create_timer(0.6).timeout
	# State enum: MENU=0 READY=1 CHARGING=2 FLYING=3 SETTLED=4
	check(game.state == 0, "启动进入主菜单 state=MENU")
	await shot("stage1-menu.png")
	# 菜单中按空格不应开始蓄力
	key(KEY_SPACE, true)
	await get_tree().create_timer(0.2).timeout
	check(game.state == 0, "菜单中空格不触发蓄力")
	key(KEY_SPACE, false)
	# 无教程/无选鱼:打开直达简化开始界面,开始游戏直达待发(2026-12-30)
	check(game.state == 0 and game.menu_panel.visible, "打开直达简化开始界面")
	check(game.get("tutorial_panel") == null and game.get("tutorial_step") == null, "无教程节点/流程")
	check(game.menu_buttons.size() == 2 and game.menu_buttons[0].text == "开始游戏", "菜单核心入口=开始游戏+每日挑战")
	check(not game.hud_top.visible and not game.hud_bottom.visible, "菜单态不露现金条/蓄力底栏")
	game.begin_run()
	check(not game.menu_panel.visible, "开始后菜单隐藏")
	check(str(game.fish.name) == "草鱼", "初始鱼=草鱼")
	await get_tree().create_timer(0.2).timeout
	check(game.state == 1, "开始后 state=READY")
	# 调角度 A 增大 / D 减小
	var a0: float = game.angle_target
	key(KEY_A, true); key(KEY_A, false)
	check(game.angle_target > a0, "A 增大炮口角度 %.0f->%.0f" % [a0, game.angle_target])
	key(KEY_D, true); key(KEY_D, false); key(KEY_D, true); key(KEY_D, false)
	check(game.angle_target < a0, "D 减小炮口角度 ->%.0f" % game.angle_target)
	game.angle_target = 48.0
	await get_tree().create_timer(0.4).timeout
	check(absf(game.angle - 48.0) < 1.0, "角度平滑跟随到 48° (实际 %.1f)" % game.angle)
	# 蓄力到甜点区
	key(KEY_SPACE, true)
	check(game.state == 2, "按住空格 state=CHARGING")
	check(game.hud_bottom.visible, "蓄力时底栏可见无教程遮挡")
	var guard := 0
	while game.charge < 0.78 and guard < 300:
		await get_tree().process_frame
		guard += 1
	check(game.charge >= 0.72 and game.charge <= 0.88, "蓄力进入甜点区 charge=%.2f" % game.charge)
	check(game.charge_bar.value > 0.7, "蓄力条同步显示 %.2f" % game.charge_bar.value)
	await shot("stage1-charging.png")
	# 松开发射
	var cash0: int = game.cash
	key(KEY_SPACE, false)
	check(game.state == 3, "松开空格 state=FLYING")
	check(game.vel.length() > 50.0, "发射初速 %.1f m/s" % game.vel.length())
	check(game.boosts == 0 and game.skill_cd == 0.0, "v0.2无补射次数,放屁技能就绪")
	check(game.shake > 0.0, "发射镜头震动 shake=%.2f" % game.shake)
	# 三次补射
	await get_tree().create_timer(0.7).timeout
	await shot("stage1-flying.png")
	var before: Vector2 = game.vel
	key(KEY_J, true); key(KEY_J, false)
	check(game.skill_time > 0.0, "J触发放屁推进 skill_time=%.2f" % game.skill_time)
	await get_tree().create_timer(0.5).timeout
	check(game.vel.length() > before.length() - 20.0, "放屁持续推力生效 %.1f->%.1f" % [before.length(), game.vel.length()])
	check(game.skill_cd > 0.0, "技能进入冷却 cd=%.2f" % game.skill_cd)
	check(game.camera_world.x > 5.0, "镜头跟随鱼 camera_x=%.1f pos_x=%.1f" % [game.camera_world.x, game.pos.x])
	# 固定步长推进，避免无窗口测试的帧率影响等待时间。
	guard = 0
	while game.state == 3 and guard < 180 * 60:
		game.simulate(1.0 / 60.0)
		guard += 1
	check(game.state == 4, "落地结算 state=SETTLED (等待帧数 %d)" % guard)
	check(game.distance > 100.0, "飞行距离 %.1f m 最高 %.1f m" % [game.distance, game.height_peak])
	check(game.cash > cash0, "结算发钱 cash %d->%d" % [cash0, game.cash])
	await get_tree().create_timer(0.3).timeout
	await shot("stage1-settled.png")
	# R 重开
	key(KEY_R, true); key(KEY_R, false)
	check(game.state == 1, "结算后 R 重新装填 state=READY")
	print("RESULT: ", "ALL PASS" if failures.is_empty() else "FAILURES=%s" % str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
