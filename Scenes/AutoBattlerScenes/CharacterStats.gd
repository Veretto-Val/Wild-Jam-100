extends PanelContainer
class_name CharacterStats

var health_label: Label
var attack_label: Label

func setup(health: int, attack: int) -> void:
	# Background
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.05, 0.75)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4

	add_theme_stylebox_override("panel", style)

	# Stats layout
	var stats = HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 12)
	add_child(stats)

	# Health
	health_label = Label.new()
	health_label.text = "♥ " + str(health)
	health_label.add_theme_font_size_override("font_size", 18)
	stats.add_child(health_label)

	# Attack
	attack_label = Label.new()
	attack_label.text = "⚔ " + str(attack)
	attack_label.add_theme_font_size_override("font_size", 18)
	stats.add_child(attack_label)

func update_health(health: int) -> void:
	health_label.text = "♥ " + str(health)

func update_attack(attack: int) -> void:
	attack_label.text = "⚔ " + str(attack)
