extends Button

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("scene") and data.has("source_button")


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	# Return the old character
	var old_button = get_meta("source_button", null)

	if old_button != null and is_instance_valid(old_button):
		old_button.return_character()

	# Use the new character
	var new_button = data["source_button"]

	if not is_instance_valid(new_button):
		return

	new_button.use_character()

	# Load the character data
	var character = data["scene"].instantiate()

	# Update the existing stats labels
	$Stats/HealthLabel.text = "♥ " + str(character.health)
	$Stats/AttackLabel.text = "⚔ " + str(character.attack)

	# Update the existing image
	$CharacterImage.texture = character.sprite_frames.get_frame_texture(
		character.animation, 0
	)

	character.free()

	# Remember which character occupies this slot
	set_meta("character_id", data["id"])
	set_meta("source_button", new_button)
	set_meta("character_scene", data["scene"])
