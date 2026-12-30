extends CharacterBody3D

@export var speed: float = 4.5
@export var mouse_sensitivity: float = 0.002

@onready var camera: Camera3D = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/RayCast3D

var hand_point: Marker3D
var held_part: PickupPart = null
var hovered_part: PickupPart = null
var original_parent: Node
var original_pos: Vector3
var looking_at_workbench: bool = false
var looking_at_monitor: bool = false
var looking_at_website_monitor: bool = false
var crosshair: ColorRect
var hint_label: Label
var flash_rect: ColorRect
var monitor_ui: CanvasLayer
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	floor_max_angle = deg_to_rad(60)
	var col_shape = get_node_or_null("CollisionShape3D")
	if col_shape and col_shape.shape is CapsuleShape3D:
		col_shape.shape.radius = 0.26

	hand_point = camera.get_node_or_null("HandPoint")
	if hand_point == null:
		hand_point = Marker3D.new()
		hand_point.name = "HandPoint"
		hand_point.position = Vector3(0.30, -0.22, -0.45)
		camera.add_child(hand_point)

	if raycast:
		raycast.enabled = true
		raycast.target_position = Vector3(0, 0, -2.5)
		raycast.add_exception(self)

	build_hud()
	var m_script = load("res://monitor_ui.gd")
	if m_script:
		monitor_ui = m_script.new()
		add_child(monitor_ui)

func build_hud():
	var hud = CanvasLayer.new()
	add_child(hud)
	crosshair = ColorRect.new()
	crosshair.size = Vector2(6, 6)
	crosshair.color = Color.WHITE
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.position = -crosshair.size / 2.0
	hud.add_child(crosshair)
	
	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.set_anchors_preset(Control.PRESET_CENTER)
	hint_label.position = Vector2(-340, 18)
	hint_label.size = Vector2(680, 30)
	hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
	hint_label.add_theme_constant_override("outline_size", 4)
	hud.add_child(hint_label)

	# Белая вспышка фотоаппарата на весь экран
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.add_child(flash_rect)

func trigger_camera_flash():
	flash_rect.color = Color(1, 1, 1, 0.85)
	var tw = create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, 0.35)
	var radio = get_tree().get_first_node_in_group("audio_radio")
	if radio: radio.play_install_click()

func _input(event: InputEvent):
	if monitor_ui and monitor_ui.visible:
		if event.is_action_pressed("ui_cancel"):
			monitor_ui.close_monitor()
		return

	if event is InputEventMouseButton and event.pressed and Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))
		
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED)

	# Фотосъемка сборки на клавишу F (срабатывает, если на верстаке стоит ПК или клавиатура и игрок рядом со столом)
	if event is InputEventKey and event.pressed and (event.keycode == KEY_F or event.physical_keycode == KEY_F):
		var gm = get_tree().get_first_node_in_group("game_manager")
		var wb = get_tree().current_scene.get_node_or_null("Workbench")
		if gm and wb:
			if wb.build_mode == "NONE":
				wb.trigger_info("⚠️ На верстаке пусто! Поставьте ПК или клавиатуру, чтобы сфоткать.")
			elif global_position.distance_to(Vector3(2.5, global_position.y, 3.1)) < 3.5:
				gm.last_photo_taken = true
				trigger_camera_flash()
				wb.trigger_info("📸 Фото сделано! Отправьте сборку на склад [E] и выставьте на сайте!")
			else:
				wb.trigger_info("⚠️ Подойдите ближе к верстаку, чтобы сделать фото!")

	if (event is InputEventKey and event.pressed and (event.keycode == KEY_E or event.physical_keycode == KEY_E)) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		handle_interaction()
		
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT) or (event is InputEventKey and event.pressed and (event.keycode == KEY_Q or event.physical_keycode == KEY_Q)):
		drop_held_part()

func drop_held_part():
	if held_part == null: return
	hand_point.remove_child(held_part)
	original_parent.add_child(held_part)
	held_part.position = original_pos
	held_part.scale = Vector3.ONE
	held_part.collision_layer = 2
	for child in held_part.get_children():
		if child is CollisionShape3D: child.disabled = false
	held_part = null

