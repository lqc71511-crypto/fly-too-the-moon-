extends Node
# stage7(夜间新增): 动能衰减终停/放屁右前方+陷阱后不可放/甜点连续/预测=实飞/空中道具=0/恒向右
var failures: Array[String] = []
var game: Node = null
func check(c: bool, label: String) -> void:
	if c: print("PASS: ", label)
	else: failures.append(label); print("FAIL: ", label)
func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true # 测试不写真实存档
	await get_tree().create_timer(0.6).timeout
	game.begin_run(); game.choose_fish(6)
	game.cannon_lv = 1; game.launch_lv = 1
	# 1) 回弹耗能:同impact下peak单调、恒<impact、次数越多越弱
	var prev := -1.0
	var mono := true
	for peak in [0.0, 100.0, 300.0, 800.0, 1500.0]:
		var e: float = game.bounce_restitution(peak, 0)
		if e < prev or e >= 1.0: mono = false
		prev = e
	check(mono, "越高弹越高且恒耗能 e(1500)=%.3f" % prev)
	check(game.bounce_restitution(800.0, 3) < game.bounce_restitution(800.0, 0), "弹跳次数越多回弹越弱")
	# 2) 整局终停:48°/0.8蓄力无放屁,固定dt模拟<=45s进SETTLED
	game.state = 1; game.reset_round(); game.angle = 48.0; game.angle_target = 48.0
	game.start_charge(); game.charge = 0.80; game.release_charge()
	var steps := 0
	while game.state == 3 and steps < 180 * 120:
		game.simulate(1.0 / 120.0)
		steps += 1
	check(game.state == 4, "整局动能衰减终停结算 t=%.1fs dist=%.0fm bounces=%d" % [steps / 120.0, game.distance, game.bounce_count])
	# 3) 低能量落地不回弹,直接滑行
	game.state = 3; game.trap_stopped = false; game.height_peak = 50.0; game.bounce_count = 0
	game.pos = Vector2(333, game.FLOOR_Y); game.vel = Vector2(8, -4)
	game.simulate(1.0 / 120.0)
	check(game.vel.y <= 0.0, "低能量impact=4不回弹 vy=%.2f" % game.vel.y)
	# 4) 放屁方向钳制多样本 + 陷阱后/贴地不可放
	for v in [Vector2(-30, 0), Vector2(6, -100), Vector2(0, 0), Vector2(80, 60), Vector2(10, 200)]:
		game.vel = v
		var d: Vector2 = game.boost_direction()
		var ang := rad_to_deg(atan2(d.y, d.x))
		check(d.x > 0.0 and ang >= -10.01 and ang <= 52.01, "放屁右前方 vel=%s ang=%.1f" % [str(v), ang])
	game.state = 3; game.skill_time = 0.0; game.skill_cd = 0.0
	game.pos = Vector2(100, 60); game.vel = Vector2(30, 0); game.trap_stopped = true
	game.use_boost()
	check(game.skill_time == 0.0, "陷阱后不可放屁")
	game.trap_stopped = false; game.pos = Vector2(100, game.FLOOR_Y)
	game.use_boost()
	check(game.skill_time == 0.0, "贴地滑行不可放屁")
	# 5) 甜点连续:相邻charge初速差<3%,0.80局部最大
	var max_jump := 0.0
	var c := 0.60
	while c < 0.99:
		var s0: float = game.launch_speed(c)
		var s1: float = game.launch_speed(c + 0.01)
		max_jump = maxf(max_jump, absf(s1 - s0) / s0)
		c += 0.01
	check(max_jump < 0.03, "甜点无悬崖 最大相邻跳变=%.2f%%" % (max_jump * 100.0))
	check(game.sweet_multiplier(0.80) > game.sweet_multiplier(0.72) and game.sweet_multiplier(0.72) > 1.0, "甜点0.80最优/边缘有加成 %.3f/%.3f" % [game.sweet_multiplier(0.80), game.sweet_multiplier(0.72)])
	# 6) 预测=实飞:预测首触地x vs 实飞首触地x差<2%
	var pts: Array = game.predict_points(0.80, 48.0, 6000) # 计算到首触地
	var pred_x: float = Vector2(pts[pts.size() - 1]).x
	game.state = 1; game.reset_round(); game.angle = 48.0; game.angle_target = 48.0
	game.start_charge(); game.charge = 0.80; game.release_charge()
	steps = 0
	while game.first_touch_x < 0.0 and steps < 60 * 120:
		game.simulate(1.0 / 120.0)
		steps += 1
	var rel: float = absf(game.first_touch_x - pred_x) / maxf(1.0, pred_x)
	check(rel < 0.02, "预测=实飞首触地 pred=%.1f real=%.1f 差=%.2f%%" % [pred_x, game.first_touch_x, rel * 100.0])
	# 7) 空中道具=0 + kind白名单
	var kinds := {}
	var air := 0
	for i in range(200):
		var it: Dictionary = game.interactables._make_item(i)
		kinds[str(it.kind)] = true
		if float(it.pos.y) > game.FLOOR_Y + 3.0: air += 1
	var key_list: Array = kinds.keys()
	key_list.sort()
	check(key_list == ["coin", "trap"], "道具白名单 kinds=%s" % str(key_list))
	check(air == 0, "空中道具=0 air=%d" % air)
	# 8) 恒向右多样本:首次触地前地板6,触地后>=0
	for v in [Vector2(-50, 10), Vector2(0, -80), Vector2(3, 0)]:
		for y in [100.0, 20.0]: # y=-5样本0.25s内已触地,属触地后规则(下方单独测)
			game.state = 3; game.first_touch_x = -1.0; game.trap_stopped = false
			game.pos = Vector2(100, y); game.vel = v; game.height_peak = 100.0
			for i in range(30): game.simulate(1.0 / 120.0)
			check(game.vel.x >= 6.0 - 0.01, "触地前恒向右 vel0=%s y=%.0f vx=%.1f" % [str(v), y, game.vel.x])
	game.state = 3; game.first_touch_x = 500.0; game.pos = Vector2(600, 30); game.vel = Vector2(-20, 0)
	for i in range(30): game.simulate(1.0 / 120.0)
	check(game.vel.x >= 0.0, "触地后弹弧不向左 vx=%.1f" % game.vel.x)
	print("STAGE7 ", "ALL PASS" if failures.is_empty() else "FAILURES: " + str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
