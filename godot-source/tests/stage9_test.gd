extends Node
# stage9(2026-12-30): 技能限3次/炮 + 水族馆查看/升级 + 存档持久化/旧存档迁移
# 隔离HOME运行;test_mode防回写,持久化段临时关test_mode写隔离存档再重读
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
	game.cash = 1000
	game.aquarium = [{"name": "草鱼", "level": 1}]
	game.fish = game.make_fish(game.FISH[6])

	# 1) 水族馆从开始界面开关:回开始界面,不重置现金/角度
	game.angle_target = 55.0
	game.open_aquarium()
	await get_tree().process_frame
	check(game.state == 11 and game.aquarium_panel.visible, "水族馆打开 state=AQUARIUM")
	check(game.aquarium_selected == "草鱼" and "草鱼 Lv.1" in game.aquarium_name_label.text, "详情=草鱼Lv.1")
	check("已拥有" in game.aquarium_stats_label.text and "推力 1.00" in game.aquarium_stats_label.text, "详情真实属性/拥有状态")
	game.aquarium_selected = "锦鲤"
	game.refresh_aquarium()
	check(game.aquarium_name_label.text == "？？？" and game.aquarium_upgrade_btn.disabled, "未拥有锁定剪影不可升级/不出战")
	game.aquarium_selected = "草鱼"
	game.refresh_aquarium()
	game.close_aquarium()
	check(game.state == 0 and game.menu_panel.visible and not game.aquarium_panel.visible, "关闭水族馆回开始界面")
	check(game.cash == 1000 and absf(game.angle_target - 55.0) < 0.01, "开关水族馆不重置现金/角度")

	# 2) 升级:扣钱/等级/属性真实生效;钱不够不误扣+上方说明缺多少
	check(game.fish_upgrade_cost(1) == 120 and game.fish_upgrade_cost(2) == 192, "升级价 Lv1->2=120 Lv2->3=192")
	var thrust0: float = game.skill_thrust_factor()
	var dur0: float = game.skill_duration_now()
	var bounce0: float = game.bounce_restitution(800.0, 0)
	check(game.upgrade_fish("草鱼"), "升级草鱼成功")
	check(game.cash == 880 and game.fish_lv() == 2, "扣钱120 Lv.2 cash=%d" % game.cash)
	check(game.skill_thrust_factor() > thrust0 and game.skill_duration_now() > dur0, "推力/持续随等级提升")
	check(game.bounce_restitution(800.0, 0) > bounce0, "回弹随等级提升")
	check(game.bounce_restitution(3000.0, 0) < 1.0, "回弹仍恒耗能 e=%.3f" % game.bounce_restitution(3000.0, 0))
	game.cash = 50
	game.open_aquarium()
	await get_tree().process_frame
	check(game.aquarium_upgrade_btn.disabled and "还差 $142" in game.aquarium_upgrade_info.text, "钱不够按钮置灰+上方说明缺142")
	check(not game.upgrade_fish("草鱼") and game.cash == 50 and game.fish_lv() == 2, "钱不够不误扣")
	game.close_aquarium()
	game.cash = 880

	# 3) 存档持久化:写隔离存档后改内存再重读,等级/现金恢复
	game.test_mode = false
	game.save_game()
	game.test_mode = true
	game.cash = 0
	game.aquarium = [{"name": "草鱼", "level": 1}]
	game.load_save()
	check(game.cash == 880 and game.fish_lv() == 2, "存档重读等级/现金 cash=%d lv=%d" % [game.cash, game.fish_lv()])

	# 4) 旧存档迁移:无aquarium字段 -> 草鱼Lv.1,现金不丢
	var old_save := {"version": 2, "cash": 4321, "best": 600.0, "best_height": 600.0,
		"launch": 1, "boost": 1, "cannon": 1, "fusions": 0, "settings": {"tutorial_seen": true},
		"achievements": [], "goals": [], "daily_date": "", "daily_done": false, "started": true,
		"fish": {"name": "草鱼", "mass": 1.0, "thrust": 1.0, "dur": 100.0, "drag": 1.0,
			"a": "8fa8bd", "b": "eef4f8", "traits": ["摸鱼高手"], "parents": []}}
	var f := FileAccess.open("user://save.cfg", FileAccess.WRITE)
	f.store_string(JSON.stringify(old_save))
	f.close()
	game.load_save()
	check(game.cash == 4321 and game.fish_lv() == 1 and game.aquarium.size() == 1, "旧存档迁移草鱼Lv.1保现金")

	# 5) 技能限3次:扣减/第4次无效/踩陷阱不扣/新一炮重置/HUD
	game.begin_run()
	game.start_charge()
	game.charge = 0.80
	game.release_charge()
	check(game.skill_uses_left == 3, "发射后技能3次")
	game.pos = Vector2(100, 60)
	game.vel = Vector2(30, 0)
	for i in range(3):
		game.skill_time = 0.0
		game.skill_cd = 0.0
		game.trap_stopped = false
		game.pos = Vector2(100, 60)
		game.use_boost()
		check(game.skill_uses_left == 2 - i and game.skill_time > 0.0, "第%d次放屁扣减剩%d" % [i + 1, game.skill_uses_left])
	game.skill_time = 0.0
	game.skill_cd = 0.0
	game.use_boost()
	check(game.skill_uses_left == 0 and game.skill_time == 0.0, "第4次无效")
	await get_tree().process_frame
	check(game.boost_btn.disabled and "用完" in game.boost_btn.text, "用完HUD置灰+文字")
	check(game.skill_dots.size() == 3, "充能点x3")
	# 踩陷阱不可放且不扣次数(结算后重置验证)
	game.state = 4
	game.reset_round()
	check(game.skill_uses_left == 3 and game.skill_uses_this_run == 0, "新一炮重置3次")
	game.start_charge()
	game.charge = 0.80
	game.release_charge()
	game.pos = Vector2(100, 60)
	game.vel = Vector2(30, 0)
	game.trap_stopped = true
	game.use_boost()
	check(game.skill_time == 0.0 and game.skill_uses_left == 3, "踩陷阱不可放不扣次数")
	game.trap_stopped = false
	game.pos = Vector2(100, game.FLOOR_Y)
	game.use_boost()
	check(game.skill_time == 0.0 and game.skill_uses_left == 3, "贴地不可放不扣次数")
	# 结算显示使用次数
	game.pos = Vector2(100, 60)
	game.use_boost()
	game.distance = 500.0
	game.height_peak = 100.0
	game.finish()
	check("放屁推进：用了 1/3 次" in game.result_label.text, "结算显示技能使用次数")

	# 6) 工作台水族馆入口:打开/关闭回游戏不重置
	game.reset_round()
	game.open_workbench("aquarium")
	await get_tree().process_frame
	check(game.state == 10 and game.aquarium_panel.visible, "工作台打开水族馆")
	game.close_workbench()
	check(game.state == 1 and not game.aquarium_panel.visible, "关闭回待发不重置")

	print("STAGE9 ", "ALL PASS" if failures.is_empty() else "FAILURES: " + str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
