extends AnimatedSprite2D

@export var character_name: String = "Owl"
@export_multiline var description: String = "Viva le Owl"

@export var health: int = 2
@export var attack: int = 4

@export var ability_1 = "Choose target at the beginning and lower their attack"
@export var ability_2 = "Upgrades give +1 attack lowered"

@export var numAvailable = 1

func get_attack_reduction(upgrade_level: int) -> int:
	return upgrade_level + 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
