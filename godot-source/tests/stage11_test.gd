extends Node
# stage11(2026-12-30): 深海八段地图重做
# 八段区间顺序/权重混合平滑/海平面高度/重力阻力连续/Lv1一炮穿越深海->浅海->海面->半空/落回海床结算/空中道具0/canon
var failures: Array[String] = []
var game: Node = null
func check(c: bool, label: String) -> void:
	if c: print("PASS: ", label)
	else: failures.append(label); print("FAIL: ", label)

func _fly(use_skills: bool) -> Dictionary:
	# 确定性实飞:Lv1草鱼48°/0.8蓄力,1/60步进走真实simulate直到结算
	game.launch_lv = 1; game.cannon_lv = 1; game.boost_lv = 1
	game.fish = game.make_fish(game.FISH[game.GRASS_FISH_INDEX])
	game.state = 1 # READY
	game.angle = 48.0; game.angle_target = 48.0
	game.reset_round()
	game.start_charge()
	game.charge = 0.80
	game.release_charge()
	var seen: Array[String] = []
	var steps := 0
	while game.state == 3 and steps < 60 * 120: # FLYING,上限120s防死循环
		if use_skills and game.vel.y < 25.0 and game.pos.y > game.FLOOR_Y + 1.0:
			game.use_boost()
		game.simulate(1.0 / 60.0)
		game.skill_cd = maxf(0.0, game.skill_cd - 1.0 / 60.0)
		var ph: String = game.phase_at(game.pos.y)
		if seen.is_empty() or seen[-1] != ph: seen.append(ph)
		steps += 1
	return {"peak": game.height_peak, "distance": game.distance, "seen": seen,
		"settled": game.state == 4, "seconds": float(steps) / 60.0, "end_y": game.pos.y}

