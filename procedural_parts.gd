class_name ProceduralParts
extends Node3D

# Создание корпуса (прозрачная боковая стенка для обзора)
static func create_case(case_color: Color) -> Node3D:
	var root = Node3D.new()
	var mat_solid = StandardMaterial3D.new()
	mat_solid.albedo_color = case_color
	
	# Размеры корпуса: ширина 0.22, высота 0.45, длина 0.45
	var walls = [
		{"size": Vector3(0.22, 0.02, 0.45), "pos": Vector3(0, -0.215, 0)}, # Дно
		{"size": Vector3(0.22, 0.02, 0.45), "pos": Vector3(0, 0.215, 0)},  # Верх
		{"size": Vector3(0.22, 0.41, 0.02), "pos": Vector3(0, 0, -0.215)}, # Задняя стенка
		{"size": Vector3(0.22, 0.41, 0.02), "pos": Vector3(0, 0, 0.215)},  # Передняя панель
		{"size": Vector3(0.02, 0.41, 0.41), "pos": Vector3(-0.10, 0, 0)}   # Глухая стенка
	]
	
	for w in walls:
		var mesh_inst = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = w["size"]
		mesh_inst.mesh = box
		mesh_inst.position = w["pos"]
		mesh_inst.material_override = mat_solid
		root.add_child(mesh_inst)
		
	# Стеклянная крышка (полупрозрачная)
	var glass = MeshInstance3D.new()
	var glass_box = BoxMesh.new()
	glass_box.size = Vector3(0.005, 0.41, 0.41)
	glass.mesh = glass_box
	glass.position = Vector3(0.105, 0, 0)
	var mat_glass = StandardMaterial3D.new()
	mat_glass.albedo_color = Color(0.7, 0.9, 1.0, 0.25)
	mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.material_override = mat_glass
	root.add_child(glass)
	
	return root

# Создание материнской платы с сокетом и слотами ОЗУ
static func create_motherboard(pcb_color: Color) -> Node3D:
	var root = Node3D.new()
	
	# Текстолит
	var board = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.01, 0.24, 0.24)
	board.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = pcb_color
	board.material_override = mat
	root.add_child(board)
	
	# Сокет процессора (серый квадрат)
	var socket = MeshInstance3D.new()
	var s_box = BoxMesh.new()
	s_box.size = Vector3(0.015, 0.05, 0.05)
	socket.mesh = s_box
	socket.position = Vector3(0.01, 0.04, 0.0)
	root.add_child(socket)
	
	return root

# Создание плашки ОЗУ (RAM)
static func create_ram(stick_color: Color) -> Node3D:
	var mesh_inst = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.008, 0.13, 0.03)
	mesh_inst.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = stick_color
	mesh_inst.material_override = mat
	return mesh_inst
