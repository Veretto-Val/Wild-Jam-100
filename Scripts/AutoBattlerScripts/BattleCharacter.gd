extends RefCounted
class_name BattleCharacter

var character_name: String
var max_health: int
var current_health: int
var attack: int
var character_scene: PackedScene

var health_label: Label
var attack_label: Label
var display_node: Control

func setup(scene: PackedScene) -> void:
	character_scene = scene

	var character = scene.instantiate()

	character_name = character.character_name
	max_health = character.health
	current_health = character.health
	attack = character.attack

	character.free()