func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true
	await get_tree().create_timer(0.6).timeout

	# 1) 八段区间顺序与海平面:上界严格递增,海面下界=SEA_Y,水深>=100m,发射点在深海
	var tops: Array = game.SEGMENT_TOPS
	var order_ok: bool = tops.size() == 8 and game.SEGMENT_NAMES.size() == 8
	for i in range(tops.size() - 1):
		if float(tops[i]) >= float(tops[i + 1]): order_ok = false
	check(order_ok, "八段上界严格递增 %s" % str(tops))
	check(game.SEGMENT_NAMES == ["深海", "浅海", "海面", "半空", "高空", "大气层", "月球", "宇宙"], "八段顺序 深海->浅海->海面->半空->高空->大气层->月球->宇宙")
	check(game.SEA_Y == 105.0 and float(tops[1]) == game.SEA_Y, "海平面105m=浅海上界")
	check(game.SEA_Y - game.FLOOR_Y >= 100.0, "水深%.0fm>=100m 海水占大比例" % (game.SEA_Y - game.FLOOR_Y))
	check(game.phase_at(game.FLOOR_Y) == "深海", "发射点/海床在深海段")
	for i in range(8):
		var lo: float = game.FLOOR_Y if i == 0 else float(tops[i - 1])
		var hi: float = float(tops[i]) if i < 7 else 1200.0
		check(game.phase_at((lo + hi) * 0.5) == game.SEGMENT_NAMES[i], "段心%d=%s" % [i, game.SEGMENT_NAMES[i]])

	# 2) 权重混合平滑:和=1,边界双段共存,5m步进无硬切,主导段随高度单调推进
	var keys := ["deep", "shallow", "surface", "lowair", "highair", "atmo", "moon", "space"]
	var smooth_ok := true
	var prev: Dictionary = game.biome_weights(-20.0)
	var prev_dom := 0
	for hi in range(-15, 1250, 5):
		var cur: Dictionary = game.biome_weights(float(hi))
		var total := 0.0
		var dom := 0
		for ki in range(keys.size()):
			total += float(cur[keys[ki]])
			if float(cur[keys[ki]]) > float(cur[keys[dom]]): dom = ki
			if absf(float(cur[keys[ki]]) - float(prev[keys[ki]])) > 0.30: smooth_ok = false
		if absf(total - 1.0) > 0.001 or dom < prev_dom: smooth_ok = false
		prev = cur; prev_dom = dom
	check(smooth_ok, "八段权重和=1/步进平滑/主导段单调推进")
	check(prev_dom == 7, "1250m主导段=宇宙")

	# 3) 重力和技能效率连续，飞行无阻力
	var g_step := 0.0
	var e_step := 0.0
	for y in range(-12, 2000):
		g_step = maxf(g_step, absf(game.gravity_at(float(y) + 1.0) - game.gravity_at(float(y))))
		e_step = maxf(e_step, absf(game.skill_eff_at(float(y) + 1.0) - game.skill_eff_at(float(y))))
	check(g_step < 0.08, "重力连续 max步进=%.3f<0.08" % g_step)
	check(e_step < 0.01, "技能效率连续 max步进=%.4f" % e_step)
	check(absf(game.gravity_at(901.0) - game.gravity_at(899.0)) < 0.1, "900m重力无悬崖 %.2f->%.2f" % [game.gravity_at(899.0), game.gravity_at(901.0)])
	check(not game.has_method("drag_at"), "已移除飞行阻力")
	check(game.skill_eff_at(0.0) < 1.0 and absf(game.skill_eff_at(235.0) - 1.0) < 0.01 and game.skill_eff_at(1050.0) > 1.1, "技能效率水下打折/半空标准/宇宙加成")

	# 4) Lv1一炮:穿越深海->浅海->冲出海面->半空,不进高空;距离与旧版同量级
	var r1: Dictionary = _fly(false)
	print("LV1_FLIGHT peak=%.1f dist=%.1f t=%.1fs seen=%s" % [r1.peak, r1.distance, r1.seconds, str(r1.seen)])
	check(r1.settled, "Lv1一炮正常结算")
	check(r1.peak > 500.0 and r1.peak < 680.0, "无阻力Lv1峰值进入大气层 peak=%.0fm" % r1.peak)
	var seen1: Array = r1.seen
	check(seen1.size() >= 4 and seen1[0] == "深海" and seen1[1] == "浅海" and seen1[2] == "海面" and seen1[3] == "半空", "Lv1穿越顺序深海->浅海->海面->半空 %s" % str(seen1))
	check(seen1.has("高空") and not seen1.has("月球"), "Lv1无技能进入高空且未到月球")
	check(r1.distance > 5000.0 and r1.distance < 12000.0, "无阻力Lv1距离范围 dist=%.0fm" % r1.distance)
	check(absf(float(r1.end_y) - game.FLOOR_Y) < 0.01, "落点回海床结算 end_y=%.1f" % float(r1.end_y))

	# 5) Lv1+3次技能:峰值明显更高(进高空门槛附近以上)
	var r2: Dictionary = _fly(true)
	print("LV1_SKILL_FLIGHT peak=%.1f dist=%.1f t=%.1fs seen=%s" % [r2.peak, r2.distance, r2.seconds, str(r2.seen)])
	check(r2.peak > float(r1.peak) + 20.0, "技能抬峰值 %.0f->%.0fm" % [r1.peak, r2.peak])
	check(r2.peak >= 320.0, "Lv1+技能进高空 peak=%.0fm" % r2.peak)

	# 6) 落回海面/浅海一致:从海面掉落沉到海床回弹结算,道具贴海床,结算阶段奖口径
	game.state = 3; game.trap_stopped = false; game.bounce_count = 0; game.first_touch_x = -1.0
	game.pos = Vector2(500.0, game.SEA_Y); game.vel = Vector2(20.0, -30.0)
	game.distance = 500.0; game.height_peak = 294.0; game.skill_uses_this_run = 0; game.combo_best = 0
	game.interactables.reset_run()
	var guard := 0
	while game.state == 3 and guard < 60 * 60:
		game.simulate(1.0 / 60.0); guard += 1
	check(game.state == 4 and absf(game.pos.y - game.FLOOR_Y) < 0.01, "海面落回沉海床结算 y=%.1f" % game.pos.y)
	check(game.first_touch_x >= 500.0, "首次触地在海床 first_touch=%.0fm" % game.first_touch_x)
	check("阶段：半空" in game.result_label.text and "阶段奖励：$25" in game.result_label.text, "结算阶段/奖励口径=半空$25")
	var items_ok := true
	for idx in range(20):
		var it: Dictionary = game.interactables._make_item(idx)
		if absf(float(it.pos.y) - (game.FLOOR_Y + 1.5)) > 0.01: items_ok = false
	check(items_ok, "地面道具贴海床 FLOOR+1.5m")

	# 7) canon:空中道具0/240m/技能3次/初始草鱼/无3D云/角度条50%透明
	var air := 0
	for idx in range(40):
		if float(game.interactables._make_item(idx).pos.y) > game.FLOOR_Y + 3.0: air += 1
	check(air == 0, "空中道具=0")
	check(game.SKILL_MAX_USES == 3, "技能每炮3次")
	check(game.fish.name == "草鱼", "初始只草鱼")
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check("cloud.png" not in game_src and "TEX_CLOUD" not in game_src, "无3D丑云预载")
	var dial_src := FileAccess.get_file_as_string("res://scripts/hud/angle_dial.gd")
	check("0.5) # 透明50%" in dial_src, "角度垂直条50%透明")
	for n in game.SEGMENT_NAMES:
		check(game.ECON_STAGE_REWARD.has(n), "阶段奖覆盖段 %s" % n)

	print("STAGE11 ", "ALL PASS" if failures.is_empty() else "FAILURES: " + str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
