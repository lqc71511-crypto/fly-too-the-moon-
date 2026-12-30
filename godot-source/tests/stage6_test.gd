extends Node
var failures: Array[String] = []
var game: Node = null
func check(c: bool, label: String) -> void:
	if c: print("PASS: ", label)
	else: failures.append(label); print("FAIL: ", label)
func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true # 测试不写真实存档(防污染)
	await get_tree().create_timer(0.6).timeout
	game.begin_run(); game.choose_fish(6)
	check(game.SEA_Y == 105.0, "海平面抬高 SEA_Y=105 深海发射")
	# 道具:无方向类,密度减半
	var kinds := {}
	var air := 0
	for i in range(120):
		var it: Dictionary = game.interactables._make_item(i)
		kinds[str(it.kind)] = true
		if float(it.pos.y) > game.FLOOR_Y + 3.0: air += 1
	check(not kinds.has("urchin") and not kinds.has("fountain") and not kinds.has("spring") and not kinds.has("launcher") and not kinds.has("breakable"), "无影响方向道具 kinds=%s" % str(kinds.keys()))
	check(game.interactables.fountain_accel(Vector2(200,100)) == 0.0, "喷泉推力取消")
	check(air == 0, "空中道具全部删除 air=%d" % air)
	check(not kinds.has("booster"), "加速环已删 kinds=%s" % str(kinds.keys()))
	var xs: Array = []
	for i in range(8): xs.append(float(game.interactables._make_item(i).pos.x))
	check(xs[1] - xs[0] >= 240.0, "地面道具不紧凑 间距=%.0f" % (xs[1] - xs[0]))
	# 向右前方保证+速度
	game.state = 3; game.pos = Vector2(100,100); game.vel = Vector2(-50,10); game.height_peak = 100
	game.simulate(0.016)
	check(game.vel.x >= 6.0, "空中恒向右 vel.x=%.1f" % game.vel.x)
	# 从不同高度静止下落，比较实际落地后的竖直速度。
	var highs: Array[float] = []
	for peak in [50.0, 800.0]:
		game.state = 3; game.trap_stopped = false; game.height_peak = peak; game.bounce_count = 0; game.first_touch_x = -1.0
		game.bounce_apex = game.FLOOR_Y + peak
		game.pos = Vector2(-10000, game.bounce_apex); game.vel = Vector2(0, 0)
		for i in range(12000):
			game.simulate(1.0 / 120.0)
			if game.bounce_count > 0: break
		highs.append(game.vel.y)
	check(highs[1] > highs[0] + 5.0, "越高弹越高 %.1f -> %.1f" % [highs[0], highs[1]])
	check(highs[0] > 0.0, "低落差产生回弹 vy=%.1f" % highs[0])
	# 发射速度加快
	game.cannon_lv = 1; game.state = 1; game.reset_round(); game.start_charge(); game.charge = 0.80; game.release_charge()
	check(game.vel.length() > 135.0, "发射更快 vel=%.0f" % game.vel.length())
	print("STAGE6 ", "ALL PASS" if failures.is_empty() else "FAIL %s" % str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
