extends Control
## 垂直角度调节条（Evan 2026-12-29：改为垂直、透明50%、颜色淡、字体清晰、调节有音效）
## 左侧竖条拖动调角：上=大角度，下=小角度。宿主设置 angle_deg/min/max，拖动发 angle_changed（宿主播音效）。
## 全屏覆盖但 mouse_filter=IGNORE，只在竖条热区内消费输入，不误触发发射。

signal angle_changed(value: float)

const TRACK_X := 56.0
const TRACK_TOP := 118.0
const TRACK_BOTTOM := 502.0
const PALE := Color(1.0, 1.0, 1.0, 0.5) # 透明50%
const PALE_GOLD := Color(1.0, 0.85, 0.55, 0.5)
const PALE_TEAL := Color(0.65, 0.95, 0.90, 0.5)

var min_angle := 15.0
var max_angle := 78.0
var angle_deg := 48.0
var pivot_screen := Vector2(255, 422) # 兼容旧宿主接口，垂直条不用
var radius := 86.0 # 兼容旧宿主接口
var interactive := true
var dragging := false
var font: Font
var _drag_touch := -1


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _y_for_angle(a: float) -> float:
	var t := clampf((a - min_angle) / maxf(1.0, max_angle - min_angle), 0.0, 1.0)
	return lerpf(TRACK_BOTTOM, TRACK_TOP, t)


func knob_pos() -> Vector2:
	return Vector2(TRACK_X, _y_for_angle(angle_deg))


func _hit(p: Vector2) -> bool:
	return absf(p.x - TRACK_X) <= 42.0 and p.y >= TRACK_TOP - 36.0 and p.y <= TRACK_BOTTOM + 36.0


func _drag_to(p: Vector2) -> void:
	var t := clampf((TRACK_BOTTOM - p.y) / (TRACK_BOTTOM - TRACK_TOP), 0.0, 1.0)
	angle_deg = lerpf(min_angle, max_angle, t)
	angle_changed.emit(angle_deg)
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible or not interactive:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _hit(event.position):
			dragging = true
			_drag_to(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and dragging:
			dragging = false
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and dragging:
		_drag_to(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and _drag_touch < 0 and _hit(event.position):
			_drag_touch = event.index
			dragging = true
			_drag_to(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _drag_touch:
			_drag_touch = -1
			dragging = false
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == _drag_touch:
		_drag_to(event.position)
		get_viewport().set_input_as_handled()


func _draw() -> void:
	# 深色衬线让50%淡轨在白雾上立得住(轨道本身仍50%透明淡色)
	draw_line(Vector2(TRACK_X, TRACK_TOP), Vector2(TRACK_X, TRACK_BOTTOM), Color(0.03, 0.14, 0.20, 0.28), 14.0, true)
	draw_line(Vector2(TRACK_X, TRACK_TOP), Vector2(TRACK_X, TRACK_BOTTOM), PALE, 10.0, true)
	draw_circle(Vector2(TRACK_X, TRACK_TOP), 5.0, PALE)
	draw_circle(Vector2(TRACK_X, TRACK_BOTTOM), 5.0, PALE)
	var knob := knob_pos()
	draw_line(Vector2(TRACK_X, TRACK_BOTTOM), knob, PALE_GOLD, 10.0, true)
	# 刻度每15° + 清晰数字（文字不透明保证可读，带深影）
	var a := 15
	while a <= 75:
		var y := _y_for_angle(float(a))
		draw_line(Vector2(TRACK_X - 13, y), Vector2(TRACK_X + 13, y), PALE_TEAL, 2.0, true)
		if font != null and a in [15, 45, 75]: # 只标15/45/75,当前字不压刻度
			draw_string(font, Vector2(TRACK_X + 20, y + 7), "%d°" % a, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.02, 0.12, 0.18, 0.85))
			draw_string(font, Vector2(TRACK_X + 18, y + 5), "%d°" % a, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.96))
		a += 15
	# 拖动钮：50%透明淡金圆环
	var r := 20.0 if dragging else 17.0
	draw_circle(knob, r, Color(1.0, 0.88, 0.60, 0.5))
	draw_arc(knob, r, 0, TAU, 40, Color(1, 1, 1, 0.5), 3.5, true)
	draw_circle(knob, 5.0, Color(1, 1, 1, 0.5))
	# 当前角度大字（清晰）贴钮右侧
	if font != null:
		var lp := knob + Vector2(44, -14)
		lp.y = clampf(lp.y, 84.0, 540.0)
		draw_string(font, lp + Vector2(2, 26), "%.0f°" % angle_deg, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(0.02, 0.12, 0.18, 0.85))
		draw_string(font, lp + Vector2(0, 24), "%.0f°" % angle_deg, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1, 0.93, 0.72, 0.98))
		draw_string(font, Vector2(TRACK_X - 16, TRACK_BOTTOM + 35), "角度", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.02, 0.12, 0.18, 0.85))
		draw_string(font, Vector2(TRACK_X - 17, TRACK_BOTTOM + 34), "角度", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 0.96))
