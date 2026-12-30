class_name PickupPart
extends StaticBody3D

var data: PartData
var visual_color: Color = Color.WHITE

func setup(part_data: PartData, color: Color):
	data = part_data
	visual_color = color
	add_to_group("pickup_items")
	
	var model = PartModels.build_visual_model(data, visual_color)
	add_child(model)
	
	var col = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = Vector3(0.32, 0.35, 0.32)
	col.position = Vector3(0, 0.15, 0)
	col.shape = box
	add_child(col)
