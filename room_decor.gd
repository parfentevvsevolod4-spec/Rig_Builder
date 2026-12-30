extends Node3D

@export var sign_text: String = "RigBuilder"

var second_floor_pc_holder: Node3D

func _ready():
	build_textured_walls_and_ceiling()
	build_second_floor_and_stairs()
	build_ceiling_lamps()
	build_neon_sign()
	build_realistic_desks_and_monitor()
	build_eight_storage_shelves()
	build_rich_workshop_decor()
	build_new_year_decor()
	
	second_floor_pc_holder = Node3D.new()
	add_child(second_floor_pc_holder)

func create_procedural_material(base_color: Color, roughness: float = 0.85, tile_scale: Vector3 = Vector3(1, 1, 1), metallic: float = 0.0) -> StandardMaterial3D:
	var mat = StandardMaterial3D.new()
	mat.albedo_color = base_color
	mat.roughness = roughness
	mat.metallic = metallic
	var noise = FastNoiseLite.new()
	noise.frequency = 0.08
	var noise_tex = NoiseTexture2D.new()
	noise_tex.width = 128
	noise_tex.height = 128
	noise_tex.noise = noise
	mat.albedo_texture = noise_tex
	mat.uv1_scale = tile_scale
	return mat

func add_box(size: Vector3, pos: Vector3, mat: Material, with_collision: bool = false, rot_deg: Vector3 = Vector3.ZERO) -> Node3D:
	if with_collision:
		var csg = CSGBox3D.new()
		csg.size = size
		csg.position = pos
		csg.rotation_degrees = rot_deg
		csg.material = mat
		csg.use_collision = true
		add_child(csg)
		return csg
	else:
		var mesh_inst = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = size
		mesh_inst.mesh = box
		mesh_inst.position = pos
		mesh_inst.rotation_degrees = rot_deg
		mesh_inst.material_override = mat
		add_child(mesh_inst)
		return mesh_inst

func add_sign_text(txt: String, pos: Vector3, rot_deg: Vector3, font_px: int = 36, col: Color = Color.WHITE):
	var lbl = Label3D.new()
	lbl.text = txt
	lbl.font_size = font_px
	lbl.modulate = col
	lbl.outline_modulate = Color.BLACK
	lbl.outline_size = 6
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	add_child(lbl)

func build_textured_walls_and_ceiling():
	var wall_mat = create_procedural_material(Color("#d4cdc1"), 0.9, Vector3(4, 2, 4))
	var accent_wall = create_procedural_material(Color("#1e293b"), 0.85, Vector3(4, 2, 4))
	var floor_mat = create_procedural_material(Color("#3f444c"), 0.7, Vector3(10, 10, 10))
	var wood_trim = create_procedural_material(Color("#271d16"), 0.6)

	add_box(Vector3(0.2, 6.0, 10.0), Vector3(5.0, 3.0, 0.0), wall_mat, true)
	add_box(Vector3(0.2, 3.0, 10.0), Vector3(-5.0, 4.5, 0.0), wall_mat, true)
	add_box(Vector3(10.0, 3.0, 0.2), Vector3(0.0, 4.5, -5.0), wall_mat, true)
	add_box(Vector3(10.0, 3.0, 0.2), Vector3(0.0, 4.5, 5.0), wall_mat, true)
	add_box(Vector3(10.0, 0.01, 10.0), Vector3(0.0, 0.005, 0.0), floor_mat, false)
	add_box(Vector3(9.8, 1.4, 0.03), Vector3(0.0, 1.4, 4.88), accent_wall)

	for y_pos in [0.06, 3.16]:
		add_box(Vector3(10.0, 0.12, 0.05), Vector3(0, y_pos, -4.9), wood_trim)
		add_box(Vector3(10.0, 0.12, 0.05), Vector3(0, y_pos, 4.9), wood_trim)
		add_box(Vector3(0.05, 0.12, 10.0), Vector3(-4.9, y_pos, 0), wood_trim)
		add_box(Vector3(0.05, 0.12, 10.0), Vector3(4.9, y_pos, 0), wood_trim)