func update_look_target():
	hovered_part = null; looking_at_workbench = false; looking_at_monitor = false; looking_at_website_monitor = false
	if not raycast or not raycast.is_colliding(): return
	var hit_pos = raycast.get_collision_point()
	var col = raycast.get_collider()
	if col.is_in_group("website_monitor") or hit_pos.distance_to(Vector3(-1.55, 1.10, 3.22)) < 0.45:
		looking_at_website_monitor = true; return
	if col.is_in_group("pc_monitor") or hit_pos.distance_to(Vector3(-2.35, 1.12, 3.25)) < 0.50:
		looking_at_monitor = true; return
	if col.is_in_group("workbench") or hit_pos.distance_to(Vector3(2.5, 0.85, 3.1)) < 0.85:
		looking_at_workbench = true; return
	if held_part == null:
		if col is PickupPart: hovered_part = col; return
		var closest: PickupPart = null; var min_dist = 0.45
		for node in get_tree().get_nodes_in_group("pickup_items"):
			if node is PickupPart and node.get_parent() != hand_point:
				var d = node.global_position.distance_to(hit_pos)
				if d < min_dist: min_dist = d; closest = node
		hovered_part = closest

func _process(_delta: float):
	if monitor_ui and monitor_ui.visible: return
	update_look_target()
	var workbench = get_tree().current_scene.get_node_or_null("Workbench")
	if looking_at_website_monitor:
		crosshair.color = Color("#22c55e")
		hint_label.text = "[ЛКМ / E] Открыть сайт магазина RigStore.ru"
		return
	if looking_at_monitor:
		crosshair.color = Color("#38bdf8")
		hint_label.text = "[ЛКМ / E] Открыть рабочий монитор"
		return
	if held_part == null:
		if hovered_part != null:
			crosshair.color = Color("#38bdf8")
			hint_label.text = "[ЛКМ / E] Взять: " + hovered_part.data.brand + " " + hovered_part.data.part_name
		elif looking_at_workbench and workbench:
			var act = workbench.get_next_empty_hand_action()
			crosshair.color = Color("#4ade80") if act != "" else Color.WHITE
			hint_label.text = act
		else:
			crosshair.color = Color.WHITE; hint_label.text = ""
	else:
		if looking_at_workbench:
			crosshair.color = Color("#4ade80")
			hint_label.text = "[ЛКМ / E] Применить / Установить | [ПКМ / Q] Вернуть"
		else:
			crosshair.color = Color("#facc15")
			hint_label.text = "В руках: " + held_part.data.part_name

func handle_interaction():
	if looking_at_website_monitor and monitor_ui:
		monitor_ui.open_monitor("WEBSITE"); return
	if looking_at_monitor and monitor_ui:
		monitor_ui.open_monitor("ORDERS"); return
	var workbench = get_tree().current_scene.get_node_or_null("Workbench")
	if held_part == null:
		if hovered_part != null:
			held_part = hovered_part
			original_parent = held_part.get_parent(); original_pos = held_part.position
			held_part.collision_layer = 0; held_part.collision_mask = 0
			for child in held_part.get_children():
				if child is CollisionShape3D: child.disabled = true
			original_parent.remove_child(held_part); hand_point.add_child(held_part)
			held_part.position = Vector3.ZERO
			if held_part.data.type == PartData.PartType.CASE and held_part.data.socket == "": held_part.scale = Vector3(0.32, 0.32, 0.32)
		elif looking_at_workbench and workbench:
			workbench.handle_empty_hand_action()
		return
	if held_part != null and looking_at_workbench and workbench:
		if workbench.install_part_visual(held_part.data, held_part.visual_color):
			held_part.queue_free(); held_part = null

func _physics_process(delta: float):
	if monitor_ui and monitor_ui.visible: return
	if not is_on_floor(): velocity.y -= gravity * delta
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed; velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed); velocity.z = move_toward(velocity.z, 0, speed)
	move_and_slide()
