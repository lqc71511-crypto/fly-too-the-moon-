extends RefCounted
const TEX_LAUNCHER: Texture2D = preload("res://assets/launcher.png")
const TEX_SPRING: Texture2D = preload("res://assets/spring_gpt.png") # GPT道具版
const TEX_COIN: Texture2D = preload("res://assets/coin_gpt.png") # GPT圆形金币
const TEX_TRAP: Texture2D = preload("res://assets/trap_gpt.png") # GPT陷阱(只在地面)
const TEX_BOOSTER: Texture2D = preload("res://assets/booster_gpt.png") # GPT加速环
const TEX_BREAKABLE: Texture2D = preload("res://assets/breakable.png")
const TEX_COIN_HALO: Texture2D = preload("res://assets/coin_halo_256.png")
const TEX_GROUND_SHADOW: Texture2D = preload("res://assets/ground_shadow_256x96.png")
const TEX_TRAP_GLOW: Texture2D = preload("res://assets/trap_ground_glow_512x256.png")

var run_coin_cash: int = 0
var _consumed: Dictionary = {}
var _cooldowns: Dictionary = {}

const ITEM_KINDS: Array[String] = [
	"coin", "booster", "coin", "trap"
] # 取消影响方向道具:只留金币/向前加速/地面陷阱
const HEIGHT_BANDS: Array[float] = [
	-4.0, 18.0, 55.0, 110.0, 180.0, 260.0, 360.0, 520.0, 720.0, 1000.0
]
const LABELS: Dictionary = {
	"launcher": ["海底弹射珊瑚", "海面弹射浮标", "云层弹射台", "高空弹射平台"],
	"spring": ["海底弹簧贝壳", "海面弹簧浮标", "云层弹簧板", "高空弹簧平台"],
	"booster": ["海底加速气泡", "海面加速气流", "云层加速气流", "高空加速环"],
	"coin": ["金币", "金币", "金币", "金币"],
	"trap": ["地面陷阱", "地面陷阱", "地面陷阱", "地面陷阱"],
	"breakable": ["海底礁石墙", "海面漂浮礁石", "云层碎石墙", "卫星残骸"],
	"urchin": ["弹射海胆", "弹射海胆", "云层海胆", "太空海胆"],
	"fountain": ["气泡喷泉", "气泡喷泉", "云层喷泉", "高空喷泉"]
}
const COLORS: Dictionary = {
	"launcher": Color(1.0, 0.35, 0.16),
	"spring": Color(0.35, 0.95, 0.5),
	"booster": Color(0.3, 0.85, 1.0),
	"coin": Color(1.0, 0.82, 0.18),
	"trap": Color(0.8, 0.4, 0.95),
	"breakable": Color(0.72, 0.56, 0.37),
	"urchin": Color(0.25, 0.2, 0.35),
	"fountain": Color(0.45, 0.85, 1.0)
}

func reset_run() -> void:
	run_coin_cash = 0
	_consumed.clear()
	_cooldowns.clear()

func _make_item(index: int) -> Dictionary:
	# Evan 2026-12-29: 空中道具全部删除,只留地面道具且不紧凑(每240m一个,陷阱约每960m)
	var kind: String = "trap" if index % 4 == 3 else "coin"
	var x: float = 160.0 + float(index) * 240.0
	return {
		"id": "%s_%d" % [kind, index],
		"kind": kind,
		"pos": Vector2(x, -10.5),
		"radius": 6.0,
		"label": "地面陷阱" if kind == "trap" else "金币"
	}

func items_near(center: Vector2) -> Array:
	var result: Array = []
	var first: int = maxi(0, int(ceil((center.x - 220.0 - 160.0) / 240.0)))
	var last: int = maxi(first, int(floor((center.x + 220.0 - 160.0) / 240.0)))
	for index in range(first, last + 1):
		result.append(_make_item(index))
	return result

func find_first(kind: String) -> Dictionary:
	for index in range(400):
		var item: Dictionary = _make_item(index)
		if str(item.get("kind", "")) == kind:
			return item
	return {}

