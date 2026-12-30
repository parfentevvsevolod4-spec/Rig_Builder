extends Node3D

@export var error_panel: Control
@export var error_label: Label

var installed_parts = {
	"case": null, "motherboard": null, "cpu": null, "cooler": null,
	"ram": null, "gpu": null, "psu": null, "ssd": null
}
var kb_parts = {"base": null, "switches": null, "caps": null}
var build_mode: String = "NONE"
var part_nodes = {}
var fans_count: int = 0
var coolant_bonus: int = 0
var coolant_filled: bool = false

var mobo_node: Node3D = null
var has_thermal_paste: bool = false
var cables_connected: bool = false
var os_installed: bool = false
var overclock_bonus: int = 0
var rgb_time: float = 0.0
var is_sending: bool = false

func _ready():
	if error_panel == null:
		var canvas = CanvasLayer.new()
		canvas.layer = 10
		add_child(canvas)
		var panel = PanelContainer.new()
		var style = StyleBoxFlat.new()
		style.bg_color = Color("#b91c1c")
		style.border_color = Color("#fca5a5")
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		style.set_content_margin_all(14)
		panel.add_theme_stylebox_override("panel", style)
		panel.size = Vector2(380, 95)
		panel.position = Vector2(2000, 40)
		canvas.add_child(panel)
		var lbl = Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl.custom_minimum_size = Vector2(350, 0)
		lbl.add_theme_font_size_override("font_size", 15)
		panel.add_child(lbl)
		error_panel = panel
		error_label = lbl

func _process(delta: float):
	var is_powered = (installed_parts["psu"] != null and installed_parts["motherboard"] != null and cables_connected)
	rgb_time += delta * 2.5
	var pulse = (1.8 + sin(rgb_time) * 0.8) if is_powered else 0.0
	for node in get_tree().get_nodes_in_group("rgb_glow"):
		if is_ancestor_of(node) and node is MeshInstance3D and node.material_override is StandardMaterial3D:
			node.material_override.emission_energy_multiplier = pulse

func get_total_watts_needed() -> int:
	var w = fans_count * 8
	for k in installed_parts:
		if k != "psu" and installed_parts[k] != null:
			w += installed_parts[k].watts
	return w
func get_next_empty_hand_action() -> String:
	if is_sending:
		return "🤖 Робот-доставщик переносит сборку на 2-й этаж..."
	if build_mode == "KB":
		if kb_parts["base"] != null and kb_parts["switches"] != null and kb_parts["caps"] != null:
			return "[ЛКМ / E] Отправить готовую клавиатуру на склад | [F] Сфоткать для сайта"
		return ""
	if installed_parts["cpu"] != null and not has_thermal_paste:
		return "[ЛКМ / E] Нанести термопасту на процессор"
	for k in installed_parts:
		if installed_parts[k] == null:
			return ""
	if installed_parts["cooler"].socket == "CUSTOM_LOOP" and not coolant_filled:
		return "⚠️ Возьмите бутылку хладагента (Краски/Жидкость) и залейте в СЖО!"
	var req_w = get_total_watts_needed()
	var psu_w = installed_parts["psu"].watts
	if not cables_connected:
		return "[ЛКМ / E] Включить ПК (Нагрузка: " + str(req_w) + "W / БП: " + str(psu_w) + "W)"
	if not os_installed:
		return "[ЛКМ / E] Установить RigOS с флешки"
	return "[ЛКМ / E] Отправить готовый ПК на склад | [F] Сфоткать для сайта"

