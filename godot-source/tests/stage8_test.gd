extends Node
# stage8(2026-12-30): 简化开始界面/删新手教程/初始鱼只保留草鱼
# 覆盖:菜单核心入口与不重叠、无教程节点、新存档直达菜单、打钱下调结算/金币、旧存档(tutorial_seen=false+其他基础鱼)
# 迁移草鱼保现金/升级/记录、choose_fish拒绝非草鱼、每日挑战草鱼+融合鱼恢复、重置回草鱼
# 运行需隔离HOME(写user://save.cfg做迁移样本,test_mode防游戏自身回写)
var failures: Array[String] = []
var game: Node = null
func check(c: bool, label: String) -> void:
	if c: print("PASS: ", label)
	else: failures.append(label); print("FAIL: ", label)

func _all_nodes(n: Node, out: Array) -> void:
	out.append(n)
	for ch in n.get_children(): _all_nodes(ch, out)

func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true # 游戏自身不写存档;本测试手动写隔离HOME样本
	await get_tree().create_timer(0.6).timeout

	# 1) 简化菜单:核心入口+小入口,无大面板,1280x720内不重叠,菜单态无HUD杂乱
	check(game.state == 0 and game.menu_panel.visible, "打开直达简化开始界面 state=MENU")
	check(game.menu_buttons.size() == 2 and game.menu_buttons[0].text == "开始游戏" and game.menu_buttons[1].text == "每日挑战", "核心入口=开始游戏/每日挑战")
	check(game.menu_icon_buttons.size() == 5, "必要功能小入口x5 水族馆/成就/设置/说明/退出")
	check(not game.hud_top.visible and not game.hud_bottom.visible and not game.workbench_bar.visible, "菜单态现金条/底栏/工作台全隐藏")
	var rects: Array[Rect2] = []
	for b in game.menu_buttons + game.menu_icon_buttons: rects.append(b.get_global_rect())
	var overlap := false
	var inside := true
	for i in range(rects.size()):
		if rects[i].position.x < 0 or rects[i].position.y < 0 or rects[i].end.x > 1280 or rects[i].end.y > 720: inside = false
		for j in range(i + 1, rects.size()):
			if rects[i].intersects(rects[j]): overlap = true
	check(inside and not overlap, "菜单按钮1280x720内且互不重叠")

	# 2) 无教程:无属性/无节点/无下一步跳过按钮
	check(game.get("tutorial_panel") == null and game.get("tutorial_step") == null and game.get("tutorial_label") == null, "无教程属性/流程")
	var nodes: Array = []
	_all_nodes(game, nodes)
	var tutorial_nodes := 0
	for n in nodes:
		if "tutorial" in n.name.to_lower(): tutorial_nodes += 1
		if n is Button and n.text in ["下一步", "跳过"]: tutorial_nodes += 1
	check(tutorial_nodes == 0, "无教程节点/下一步/跳过按钮 count=%d" % tutorial_nodes)
	check(game.get("fish_panel") == null, "无选鱼面板")

	# 3) 新存档:删隔离存档后全新实例直达菜单+草鱼,不弹教程
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.cfg"))
	var fresh: Node = load("res://Main.tscn").instantiate()
	add_child(fresh)
	await get_tree().create_timer(0.4).timeout
	check(fresh.state == 0 and fresh.menu_panel.visible, "新存档直达开始界面")
	check(str(fresh.fish.name) == "草鱼" and fresh.cash == 0, "新存档初始鱼=草鱼 cash=0")
	remove_child(fresh)
	fresh.queue_free()
	await get_tree().process_frame

	# 4) 旧存档迁移:tutorial_seen=false + 高考鱼 -> 草鱼,现金/升级/记录不丢,不崩
	var old_save := {"version": 2, "cash": 7777, "best": 1234.0, "best_height": 600.0,
		"launch": 3, "boost": 2, "cannon": 2, "fusions": 0,
		"settings": {"volume": 0.8, "shake": true, "trajectory": true, "particles": true, "tutorial_seen": false},
		"achievements": ["launch"], "goals": [], "daily_date": "", "daily_done": false, "started": true,
		"fish": {"name": "高考鱼", "mass": 0.95, "thrust": 1.18, "dur": 82.0, "drag": 0.95,
			"a": "e8a53a", "b": "fff0a8", "traits": ["临门一脚", "考前焦虑"], "parents": []}}
	var f := FileAccess.open("user://save.cfg", FileAccess.WRITE)
	f.store_string(JSON.stringify(old_save))
	f.close()
	game.load_save()
	check(str(game.fish.name) == "草鱼", "旧存档高考鱼迁移回草鱼")
	check(game.cash == 7777 and game.launch_lv == 3 and game.cannon_lv == 2, "迁移保现金/升级 cash=%d" % game.cash)
	check(game.best == 1234.0 and game.best_height == 600.0, "迁移保记录 best=%.0f" % game.best)
	check(not game.settings.has("tutorial_seen"), "tutorial_seen不回写settings")

	# 5) 初始可选只剩草鱼:choose_fish拒绝其他鱼,begin_run直达READY草鱼
	game.state = 0
	game.menu_panel.visible = true
	game.choose_fish(0)
	check(str(game.fish.name) == "草鱼" and game.state == 0, "choose_fish(高考鱼)被拒绝")
	game.choose_fish(4)
	check(str(game.fish.name) == "草鱼", "choose_fish(锦鲤)被拒绝")
	game.begin_run()
	await get_tree().process_frame
	check(game.state == 1 and str(game.fish.name) == "草鱼" and not game.menu_panel.visible, "开始游戏直达READY草鱼")
	check(game.hud_top.visible and game.hud_bottom.visible, "待发态HUD恢复")

	# 6) 每日挑战回退草鱼;融合鱼暂存,结算后恢复
	game.fish = game.make_fish({"name": "合成鱼 #1", "mass": 1.0, "thrust": 1.1, "dur": 100.0, "drag": 1.0,
		"a": Color("#8fa8bd"), "b": Color("#eef4f8"), "traits": ["摸鱼高手"], "parents": ["草鱼", "锦鲤"]}, ["摸鱼高手"])
	game.start_daily()
	check(game.daily_active and str(game.fish.name) == "草鱼", "每日挑战用草鱼")
	game.state = 3
	game.distance = 100.0
	game.height_peak = 50.0
	var cash0: int = game.cash
	game.finish()
	check(str(game.fish.name) == "合成鱼 #1", "每日结算后恢复融合鱼")
	check(game.cash > cash0, "每日结算发钱 cash %d->%d" % [cash0, game.cash])

	# 7) 重置存档回草鱼清零(真实确认框信号)
	game.confirm_reset_save()
	await get_tree().process_frame
	var dialog: ConfirmationDialog = null
	for ch in game.get_children():
		if ch is ConfirmationDialog: dialog = ch
	check(dialog != null, "重置确认框存在")
	if dialog != null: dialog.confirmed.emit()
	check(str(game.fish.name) == "草鱼" and game.cash == 0 and game.cannon_lv == 1 and game.best == 0.0, "重置后草鱼/现金清零/弹弓")

	# 8) 打钱速度下调(2026-12-30更正:降赚钱不降飞行):同等表现结算=改后公式,金币面值10
	for g in game.GOALS: game.claimed_goals.append(str(g[0])) # 隔离里程碑奖金
	game.combo_best = 3
	game.interactables.reset_run()
	game.state = 3
	game.distance = 1000.0
	game.height_peak = 400.0
	var cash_before: int = game.cash
	game.finish()
	# 距离300+高度12+高空55=367,词条+44,COMBO(3-1)*8=16 => +427(八段阶段奖,打钱仍慢)
	check(game.cash - cash_before == 427, "结算收入下调 1000m/400m +%d (期望427)" % (game.cash - cash_before))
	check("距离收入：$300" in game.result_label.text and "总收入：$411" in game.result_label.text, "结算面板数字同步新系数")
	var coin: Dictionary = game.interactables.find_first("coin")
	var cash_coin: int = game.cash
	game.pos = Vector2(coin.pos)
	game.vel = Vector2(40.0, 10.0)
	game._check_interactables()
	check(game.cash - cash_coin == 10, "地面金币面值=10 (旧25)")

	print("STAGE8 ", "ALL PASS" if failures.is_empty() else "FAILURES: " + str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
