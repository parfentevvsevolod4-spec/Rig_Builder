class_name PartModels
extends Node

static func create_mat(col: Color, metallic: float = 0.2, roughness: float = 0.5, emission_col: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var mat = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.metallic = metallic
	mat.roughness = roughness
	if emission_col != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission_col
		mat.emission_energy_multiplier = energy
	return mat

static func add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO):
	var m = MeshInstance3D.new()
	var b = BoxMesh.new()
	b.size = size
	m.mesh = b
	m.position = pos
	m.rotation_degrees = rot_deg
	m.material_override = mat
	parent.add_child(m)

static func add_cyl(parent: Node3D, radius: float, height: float, pos: Vector3, rot_deg: Vector3, mat: Material):
	var m = MeshInstance3D.new()
	var c = CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 16
	m.mesh = c
	m.position = pos
	m.rotation_degrees = rot_deg
	m.material_override = mat
	parent.add_child(m)

static func add_3d_text(parent: Node3D, txt: String, pos: Vector3, rot_deg: Vector3, font_px: int = 18, col: Color = Color.WHITE):
	var lbl = Label3D.new()
	lbl.text = txt
	lbl.font_size = font_px
	lbl.pixel_size = 0.0012
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color(0, 0, 0, 0.85)
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	parent.add_child(lbl)

static func build_fan(parent: Node3D, radius: float, pos: Vector3, rot_deg: Vector3, rgb_color: Color = Color.BLACK):
	var fan_root = Node3D.new()
	fan_root.position = pos
	fan_root.rotation_degrees = rot_deg
	parent.add_child(fan_root)

	var dark_plastic = create_mat(Color("#0f172a"), 0.1, 0.6)
	var blade_mat = create_mat(Color("#334155"), 0.25, 0.35)
	add_cyl(fan_root, radius * 0.30, 0.014, Vector3.ZERO, Vector3.ZERO, dark_plastic)
	for i in range(9):
		var blade = Node3D.new()
		blade.rotation_degrees = Vector3(0, i * 40.0, 0)
		fan_root.add_child(blade)
		add_box(blade, Vector3(radius * 0.58, 0.0025, radius * 0.20), Vector3(radius * 0.55, 0, 0), blade_mat, Vector3(28, 0, 0))

	if rgb_color != Color.BLACK:
		var rgb_mat = create_mat(rgb_color, 0.0, 0.2, rgb_color, 0.0)
		var ring = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = radius
		cyl.bottom_radius = radius
		cyl.height = 0.004
		ring.mesh = cyl
		ring.position = Vector3(0, 0.006, 0)
		ring.material_override = rgb_mat
		ring.add_to_group("rgb_glow")
		fan_root.add_child(ring)

