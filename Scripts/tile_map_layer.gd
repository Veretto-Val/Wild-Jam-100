class_name TileMapController extends TileMapLayer

var hovered_tile: Vector2i
var selected_tile: Vector2i
var last_tile: Vector2i

var moving_ui: bool

var theme: Theme

class CustomTileData:
	enum Owner {
		CATS,
		DOGS,
		NOBODY,
	}
	
	enum Habitat {
		NONE,
		CAT,
		OWL,
		RACCOON,
		TURTLE,
		RAT,
		DOG,
	}
	
	var current_owner: Owner
	var cat_count: int
	var dog_count: int
	var owl_count: int
	var raccoon_count: int
	var turtle_count: int
	var rat_count: int
	var food_tile: bool
	var habitat_type: Habitat
	var vbox: VBoxContainer
	
	
	
	
	func _init():
		current_owner = Owner.NOBODY
		cat_count = 0
		dog_count = 0
		owl_count = 0
		raccoon_count = 0
		turtle_count = 0
		rat_count = 0
		food_tile = false
		habitat_type = Habitat.NONE



var cat_img_resource: Texture2D
var foodtile_img_resource: Texture2D
var cat_habitat_tile: Texture2D
var raccoon_habitat_tile: Texture2D
var turtle_habitat_tile: Texture2D
var rat_habitat_tile: Texture2D
var owl_habitat_tile: Texture2D
var dog_habitat_tile: Texture2D


## Cell coords as key, TileData class as value
var tile_data_dictionary: Dictionary[Vector2i, CustomTileData]




func _ready():
	selected_tile = Vector2i(-99, -99)
	
	
	cat_img_resource = load("res://Assets/Map_Cat_Temp.png")
	foodtile_img_resource = load("res://Assets/TileSprites/foodtile_sprite.png")
	cat_habitat_tile = load("res://Assets/TileSprites/cattower_sprite.png")
	raccoon_habitat_tile = load("res://Assets/TileSprites/trashcan_sprite.png")
	owl_habitat_tile = load("res://Assets/TileSprites/tree_sprite.png")
	turtle_habitat_tile = load("res://Assets/TileSprites/pond_sprite.png")
	rat_habitat_tile = load("res://Assets/TileSprites/cheesehome_sprite.png")
	dog_habitat_tile = load("res://Assets/TileSprites/doghouse_sprite.png")
	for i in get_used_cells():
		set_data(i, CustomTileData.new())

		var a: CustomTileData = get_data(i)
		
		match i:
			Vector2i(0, 0):
				a.cat_count = 1
				a.habitat_type = a.Habitat.CAT
			Vector2i(0, 1):
				a.cat_count = 1
			Vector2i(1,0):
				a.food_tile = true
			Vector2i(-1,2):
				a.food_tile = true
			Vector2i(3,2):
				a.food_tile = true
			Vector2i(0,2):
				a.habitat_type = a.Habitat.RACCOON
			Vector2i(2,-1):
				a.habitat_type = a.Habitat.OWL
			Vector2i(2,-2):
				a.habitat_type = a.Habitat.TURTLE
			Vector2i(3,1):
				a.habitat_type = a.Habitat.RAT
			Vector2i(5,-2):
				a.habitat_type = a.Habitat.DOG
		
		
		if a.cat_count > 0:
			a.current_owner = CustomTileData.Owner.CATS
		elif a.dog_count > 0:
			a.current_owner = CustomTileData.Owner.DOGS
		
		tile_UI_update(i, false)