func check(pos: Vector2, vel: Vector2, now: float) -> Dictionary:
	var speed: float = vel.length()
	for item_value in items_near(pos):
		var item: Dictionary = item_value
		var id: String = str(item.get("id", ""))
		var kind: String = str(item.get("kind", ""))
		if _consumed.has(id):
			continue
		var item_pos: Vector2 = Vector2(item.get("pos", Vector2.ZERO))
		if kind == "trap" and pos.y > -8.5:
			continue # 地面陷阱只在贴地触发,低空掠过不算踩中(WB真修复)
		var radius: float = float(item.get("radius", 5.0))
		if pos.distance_to(item_pos) > radius:
			continue
		var cooldown_until: float = float(_cooldowns.get(id, -1000000.0))
		if now < cooldown_until:
			continue

		var new_vel: Vector2 = vel
		var cash: int = 0
		var message: String = ""
		var shake: float = 0.0
		var burst_count: int = 0
		var color: Color = Color.WHITE
		match kind:
			"fountain":
				continue # 喷泉是持续区域推力,见 fountain_accel()
			"urchin":
				var normal: Vector2 = (pos - item_pos).normalized()
				if normal.length_squared() < 0.001:
					normal = Vector2(0.6, 0.8).normalized()
				var power: float = clampf(1.05 + speed * 0.006, 1.05, 1.45)
				new_vel = vel.bounce(normal) * power + normal * 16.0
				if new_vel.length() < 34.0:
					new_vel = new_vel.normalized() * 34.0 if new_vel.length() > 0.1 else normal * 34.0
				message = "弹射海胆：按碰撞方向强力反弹！"
				shake = 6.0
				burst_count = 20
				color = Color(0.55, 0.45, 0.85)
				_cooldowns[id] = now + 1.5
			"launcher":
				new_vel = Vector2(maxf(vel.x, 0.0) + 22.0, maxf(52.0, absf(vel.y) * 0.65 + 42.0))
				message = "弹射珊瑚加速：向前 +22，向上至少 52 m/s"
				shake = 7.0
				burst_count = 18
				color = Color(1.0, 0.35, 0.16)
				_cooldowns[id] = now + 1.5
			"spring":
				new_vel = Vector2(vel.x, minf(absf(vel.y) * 0.9 + 26.0, 68.0))
				message = "弹簧回弹：向上 +26 m/s"
				shake = 4.0
				burst_count = 14
				color = Color(0.35, 0.95, 0.5)
				_cooldowns[id] = now + 1.5
			"booster":
				new_vel = Vector2(maxf(vel.x,0.0) + 30.0, vel.y)
				message = "加速：向前 +30 m/s"
				shake = 2.0
				burst_count = 12
				color = Color(0.3, 0.85, 1.0)
				_cooldowns[id] = now + 1.5
			"coin":
				var item_height: float = maxf(0.0, item_pos.y)
				cash = 10 # 地面金币面值(2026-12-30打钱下调,旧25)
				run_coin_cash += cash
				message = "地面金币：+$%d" % cash
				shake = 1.0
				burst_count = 10
				color = Color(1.0, 0.82, 0.18)
				_consumed[id] = true
			"trap":
				# 地面紫水母:一次性,滑行惯性砍到35%(空中已无陷阱)
				new_vel = Vector2(vel.x * 0.15, 0.0)
				message = "踩到地面陷阱：回弹停止，动能被吃掉"
				shake = 5.0
				burst_count = 16
				color = Color(0.8, 0.4, 0.95)
				_consumed[id] = true
			"breakable":
				color = Color(0.72, 0.56, 0.37)
				if speed > 55.0:
					cash = 3 # 撞碎障碍(旧8;该kind当前不生成,保持比例一致)
					_consumed[id] = true
					message = "高速撞碎障碍：+$3，碎石已清场"
					shake = 6.0
					burst_count = 20
				else:
					var normal: Vector2 = (pos - item_pos).normalized()
					if normal.length_squared() < 0.001:
						normal = Vector2.LEFT
					new_vel = vel.bounce(normal) * 0.72
					message = "速度不够，障碍挡回来了"
					shake = 3.0
					burst_count = 8
					_cooldowns[id] = now + 1.5
			_:
				continue

		return {
			"kind": kind,
			"id": id,
			"vel": new_vel,
			"cash": cash,
			"message": message,
			"color": color,
			"shake": shake,
			"burst_count": burst_count
		}
	return {}