static func build_visual_model(data: PartData, main_color: Color) -> Node3D:
	var root = Node3D.new()
	var body_mat = create_mat(main_color, 0.45, 0.3)
	var pcb_green = create_mat(Color("#14532d"), 0.1, 0.6)
	var pcb_black = create_mat(Color("#09090b"), 0.15, 0.45)
	var metal_mat = create_mat(Color("#e2e8f0"), 0.9, 0.18)
	var copper_mat = create_mat(Color("#d97706"), 0.9, 0.22)
	var gold_mat = create_mat(Color("#facc15"), 0.95, 0.15)
	var dark_mat = create_mat(Color("#1e293b"), 0.2, 0.6)
	var tube_mat = create_mat(Color("#111827"), 0.05, 0.85)

	if data.socket == "KB_BASE":
		var kb_w = 0.31
		if data.case_style == "KB_60": kb_w = 0.28
		elif data.case_style == "KB_75": kb_w = 0.34
		elif data.case_style == "KB_80": kb_w = 0.37
		elif data.case_style == "KB_100": kb_w = 0.44
		add_box(root, Vector3(kb_w, 0.018, 0.115), Vector3(0, 0.009, 0), body_mat)
		add_box(root, Vector3(kb_w - 0.015, 0.004, 0.098), Vector3(0, 0.019, 0), gold_mat)
		add_3d_text(root, data.brand + " " + data.case_style, Vector3(0, 0.022, 0), Vector3(-90, 0, 0), 12, Color("#0f172a"))
		return root

	if data.socket == "KB_SWITCH":
		add_box(root, Vector3(0.14, 0.014, 0.08), Vector3(0, 0.007, 0), dark_mat)
		for sx in range(-3, 4):
			for sz in [-0.02, 0.02]:
				add_box(root, Vector3(0.014, 0.012, 0.014), Vector3(sx * 0.018, 0.018, sz), body_mat)
		add_3d_text(root, data.part_name, Vector3(0, 0.026, 0), Vector3(-90, 0, 0), 9, Color.WHITE)
		return root

	if data.socket == "KB_CAPS":
		add_box(root, Vector3(0.29, 0.010, 0.092), Vector3(0, 0.005, 0), body_mat)
		for kx in range(-6, 7):
			for kz in range(-2, 3):
				var cap_col = create_mat(Color("#f8fafc")) if (kx + kz) % 2 == 0 else body_mat
				add_box(root, Vector3(0.018, 0.008, 0.016), Vector3(kx * 0.021, 0.012, kz * 0.018), cap_col)
		add_3d_text(root, data.part_name, Vector3(0, 0.018, 0), Vector3(-90, 0, 0), 10, Color("#0f172a"))
		return root

	if data.socket == "PAINT" or data.socket == "COOLANT":
		add_cyl(root, 0.032, 0.16, Vector3(0, 0.08, 0), Vector3.ZERO, body_mat)
		add_cyl(root, 0.028, 0.03, Vector3(0, 0.175, 0), Vector3.ZERO, create_mat(Color("#f8fafc")))
		var tag = "LIQUID\n" if data.socket == "COOLANT" else "SPRAY\n"
		add_3d_text(root, tag + data.color_name, Vector3(0, 0.08, 0.034), Vector3.ZERO, 11, Color("#0f172a"))
		return root

	match data.type:
		PartData.PartType.CPU:
			add_box(root, Vector3(0.050, 0.003, 0.050), Vector3(0, 0.0015, 0), pcb_green)
			add_box(root, Vector3(0.048, 0.001, 0.048), Vector3(0, 0.0005, 0), gold_mat)
			add_box(root, Vector3(0.040, 0.005, 0.040), Vector3(0, 0.0055, 0), metal_mat)
			add_box(root, Vector3(0.032, 0.006, 0.032), Vector3(0, 0.006, 0), metal_mat)
			add_box(root, Vector3(0.006, 0.002, 0.006), Vector3(-0.020, 0.0035, -0.020), gold_mat)
			add_3d_text(root, data.brand + "\n" + data.part_name + "\n[" + data.socket + "]", Vector3(0, 0.0095, 0), Vector3(-90, 90, 0), 9, Color("#0f172a"))

		PartData.PartType.MOTHERBOARD:
			add_box(root, Vector3(0.24, 0.006, 0.24), Vector3(0, 0.003, 0), pcb_black)
			for bx in [-0.105, 0.0, 0.105]:
				for bz in [-0.105, 0.105]:
					add_cyl(root, 0.004, 0.008, Vector3(bx, 0.005, bz), Vector3.ZERO, metal_mat)
			add_box(root, Vector3(0.025, 0.032, 0.14), Vector3(-0.108, 0.019, -0.035), metal_mat)
			add_box(root, Vector3(0.056, 0.006, 0.056), Vector3(-0.02, 0.006, -0.03), metal_mat)
			add_box(root, Vector3(0.042, 0.007, 0.042), Vector3(-0.02, 0.0065, -0.03), dark_mat)
			add_box(root, Vector3(0.032, 0.026, 0.11), Vector3(-0.082, 0.016, -0.03), body_mat)
			add_3d_text(root, data.brand, Vector3(-0.082, 0.030, -0.03), Vector3(-90, 90, 0), 14, Color.WHITE)
			add_box(root, Vector3(0.10, 0.026, 0.028), Vector3(-0.02, 0.016, -0.098), body_mat)
			for s in range(4):
				var sx = 0.045 + s * 0.013
				add_box(root, Vector3(0.007, 0.012, 0.135), Vector3(sx, 0.009, -0.02), body_mat if s % 2 == 0 else dark_mat)
			add_box(root, Vector3(0.08, 0.008, 0.022), Vector3(-0.01, 0.007, 0.015), gold_mat)
			add_box(root, Vector3(0.15, 0.013, 0.014), Vector3(-0.01, 0.009, 0.055), metal_mat)
			add_box(root, Vector3(0.065, 0.014, 0.065), Vector3(0.065, 0.01, 0.075), body_mat)
			add_3d_text(root, data.part_name, Vector3(0.065, 0.018, 0.075), Vector3(-90, 90, 0), 10, Color("#38bdf8"))

		PartData.PartType.COOLER:
			if data.socket == "FAN":
				add_box(root, Vector3(0.095, 0.095, 0.018), Vector3.ZERO, dark_mat)
				build_fan(root, 0.042, Vector3(0, 0, 0.002), Vector3(90, 0, 0), main_color)
				add_3d_text(root, data.brand, Vector3(0, 0.052, 0), Vector3.ZERO, 9, Color.WHITE)
			elif not data.is_aio:
				add_box(root, Vector3(0.045, 0.008, 0.045), Vector3(0, 0.004, 0), copper_mat)
				for tx in [-0.012, 0.012]:
					for tz in [-0.012, 0.012]:
						add_cyl(root, 0.003, 0.115, Vector3(tx, 0.058, tz), Vector3.ZERO, copper_mat)
				var sections = [-0.022, 0.022] if data.price > 70 else [0.0]
				for sec_z in sections:
					for plate in range(12):
						add_box(root, Vector3(0.082, 0.002, 0.032), Vector3(0, 0.035 + plate * 0.006, sec_z), metal_mat)
					add_box(root, Vector3(0.086, 0.006, 0.036), Vector3(0, 0.112, sec_z), body_mat)
				add_3d_text(root, data.brand, Vector3(0, 0.116, 0), Vector3(-90, 90, 0), 12, Color("#38bdf8"))
				build_fan(root, 0.042, Vector3(0, 0.07, 0.042 if data.price > 70 else 0.025), Vector3(90, 0, 0), main_color)
			else:
				add_cyl(root, 0.032, 0.042, Vector3(0, 0.021, 0), Vector3.ZERO, body_mat)
				var pump_glow = create_mat(main_color, 0.0, 0.2, main_color, 0.0)
				var pump_m = MeshInstance3D.new()
				var p_cyl = CylinderMesh.new()
				p_cyl.top_radius = 0.028; p_cyl.bottom_radius = 0.028; p_cyl.height = 0.004
				pump_m.mesh = p_cyl; pump_m.position = Vector3(0, 0.043, 0); pump_m.material_override = pump_glow; pump_m.add_to_group("rgb_glow")
				root.add_child(pump_m)
				add_3d_text(root, data.brand + "\nAIO", Vector3(0, 0.046, 0), Vector3(-90, 90, 0), 10, Color.WHITE)
				add_cyl(root, 0.005, 0.14, Vector3(-0.05, 0.07, 0.02), Vector3(12, 0, 35), tube_mat)
				add_cyl(root, 0.005, 0.14, Vector3(-0.05, 0.07, 0.04), Vector3(12, 0, 35), tube_mat)
				var rad_pos = Vector3(-0.115, 0.085, 0.03)
				add_box(root, Vector3(0.022, 0.11, 0.24), rad_pos, dark_mat)
				build_fan(root, 0.046, rad_pos + Vector3(0.015, 0, -0.055), Vector3(0, 0, -90), main_color)
				build_fan(root, 0.046, rad_pos + Vector3(0.015, 0, 0.055), Vector3(0, 0, -90), main_color)

		PartData.PartType.RAM:
			add_box(root, Vector3(0.005, 0.032, 0.134), Vector3(0, 0.018, 0), pcb_black)
			add_box(root, Vector3(0.009, 0.034, 0.136), Vector3(0, 0.020, 0), body_mat)
			add_box(root, Vector3(0.004, 0.006, 0.130), Vector3(0, 0.003, 0), gold_mat)
			var rgb_strip = create_mat(main_color, 0.0, 0.2, main_color, 0.0)
			var strip_m = MeshInstance3D.new()
			var s_box = BoxMesh.new()
			s_box.size = Vector3(0.007, 0.006, 0.134)
			strip_m.mesh = s_box; strip_m.position = Vector3(0, 0.039, 0); strip_m.material_override = rgb_strip; strip_m.add_to_group("rgb_glow")
			root.add_child(strip_m)
			add_3d_text(root, data.part_name, Vector3(0.0055, 0.022, 0), Vector3(0, 90, 0), 9, Color.WHITE)

		PartData.PartType.SSD:
			add_box(root, Vector3(0.075, 0.004, 0.022), Vector3(0, 0.002, 0), pcb_black)
			add_box(root, Vector3(0.065, 0.006, 0.020), Vector3(-0.002, 0.006, 0), body_mat)
			add_box(root, Vector3(0.008, 0.004, 0.018), Vector3(0.036, 0.002, 0), gold_mat)
			add_3d_text(root, data.brand + " " + data.part_name, Vector3(-0.002, 0.010, 0), Vector3(-90, 0, 0), 8, Color.WHITE)

		PartData.PartType.GPU:
			var is_triple = data.price > 700
			var gpu_len = 0.20 if is_triple else 0.17
			add_box(root, Vector3(0.09, 0.008, 0.004), Vector3(-0.03, -0.002, 0), gold_mat)
			add_box(root, Vector3(0.005, 0.050, 0.095), Vector3(-gpu_len * 0.5 - 0.003, 0.02, 0), metal_mat)
			add_box(root, Vector3(gpu_len, 0.004, 0.092), Vector3(0, 0.036, 0), pcb_black)
			add_box(root, Vector3(gpu_len + 0.002, 0.004, 0.094), Vector3(0, 0.040, 0), metal_mat)
			add_3d_text(root, data.brand + " // " + data.part_name, Vector3(0, 0.043, 0), Vector3(-90, 0, 0), 11, Color("#0f172a"))
			var side_rgb = create_mat(main_color, 0.0, 0.2, main_color, 0.0)
			var g_rgb = MeshInstance3D.new()
			var gb = BoxMesh.new()
			gb.size = Vector3(gpu_len * 0.7, 0.007, 0.004)
			g_rgb.mesh = gb; g_rgb.position = Vector3(0, 0.026, 0.048); g_rgb.material_override = side_rgb; g_rgb.add_to_group("rgb_glow")
			root.add_child(g_rgb)
			add_3d_text(root, data.part_name, Vector3(0, 0.015, 0.049), Vector3(0, 0, 0), 10, Color.WHITE)
			add_box(root, Vector3(gpu_len - 0.015, 0.020, 0.086), Vector3(0, 0.023, 0), metal_mat)
			for z_tube in [-0.024, 0.0, 0.024]:
				add_cyl(root, 0.0035, gpu_len - 0.01, Vector3(0, 0.020, z_tube), Vector3(0, 0, 90), copper_mat)
			add_box(root, Vector3(gpu_len + 0.004, 0.011, 0.095), Vector3(0, 0.013, 0), body_mat)
			if is_triple:
				for fx in [-0.064, 0.0, 0.064]:
					build_fan(root, 0.029, Vector3(fx, 0.007, 0), Vector3(180, 0, 0), main_color)
			else:
				for fx in [-0.042, 0.042]:
					build_fan(root, 0.034, Vector3(fx, 0.007, 0), Vector3(180, 0, 0), main_color)

		PartData.PartType.PSU:
			add_box(root, Vector3(0.15, 0.086, 0.14), Vector3(0, 0.043, 0), body_mat)
			build_fan(root, 0.058, Vector3(0, 0.087, 0), Vector3.ZERO)
			add_box(root, Vector3(0.12, 0.055, 0.003), Vector3(0, 0.043, 0.071), dark_mat)
			add_3d_text(root, data.brand + "\n" + data.part_name, Vector3(0, 0.043, 0.074), Vector3.ZERO, 12, Color("#facc15"))

		PartData.PartType.CASE:
			if data.case_style == "OPEN_FRAME":
				add_box(root, Vector3(0.04, 0.42, 0.44), Vector3(-0.08, 0.22, 0), body_mat)
				add_box(root, Vector3(0.22, 0.02, 0.44), Vector3(0.01, 0.01, 0), dark_mat)
				for py in [0.06, 0.38]:
					for pz in [-0.18, 0.18]:
						add_cyl(root, 0.008, 0.18, Vector3(0.01, py, pz), Vector3(0, 0, 90), metal_mat)
				add_3d_text(root, "OPEN BENCH // " + data.brand, Vector3(-0.058, 0.39, 0.05), Vector3(0, 90, 0), 14, Color("#facc15"))
			elif data.case_style == "RETRO":
				add_box(root, Vector3(0.20, 0.41, 0.42), Vector3(0, 0.21, 0), body_mat)
				add_box(root, Vector3(0.18, 0.04, 0.01), Vector3(0, 0.36, 0.212), dark_mat)
				add_box(root, Vector3(0.12, 0.015, 0.01), Vector3(0, 0.31, 0.212), dark_mat)
				add_box(root, Vector3(0.025, 0.025, 0.015), Vector3(0, 0.22, 0.212), create_mat(Color("#16a34a")))
				add_3d_text(root, "TURBO 66MHz", Vector3(0, 0.18, 0.215), Vector3.ZERO, 12, Color("#1e293b"))
			else:
				var white_trim = create_mat(Color("#f8fafc"), 0.2, 0.4)
				var shell_mat = white_trim if data.case_style == "ANIME" else (dark_mat if data.case_style == "CYBER" else body_mat)
				var accent_mat = body_mat
				
				for nx in [-0.08, 0.08]:
					for nz in [-0.17, 0.17]:
						add_box(root, Vector3(0.03, 0.018, 0.04), Vector3(nx, 0.009, nz), dark_mat)
				add_box(root, Vector3(0.21, 0.015, 0.43), Vector3(0, 0.025, 0), shell_mat)
				add_box(root, Vector3(0.21, 0.015, 0.43), Vector3(0, 0.425, 0), shell_mat)
				add_box(root, Vector3(0.21, 0.39, 0.015), Vector3(0, 0.225, -0.208), shell_mat)
				add_box(root, Vector3(0.015, 0.39, 0.42), Vector3(-0.098, 0.225, 0), shell_mat)
				add_box(root, Vector3(0.19, 0.09, 0.41), Vector3(0, 0.075, 0), accent_mat)
				
				var glass_mat = StandardMaterial3D.new()
				glass_mat.albedo_color = Color(0.65, 0.88, 1.0, 0.16)
				glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				add_box(root, Vector3(0.005, 0.38, 0.40), Vector3(0.102, 0.225, 0), glass_mat)
				
				if data.case_style == "AQUARIUM":
					add_box(root, Vector3(0.20, 0.38, 0.005), Vector3(0, 0.225, 0.21), glass_mat)
					for fy in [0.16, 0.26, 0.36]:
						build_fan(root, 0.042, Vector3(-0.085, fy, 0.14), Vector3(0, 0, -90), Color("#38bdf8"))
				else:
					var fan_col = Color("#00aaff")
					if data.case_style == "ANIME": fan_col = Color("#f472b6")
					elif data.case_style == "CYBER": fan_col = Color("#facc15")
					elif data.case_style == "NUCLEAR": fan_col = Color("#22c55e")
					elif data.case_style == "GOLD": fan_col = Color("#ffffff")
					for fy in [0.15, 0.25, 0.35]:
						build_fan(root, 0.045, Vector3(0, fy, 0.195), Vector3(90, 0, 0), fan_col)
				
				if data.case_style == "ANIME":
					add_box(root, Vector3(0.214, 0.025, 0.434), Vector3(0, 0.428, 0), accent_mat)
					add_box(root, Vector3(0.05, 0.01, 0.05), Vector3(0.04, 0.44, 0.10), white_trim)
					add_box(root, Vector3(0.036, 0.045, 0.036), Vector3(0.04, 0.465, 0.10), accent_mat)
					add_box(root, Vector3(0.032, 0.032, 0.032), Vector3(0.04, 0.50, 0.10), create_mat(Color("#fde68a")))
					add_box(root, Vector3(0.008, 0.016, 0.008), Vector3(0.04, 0.522, 0.088), accent_mat, Vector3(20, 0, 0))
					add_box(root, Vector3(0.008, 0.016, 0.008), Vector3(0.04, 0.522, 0.112), accent_mat, Vector3(-20, 0, 0))
					add_3d_text(root, "★ SAKURA WAIFU ★\n東京サイバー 2077", Vector3(0.097, 0.075, 0.0), Vector3(0, 90, 0), 15, Color("#ffffff"))
					add_3d_text(root, "(≧◡≦) ♡", Vector3(0.106, 0.26, 0.02), Vector3(0, 90, 0), 18, Color("#f472b6"))
				elif data.case_style == "CYBER":
					add_box(root, Vector3(0.214, 0.03, 0.434), Vector3(0, 0.425, 0), create_mat(Color("#facc15")))
					add_cyl(root, 0.008, 0.36, Vector3(0.105, 0.24, -0.16), Vector3(0, 0, 0), create_mat(Color("#38bdf8"), 0.0, 0.2, Color("#38bdf8"), 2.5))
					add_3d_text(root, "NIGHT CITY // EDGERUNNER", Vector3(0.097, 0.075, 0.0), Vector3(0, 90, 0), 14, Color("#0f172a"))
				elif data.case_style == "NUCLEAR":
					add_cyl(root, 0.024, 0.14, Vector3(0.04, 0.49, 0.08), Vector3(0, 0, 0), create_mat(Color("#22c55e"), 0.1, 0.3, Color("#22c55e"), 2.0))
					add_3d_text(root, "☢ BIOHAZARD ZONE ☢", Vector3(0.097, 0.075, 0.0), Vector3(0, 90, 0), 15, Color("#facc15"))
				elif data.case_style == "GOLD":
					add_box(root, Vector3(0.212, 0.432, 0.432), Vector3(0, 0.225, 0), gold_mat)
					add_3d_text(root, "👑 24K ROYAL EDITION 👑", Vector3(0.108, 0.075, 0.0), Vector3(0, 90, 0), 15, Color("#0f172a"))
				else:
					add_3d_text(root, data.brand, Vector3(0.096, 0.075, 0.05), Vector3(0, 90, 0), 16, Color("#38bdf8"))

	return root
