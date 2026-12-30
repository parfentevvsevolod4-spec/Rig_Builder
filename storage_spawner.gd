extends Node3D

const SHELF_ZONES = {
	PartData.PartType.CASE: {"x": -3.0, "z": -0.8},
	PartData.PartType.GPU: {"x": 3.0, "z": -0.8},
	PartData.PartType.MOTHERBOARD: {"x": -3.0, "z": -2.15},
	PartData.PartType.COOLER: {"x": 3.0, "z": -2.15},
	PartData.PartType.PSU: {"x": -3.0, "z": -3.5},
	PartData.PartType.CPU: {"x": 3.0, "z": -3.5},
	PartData.PartType.SSD: {"x": -3.0, "z": -4.65},
	PartData.PartType.RAM: {"x": 3.0, "z": -4.65}
}

var type_counts = {}

func _ready():
	add_to_group("storage_spawner")

func get_case_shelf_level_by_color(col_name: String) -> float:
	match col_name:
		"Черный", "Бежевый":
			return 0.27 # Нижняя полка: строгие и классические
		"Белый", "Красный", "Синий", "Зеленый":
			return 0.72 # Средняя полка: светлые и базовые цветные
		"Золотой", "Розовый", "Желтый":
			return 1.17 # Верхняя полка: кастомные и VIP-цвета
	return 0.72

func spawn_purchased_part(item_dict: Dictionary):
	var d = PartData.new()
	d.part_name = item_dict["name"]
	d.brand = item_dict["brand"]
	d.type = item_dict["type"]
	d.price = item_dict["price"]
	d.color_name = item_dict["col_n"]
	d.performance_score = item_dict["score"]
	d.watts = item_dict.get("watts", 0)
	d.socket = item_dict.get("sock", "")
	d.ram_type = item_dict.get("ram", "")
	d.is_aio = item_dict.get("aio", false)
	d.case_style = item_dict.get("style", "STANDARD")
	
	var is_custom_or_kb = d.socket.begins_with("KB") or d.socket == "PAINT" or d.socket == "COOLANT"
	var zone_key = "KB_PAINT" if is_custom_or_kb else str(d.type)
	
	# Для корпусов ведём отдельный счётчик по каждому цвету, чтобы они не перекрывали друг друга
	if d.type == PartData.PartType.CASE and not is_custom_or_kb:
		zone_key = "CASE_" + d.color_name

	var count = type_counts.get(zone_key, 0)
	type_counts[zone_key] = count + 1
	
	var zone = {"x": 0.0, "z": -3.5} if is_custom_or_kb else SHELF_ZONES.get(d.type, {"x": 0.0, "z": 3.85})
	var shelf_level = 0.27 if (count % 6) < 3 else 0.72
	
	if d.type == PartData.PartType.CASE and not is_custom_or_kb:
		shelf_level = get_case_shelf_level_by_color(d.color_name)

	var offset_x = -0.65 + (count % 4) * 0.43
	
	var p = PickupPart.new()
	p.position = Vector3(zone["x"] + offset_x, shelf_level, zone["z"])
	add_child(p)
	p.setup(d, Color(item_dict["col_hex"]))