func build_second_floor_and_stairs():
	var deck_mat = create_procedural_material(Color("#475569"), 0.75, Vector3(8, 8, 8))
	var ceiling_mat = create_procedural_material(Color("#e5e7eb"), 0.95, Vector3(5, 5, 5))
	var step_mat = create_procedural_material(Color("#78350f"), 0.6)
	var rail_mat = create_procedural_material(Color("#0f172a"), 0.4, Vector3.ONE, 0.7)

	add_box(Vector3(8.5, 0.2, 10.0), Vector3(-0.75, 3.0, 0.0), deck_mat, true)
	add_box(Vector3(1.5, 0.2, 1.5), Vector3(4.25, 3.0, 4.25), deck_mat, true)
	add_box(Vector3(1.5, 0.2, 3.5), Vector3(4.25, 3.0, -3.25), deck_mat, true)
	add_box(Vector3(10.2, 0.2, 10.2), Vector3(0.0, 6.05, 0.0), ceiling_mat, true)

	for i in range(15):
		var sy = 0.1 + i * 0.2
		var sz = 3.2 - i * 0.3
		add_box(Vector3(1.2, 0.18, 0.32), Vector3(4.25, sy, sz), step_mat, false)

	var ramp = add_box(Vector3(1.2, 0.1, 5.4), Vector3(4.25, 1.5, 1.0), step_mat, true, Vector3(33.7, 0, 0))
	ramp.visible = false

	add_box(Vector3(0.06, 0.9, 5.0), Vector3(3.5, 3.55, 1.0), rail_mat, true)
	add_box(Vector3(1.4, 0.9, 0.06), Vector3(4.2, 3.55, 3.5), rail_mat, true)
	add_sign_text("СКЛАД ГОТОВЫХ ПК (2 ЭТАЖ)", Vector3(0.0, 4.8, -4.85), Vector3.ZERO, 54, Color("#38bdf8"))
	add_box(Vector3(6.5, 0.8, 1.2), Vector3(-0.5, 3.5, -2.5), rail_mat, true)

func build_ceiling_lamps():
	var frame_mat = create_procedural_material(Color("#1f2937"), 0.4, Vector3.ONE, 0.6)
	var bulb_mat = StandardMaterial3D.new()
	bulb_mat.albedo_color = Color("#ffffff")
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color("#eef6ff")
	bulb_mat.emission_energy_multiplier = 2.5

	for pos in [
		Vector3(-2.0, 2.88, 2.5), Vector3(2.2, 2.88, 2.5),
		Vector3(-2.0, 2.88, -2.5), Vector3(2.2, 2.88, -2.5),
		Vector3(0.5, 5.92, -1.5), Vector3(0.5, 5.92, 2.0)
	]:
		add_box(Vector3(1.4, 0.05, 0.32), pos, frame_mat)
		add_box(Vector3(1.3, 0.02, 0.24), pos + Vector3(0, -0.025, 0), bulb_mat)
		var light = OmniLight3D.new()
		light.position = pos + Vector3(0, -0.25, 0)
		light.light_energy = 1.15
		light.omni_range = 7.5
		light.shadow_enabled = false
		add_child(light)

func build_neon_sign():
	var backing_mat = create_procedural_material(Color("#0f172a"), 0.5)
	var neon_mat = StandardMaterial3D.new()
	neon_mat.albedo_color = Color("#00aaff")
	neon_mat.emission_enabled = true
	neon_mat.emission = Color("#0088ff")
	neon_mat.emission_energy_multiplier = 3.0

	add_box(Vector3(2.6, 0.45, 0.04), Vector3(0.0, 2.45, 0.12), backing_mat)
	add_box(Vector3(2.55, 0.02, 0.05), Vector3(0.0, 2.65, 0.13), neon_mat)
	add_box(Vector3(2.55, 0.02, 0.05), Vector3(0.0, 2.25, 0.13), neon_mat)
	add_sign_text(sign_text, Vector3(0.0, 2.45, 0.15), Vector3.ZERO, 68, Color("#38bdf8"))