func handle_empty_hand_action():
	if is_sending:
		return

	if build_mode == "KB":
		if kb_parts["base"] != null and kb_parts["switches"] != null and kb_parts["caps"] != null:
			send_pc_to_second_floor()
		else:
			trigger_error("Установите базу, свитчи и кейкапы для клавиатуры!")
		return

	if installed_parts["cpu"] != null and not has_thermal_paste:
		has_thermal_paste = true
		var paste = MeshInstance3D.new()
		var sph = SphereMesh.new()
		sph.radius = 0.014
		sph.height = 0.006
		paste.mesh = sph
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color("#94a3b8")
		mat.metallic = 0.6
		paste.material_override = mat
		paste.position = Vector3(-0.02, 0.014, -0.03)
		mobo_node.add_child(paste)
		var radio = get_tree().get_first_node_in_group("audio_radio")
		if radio:
			radio.play_install_click()
		return

	for k in installed_parts:
		if installed_parts[k] == null:
			trigger_error("Сначала установите все детали (не хватает: " + k.to_upper() + ")")
			return

	if installed_parts["cooler"].socket == "CUSTOM_LOOP" and not coolant_filled:
		trigger_error("💧 Залейте хладагент из бутылки в систему Custom Loop!")
		return

	var req_w = get_total_watts_needed()
	var psu_w = installed_parts["psu"].watts
	if psu_w < req_w:
		spawn_short_circuit_sparks()
		trigger_error("⚡ ПЕРЕГРУЗКА БП! Система требует " + str(req_w) + "W, а БП на " + str(psu_w) + "W. Возьмите мощнее БП и кликните по столу!")
		return

	if not cables_connected:
		cables_connected = true
		build_3d_cables()
		var radio = get_tree().get_first_node_in_group("audio_radio")
		if radio:
			radio.play_install_click()
		return

	if not os_installed:
		os_installed = true
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_auto_robot:
			is_sending = true
			trigger_info("🤖 Робот-доставщик автоматически переносит готовый ПК на 2-й этаж!")
			await get_tree().create_timer(1.2).timeout
			send_pc_to_second_floor()
			is_sending = false
		else:
			trigger_info("✅ RigOS установлена! Нажмите [F] для фото на сайт или [E] для отправки.")
		return

	send_pc_to_second_floor()

func spawn_short_circuit_sparks():
	var spark_mat = PartModels.create_mat(Color("#facc15"), 0.0, 0.1, Color("#facc15"), 4.0)
	for i in range(12):
		var sp = MeshInstance3D.new()
		var bm = BoxMesh.new()
		bm.size = Vector3(0.015, 0.015, 0.015)
		sp.mesh = bm
		sp.material_override = spark_mat
		sp.position = Vector3(0.0, 0.12, -0.10)
		add_child(sp)
		var tw = create_tween()
		tw.tween_property(sp, "position", sp.position + Vector3(randf_range(-0.3, 0.3), randf_range(0.1, 0.4), randf_range(-0.3, 0.3)), 0.4)
		tw.tween_callback(sp.queue_free)

func build_3d_cables():
	var cable_black = PartModels.create_mat(Color("#09090b"), 0.1, 0.8)
	var cable_red = PartModels.create_mat(Color("#dc2626"), 0.1, 0.7)
	PartModels.add_cyl(self, 0.008, 0.24, Vector3(-0.04, 0.18, -0.04), Vector3(0, 0, -15), cable_black)
	PartModels.add_cyl(self, 0.006, 0.18, Vector3(0.02, 0.14, 0.02), Vector3(25, 0, 10), cable_red)
	PartModels.add_cyl(self, 0.006, 0.28, Vector3(-0.06, 0.22, -0.11), Vector3(-10, 0, 0), cable_black)
func clear_workbench():
	for child in get_children():
		if not (child is StaticBody3D or child is CanvasLayer):
			child.queue_free()
	for k in installed_parts:
		installed_parts[k] = null
	for k in kb_parts:
		kb_parts[k] = null
	build_mode = "NONE"
	part_nodes.clear()
	fans_count = 0
	coolant_bonus = 0
	coolant_filled = false
	mobo_node = null
	has_thermal_paste = false
	cables_connected = false
	os_installed = false
	overclock_bonus = 0
	is_sending = false

