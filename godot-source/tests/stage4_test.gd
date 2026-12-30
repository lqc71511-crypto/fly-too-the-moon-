extends Node
# stage4(夜间重写): 放屁推进右前方钳角/冷却/贴地与陷阱后门控/金币/镜头缩放/结算
# 旧机关(海胆/喷泉)已删;不采纳WB耐久燃料与过劳掉速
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
	game.start_charge(); game.charge = 0.80; game.release_charge()
	check(game.boosts == 0, "三次补射已移除 boosts=0")
	# 放屁推进:陡降时方向角钳到-10°,恒右前方,不朝下推
	game.shot_freeze = true
	game.pos = Vector2(-500, 120); game.vel = Vector2(6, -100)
	var dir0: Vector2 = game.boost_direction()
	check(dir0.x > 0.9 and dir0.y > -0.2, "陡降放屁方向钳右前方 dir=%s" % str(dir0))
	game.use_boost()
	check(game.skill_time > 0.0, "放屁推进触发")
	var v_before: Vector2 = game.vel
	for i in range(18): game.simulate(1.0 / 60.0)
	var gained: Vector2 = game.vel - v_before
	check(gained.x > 5.0, "推力向右 gained=%s" % str(gained))
	check(game.particles.size() > 0, "气泡粒子喷射 count=%d" % game.particles.size())
	check(game.skill_cd > 0.0, "技能冷却中")
	var st: float = game.skill_time
	game.use_boost()
	check(game.skill_time <= st, "冷却/持续中重复触发无效")
	# 贴地滑行不可放屁
	game.skill_time = 0.0; game.skill_cd = 0.0
	game.pos = Vector2(300, game.FLOOR_Y); game.vel = Vector2(30, 0)
	game.use_boost()
	check(game.skill_time == 0.0, "贴地滑行不可放屁")
	# 踩陷阱后不可放屁
	game.pos = Vector2(300, 60); game.vel = Vector2(30, 0); game.trap_stopped = true
	game.use_boost()
	check(game.skill_time == 0.0, "踩陷阱后不可放屁")
	game.trap_stopped = false
	# 金币+COMBO
	var coin: Dictionary = game.interactables.find_first("coin")
	var cash0: int = game.cash
	game.pos = Vector2(coin.pos); game.vel = Vector2(40, 10)
	game._check_interactables()
	check(game.cash > cash0, "金币碰撞收集 cash %d->%d" % [cash0, game.cash])
	# 镜头速度缩放
	game.state = 3; game.vel = Vector2(120, 40); game.pos = Vector2(0, 200)
	await get_tree().create_timer(1.2).timeout
	check(game.cam_zoom < 1.0, "高速镜头拉远 zoom=%.2f" % game.cam_zoom)
	# 结算含COMBO奖励
	game.pos = Vector2(500, -12); game.vel = Vector2(1, -1); game.distance = 500.0
	game.finish()
	check(game.state == 4, "结算完成")
	check("COMBO" in game.result_label.text, "结算含COMBO奖励行")
	print("STAGE4 ", "ALL PASS" if failures.is_empty() else "FAILURES: " + str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
