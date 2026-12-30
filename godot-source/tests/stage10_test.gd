extends Node
# stage10(2026-12-30): A清透夏日海边 + 地图整合
# 八段Biome权重/视差参数/过渡带/地标确定性间距/空中道具0/P0平坦碰撞+视觉沙丘/canon回归(2026-12-30深海八段同步更新)
var failures: Array[String] = []
var game: Node = null
func check(c: bool, label: String) -> void:
	if c: print("PASS: ", label)
	else: failures.append(label); print("FAIL: ", label)

func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true
	await get_tree().create_timer(0.6).timeout

	# 1) 八段背景切换:各段中心主导权重>0.8,权重和恒=1,边界混合平滑无硬切
	var samples := {10.0: "deep", 75.0: "shallow", 127.0: "surface", 235.0: "lowair", 410.0: "highair", 590.0: "atmo", 790.0: "moon", 1050.0: "space"}
	for h in samples:
		var bw: Dictionary = game.biome_weights(h)
		var total := 0.0
		for k in bw: total += float(bw[k])
		check(absf(total - 1.0) < 0.001, "h=%.0f 八段权重和=1 (%.3f)" % [h, total])
		check(float(bw[samples[h]]) > 0.8, "h=%.0f 主导段=%s (%.2f)" % [h, samples[h], float(bw[samples[h]])])
	var mix_sea: Dictionary = game.biome_weights(105.0)
	check(float(mix_sea.shallow) > 0.2 and float(mix_sea.surface) > 0.2, "海面边界浅海/海面混合 %.2f/%.2f" % [float(mix_sea.shallow), float(mix_sea.surface)])
	var mix_space: Dictionary = game.biome_weights(900.0)
	check(float(mix_space.moon) > 0.2 and float(mix_space.space) > 0.2, "900m边界月球/宇宙混合 %.2f/%.2f" % [float(mix_space.moon), float(mix_space.space)])
	var smooth_ok := true
	var prev: Dictionary = game.biome_weights(-20.0)
	for hi in range(-15, 1250, 5):
		var cur: Dictionary = game.biome_weights(float(hi))
		for k in cur:
			if absf(float(cur[k]) - float(prev[k])) > 0.30: smooth_ok = false
		prev = cur
	check(smooth_ok, "八段权重5m步进变化<0.30无硬切")
	check(game.phase_at(-12.0) == "深海" and game.phase_at(75.0) == "浅海" and game.phase_at(127.0) == "海面" and game.phase_at(235.0) == "半空" and game.phase_at(410.0) == "高空" and game.phase_at(590.0) == "大气层" and game.phase_at(790.0) == "月球" and game.phase_at(1050.0) == "宇宙", "phase八段命名/顺序")
	check(game.SEA_Y == 105.0 and game.SEA_Y - game.FLOOR_Y >= 100.0, "海平面105m水深>=100m SEA=%.0f" % game.SEA_Y)

	# 2) 视差参数定版
	check(game.PARALLAX_L0 == 0.08 and game.PARALLAX_L1 == 0.28 and game.PARALLAX_L2 == 0.52 and game.PARALLAX_L2_Y == 0.85 and game.PARALLAX_L3 == 1.22, "视差 L0 0.08/L1 0.28/L2 0.52x0.85y/L3 1.22")

	# 3) 过渡带存在且峰值在带心、远离渐隐
	check(game.transition_alpha("shallows", 45.0) > 0.4 and game.transition_alpha("shallows", 400.0) == 0.0, "浅海过渡带峰值45m")
	check(game.transition_alpha("waterline", 105.0) > 0.5 and game.transition_alpha("waterline", 400.0) == 0.0, "水面线过渡带峰值105m")
	check(game.transition_alpha("fogline", 320.0) > 0.4 and game.transition_alpha("fogline", -12.0) == 0.0, "雾线过渡带峰值320m")
	check(game.transition_alpha("atmosphere", 590.0) > 0.45 and game.transition_alpha("atmosphere", 100.0) == 0.0, "大气层过渡带峰值590m")
	check(game.transition_alpha("moon", 790.0) > 0.35 and game.transition_alpha("space", 900.0) > 0.4, "月球/宇宙过渡带峰值790/900m")
	for tex in [game.TEX_TRANS_WATERLINE, game.TEX_TRANS_FOGLINE, game.TEX_TRANS_ATMOSPHERE,
			game.TEX_BG_SEABED, game.TEX_BG_SURFACE, game.TEX_BG_SKY, game.TEX_BG_SPACE,
			game.TEX_L0_RIDGE, game.TEX_L1_FOG_SKY, game.TEX_L3_FOG_SKY]:
		check(tex != null and tex.get_width() > 0, "地图素材已加载 %s" % tex.resource_path.get_file())

	# 4) 地标确定性+间距:同index同结果,相邻间距1.6-4.4km,种类覆盖>=6
	var kinds := {}
	var prev_x := -1.0
	var spacing_ok := true
	for i in range(24):
		var a: Dictionary = game.landmark_at(i)
		var b: Dictionary = game.landmark_at(i)
		if a.x != b.x or a.kind != b.kind: spacing_ok = false
		kinds[a.kind] = true
		if prev_x >= 0.0:
			var gap := float(a.x) - prev_x
			if gap < 1600.0 or gap > 4400.0: spacing_ok = false
		prev_x = float(a.x)
	check(spacing_ok, "地标确定性+间距1.6-4.4km(约每3km)")
	check(kinds.size() >= 6, "地标种类覆盖 %d 种 %s" % [kinds.size(), str(kinds.keys())])
	check(game.landmarks_near(2400.0).size() >= 1, "landmarks_near可查")
	var alt_ok := true
	for i in range(40):
		var lm: Dictionary = game.landmark_at(i)
		match str(lm.kind):
			"lighthouse": alt_ok = alt_ok and float(lm.y) == game.SEA_Y
			"island": alt_ok = alt_ok and float(lm.y) >= 210.0 and float(lm.y) <= 390.0
			"moon": alt_ok = alt_ok and float(lm.y) >= 560.0 and float(lm.y) <= 670.0
			"satellite": alt_ok = alt_ok and float(lm.y) >= 960.0 and float(lm.y) <= 1280.0
			_: alt_ok = alt_ok and float(lm.y) == game.FLOOR_Y
	check(alt_ok, "地标高度落段:灯塔海面/浮岛半空高空/月亮大气层/卫星宇宙/地面类海床")

	# 5) 空中道具0:道具全在地面240m网格,不显示名称(绘制层无label断言靠items数据)
	var air_items := 0
	var ground_ok := true
	for item in game.interactables.items_near(Vector2(5000, 0)):
		if Vector2(item.pos).y > -8.5: air_items += 1
	for idx in range(40):
		var it: Dictionary = game.interactables._make_item(idx)
		if Vector2(it.pos).y > -8.5: air_items += 1
		if idx > 0 and absf(float(it.pos.x) - (160.0 + float(idx) * 240.0)) > 0.01: ground_ok = false
	check(air_items == 0, "空中道具=0")
	check(ground_ok, "地面道具240m网格")

	# 6) P0地形:碰撞恒平坦,视觉沙丘0..0.6m且炮位压平
	check(game.ground_height(0.0) == game.FLOOR_Y and game.ground_height(9999.0) == game.FLOOR_Y, "P0平坦碰撞恒FLOOR_Y")
	var dune_ok := true
	for x in range(0, 20000, 137):
		var d: float = game.visual_dune_offset(float(x))
		if d < -0.001 or d > 0.601: dune_ok = false
	check(dune_ok, "视觉沙丘0..0.6m只向上")
	check(game.visual_dune_offset(0.0) < 0.01, "炮位沙丘压平")

	# 7) canon回归:重力平滑连续(旧900m悬崖已消除)/技能3次/初始草鱼/角度条50%透明
	var gmax_step := 0.0
	for gy in range(-12, 2000):
		gmax_step = maxf(gmax_step, absf(game.gravity_at(float(gy) + 1.0) - game.gravity_at(float(gy))))
	check(gmax_step < 0.08, "重力全程连续 每米变化<0.08 (max=%.3f)" % gmax_step)
	check(absf(game.gravity_at(901.0) - game.gravity_at(899.0)) < 0.1 and game.gravity_at(900.0) > 4.5 and game.gravity_at(900.0) < 6.0, "900m无悬崖 g=%.2f" % game.gravity_at(900.0))
	check(absf(game.gravity_at(105.0) - 9.8) < 0.01 and absf(game.gravity_at(235.0) - 9.8) < 0.01, "海面/半空重力9.8")
	check(game.gravity_at(410.0) > game.gravity_at(590.0) and game.gravity_at(590.0) > game.gravity_at(790.0) and game.gravity_at(790.0) > game.gravity_at(1050.0), "高空起重力连续变轻")
	check(game.SKILL_MAX_USES == 3, "技能3次")
	check(game.fish.name == "草鱼", "初始只草鱼")
	var dial_src := FileAccess.get_file_as_string("res://scripts/hud/angle_dial.gd")
	check("0.5) # 透明50%" in dial_src, "角度垂直条50%透明")
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check("cloud.png" not in game_src and "TEX_CLOUD" not in game_src, "cloud.png不再绘制/预载(无3D丑云)")

	print("STAGE10 ", "ALL PASS" if failures.is_empty() else "FAILURES: " + str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
