extends Control

@onready var character_name_label = $MainLayout/CharacterInfo/InfoLayout/CharacterName
@onready var description_label = $MainLayout/CharacterInfo/InfoLayout/CharacterDescription

@onready var health_label = $MainLayout/CharacterInfo/InfoLayout/Stats/Health
@onready var attack_label = $MainLayout/CharacterInfo/InfoLayout/Stats/Attack

@onready var ability_1_label = $MainLayout/CharacterInfo/InfoLayout/Abilities/Ability1
@onready var ability_2_label = $MainLayout/CharacterInfo/InfoLayout/Abilities/Ability2

@export var cat_scene: PackedScene
@export var owl_scene: PackedScene
@export var raccoon_scene: PackedScene
@export var turtle_scene: PackedScene
@export var rat_scene: PackedScene

@onready var cat_button = $MainLayout/CharacterList/CatButton
@onready var owl_button = $MainLayout/CharacterList/OwlButton
@onready var raccoon_button = $MainLayout/CharacterList/RaccoonButton
@onready var turtle_button = $MainLayout/CharacterList/TurtleButton
@onready var rat_button = $MainLayout/CharacterList/RatButton

func show_character(character):
	character_name_label.text = character.character_name
	description_label.text = character.description

	health_label.text = "HP: " + str(character.health)
	attack_label.text = "ATK: " + str(character.attack)

	ability_1_label.text = "Ability 1: " + character.ability_1
	ability_2_label.text = "Ability 2: " + character.ability_2

func _ready():
	$MainLayout/CharacterInfo.hide()
	cat_button.pressed.connect(_on_cat_button_pressed)
	owl_button.pressed.connect(_on_owl_button_pressed)
	raccoon_button.pressed.connect(_on_raccoon_button_pressed)
	turtle_button.pressed.connect(_on_turtle_button_pressed)
	rat_button.pressed.connect(_on_rat_button_pressed)

func start_battle():
	BattleData.player_team.clear()

	for slot in $MainLayout/TeamSlot.get_children():
		var character_scene = slot.get_meta("character_scene", null)
		BattleData.player_team.append(character_scene)
	
	# Generate enemy team
	BattleData.enemy_team = [
		preload("res://Scenes/TroopScenes/dog.tscn"),
		preload("res://Scenes/TroopScenes/dog.tscn"),
		preload("res://Scenes/TroopScenes/dog.tscn"),
		preload("res://Scenes/TroopScenes/dog.tscn"),
		preload("res://Scenes/TroopScenes/dog.tscn")
	]
	
	print(BattleData.player_team)
	get_tree().change_scene_to_file("res://Scenes/AutoBattlerScenes/prebattle.tscn")

func _on_cat_button_pressed():
	if $MainLayout/CharacterInfo.visible:
		$MainLayout/CharacterInfo.hide()
	else:
		var cat = cat_scene.instantiate()
		show_character(cat)
		cat.free()
		$MainLayout/CharacterInfo.show()

func _on_owl_button_pressed():
	if $MainLayout/CharacterInfo.visible:
		$MainLayout/CharacterInfo.hide()
	else:
		var owl = owl_scene.instantiate()
		show_character(owl)
		owl.free()
		$MainLayout/CharacterInfo.show()

func _on_raccoon_button_pressed():
	if $MainLayout/CharacterInfo.visible:
		$MainLayout/CharacterInfo.hide()
	else:
		var raccoon = raccoon_scene.instantiate()
		show_character(raccoon)
		raccoon.free()
		$MainLayout/CharacterInfo.show()

func _on_turtle_button_pressed():
	if $MainLayout/CharacterInfo.visible:
		$MainLayout/CharacterInfo.hide()
	else:
		var turtle = turtle_scene.instantiate()
		show_character(turtle)
		turtle.free()
		$MainLayout/CharacterInfo.show()

func _on_rat_button_pressed():
	if $MainLayout/CharacterInfo.visible:
		$MainLayout/CharacterInfo.hide()
	else:
		var rat = rat_scene.instantiate()
		show_character(rat)
		rat.free()
		$MainLayout/CharacterInfo.show()