func build_realistic_desks_and_monitor():
	var wood_top = create_procedural_material(Color("#8c583a"), 0.5, Vector3(2, 1, 2))
	var black_metal = create_procedural_material(Color("#18181b"), 0.4, Vector3.ONE, 0.7)
	var drawer_mat = create_procedural_material(Color("#27272a"), 0.6)

	add_box(Vector3(1.9, 0.05, 0.85), Vector3(-2.1, 0.775, 3.1), wood_top, true)
	for dx in [-0.86, 0.86]:
		for dz in [-0.36, 0.36]:
			add_box(Vector3(0.05, 0.75, 0.05), Vector3(-2.1 + dx, 0.375, 3.1 + dz), black_metal, true)
	add_box(Vector3(0.45, 0.68, 0.72), Vector3(-1.35, 0.38, 3.1), drawer_mat, true)

	add_box(Vector3(0.24, 0.02, 0.18), Vector3(-2.35, 0.81, 3.25), black_metal)
	add_box(Vector3(0.06, 0.22, 0.04), Vector3(-2.35, 0.92, 3.30), black_metal)
	var monitor_body = add_box(Vector3(0.70, 0.40, 0.04), Vector3(-2.35, 1.12, 3.25), black_metal, true)
	monitor_body.add_to_group("pc_monitor")
	var screen_mat = StandardMaterial3D.new()
	screen_mat.albedo_color = Color("#0284c7"); screen_mat.emission_enabled = true; screen_mat.emission = Color("#0ea5e9"); screen_mat.emission_energy_multiplier = 1.6
	add_box(Vector3(0.66, 0.36, 0.01), Vector3(-2.35, 1.12, 3.225), screen_mat)
	add_sign_text("RigOS v5.0\n[Заказы и Магазин]", Vector3(-2.35, 1.12, 3.215), Vector3(0, 180, 0), 20, Color.WHITE)

	add_box(Vector3(0.20, 0.02, 0.16), Vector3(-1.55, 0.81, 3.22), black_metal)
	add_box(Vector3(0.05, 0.20, 0.04), Vector3(-1.55, 0.91, 3.27), black_metal)
	var web_mon = add_box(Vector3(0.64, 0.38, 0.04), Vector3(-1.55, 1.10, 3.22), black_metal, true, Vector3(0, 18, 0))
	web_mon.add_to_group("website_monitor")
	var web_scr = StandardMaterial3D.new()
	web_scr.albedo_color = Color("#16a34a"); web_scr.emission_enabled = true; web_scr.emission = Color("#22c55e"); web_scr.emission_energy_multiplier = 1.5
	add_box(Vector3(0.60, 0.34, 0.01), Vector3(-1.55, 1.10, 3.195), web_scr, false, Vector3(0, 18, 0))
	add_sign_text("RigStore.ru\n[Сайт и Отзывы]", Vector3(-1.55, 1.10, 3.185), Vector3(0, 198, 0), 20, Color.WHITE)

	add_box(Vector3(1.8, 0.06, 0.95), Vector3(2.5, 0.82, 3.1), wood_top, true)
	for dx in [-0.82, 0.82]:
		for dz in [-0.4, 0.4]:
			add_box(Vector3(0.06, 0.79, 0.06), Vector3(2.5 + dx, 0.395, 3.1 + dz), black_metal, true)
	add_box(Vector3(1.6, 0.03, 0.75), Vector3(2.5, 0.2, 3.1), drawer_mat, true)

func build_eight_storage_shelves():
	var metal = create_procedural_material(Color("#334155"), 0.4, Vector3.ONE, 0.6)
	var shelf_wood = create_procedural_material(Color("#cbd5e1"), 0.75, Vector3(3, 1, 1))
	var tag_bg = create_procedural_material(Color("#0f172a"), 0.5)
	
	for info in [
		{"pos": Vector3(-3.0, 0, -0.8), "label": "КОРПУСА"},
		{"pos": Vector3(3.0, 0, -0.8),  "label": "ВИДЕОКАРТЫ"},
		{"pos": Vector3(-3.0, 0, -2.15), "label": "МАТЕРИНСКИЕ ПЛАТЫ"},
		{"pos": Vector3(3.0, 0, -2.15),  "label": "КУЛЕРЫ И ВЕНТИЛЯТОРЫ"},
		{"pos": Vector3(-3.0, 0, -3.5), "label": "БЛОКИ ПИТАНИЯ"},
		{"pos": Vector3(3.0, 0, -3.5),  "label": "ПРОЦЕССОРЫ"},
		{"pos": Vector3(-3.0, 0, -4.65), "label": "SSD НАКОПИТЕЛИ"},
		{"pos": Vector3(3.0, 0, -4.65),  "label": "ОПЕРАТИВНАЯ ПАМЯТЬ"},
		{"pos": Vector3(0.0, 0, -3.5),   "label": "КЛАВИАТУРЫ И КРАСКИ"}
	]:
		var sc: Vector3 = info["pos"]
		for dx in [-1.0, 1.0]:
			for dz in [-0.22, 0.22]:
				add_box(Vector3(0.045, 1.35, 0.045), sc + Vector3(dx, 0.675, dz), metal, true)
		for y_lvl in [0.25, 0.70, 1.15]:
			add_box(Vector3(2.05, 0.03, 0.46), sc + Vector3(0, y_lvl, 0), shelf_wood, true)
		add_box(Vector3(1.4, 0.16, 0.03), sc + Vector3(0, 1.43, 0), tag_bg)
		add_sign_text(info["label"], sc + Vector3(0, 1.43, 0.025), Vector3.ZERO, 22, Color("#38bdf8"))

