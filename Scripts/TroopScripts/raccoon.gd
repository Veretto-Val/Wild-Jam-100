extends AnimatedSprite2D

@export var character_name: String = "Raccoon"
@export_multiline var description: String = "Viva le Raccoon"

@export var health: int = 3
@export var attack: int = 3

@export var ability_1 = "Raise the attack of the one in front of you"
@export var ability_2 = "Upgrades give +1 attack raise"

@export var numAvailable = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
