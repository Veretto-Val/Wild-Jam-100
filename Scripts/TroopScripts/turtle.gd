extends AnimatedSprite2D

@export var character_name: String = "Turtle"
@export_multiline var description: String = "Viva le Turtle"

@export var health: int = 8
@export var attack: int = 1

@export var ability_1 = "1 health point for troop in front and behind"
@export var ability_2 = "Upgrades give +1 health point"

@export var numAvailable = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