func build_rich_workshop_decor():
	var dark_mat = create_procedural_material(Color("#111827"), 0.6)
	var blue_mat = create_procedural_material(Color("#1d4ed8"), 0.8)
	var green_pallet = create_procedural_material(Color("#15803d"), 0.8)
	var white_ceramic = create_procedural_material(Color("#f8fafc"), 0.2)
	var coffee_mat = create_procedural_material(Color("#3e2723"), 0.1)
	var red_tool = create_procedural_material(Color("#dc2626"), 0.4)
	var metal_mat = create_procedural_material(Color("#94a3b8"), 0.3, Vector3.ONE, 0.8)
	var led_blue = StandardMaterial3D.new()
	led_blue.albedo_color = Color("#00aaff"); led_blue.emission_enabled = true; led_blue.emission = Color("#00aaff"); led_blue.emission_energy_multiplier = 2.0

	add_box(Vector3(0.95, 0.004, 0.40), Vector3(-2.35, 0.802, 2.95), dark_mat)
	add_box(Vector3(0.44, 0.015, 0.15), Vector3(-2.45, 0.812, 2.95), dark_mat)
	add_box(Vector3(0.42, 0.004, 0.13), Vector3(-2.45, 0.82, 2.95), led_blue)
	add_box(Vector3(0.06, 0.022, 0.11), Vector3(-2.05, 0.814, 2.95), dark_mat)
	add_box(Vector3(0.08, 0.10, 0.08), Vector3(-2.85, 0.85, 3.0), white_ceramic)
	add_box(Vector3(0.065, 0.01, 0.065), Vector3(-2.85, 0.895, 3.0), coffee_mat)

	add_box(Vector3(1.1, 0.006, 0.6), Vector3(2.5, 0.853, 3.1), blue_mat)
	add_box(Vector3(0.03, 0.03, 0.14), Vector3(3.15, 0.865, 2.9), red_tool)
	add_box(Vector3(0.01, 0.01, 0.12), Vector3(3.15, 0.865, 3.03), metal_mat)
	add_box(Vector3(0.025, 0.025, 0.11), Vector3(3.25, 0.862, 2.95), white_ceramic)
	
	add_box(Vector3(1.5, 0.7, 0.03), Vector3(2.5, 1.55, 4.86), dark_mat)
	for i in range(5):
		add_box(Vector3(0.02, 0.22, 0.02), Vector3(2.0 + i * 0.25, 1.6, 4.83), red_tool)
		add_box(Vector3(0.01, 0.15, 0.01), Vector3(2.0 + i * 0.25, 1.42, 4.83), metal_mat)

	add_box(Vector3(1.1, 0.06, 0.8), Vector3(0.0, 0.03, 3.85), green_pallet, true)
	add_sign_text("ЗОНА ДОСТАВКИ", Vector3(0.0, 0.07, 3.85), Vector3(-90, 0, 0), 22, Color.WHITE)

