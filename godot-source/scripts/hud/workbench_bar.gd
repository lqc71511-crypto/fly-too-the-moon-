extends Control
## 顶部工作台入口栏（独立可复用组件）：图标优先、文字辅助，点击发 entry_pressed(id)。
## 海洋工业风：深海蓝半透明底、暖金描边、墨绿/青色图标线条，不用大面积纯色矩形。

signal entry_pressed(id: String)

const GOLD := Color("#e8b557")
const GOLD_HOT := Color("#ffd98a")
const TEAL := Color("#57d8c9")
const GREEN := Color("#3fae8a")
const CELL_W := 72.0
const CELL_H := 60.0
const GAP := 6.0

var entries: Array = [
	{"id": "fusion", "label": "鱼类融合"},
	{"id": "upgrade", "label": "发射器进化"},
	{"id": "backpack", "label": "背包"},
	{"id": "achievement", "label": "成就"},
	{"id": "aquarium", "label": "水族馆"},
]
var active_id := ""
var font: Font
var _hover := -1


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(CELL_W, entries.size() * CELL_H + (entries.size() - 1) * GAP)
	size = custom_minimum_size


func _cell_rect(i: int) -> Rect2:
	return Rect2(Vector2(0, i * (CELL_H + GAP)), Vector2(CELL_W, CELL_H))


func _index_at(p: Vector2) -> int:
	for i in range(entries.size()):
		if _cell_rect(i).has_point(p):
			return i
	return -1


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var idx := _index_at(event.position)
		if idx != _hover:
			_hover = idx
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var idx := _index_at(event.position)
		if idx >= 0:
			accept_event()
			entry_pressed.emit(str(entries[idx].id))
	elif event is InputEventScreenTouch and event.pressed:
		var idx := _index_at(event.position)
		if idx >= 0:
			accept_event()
			entry_pressed.emit(str(entries[idx].id))


func _draw() -> void:
	for i in range(entries.size()):
		var rect := _cell_rect(i)
		var active := str(entries[i].id) == active_id
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.04,0.16,0.24,0.55) if active else Color(0.04,0.16,0.24,0.42) # P1深色玻璃加深,浅天右栏字可读,仍透明无边框
		if i == _hover and not active:
			sb.bg_color = Color(0.04,0.16,0.24,0.50)
		sb.border_color = GOLD if active else Color(0.85, 0.62, 0.25, 0.50)
		sb.set_border_width_all(0)
		sb.set_corner_radius_all(12)
		draw_style_box(sb, rect)
		var center := rect.position + Vector2(CELL_W * 0.5, 22)
		match str(entries[i].id):
			"fusion":
				_icon_fusion(center)
			"upgrade":
				_icon_upgrade(center)
			"backpack":
				_icon_backpack(center)
			"achievement":
				_icon_trophy(center)
			"aquarium":
				_icon_aquarium(center)
		if font != null:
			draw_string(font, rect.position + Vector2(1, 53), str(entries[i].label),
					HORIZONTAL_ALIGNMENT_CENTER, CELL_W, 13, Color(0.02, 0.10, 0.16, 0.9))
			draw_string(font, rect.position + Vector2(0, 52), str(entries[i].label),
					HORIZONTAL_ALIGNMENT_CENTER, CELL_W, 13,
					GOLD_HOT if active else Color(0.90, 0.96, 0.98, 0.95))


func _fish(c: Vector2, flip: float, col: Color) -> void:
	var body := PackedVector2Array()
	for i in range(17):
		var t := TAU * float(i) / 16.0
		body.append(c + Vector2(cos(t) * 14.0 * flip, sin(t) * 7.0))
	draw_polyline(body, col, 2.6)
	var tail := PackedVector2Array([
		c + Vector2(-13.0 * flip, 0), c + Vector2(-18.0 * flip, -7),
		c + Vector2(-18.0 * flip, 7), c + Vector2(-13.0 * flip, 0)])
	draw_polyline(tail, col, 2.6)
	draw_circle(c + Vector2(7.0 * flip, -2), 2.2, col)


func _icon_fusion(c: Vector2) -> void:
	_fish(c + Vector2(-10, -6), 1.0, TEAL)
	_fish(c + Vector2(10, 8), -1.0, GOLD)
	draw_line(c + Vector2(-5, 12), c + Vector2(5, 12), GOLD_HOT, 3.0)
	draw_line(c + Vector2(0, 7), c + Vector2(0, 17), GOLD_HOT, 3.0)


func _icon_upgrade(c: Vector2) -> void:
	for i in range(8):
		var d := Vector2(cos(TAU * i / 8.0), sin(TAU * i / 8.0))
		draw_line(c + d * 13.0, c + d * 19.0, GOLD, 4.0)
	draw_arc(c, 13.0, 0, TAU, 36, GOLD, 3.0)
	draw_arc(c, 5.5, 0, TAU, 24, TEAL, 2.6)
	draw_line(c + Vector2(8, 10), c + Vector2(20, 20), TEAL, 4.0)


func _icon_backpack(c: Vector2) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1,1,1,0.20)
	sb.border_color = TEAL
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(8)
	draw_style_box(sb, Rect2(c + Vector2(-15, -12), Vector2(30, 32)))
	draw_arc(c + Vector2(0, -12), 8.0, PI, TAU, 20, GOLD, 3.0)
	var pocket := StyleBoxFlat.new()
	pocket.bg_color = Color(1,1,1,0.16)
	pocket.border_color = GOLD
	pocket.set_border_width_all(0)
	pocket.set_corner_radius_all(5)
	draw_style_box(pocket, Rect2(c + Vector2(-9, 2), Vector2(18, 13)))
	draw_line(c + Vector2(-15, -2), c + Vector2(15, -2), GOLD, 2.0)


func _icon_trophy(c: Vector2) -> void:
	var cup := PackedVector2Array([
		c + Vector2(-13, -16), c + Vector2(13, -16), c + Vector2(10, 2),
		c + Vector2(4, 8), c + Vector2(-4, 8), c + Vector2(-10, 2), c + Vector2(-13, -16)])
	draw_polyline(cup, GOLD, 3.0)
	draw_arc(c + Vector2(-15, -9), 6.0, PI * 0.5, PI * 1.5, 16, GOLD, 2.6)
	draw_arc(c + Vector2(15, -9), 6.0, -PI * 0.5, PI * 0.5, 16, GOLD, 2.6)
	draw_line(c + Vector2(0, 8), c + Vector2(0, 15), GOLD, 3.5)
	draw_line(c + Vector2(-10, 18), c + Vector2(10, 18), GOLD, 3.5)
	draw_circle(c + Vector2(0, -6), 3.2, TEAL)

func _icon_aquarium(c: Vector2) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.35,0.75,0.90,0.18)
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(8)
	draw_style_box(sb, Rect2(c + Vector2(-20, -16), Vector2(40, 32)))
	_fish(c + Vector2(0, 2), 1.0, TEAL)
	draw_circle(c + Vector2(13, -9), 2.4, Color(0.85,0.97,1.0,0.9))
	draw_circle(c + Vector2(17, -13), 1.7, Color(0.85,0.97,1.0,0.7))