func tile_UI_update(coords: Vector2i, elevate: bool):
	var current_tile: CustomTileData = get_data(coords)
	if current_tile.vbox != null:
		current_tile.vbox.queue_free()
	
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.size = Vector2(32, 48)
	vbox.scale = Vector2(0.25, 0.25)
	
	current_tile.vbox = vbox
	
	if current_tile.food_tile:
		# food tile
		display_tile_image(vbox, foodtile_img_resource, Vector2(32, 32))

		# Cat on habitat
		if current_tile.cat_count > 0:
			display_troop(vbox, cat_img_resource, get_data(coords).cat_count)
	
	elif current_tile.habitat_type != current_tile.Habitat.NONE:
		match current_tile.habitat_type:
			current_tile.Habitat.CAT:
				display_tile_image(vbox, cat_habitat_tile, Vector2(32, 32))
			current_tile.Habitat.RACCOON:
				display_tile_image(vbox, raccoon_habitat_tile, Vector2(32, 32))
			current_tile.Habitat.OWL:
				display_tile_image(vbox, owl_habitat_tile, Vector2(32, 32))
			current_tile.Habitat.TURTLE:
				display_tile_image(vbox, turtle_habitat_tile, Vector2(32, 32))
			current_tile.Habitat.RAT:
				display_tile_image(vbox, rat_habitat_tile, Vector2(32, 32))
			current_tile.Habitat.DOG:
				display_tile_image(vbox, dog_habitat_tile, Vector2(32, 32))
		if current_tile.cat_count > 0:
			display_troop(vbox, cat_img_resource, get_data(coords).cat_count)
	
	elif current_tile.cat_count > 0:
	#	tiles with just troops
		display_troop(vbox, cat_img_resource, get_data(coords).cat_count)
	
	var offset: Vector2
	if elevate:
		offset = Vector2(4, 9.7)
		vbox.z_index = 2
	else:
		offset = Vector2(4, 6.7)
		vbox.z_index = 0
			
	vbox.position = map_to_local(coords) - offset
	add_child(vbox)


func display_tile_image(vbox: VBoxContainer, img_resource: Texture2D, img_size: Vector2):
	var img: TextureRect = TextureRect.new()
	img.texture = img_resource
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.custom_minimum_size = img_size
	img.size = img_size
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(img)


func display_troop(vbox: VBoxContainer, img_resource: Texture2D, troop_count: int):
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 1)

	var label: Label = Label.new()
	label.text = str(troop_count)
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color.WHITE)

	var img: TextureRect = TextureRect.new()
	img.texture = img_resource
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.custom_minimum_size = Vector2(12, 12)
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	hbox.add_child(label)
	hbox.add_child(img)

	vbox.add_child(hbox)


func set_data(key: Vector2i, data: CustomTileData):
	tile_data_dictionary.set(key, data)


func get_data(key: Vector2i):
	return tile_data_dictionary.get(key)


func select_tile(tile: Vector2i) -> bool:
	var data: CustomTileData = get_data(tile)
	if (data.current_owner == CustomTileData.Owner.CATS and 
			(data.cat_count > 0 or data.owl_count > 0 or data.raccoon_count > 0
			or data.turtle_count > 0 or data.rat_count > 0)):
		selected_tile = tile
		set_cell(tile, 0, Vector2i(1, 0))
		return true
		
	return false


func deselect_tile():
	if selected_tile != null and selected_tile != Vector2i(-99, -99):
		set_cell(selected_tile, 0, Vector2i(0, 0))
		selected_tile = Vector2i(-99, -99)


func move_troops(old_tile, new_tile, cats, owls, raccoons, turtles, rats):
	if fight(cats, owls, raccoons, turtles, rats, new_tile):
		var data: CustomTileData = get_data(old_tile)
		data.cat_count -= cats
		data.owl_count -= owls
		data.raccoon_count -= raccoons
		data.turtle_count -= turtles
		data.rat_count -= rats
		tile_UI_update(old_tile, false)
		
		data = get_data(new_tile)
		data.cat_count += cats
		data.owl_count += owls
		data.raccoon_count += raccoons
		data.turtle_count += turtles
		data.rat_count += rats
		data.current_owner = CustomTileData.Owner.CATS
		tile_UI_update(new_tile, false)



func fight(cats, owls, raccoons, turtles, rats, target_tile):
	return true


## Tells the sysmem to update the current selected and 
## previously selected tile if the moving_ui isn't up on the screen
func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return (coords == hovered_tile or coords == last_tile) and not moving_ui

## Lifts the tile up a little. Also resets the last tile that was lifted
func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	if coords == hovered_tile:
		if selected_tile != null and selected_tile != Vector2i(-99, -99):
			if not get_surrounding_cells(selected_tile).has(coords):
				return
		tile_data.z_index = 1
		tile_data.texture_origin += Vector2i(0, 3)
		tile_UI_update(coords, true)
	else:
		tile_UI_update(coords, false)


func _process(delta: float) -> void:
	var pos = get_local_mouse_position()
	last_tile = hovered_tile
	hovered_tile = local_to_map(pos)
	notify_runtime_tile_data_update()