func build_new_year_decor():
	var tree_green = create_procedural_material(Color("#15803d"), 0.8)
	var trunk_brown = create_procedural_material(Color("#451a03"), 0.9)
	var snow_white = create_procedural_material(Color("#f8fafc"), 0.4)
	var carrot_orange = create_procedural_material(Color("#f97316"), 0.5)
	
	add_box(Vector3(0.18, 0.4, 0.18), Vector3(-4.2, 0.2, 4.2), trunk_brown, true)
	for t in [
		{"y": 0.65, "r": 0.65, "h": 0.7}, {"y": 1.15, "r": 0.50, "h": 0.65},
		{"y": 1.60, "r": 0.35, "h": 0.6}, {"y": 2.00, "r": 0.20, "h": 0.5}
	]:
		var cone = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = 0.02; cm.bottom_radius = t["r"]; cm.height = t["h"]
		cone.mesh = cm; cone.position = Vector3(-4.2, t["y"], 4.2); cone.material_override = tree_green
		add_child(cone)

	var star_mat = PartModels.create_mat(Color("#facc15"), 0.2, 0.2, Color("#facc15"), 3.0)
	add_box(Vector3(0.16, 0.16, 0.06), Vector3(-4.2, 2.32, 4.2), star_mat, false, Vector3(0, 0, 45))
	
	var ornament_cols = [Color("#ef4444"), Color("#38bdf8"), Color("#facc15"), Color("#ec4899")]
	for i in range(16):
		var angle = i * 0.8; var h_y = 0.5 + (i % 8) * 0.2; var rad = 0.55 - (h_y - 0.5) * 0.25
		var c = ornament_cols[i % ornament_cols.size()]
		var o_mat = PartModels.create_mat(c, 0.1, 0.2, c, 2.5)
		add_box(Vector3(0.06, 0.06, 0.06), Vector3(-4.2 + cos(angle) * rad, h_y, 4.2 + sin(angle) * rad), o_mat)

	add_box(Vector3(0.32, 0.24, 0.32), Vector3(-3.65, 0.12, 4.35), create_procedural_material(Color("#dc2626"), 0.4), true)
	add_box(Vector3(0.26, 0.28, 0.26), Vector3(-4.35, 0.14, 3.65), create_procedural_material(Color("#2563eb"), 0.4), true)
	add_box(Vector3(0.22, 0.18, 0.22), Vector3(-3.80, 0.09, 3.75), create_procedural_material(Color("#eab308"), 0.4), true)

	add_box(Vector3(0.36, 0.34, 0.36), Vector3(0.8, 0.17, 0.35), snow_white, true)
	add_box(Vector3(0.28, 0.26, 0.28), Vector3(0.8, 0.45, 0.35), snow_white)
	add_box(Vector3(0.20, 0.20, 0.20), Vector3(0.8, 0.67, 0.35), snow_white)
	add_box(Vector3(0.03, 0.03, 0.12), Vector3(0.8, 0.67, 0.48), carrot_orange)
	add_box(Vector3(0.18, 0.14, 0.18), Vector3(0.8, 0.83, 0.35), create_procedural_material(Color("#1e293b"), 0.7))

	for gx in range(-4, 5):
		var c = ornament_cols[abs(gx) % ornament_cols.size()]
		var g_mat = PartModels.create_mat(c, 0.0, 0.2, c, 2.5)
		add_box(Vector3(0.08, 0.08, 0.04), Vector3(gx * 0.95, 2.85, 0.12), g_mat)

func refresh_2nd_floor_pcs(pcs_list: Array):
	if second_floor_pc_holder == null: return
	for c in second_floor_pc_holder.get_children(): c.queue_free()
	var dummy_data = PartData.new()
	dummy_data.type = PartData.PartType.CASE; dummy_data.brand = sign_text
	for i in range(pcs_list.size()):
		var col = Color("#1f2937")
		var cname = pcs_list[i].get("case_color", "Черный")
		if cname == "Белый": col = Color("#f1f5f9")
		elif cname == "Красный": col = Color("#dc2626")
		elif cname == "Синий": col = Color("#2563eb")
		elif cname == "Розовый": col = Color("#f472b6")
		elif cname == "Золотой": col = Color("#eab308")
		elif cname == "Желтый": col = Color("#facc15")
		elif cname == "Бежевый": col = Color("#d6cfc2")
		var pc_mesh = PartModels.build_visual_model(dummy_data, col)
		pc_mesh.position = Vector3(-3.2 + i * 0.65, 3.9, -2.5)
		second_floor_pc_holder.add_child(pc_mesh)
