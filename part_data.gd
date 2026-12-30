class_name PartData
extends Resource

enum PartType {
	CASE,
	MOTHERBOARD,
	CPU,
	COOLER,
	RAM,
	GPU,
	PSU,
	SSD
}

@export var part_name: String = ""
@export var brand: String = ""
@export var type: PartType = PartType.CPU
@export var price: int = 100
@export var color_name: String = "Черный"
@export var performance_score: int = 100
@export var watts: int = 0
@export var socket: String = ""
@export var ram_type: String = ""
@export var is_aio: bool = false
@export var case_style: String = "STANDARD"
