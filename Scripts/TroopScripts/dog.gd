extends AnimatedSprite2D

@export var character_name: String = "Dog"
@export_multiline var description: String = "Viva le Doggo"

@export var health: int = 2
@export var attack: int = 2

@export var ability_1 = "Bark"
@export var ability_2 = "Supervise"

@export var numAvailable = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
