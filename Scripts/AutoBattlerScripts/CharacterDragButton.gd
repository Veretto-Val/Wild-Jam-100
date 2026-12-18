
extends Button

@export var character_scene: PackedScene

@onready var count_label = $CountLabel

@export var character_id: String

var remaining: int

func get_character():
	return character_scene.instantiate()

func use_character():
	remaining -= 1
	update_count()

	disabled = remaining <= 0
	modulate = Color(0.55, 0.55, 0.55) if disabled else Color.WHITE

func return_character():
	remaining += 1
	update_count()

	disabled = false
	modulate = Color.WHITE

func _ready():
	var character = get_character()
	remaining = character.numAvailable
	character.free()

	update_count()

	disabled = remaining <= 0
	modulate = Color(0.55, 0.55, 0.55) if disabled else Color.WHITE

func update_count() -> void:
	count_label.text = str(remaining)

func _get_drag_data(_at_position: Vector2) -> Variant:
	if remaining <= 0:
		return null

	var character = get_character()

	var drag_data = {
		"scene": character_scene,
		"name": character.character_name,
		"id": character_id,
		"source_button": self
	}

	character.free()

	var preview = TextureRect.new()
	preview.texture = $CharacterImage.texture
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.custom_minimum_size = Vector2(100, 100)

	set_drag_preview(preview)

	return drag_data
