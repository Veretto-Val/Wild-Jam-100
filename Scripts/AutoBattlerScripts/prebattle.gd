
extends Control

@onready var upgrade_points_label = $MainLayout/UpgradePointsLabel
@onready var team_display = $MainLayout/TeamDisplay

@onready var character_info = $MainLayout/CharacterUpgradeInfo
@onready var character_name = $MainLayout/CharacterUpgradeInfo/InfoLayout/CharacterName
@onready var upgrade_level = $MainLayout/CharacterUpgradeInfo/InfoLayout/UpgradeLevel
@onready var ability_description = $MainLayout/CharacterUpgradeInfo/InfoLayout/AbilityDescription

@onready var activate_owl_button = $MainLayout/ActivateOwlButton
@onready var ability_selection = $MainLayout/AbilitySelection

@onready var upgrade_button = $MainLayout/CharacterUpgradeInfo/InfoLayout/ButtonRow/UpgradeButton
@onready var remove_upgrade_button = $MainLayout/CharacterUpgradeInfo/InfoLayout/ButtonRow/RemoveUpgradeButton

@onready var continue_button = $MainLayout/ContinueButton

var selected_character_index: int = -1

func _ready() -> void:
	BattleData.owl_target_index = -1

	character_info.hide()
	ability_selection.hide()

	display_team()
	update_upgrade_points()
	setup_owl_ability()

func display_team() -> void:
	for i in range(BattleData.player_team.size()):
		var character_scene = BattleData.player_team[i]

		if character_scene == null:
			continue

		var character = character_scene.instantiate()

		var character_display = VBoxContainer.new()
		character_display.custom_minimum_size = Vector2(130, 180)
		character_display.alignment = BoxContainer.ALIGNMENT_CENTER
		team_display.add_child(character_display)

		# Health and attack
		var stats_display = CharacterStats.new()
		stats_display.setup(character.health, character.attack)
		character_display.add_child(stats_display)

		# Character image
		var image = TextureRect.new()
		image.texture = character.sprite_frames.get_frame_texture(
			character.animation, 0
		)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(120, 120)
		character_display.add_child(image)

		# Select character when clicked
		character_display.mouse_filter = Control.MOUSE_FILTER_PASS

		var button = Button.new()
		button.text = "Select"
		button.pressed.connect(_on_character_selected.bind(i))
		character_display.add_child(button)

		character.free()

func _on_character_selected(index: int) -> void:
	selected_character_index = index

	var character = BattleData.player_team[index].instantiate()

	character_info.show()

	character_name.text = character.character_name
	upgrade_level.text = "Upgrade Level: " + str(BattleData.character_upgrades[index])
	ability_description.text = "Ability: " + character.ability_1 + ", Level Bonus: " + character.ability_2

	upgrade_button.disabled = (
		BattleData.character_upgrades[index] >= 3
		or get_points_spent() >= BattleData.upgrade_points
	)
	remove_upgrade_button.disabled = (
		BattleData.character_upgrades[index] <= 0
	)
	

	character.free()

func get_points_spent() -> int:
	var total = 0

	for level in BattleData.character_upgrades:
		total += level

	return total

func update_upgrade_points() -> void:
	upgrade_points_label.text = (
        "Upgrade Points: "
		+ str(BattleData.upgrade_points - get_points_spent())
		+ " / "
		+ str(BattleData.upgrade_points)
		+ " remaining"
	)

func _on_upgrade_button_pressed() -> void:
	if selected_character_index == -1:
		return

	if BattleData.character_upgrades[selected_character_index] >= 3:
		return

	if get_points_spent() >= BattleData.upgrade_points:
		return

	BattleData.character_upgrades[selected_character_index] += 1

	update_upgrade_points()
	_on_character_selected(selected_character_index)
	setup_owl_ability()


func _on_remove_upgrade_button_pressed() -> void:
	if selected_character_index == -1:
		return

	if BattleData.character_upgrades[selected_character_index] <= 0:
		return

	BattleData.character_upgrades[selected_character_index] -= 1

	update_upgrade_points()
	_on_character_selected(selected_character_index)
	setup_owl_ability()

func create_stats_background() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()

	style.bg_color = Color(0.05, 0.05, 0.05, 0.75)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4

	return style

func get_owl_index() -> int:
	for i in range(BattleData.player_team.size()):
		if BattleData.player_team[i] == null:
			continue

		var character = BattleData.player_team[i].instantiate()
		var is_owl = character.character_name == "Owl"
		character.free()

		if is_owl:
			return i

	return -1

func setup_owl_ability() -> void:
	activate_owl_button.visible = false
	ability_selection.hide()

	if get_points_spent() < BattleData.upgrade_points:
		return

	activate_owl_button.visible = get_owl_index() != -1

func _on_activate_owl_button_pressed() -> void:
	BattleData.owl_target_index = -1

	activate_owl_button.hide()
	ability_selection.show()

	display_owl_targets()

func display_owl_targets() -> void:
	# Clear previous cards
	for child in ability_selection.get_children():
		child.queue_free()

	var layout = VBoxContainer.new()
	ability_selection.add_child(layout)

	var title = Label.new()
	title.text = "Choose an enemy to weaken"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)

	var enemy_display = HBoxContainer.new()
	enemy_display.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_display.add_theme_constant_override("separation", 20)
	layout.add_child(enemy_display)

	var owl_index = get_owl_index()

	if owl_index == -1:
		return

	var owl = BattleData.player_team[owl_index].instantiate()
	var reduction = owl.get_attack_reduction(
		BattleData.character_upgrades[owl_index]
	)
	owl.free()

	for i in range(BattleData.enemy_team.size()):
		var enemy_scene = BattleData.enemy_team[i]

		if enemy_scene == null:
			continue

		var enemy = enemy_scene.instantiate()

		var card = VBoxContainer.new()
		card.custom_minimum_size = Vector2(130, 180)
		card.alignment = BoxContainer.ALIGNMENT_CENTER
		enemy_display.add_child(card)

		# Health and attack background
		var displayed_attack = enemy.attack

		if BattleData.owl_target_index == i:
			displayed_attack = maxi(0, displayed_attack - reduction)

		var stats_display = CharacterStats.new()
		stats_display.setup(enemy.health, displayed_attack)
		card.add_child(stats_display)

		# Character picture
		var image = TextureRect.new()
		image.texture = enemy.sprite_frames.get_frame_texture(
			enemy.animation, 0
		)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(100, 100)
		card.add_child(image)

		# Selection button
		var button = Button.new()

		if BattleData.owl_target_index == i:
			button.text = "Unselect Enemy"
			button.pressed.connect(_on_owl_target_unselected)
		else:
			button.text = "Select Enemy"
			button.pressed.connect(_on_owl_target_selected.bind(i))

		card.add_child(button)

		enemy.free()

func _on_owl_target_selected(index: int) -> void:
	BattleData.owl_target_index = index
	display_owl_targets()

func _on_owl_target_unselected() -> void:
	BattleData.owl_target_index = -1
	display_owl_targets()
	ability_selection.show()
	activate_owl_button.hide()

	# Display the enemy cards
	display_owl_targets()

func _on_continue_button_pressed() -> void:
	if get_owl_index() != -1:
		if BattleData.owl_target_index == -1:
			return

	get_tree().change_scene_to_file("res://Scenes/AutoBattlerScenes/battle.tscn")