func send_pc_to_second_floor():
	var gm = get_tree().get_first_node_in_group("game_manager")
	if build_mode == "KB":
		if kb_parts["base"] == null or kb_parts["switches"] == null or kb_parts["caps"] == null:
			return
		var kb_score = kb_parts["base"].performance_score + kb_parts["switches"].performance_score + kb_parts["caps"].performance_score
		var kb_summary = {"title": "Клавиатура " + kb_parts["base"].brand + " (" + kb_parts["switches"].part_name + ")", "score": kb_score, "case_color": kb_parts["caps"].color_name, "is_kb": true}
		if gm:
			gm.register_finished_pc(kb_summary)
		clear_workbench()
		return

	for k in installed_parts:
		if installed_parts[k] == null:
			return

	var total_score = overclock_bonus + coolant_bonus + fans_count * 90
	var saved_part_names = []
	for k in installed_parts:
		total_score += installed_parts[k].performance_score
		saved_part_names.append(installed_parts[k].part_name)
	var pc_summary = {
		"title": installed_parts["cpu"].part_name + " + " + installed_parts["gpu"].part_name,
		"score": total_score, "case_color": installed_parts["case"].color_name,
		"part_names": saved_part_names, "overclock": overclock_bonus, "fans": fans_count, "is_kb": false
	}
	if gm:
		gm.register_finished_pc(pc_summary)
	clear_workbench()

func load_pc_onto_workbench(pc_info: Dictionary):
	clear_workbench()
	if pc_info.get("is_kb", false):
		return
	var catalog = PartsCatalog.get_all_parts()
	var names = pc_info.get("part_names", [])
	has_thermal_paste = true
	coolant_filled = true
	for p_name in names:
		for item in catalog:
			if item["name"] == p_name:
				var d = PartData.new()
				d.part_name = item["name"]; d.brand = item["brand"]; d.type = item["type"]; d.price = item["price"]
				d.color_name = item["col_n"]; d.performance_score = item["score"]; d.watts = item.get("watts", 0)
				d.socket = item.get("sock", ""); d.ram_type = item.get("ram", ""); d.is_aio = item.get("aio", false); d.case_style = item.get("style", "STANDARD")
				if d.type == PartData.PartType.CASE:
					d.color_name = pc_info.get("case_color", d.color_name)
				install_part_visual(d, Color(item["col_hex"]), true)
				break
	cables_connected = true
	build_3d_cables()
	os_installed = true
	overclock_bonus = pc_info.get("overclock", 0)