func fountain_accel(pos: Vector2) -> float:
	return 0.0 # 已取消影响方向的喷泉
	for item_value in items_near(pos):
		var item: Dictionary = item_value
		if str(item.get("kind", "")) != "fountain":
			continue
		var ip: Vector2 = Vector2(item.get("pos", Vector2.ZERO))
		if absf(pos.x - ip.x) < 7.0 and pos.y > ip.y - 5.0 and pos.y < ip.y + 30.0:
			return 55.0
	return 0.0

func draw_items(canvas: CanvasItem, center: Vector2, to_screen: Callable, font: Font, t: float) -> void:
	for item_value in items_near(center):
		var item: Dictionary = item_value
		var id: String = str(item.get("id", ""))
		if _consumed.has(id):
			continue
		var kind: String = str(item.get("kind", ""))
		var world_pos: Vector2 = Vector2(item.get("pos", Vector2.ZERO))
		var screen_pos: Vector2 = to_screen.call(world_pos)
		var radius: float = float(item.get("radius", 5.0)) * 10.0
		if screen_pos.x < -140.0 or screen_pos.x > 1420.0 or screen_pos.y < -100.0 or screen_pos.y > 820.0:
			continue
		var label: String = str(item.get("label", kind))
		var color: Color = Color(COLORS.get(kind, Color.WHITE))
		var sprite_tex: Texture2D = null
		match kind:
			"launcher": sprite_tex = TEX_LAUNCHER
			"spring": sprite_tex = TEX_SPRING
			"coin": sprite_tex = TEX_COIN
			"trap": sprite_tex = TEX_TRAP
			"booster": sprite_tex = TEX_BOOSTER
			"breakable": sprite_tex = TEX_BREAKABLE
		if kind == "urchin":
			var squash_u: float = 1.0 + sin(t * 3.0 + screen_pos.x * 0.02) * 0.06
			for spike in range(14):
				var sa: float = TAU * float(spike) / 14.0
				var sdir := Vector2(cos(sa), sin(sa))
				canvas.draw_line(screen_pos + sdir * radius * 0.45, screen_pos + sdir * radius * 1.05 * squash_u, Color(0.16, 0.13, 0.28), 4.0)
			canvas.draw_circle(screen_pos, radius * 0.62 * squash_u, Color(0.28, 0.22, 0.42))
			canvas.draw_circle(screen_pos + Vector2(-radius * 0.2, -radius * 0.15), radius * 0.12, Color.WHITE)
			canvas.draw_circle(screen_pos + Vector2(radius * 0.2, -radius * 0.15), radius * 0.12, Color.WHITE)
			canvas.draw_arc(screen_pos, radius * 1.25, 0, TAU, 28, Color(0.7, 0.6, 1.0, 0.35), 2.5)
		elif kind == "fountain":
			var col_h: float = 300.0
			canvas.draw_rect(Rect2(screen_pos.x - radius * 0.7, screen_pos.y - col_h, radius * 1.4, col_h), Color(0.45, 0.85, 1.0, 0.13), true)
			for bi in range(16):
				var by: float = screen_pos.y - fposmod(float(bi) * 53.0 + t * 130.0, col_h)
				var bx: float = screen_pos.x + sin(float(bi) * 2.7 + t * 3.0) * radius * 0.45
				canvas.draw_arc(Vector2(bx, by), 3.0 + float(bi % 4) * 1.8, 0, TAU, 14, Color(0.8, 0.96, 1.0, 0.65), 1.6)
			canvas.draw_circle(screen_pos, radius * 0.4, Color(0.5, 0.85, 1.0, 0.8))
		if kind in ["urchin", "fountain"]:
			continue
		if sprite_tex != null:
			var bob: float = 0.0 if kind == "trap" else sin(t * 2.4 + screen_pos.x * 0.01) * 3.0
			# 贴图可见内容约占画布27%(金币)/34%(陷阱):放大到金币直径约52px、陷阱约71px可读
			var side: float = radius * (3.1 if kind == "coin" else 3.3)
			canvas.draw_texture_rect(TEX_GROUND_SHADOW, Rect2(screen_pos + Vector2(-48.0, side * 0.30), Vector2(96.0, 36.0)), false, Color(1, 1, 1, 0.8))
			if kind == "coin":
				canvas.draw_texture_rect(TEX_COIN_HALO, Rect2(screen_pos + Vector2(-65.0, -65.0 + bob), Vector2(130.0, 130.0)), false, Color(1, 1, 1, 0.5 + 0.15 * sin(t * 3.0)))
			elif kind == "trap":
				canvas.draw_texture_rect(TEX_TRAP_GLOW, Rect2(screen_pos + Vector2(-100.0, -28.0), Vector2(200.0, 100.0)), false, Color(1, 1, 1, 0.55))
			canvas.draw_texture_rect(sprite_tex, Rect2(screen_pos + Vector2(-side * 0.5, -side * 0.5 + bob), Vector2(side, side)), false)
			continue
		match kind:
			"launcher":
				var base: Vector2 = screen_pos + Vector2(0.0, radius * 0.45)
				canvas.draw_line(base + Vector2(-radius, 0.0), base + Vector2(radius, 0.0), color, 5.0)
				canvas.draw_line(base + Vector2(-radius * 0.5, 0.0), base + Vector2(0.0, -radius * 0.85), color, 4.0)
				canvas.draw_line(base + Vector2(0.0, -radius * 0.85), base + Vector2(radius * 0.5, 0.0), color, 4.0)
				canvas.draw_line(screen_pos + Vector2(radius * 0.2, -radius * 0.75), screen_pos + Vector2(radius, -radius * 0.75), color, 3.0)
				canvas.draw_line(screen_pos + Vector2(radius, -radius * 0.75), screen_pos + Vector2(radius * 0.65, -radius), color, 3.0)
			"spring":
				canvas.draw_arc(screen_pos, radius * 0.8, 0.0, PI, 16, color, 3.0)
				canvas.draw_arc(screen_pos + Vector2(0.0, -radius * 0.25), radius * 0.55, 0.0, PI, 16, color, 3.0)
				canvas.draw_arc(screen_pos + Vector2(0.0, -radius * 0.5), radius * 0.3, 0.0, PI, 16, color, 3.0)
			"booster":
				canvas.draw_arc(screen_pos, radius * 0.75 + sin(t * 5.0) * 2.0, 0.0, TAU, 24, color, 3.0)
				canvas.draw_line(screen_pos + Vector2(-radius * 0.35, radius * 0.45), screen_pos + Vector2(radius * 0.35, -radius * 0.45), color, 3.0)
			"coin":
				canvas.draw_circle(screen_pos, radius * 0.75, color)
				canvas.draw_arc(screen_pos, radius * 0.75, 0.0, TAU, 24, Color(0.45, 0.27, 0.02), 2.0)
				if font != null:
					canvas.draw_string(font, screen_pos + Vector2(-4.0, 5.0), "$", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, Color(0.2, 0.14, 0.02))
			"trap":
				canvas.draw_rect(Rect2(screen_pos - Vector2(radius, radius * 0.65), Vector2(radius * 2.0, radius * 1.3)), Color(0.35, 0.16, 0.42, 0.35), true)
				for line_index in range(-2, 3):
					var offset: float = float(line_index) * radius * 0.4
					canvas.draw_line(screen_pos + Vector2(-radius, offset - radius * 0.25), screen_pos + Vector2(radius, offset + radius * 0.25), color, 2.0)
					canvas.draw_line(screen_pos + Vector2(offset, -radius * 0.65), screen_pos + Vector2(offset, radius * 0.65), color, 2.0)
			"breakable":
				var brick_rect: Rect2 = Rect2(screen_pos - Vector2(radius, radius * 0.65), Vector2(radius * 2.0, radius * 1.3))
				canvas.draw_rect(brick_rect, color, true)
				canvas.draw_rect(brick_rect, Color(0.25, 0.18, 0.12), false, 2.0)
				canvas.draw_line(screen_pos + Vector2(-radius, 0.0), screen_pos + Vector2(radius, 0.0), Color(0.25, 0.18, 0.12), 2.0)
				canvas.draw_line(screen_pos, screen_pos + Vector2(0.0, -radius * 0.65), Color(0.25, 0.18, 0.12), 2.0)