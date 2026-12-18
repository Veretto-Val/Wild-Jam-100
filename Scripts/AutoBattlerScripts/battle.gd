
extends Control

@onready var player_team = $MainLayout/TeamDisplay/PlayerTeam
@onready var enemy_team = $MainLayout/TeamDisplay/EnemyTeam
@onready var battle_info = $MainLayout/BattleInfoPanel/BattleInfo

var player_battle_team: Array = []
var enemy_battle_team: Array = []

func _ready() -> void:
	setup_battle_teams()

	display_team(
		player_battle_team,
		$MainLayout/TeamDisplay/PlayerTeam
	)

	display_team(
		enemy_battle_team,
		$MainLayout/TeamDisplay/EnemyTeam
	)

	await start_battle_sequence()

func display_team(team: Array, container: HBoxContainer) -> void:
	for child in container.get_children():
		child.queue_free()

	for character in team:
		if character == null:
			var empty_slot = Control.new()
			empty_slot.custom_minimum_size = Vector2(120, 150)
			container.add_child(empty_slot)
			continue

		var character_scene = character.character_scene
		var original = character_scene.instantiate()

		var character_display = VBoxContainer.new()
		character_display.custom_minimum_size = Vector2(100, 150)
		character_display.alignment = BoxContainer.ALIGNMENT_CENTER
		container.add_child(character_display)

		character.display_node = character_display

		# Stats
		var stats_display = CharacterStats.new()
		stats_display.setup(character.current_health, character.attack)
		character_display.add_child(stats_display)

		character.health_label = stats_display.health_label
		character.attack_label = stats_display.attack_label

		# Image
		var image = TextureRect.new()
		image.texture = original.sprite_frames.get_frame_texture(
			original.animation, 0
		)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(100, 100)
		character_display.add_child(image)

		original.free()

func setup_battle_teams() -> void:
	player_battle_team.clear()
	enemy_battle_team.clear()

	for scene in BattleData.player_team:
		if scene == null:
			player_battle_team.append(null)
			continue

		var character = BattleCharacter.new()
		character.setup(scene)
		player_battle_team.append(character)

	for scene in BattleData.enemy_team:
		if scene == null:
			enemy_battle_team.append(null)
			continue

		var character = BattleCharacter.new()
		character.setup(scene)
		enemy_battle_team.append(character)

	apply_owl_ability()
	apply_turtle_abilities()
	apply_raccoon_ability()

func start_battle_sequence() -> void:

	for i in range(3, 0, -1):
		battle_info.text = "Battle starting in " + str(i) + "..."
		await get_tree().create_timer(1.0).timeout

	battle_info.text = "BATTLE START!"
	await get_tree().create_timer(1.0).timeout

	await run_battle()

func get_front_character(team: Array, is_player: bool) -> int:
	if is_player:
		# Player attacks from the end toward the beginning
		for i in range(team.size() - 1, -1, -1):
			if team[i] != null and team[i].current_health > 0:
				return i
	else:
		# Enemy attacks from the beginning toward the end
		for i in range(team.size()):
			if team[i] != null and team[i].current_health > 0:
				return i
	return -1

func get_back_character(team: Array, is_player: bool) -> int:
	if is_player:
		# Player back is index 0
		for i in range(team.size()):
			if team[i] != null and team[i].current_health > 0:
				return i
	else:
		# Enemy back is the last index
		for i in range(team.size() - 1, -1, -1):
			if team[i] != null and team[i].current_health > 0:
				return i

	return -1

