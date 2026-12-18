extends Node

var player_team: Array[PackedScene] = []
var enemy_team: Array[PackedScene] = []

var upgrade_points: int = 5

var character_upgrades: Array[int] = [0, 0, 0, 0, 0]

var owl_target_index: int = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
