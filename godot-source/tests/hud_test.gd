extends Node
# HUD 重做回归：弧形仪表拖动 + 顶部工作台开关保状态
# 运行: Godot --path . res://tests/hud_test.tscn (Xvfb 可截图)
var game: Node
var failures: Array[String] = []

func check(cond: bool, label: String) -> void:
	if cond:
		print("PASS: ", label)
	else:
		failures.append(label)
		print("FAIL: ", label)

func shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		return
	var img := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://") + "../" + name
	img.save_png(path)
	print("SHOT: ", path)

func mouse_button(pos: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = pos
	e.pressed = pressed
	game.angle_dial._input(e)

func mouse_motion(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	game.angle_dial._input(e)

func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true # 测试不写真实存档(防污染)
	await get_tree().create_timer(0.6).timeout
	game.begin_run() # 直达待发,初始草鱼
	await get_tree().create_timer(0.3).timeout
	check(game.state == 1, "进入 READY")
	check(game.angle_dial.visible, "垂直角度条可见")
	check(game.workbench_bar.visible, "顶部工作台可见")
	check(not game.upgrade_panel.visible and not game.fusion_panel.visible, "工作台菜单默认不展开")
	await shot("hud-after.png")
	# 拖动指针: 从当前钮位置拖到 65° 方向
	var knob: Vector2 = game.angle_dial.knob_pos()
	mouse_button(knob, true)
	check(game.angle_dial.dragging, "按下指针开始拖动")
	check(game.state == 1, "拖动不误触发发射 state=READY")
	var target: Vector2 = Vector2(game.angle_dial.TRACK_X, game.angle_dial._y_for_angle(65.0))
	mouse_motion(target)
	check(absf(game.angle_target - 65.0) < 0.6, "拖到 65° angle_target=%.1f" % game.angle_target)
	# 拖出上限应钳制到 78
	mouse_motion(Vector2(game.angle_dial.TRACK_X, -100.0))
	check(game.angle_target <= 78.0, "拖过上限钳制 78° 实际 %.1f" % game.angle_target)
	mouse_motion(target)
	mouse_button(target, false)
	check(not game.angle_dial.dragging, "松开结束拖动")
	await get_tree().create_timer(0.5).timeout
	check(absf(game.angle - 65.0) < 1.5, "炮管同步转到 65° 实际 %.1f" % game.angle)
	# 键盘精细调整 Shift+A = +0.5
	var e := InputEventKey.new()
	e.keycode = KEY_A
	e.pressed = true
	e.shift_pressed = true
	game._input(e)
	check(absf(game.angle_target - 65.5) < 0.01, "Shift+A 精细 +0.5° -> %.1f" % game.angle_target)
	# 蓄力中打开工作台: 保角度/蓄力/状态
	var sp := InputEventKey.new()
	sp.keycode = KEY_SPACE
	sp.pressed = true
	game._input(sp)
	await get_tree().create_timer(0.5).timeout
	check(game.state == 2 and game.charge > 0.1, "蓄力中 charge=%.2f" % game.charge)
	var charge_before: float = game.charge
	game.open_workbench("upgrade")
	check(game.state == 10, "打开改装菜单 state=WORKBENCH")
	check(game.upgrade_panel.visible, "改装面板可见")
	check(absf(game.charge - charge_before) < 0.001, "打开菜单不重置蓄力 %.2f" % game.charge)
	await get_tree().create_timer(0.3).timeout
	check(absf(game.charge - charge_before) < 0.001, "菜单打开期间蓄力冻结")
	await shot("hud-workbench.png")
	game.open_workbench("backpack")
	check(game.backpack_panel.visible and not game.upgrade_panel.visible, "切换到背包面板")
	game.open_workbench("achievement")
	check(game.achievement_panel.visible, "切换到成就面板")
	await shot("hud-achievement.png")
	# 松开空格后关闭菜单 -> 回到蓄力并因空格已松开发射(不重置)
	var sp2 := InputEventKey.new()
	sp2.keycode = KEY_SPACE
	sp2.pressed = false
	game._input(sp2)
	game.close_workbench()
	await get_tree().create_timer(0.2).timeout
	check(game.state == 3, "关闭菜单回到游戏并完成发射 state=FLYING")
	check(absf(game.angle_target - 65.5) < 0.01, "角度保留 %.1f" % game.angle_target)
	print("RESULT: ", "ALL PASS" if failures.is_empty() else "FAILURES=%s" % str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