func install_part_visual(part: PartData, color: Color, skip_warehouse: bool = false) -> bool:
	if part == null or is_sending:
		return false
	var gm = get_tree().get_first_node_in_group("game_manager")
	var radio = get_tree().get_first_node_in_group("audio_radio")
	var sock = str(part.socket)

	if sock == "COOLANT":
		if build_mode != "PC" or installed_parts["cooler"] == null or installed_parts["cooler"].socket != "CUSTOM_LOOP":
			trigger_error("Сначала установите водоблок Custom Loop на процессор!"); return false
		if coolant_filled:
			trigger_error("Жидкость уже залита в контур!"); return false
		coolant_filled = true; coolant_bonus = part.performance_score
		var liquid_mat = PartModels.create_mat(color, 0.0, 0.1, color, 2.8)
		PartModels.add_cyl(self, 0.018, 0.14, Vector3(0.05, 0.22, 0.15), Vector3.ZERO, liquid_mat)
		PartModels.add_cyl(self, 0.006, 0.18, Vector3(0.01, 0.26, 0.06), Vector3(0, 0, 55), liquid_mat)
		PartModels.add_cyl(self, 0.006, 0.16, Vector3(-0.04, 0.30, 0.02), Vector3(45, 0, 0), liquid_mat)
		if not skip_warehouse and gm: gm.consume_part_from_warehouse(part.part_name)
		if radio: radio.play_install_click()
		trigger_info("💧 Контур Custom Loop заправлен! (+1500 баллов мощности)"); return true

	if sock == "PAINT":
		if build_mode != "PC" or installed_parts["case"] == null:
			trigger_error("Сначала поставьте корпус ПК на верстак!"); return false
		installed_parts["case"].color_name = part.color_name
		if part.case_style != "": installed_parts["case"].case_style = part.case_style
		if part_nodes.has("case") and is_instance_valid(part_nodes["case"]): part_nodes["case"].queue_free()
		var new_case = PartModels.build_visual_model(installed_parts["case"], color)
		new_case.position = Vector3.ZERO; add_child(new_case); part_nodes["case"] = new_case
		if not skip_warehouse and gm: gm.consume_part_from_warehouse(part.part_name)
		if radio: radio.play_install_click()
		trigger_info("🎨 Корпус перекрашен в цвет: " + part.color_name + "!"); return true

	if sock == "KB_BASE" or sock == "KB_SWITCH" or sock == "KB_CAPS":
		if build_mode == "PC": trigger_error("На столе уже стоит корпус ПК!"); return false
		if sock == "KB_BASE":
			if kb_parts["base"] != null: trigger_error("База уже на столе!"); return false
			build_mode = "KB"; kb_parts["base"] = part
			var v_base = PartModels.build_visual_model(part, color); v_base.position = Vector3(0, 0.002, 0); add_child(v_base)
		elif sock == "KB_SWITCH":
			if kb_parts["base"] == null: trigger_error("Сначала положите базу клавиатуры!"); return false
			if kb_parts["switches"] != null: trigger_error("Свитчи уже установлены!"); return false
			kb_parts["switches"] = part
			var v_sw = PartModels.build_visual_model(part, color); v_sw.position = Vector3(0, 0.015, 0); add_child(v_sw)
		elif sock == "KB_CAPS":
			if kb_parts["switches"] == null: trigger_error("Сначала вставьте свитчи!"); return false
			if kb_parts["caps"] != null: trigger_error("Кейкапы уже установлены!"); return false
			kb_parts["caps"] = part
			var v_caps = PartModels.build_visual_model(part, color); v_caps.position = Vector3(0, 0.022, 0); add_child(v_caps)
		if not skip_warehouse and gm: gm.consume_part_from_warehouse(part.part_name)
		if radio: radio.play_install_click()
		return true

	if build_mode == "KB": trigger_error("На столе собирается клавиатура!"); return false
	if part.type != PartData.PartType.CASE and installed_parts["case"] == null: trigger_error("Сначала поставьте корпус на стол!"); return false
	if sock == "FAN":
		if fans_count >= 3: trigger_error("Максимум 3 вентилятора!"); return false
		fans_count += 1
		var v_fan = PartModels.build_visual_model(part, color)
		var f_idx = fans_count - 1
		if f_idx == 0: v_fan.position = Vector3(0.0, 0.33, -0.195)
		else: v_fan.position = Vector3(0.0, 0.41, -0.05 + f_idx * 0.11); v_fan.rotation_degrees = Vector3(90, 0, 0)
		add_child(v_fan)
		if not skip_warehouse and gm: gm.consume_part_from_warehouse(part.part_name)
		if radio: radio.play_install_click()
		return true

	var type_key = get_key_by_type(part.type)
	if part.type in [PartData.PartType.CPU, PartData.PartType.COOLER, PartData.PartType.RAM, PartData.PartType.GPU, PartData.PartType.SSD] and installed_parts["motherboard"] == null:
		trigger_error("Сначала установите материнскую плату!"); return false
	if part.type == PartData.PartType.COOLER:
		if installed_parts["cpu"] == null: trigger_error("Сначала установите процессор!"); return false
		if not has_thermal_paste: trigger_error("Сначала нанесите термопасту!"); return false
	if part.type == PartData.PartType.CPU and part.socket != installed_parts["motherboard"].socket:
		trigger_error("Сокет " + part.socket + " не подходит к плате " + installed_parts["motherboard"].socket); return false
	if part.type == PartData.PartType.RAM and part.ram_type != "" and installed_parts["motherboard"].ram_type != "":
		if part.ram_type != installed_parts["motherboard"].ram_type:
			trigger_error("Плата требует " + installed_parts["motherboard"].ram_type + ", а у вас " + part.ram_type); return false

	if installed_parts[type_key] != null:
		if type_key in ["psu", "gpu", "cpu", "cooler", "ram", "ssd"]:
			var old_p = installed_parts[type_key]
			if not skip_warehouse and gm:
				gm.buy_part({"cat": "OTHER", "name": old_p.part_name, "brand": old_p.brand, "type": old_p.type, "price": old_p.price, "col_n": old_p.color_name, "score": old_p.performance_score, "watts": old_p.watts, "col_hex": "#334155", "sock": old_p.socket, "ram": old_p.ram_type, "aio": old_p.is_aio, "style": old_p.case_style})
			if part_nodes.has(type_key) and is_instance_valid(part_nodes[type_key]):
				part_nodes[type_key].queue_free()
			installed_parts[type_key] = null
			cables_connected = false
			trigger_info("🔄 Старая деталь («" + old_p.part_name + "») возвращена на склад!")
		else:
			trigger_error("Эта деталь уже установлена!"); return false

	installed_parts[type_key] = part
	if part.type == PartData.PartType.CASE: build_mode = "PC"
	var visual = PartModels.build_visual_model(part, color); part_nodes[type_key] = visual

	match part.type:
		PartData.PartType.CASE: visual.position = Vector3.ZERO; add_child(visual)
		PartData.PartType.PSU: visual.position = Vector3(0.0, 0.068, -0.12); add_child(visual)
		PartData.PartType.MOTHERBOARD: visual.position = Vector3(-0.085, 0.265, -0.04); visual.rotation_degrees = Vector3(0, 0, -90); add_child(visual); mobo_node = visual
		PartData.PartType.CPU: visual.position = Vector3(-0.02, 0.008, -0.03); mobo_node.add_child(visual)
		PartData.PartType.COOLER: visual.position = Vector3(-0.02, 0.015, -0.03); mobo_node.add_child(visual)
		PartData.PartType.RAM: visual.position = Vector3(0.045, 0.011, -0.02); mobo_node.add_child(visual)
		PartData.PartType.SSD: visual.position = Vector3(-0.01, 0.009, 0.015); mobo_node.add_child(visual)
		PartData.PartType.GPU: visual.position = Vector3(0.01, 0.062, 0.02); visual.rotation_degrees = Vector3(0, 90, 90); mobo_node.add_child(visual)

	if not skip_warehouse and gm: gm.consume_part_from_warehouse(part.part_name)
	if radio: radio.play_install_click()
	return true

func get_key_by_type(type: PartData.PartType) -> String:
	match type:
		PartData.PartType.CASE: return "case"
		PartData.PartType.MOTHERBOARD: return "motherboard"
		PartData.PartType.CPU: return "cpu"
		PartData.PartType.COOLER: return "cooler"
		PartData.PartType.RAM: return "ram"
		PartData.PartType.GPU: return "gpu"
		PartData.PartType.PSU: return "psu"
		PartData.PartType.SSD: return "ssd"
	return ""

func trigger_info(msg: String):
	trigger_error(msg)

func trigger_error(message: String):
	if error_label == null or error_panel == null:
		return
	error_label.text = message
	var viewport_width = get_viewport().get_visible_rect().size.x
	error_panel.position.x = viewport_width
	var tween = create_tween()
	tween.tween_property(error_panel, "position:x", viewport_width - error_panel.size.x - 20, 0.3).set_trans(Tween.TRANS_QUAD)
	tween.tween_interval(3.0)
	tween.tween_property(error_panel, "position:x", viewport_width, 0.3)
