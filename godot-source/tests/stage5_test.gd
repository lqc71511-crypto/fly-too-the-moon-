extends Node
# stage5: 发射器进化 弹弓->投石机->大炮->高科技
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
	game.cannon_lv = 1
	check(game.launcher_name() == "弹弓", "初始形态=弹弓")
	check(game.launcher_name(2) == "投石机", "Lv2=投石机")
	check(game.launcher_name(3) == "大炮", "Lv3=大炮(GPT版)")
	check(game.launcher_name(8) == "咸鱼飞升炮", "Lv8=咸鱼飞升炮(高科技)")
	check(game.upgrade_cost("cannon", 1) == 150, "弹弓进化价150")
	# 真实升级链:给钱逐级进化
	game.cash = 100000
	var names: Array[String] = []
	for i in range(7):
		game.upgrade("cannon")
		names.append(game.launcher_name())
	check(game.cannon_lv == 8, "进化到Lv8 lv=%d" % game.cannon_lv)
	check(names == ["投石机","大炮","磁轨炮","等离子炮","量子弹射器","星舰主炮","咸鱼飞升炮"], "进化链顺序 %s" % str(names))
	check(game.cash == 100000 - 150 - 400 - 900 - 1800 - 3200 - 5500 - 9000, "进化总价扣除 cash=%d" % game.cash)
	game.upgrade("cannon")
	check(game.cannon_lv == 8, "满级不再升")
	# 每种形态都能蓄力发射
	for lv in [1, 2, 3, 5, 8]:
		game.cannon_lv = lv
		game.state = 1
		game.reset_round()
		game.start_charge(); game.charge = 0.80; game.release_charge()
		check(game.state == 3 and game.vel.length() > 40.0, "%s 发射 vel=%.0f" % [game.launcher_name(), game.vel.length()])
	print("STAGE5 ", "ALL PASS" if failures.is_empty() else "FAIL %s" % str(failures))
	get_tree().quit(0 if failures.is_empty() else 1)
