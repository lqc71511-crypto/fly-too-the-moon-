extends Node
# stage3: 落地惯性 / 地面陷阱 / 鱼骨骼尾摆
var failures: Array[String] = []
var game: Node = null

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: ", label)
	else:
		failures.append(label)
		print("FAIL: ", label)

func _ready() -> void:
	var packed: PackedScene = load("res://Main.tscn")
	game = packed.instantiate()
	add_child(game)
	game.test_mode = true # 测试不写真实存档(防污染)
	await get_tree().create_timer(0.6).timeout
	game.begin_run()
	game.choose_fish(6)

	# 1) 陷阱只在地面:扫2000m内全部道具
	var trap_count := 0
	var air_trap := 0
	var x := 0.0
	while x < 2000.0:
		for item in game.interactables.items_near(Vector2(x, 0)):
			if str(item.kind) == "trap":
				trap_count += 1
				if Vector2(item.pos).y > -9.0:
					air_trap += 1
		x += 120.0
	check(air_trap == 0, "空中无紫水母陷阱 air_trap=%d" % air_trap)
	check(trap_count > 0, "地面仍有陷阱 count=%d" % trap_count)

	# 2) 落地惯性:高速触地先弹跳保留水平速度,再滑行停稳才结算
	game.start_charge()
	game.charge = 0.80
	game.release_charge()
	game.pos = Vector2(300.0, -11.0)
	game.vel = Vector2(45.0, -35.0)
	game.bounce_count = 0
	game.simulate(1.0 / 60.0)
	# 可能先撞道具;只断言弹跳或滑行后水平速度仍显著保留
	check(game.vel.x > 20.0, "触地后水平惯性保留 vx=%.1f vy=%.1f" % [game.vel.x, game.vel.y])
	# 贴地滑行:初速40应滑出>15m且结算时速度<2.5(不被0.38s硬切)
	game.pos = Vector2(400.0, -12.0)
	game.vel = Vector2(40.0, -1.0)
	game.bounce_count = 99
	game.first_touch_x = 400.0
	game.distance = 400.0
	var guard := 0
	while game.state == 3 and guard < 60 * 6:
		game.simulate(1.0 / 60.0)
		guard += 1
	check(game.state == 4, "滑行停稳后结算 state=%d 用时=%.2fs" % [game.state, guard / 60.0])
	check(game.distance - 400.0 > 15.0, "滑行距离 %.1f m" % (game.distance - 400.0))
	check(absf(game.vel.x) < 2.5, "结算时速度已停稳 vx=%.2f" % game.vel.x)
	check("落地惯性" in game.result_label.text, "结算含惯性概括")

	# 3) 尾摆相位随飞行推进
	game.start_charge()
	game.charge = 0.80
	game.release_charge()
	var wiggle_before: float = game.fish_wiggle
	await get_tree().create_timer(0.5).timeout
	check(game.fish_wiggle > wiggle_before + 1.0, "飞行尾摆相位推进 %.2f->%.2f" % [wiggle_before, game.fish_wiggle])

	if failures.is_empty():
		print("RESULT: PASS")
		get_tree().quit(0)
	else:
		print("RESULT: FAIL (", failures.size(), ")")
		get_tree().quit(1)
