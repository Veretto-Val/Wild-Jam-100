extends AnimatedSprite2D

@export var character_name: String = "Rat"
@export_multiline var description: String = "Viva le Rat"

@export var health: int = 4
@export var attack: int = 3

@export var ability_1 = "Attack from the back forward"
@export var ability_2 = "Upgrades give +1 attack"

@export var numAvailable = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
