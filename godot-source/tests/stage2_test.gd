extends Node
# stage2: 地面道具布局 / 金币拾取 / 地面陷阱 / BGM 高度交叉淡化
var failures: Array[String] = []
var game: Node = null

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: ", label)
	else:
		failures.append(label)
		print("FAIL: ", label)

func _ready() -> void:
	game = load("res://Main.tscn").instantiate()
	add_child(game)
	game.test_mode = true # 测试不写真实存档(防污染)
	await get_tree().create_timer(0.6).timeout
	game.begin_run()
	game.choose_fish(6)

	# 1) 道具仅限地面金币与地面陷阱，间距 240m、陷阱每 4 个一个
	var kinds := {}
	var air := 0
	var trap_count := 0
	var xs: Array[float] = []
	for i in range(40):
		var item: Dictionary = game.interactables._make_item(i)
		kinds[str(item.kind)] = true
		if float(item.pos.y) > game.FLOOR_Y + 3.0:
			air += 1
		if str(item.kind) == "trap":
			trap_count += 1
		xs.append(float(item.pos.x))
	var key_list: Array = kinds.keys()
	key_list.sort()
	check(key_list == ["coin", "trap"], "道具仅金币与地面陷阱 kinds=%s" % str(key_list))
	check(air == 0, "空中无道具 air=%d" % air)
	check(xs[1] - xs[0] >= 240.0, "道具不紧凑 间距=%.0fm" % (xs[1] - xs[0]))
	check(trap_count == 10, "陷阱密度约每%.0fm一个" % (240.0 * 4.0))

	# 2) 地面金币：可拾取且不可重复领取
	var coin: Dictionary = game.interactables.find_first("coin")
	game.start_charge()
	game.charge = 0.80
	game.release_charge()
	var cash0: int = game.cash
	game.pos = Vector2(coin.pos)
	game.vel = Vector2(40.0, 10.0)
	game._check_interactables()
	check(game.cash > cash0, "金币碰撞收集 cash %d->%d" % [cash0, game.cash])
	check(game.interactables.run_coin_cash > 0, "统计本炮道具收入 $%d" % game.interactables.run_coin_cash)
	var cash1: int = game.cash
	game.pos = Vector2(coin.pos)
	game._check_interactables()
	check(game.cash == cash1, "金币不可重复领取")

	# 3) 陷阱只吃贴地动能；低空掠过不触发
	var trap: Dictionary = game.interactables.find_first("trap")
	game.trap_stopped = false
	game.bounce_count = 0
	game.pos = Vector2(trap.pos) - Vector2(0.0, 2.0)
	game.vel = Vector2(32.0, 0.0)
	game._check_interactables()
	check(game.trap_stopped, "贴地踩陷阱停止回弹")
	check(game.vel.length() < 10.0, "陷阱吃掉水平动能 vx=%.1f" % game.vel.x)

	var trap2: Dictionary = game.interactables._make_item(7)
	game.trap_stopped = false
	game.pos = Vector2(trap2.pos) + Vector2(0.0, 4.0)
	game.vel = Vector2(40.0, 0.0)
	game._check_interactables()
	check(not game.trap_stopped, "低空掠过不算踩中陷阱")

	# 4) BGM 按高度交叉淡化
	game.camera_world = Vector2(0.0, -60.0)
	game._update_bgm_targets()
	check(float(game.bgm_targets["deep"]) > 0.99, "海底目标为深水轨 deep=%.2f" % float(game.bgm_targets["deep"]))
	game.camera_world = Vector2(0.0, 300.0)
	game._update_bgm_targets()
	check(float(game.bgm_targets["sky"]) > 0.99, "高空目标为海面/天空轨 sky=%.2f" % float(game.bgm_targets["sky"]))

	if failures.is_empty():
		print("RESULT: PASS")
		get_tree().quit(0)
	else:
		print("RESULT: FAIL (", failures.size(), ")")
		get_tree().quit(1)