func run_battle() -> void:

	while true:
		var player_index = get_front_character(player_battle_team, true)
		var enemy_index = get_front_character(enemy_battle_team, false)

		if player_index == -1 or enemy_index == -1:
			break

		var player = player_battle_team[player_index]
		var enemy = enemy_battle_team[enemy_index]

		# Rat attacks the backmost enemy instead of the frontmost
		if player.character_name == "Rat":
			enemy_index = get_back_character(enemy_battle_team, false)
			enemy = enemy_battle_team[enemy_index]

		if enemy.character_name == "Rat":
			player_index = get_back_character(player_battle_team, true)
			player = player_battle_team[player_index]

		# Save damage before applying it
		var player_damage = player.attack
		var enemy_damage = enemy.attack

		# Both characters attack
		battle_info.text = (
			player.character_name
			+ " attacks "
			+ enemy.character_name
			+ " for "
			+ str(player_damage)
			+ " damage!"
		)

		await get_tree().create_timer(2).timeout

		battle_info.text = (
			enemy.character_name
			+ " attacks "
			+ player.character_name
			+ " for "
			+ str(enemy_damage)
			+ " damage!"
		)

		await get_tree().create_timer(2).timeout

		# Apply both attacks simultaneously
		player.current_health = maxi(
			0,
			player.current_health - enemy_damage
		)

		enemy.current_health = maxi(
			0,
			enemy.current_health - player_damage
		)

		# Update displayed health
		player.health_label.text = "♥ " + str(player.current_health)
		enemy.health_label.text = "♥ " + str(enemy.current_health)

		await get_tree().create_timer(1).timeout

		# Remove defeated characters
		if player.current_health <= 0:
			battle_info.text = player.character_name + " is defeated!"
			player.display_node.queue_free()
			player_battle_team[player_index] = null
			await get_tree().create_timer(1.0).timeout

		if enemy.current_health <= 0:
			battle_info.text = enemy.character_name + " is defeated!"
			enemy.display_node.queue_free()
			enemy_battle_team[enemy_index] = null
			await get_tree().create_timer(1.0).timeout

	# Determine winner
	var player_remaining = get_front_character(player_battle_team, true)
	var enemy_remaining = get_front_character(enemy_battle_team, false)

	if player_remaining == -1 and enemy_remaining == -1:
		battle_info.text = "DRAW!"
	elif enemy_remaining == -1:
		battle_info.text = "VICTORY! Your team wins!"
	else:
		battle_info.text = "DEFEAT! The enemy team wins!"

func apply_owl_ability() -> void:
	if BattleData.owl_target_index < 0:
		return

	var owl_index = -1

	for i in range(BattleData.player_team.size()):
		if BattleData.player_team[i] == null:
			continue

		var owl = BattleData.player_team[i].instantiate()
		var is_owl = owl.character_name == "Owl"
		owl.free()

		if is_owl:
			owl_index = i
			break

	if owl_index == -1:
		return

	var reduction = BattleData.character_upgrades[owl_index] + 1
	var target_index = BattleData.owl_target_index

	if target_index >= enemy_battle_team.size():
		return

	var enemy = enemy_battle_team[target_index]

	if enemy != null:
		enemy.attack = maxi(0, enemy.attack - reduction)

func apply_turtle_abilities() -> void:
	apply_turtle_bonus(player_battle_team, true)
	apply_turtle_bonus(enemy_battle_team, false)

func apply_turtle_bonus(team: Array, is_player: bool) -> void:
	for i in range(team.size()):
		if team[i] == null:
			continue

		if team[i].character_name != "Turtle":
			continue

		# Player front is toward the end of the array
		# Enemy front is toward the beginning
		var front_index = i + 1 if is_player else i - 1
		var back_index = i - 1 if is_player else i + 1

		for neighbor_index in [front_index, back_index]:
			if neighbor_index < 0 or neighbor_index >= team.size():
				continue

			var neighbor = team[neighbor_index]

			if neighbor == null:
				continue

			neighbor.max_health += 1
			neighbor.current_health += 1

func apply_raccoon_ability() -> void:
	apply_raccoon_bonus(player_battle_team, true)
	apply_raccoon_bonus(enemy_battle_team, false)

func apply_raccoon_bonus(team: Array, is_player: bool) -> void:
	for i in range(team.size()):
		if team[i] == null:
			continue

		if team[i].character_name != "Raccoon":
			continue

		# Find the slot immediately in front of thr raccoon
		var front_index = i + 1 if is_player else i - 1

		if front_index < 0 or front_index >= team.size():
			continue

		var neighbor = team[front_index]

		if neighbor == null:
			continue

		neighbor.attack += 1
