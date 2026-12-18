class_name Amount extends Label

enum AnimalType {
	CAT,
	OWL,
	RACCOON,
	TURTLE,
	RAT
}

var max_troops: int
var curr_count: int

@export var type: AnimalType

func reset():
	curr_count = 1
	text = str(curr_count)

## Should only be passed the CustomTileData class as specified in tile_map_layer.gd
func give_data(data):
	match type:
		AnimalType.CAT:
			max_troops = data.cat_count
		AnimalType.OWL:
			max_troops = data.owl_count
		AnimalType.RACCOON:
			max_troops = data.rat_count
		AnimalType.TURTLE:
			max_troops = data.turtle_count
		AnimalType.RAT:
			max_troops = data.rat_count
	if max_troops == 0:
		$"..".visible = false
		curr_count = 0
	else:
		$"..".visible = true


func _on_lower_pressed() -> void:
	if curr_count - 1 >= 0:
		curr_count -= 1
		text = str(curr_count)


func _on_higher_pressed() -> void:
	print("Curr count: " + str(curr_count))
	if curr_count + 1 <= max_troops:
		curr_count += 1
		text = str(curr_count)
