extends CanvasLayer

var move_vec: Vector2 = Vector2.ZERO
var look_touch_idx: int = -1
var move_touch_idx: int = -1
var move_origin: Vector2 = Vector2.ZERO

func _ready():
	layer = 15
	# Показываем кнопки только на Android / сенсорных экранах (или можно включить для теста)
	if not OS.has_feature("mobile") and not OS.has_feature("android"):
		queue_free()
		return
	build_touch_buttons()

func build_touch_buttons():
	var btn_use = Button.new()
	btn_use.text = "🖐️ Действие [E]"
	btn_use.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn_use.position = Vector2(-210, -180)
	btn_use.size = Vector2(180, 70)
	btn_use.pressed.connect(func():
		var p = get_parent()
		if p and p.has_method("handle_interaction"): p.handle_interaction()
	)
	add_child(btn_use)

	var btn_drop = Button.new()
	btn_drop.text = "↩️ На полку [Q]"
	btn_drop.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn_drop.position = Vector2(-210, -95)
	btn_drop.size = Vector2(180, 60)
	btn_drop.pressed.connect(func():
		var p = get_parent()
		if p and p.has_method("drop_held_part"): p.drop_held_part()
	)
	add_child(btn_drop)

func _input(event: InputEvent):
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.45 and move_touch_idx == -1:
				move_touch_idx = event.index
				move_origin = event.position
			elif look_touch_idx == -1:
				look_touch_idx = event.index
		else:
			if event.index == move_touch_idx:
				move_touch_idx = -1
				move_vec = Vector2.ZERO
			elif event.index == look_touch_idx:
				look_touch_idx = -1

	elif event is InputEventScreenDrag:
		if event.index == move_touch_idx:
			move_vec = ((event.position - move_origin) / 80.0).limit_length(1.0)
		elif event.index == look_touch_idx:
			var p = get_parent()
			if p and p.get("camera"):
				p.rotate_y(-event.relative.x * 0.004)
				p.camera.rotate_x(-event.relative.y * 0.004)
				p.camera.rotation.x = clamp(p.camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))
