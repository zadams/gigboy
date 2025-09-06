extends Node
class_name PlaceholderArt

# Utility class for generating simple placeholder sprites using code
# This provides consistent, readable placeholders until real art assets are created

static func create_player_sprite(bike_type: String = "bike") -> ImageTexture:
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	
	match bike_type:
		"bike":
			_draw_bike_sprite(image)
		"scooter":
			_draw_scooter_sprite(image)
		"ebike":
			_draw_ebike_sprite(image)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_car_sprite(car_type: String = "sedan") -> ImageTexture:
	var image = Image.create(20, 12, false, Image.FORMAT_RGBA8)
	
	match car_type:
		"sedan":
			_draw_sedan_sprite(image)
		"truck":
			_draw_truck_sprite(image)
		"van":
			_draw_van_sprite(image)
		"bus":
			_draw_bus_sprite(image)
		"taxi":
			_draw_taxi_sprite(image)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_npc_sprite(npc_type: String = "pedestrian") -> ImageTexture:
	var image = Image.create(12, 16, false, Image.FORMAT_RGBA8)
	
	match npc_type:
		"pedestrian":
			_draw_pedestrian_sprite(image)
		"skateboarder":
			_draw_skateboarder_sprite(image)
		"westie":
			_draw_westie_sprite(image)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_item_sprite(item_type: String = "order") -> ImageTexture:
	var image = Image.create(12, 12, false, Image.FORMAT_RGBA8)
	
	match item_type:
		"order":
			_draw_order_sprite(image)
		"vendor":
			_draw_vendor_sprite(image)
		"puddle":
			_draw_puddle_sprite(image)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_tile_sprite(tile_type: String = "road") -> ImageTexture:
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	
	match tile_type:
		"road":
			_draw_road_tile(image)
		"sidewalk":
			_draw_sidewalk_tile(image)
		"grass":
			_draw_grass_tile(image)
		"building":
			_draw_building_tile(image)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

# Sprite drawing functions
static func _draw_bike_sprite(image: Image):
	var green = Color.GREEN
	var dark_green = Color(0, 0.5, 0, 1)
	
	# Bike frame (simple triangle-ish shape)
	for x in range(6, 10):
		for y in range(6, 10):
			image.set_pixel(x, y, dark_green)
	
	# Wheels
	image.set_pixel(3, 12, Color.BLACK)
	image.set_pixel(12, 12, Color.BLACK)
	
	# Rider silhouette
	for x in range(7, 9):
		for y in range(4, 7):
			image.set_pixel(x, y, green)

static func _draw_scooter_sprite(image: Image):
	var blue = Color.BLUE
	var light_blue = Color.CYAN
	
	# Scooter deck
	for x in range(4, 12):
		image.set_pixel(x, 10, blue)
	
	# Handle and rider
	for x in range(7, 9):
		for y in range(4, 8):
			image.set_pixel(x, y, light_blue)
	
	# Wheels
	image.set_pixel(4, 12, Color.BLACK)
	image.set_pixel(10, 12, Color.BLACK)

static func _draw_ebike_sprite(image: Image):
	var purple = Color.MAGENTA
	var dark_purple = Color(0.5, 0, 0.5, 1)
	
	# E-bike frame (slightly larger)
	for x in range(5, 11):
		for y in range(6, 11):
			image.set_pixel(x, y, dark_purple)
	
	# Battery pack
	for x in range(7, 9):
		for y in range(8, 10):
			image.set_pixel(x, y, purple)
	
	# Wheels
	image.set_pixel(3, 13, Color.BLACK)
	image.set_pixel(12, 13, Color.BLACK)
	
	# Rider
	for x in range(6, 10):
		for y in range(3, 6):
			image.set_pixel(x, y, purple)

static func _draw_sedan_sprite(image: Image):
	var red = Color.RED
	var dark_red = Color(0.5, 0, 0, 1)
	
	# Car body
	for x in range(2, 18):
		for y in range(3, 9):
			image.set_pixel(x, y, red)
	
	# Roof
	for x in range(4, 16):
		for y in range(1, 5):
			image.set_pixel(x, y, dark_red)
	
	# Wheels
	image.set_pixel(3, 10, Color.BLACK)
	image.set_pixel(16, 10, Color.BLACK)

static func _draw_truck_sprite(image: Image):
	var orange = Color.ORANGE
	var brown = Color(0.4, 0.2, 0, 1)
	
	# Truck cab
	for x in range(1, 7):
		for y in range(2, 8):
			image.set_pixel(x, y, orange)
	
	# Truck bed
	for x in range(7, 19):
		for y in range(3, 9):
			image.set_pixel(x, y, brown)
	
	# Wheels
	image.set_pixel(2, 10, Color.BLACK)
	image.set_pixel(8, 10, Color.BLACK)
	image.set_pixel(16, 10, Color.BLACK)

static func _draw_van_sprite(image: Image):
	var gray = Color.GRAY
	var light_gray = Color.LIGHT_GRAY
	
	# Van body (tall and boxy)
	for x in range(2, 18):
		for y in range(1, 9):
			image.set_pixel(x, y, gray)
	
	# Windows
	for x in range(4, 8):
		for y in range(2, 4):
			image.set_pixel(x, y, light_gray)
	
	# Wheels
	image.set_pixel(4, 10, Color.BLACK)
	image.set_pixel(15, 10, Color.BLACK)

static func _draw_bus_sprite(image: Image):
	var yellow = Color.YELLOW
	var dark_yellow = Color(0.8, 0.6, 0, 1)
	
	# Bus body (very long)
	for x in range(0, 20):
		for y in range(2, 8):
			image.set_pixel(x, y, yellow)
	
	# Windows
	for x in range(2, 18, 3):
		for y in range(3, 5):
			image.set_pixel(x, y, dark_yellow)
	
	# Wheels
	image.set_pixel(2, 9, Color.BLACK)
	image.set_pixel(9, 9, Color.BLACK)
	image.set_pixel(16, 9, Color.BLACK)

static func _draw_taxi_sprite(image: Image):
	var yellow = Color.YELLOW
	var black = Color.BLACK
	
	# Taxi body (like sedan but yellow)
	for x in range(2, 18):
		for y in range(3, 9):
			image.set_pixel(x, y, yellow)
	
	# Roof
	for x in range(4, 16):
		for y in range(1, 5):
			image.set_pixel(x, y, yellow)
	
	# Taxi sign
	for x in range(8, 12):
		image.set_pixel(x, 0, black)
	
	# Wheels
	image.set_pixel(3, 10, Color.BLACK)
	image.set_pixel(16, 10, Color.BLACK)

static func _draw_pedestrian_sprite(image: Image):
	var skin = Color(0.9, 0.7, 0.5, 1)
	var shirt = Color.BLUE
	
	# Head
	for x in range(5, 8):
		for y in range(1, 4):
			image.set_pixel(x, y, skin)
	
	# Body
	for x in range(4, 9):
		for y in range(4, 12):
			image.set_pixel(x, y, shirt)
	
	# Legs
	for x in range(5, 7):
		for y in range(12, 16):
			image.set_pixel(x, y, Color.BLACK)

static func _draw_skateboarder_sprite(image: Image):
	var skin = Color(0.8, 0.6, 0.4, 1)
	var shirt = Color.RED
	
	# Head
	for x in range(5, 8):
		for y in range(1, 4):
			image.set_pixel(x, y, skin)
	
	# Body (leaning forward)
	for x in range(3, 8):
		for y in range(4, 10):
			image.set_pixel(x, y, shirt)
	
	# Legs
	for x in range(4, 6):
		for y in range(10, 14):
			image.set_pixel(x, y, Color.BLACK)
	
	# Skateboard
	for x in range(2, 10):
		image.set_pixel(x, 14, Color.ORANGE)

static func _draw_westie_sprite(image: Image):
	var white = Color.WHITE
	var dark_gray = Color.DARK_GRAY
	
	# Dog body
	for x in range(3, 9):
		for y in range(6, 12):
			image.set_pixel(x, y, white)
	
	# Head
	for x in range(4, 8):
		for y in range(3, 7):
			image.set_pixel(x, y, white)
	
	# Ears
	image.set_pixel(4, 2, dark_gray)
	image.set_pixel(7, 2, dark_gray)
	
	# Tail
	for y in range(7, 10):
		image.set_pixel(9, y, white)
	
	# Legs
	image.set_pixel(4, 12, dark_gray)
	image.set_pixel(7, 12, dark_gray)

static func _draw_order_sprite(image: Image):
	var brown = Color(0.6, 0.4, 0.2, 1)
	var yellow = Color.YELLOW
	
	# Box/bag shape
	for x in range(2, 10):
		for y in range(2, 10):
			image.set_pixel(x, y, brown)
	
	# Label/tape
	for x in range(4, 8):
		for y in range(5, 7):
			image.set_pixel(x, y, yellow)

static func _draw_vendor_sprite(image: Image):
	var orange = Color.ORANGE
	var red = Color.RED
	
	# Vendor stall
	for x in range(1, 11):
		for y in range(4, 11):
			image.set_pixel(x, y, orange)
	
	# Awning
	for x in range(0, 12):
		for y in range(1, 4):
			image.set_pixel(x, y, red)

static func _draw_puddle_sprite(image: Image):
	var blue = Color(0.3, 0.6, 0.8, 0.7)
	var light_blue = Color(0.5, 0.8, 1.0, 0.5)
	
	# Puddle shape (irregular circle)
	for x in range(2, 10):
		for y in range(4, 8):
			image.set_pixel(x, y, blue)
	
	# Highlights
	image.set_pixel(3, 5, light_blue)
	image.set_pixel(7, 6, light_blue)

static func _draw_road_tile(image: Image):
	var dark_gray = Color.DARK_GRAY
	var yellow = Color.YELLOW
	
	# Road surface
	for x in range(32):
		for y in range(32):
			image.set_pixel(x, y, dark_gray)
	
	# Lane divider
	for x in range(0, 32, 4):
		for y in range(14, 18):
			image.set_pixel(x, y, yellow)

static func _draw_sidewalk_tile(image: Image):
	var light_gray = Color.LIGHT_GRAY
	var gray = Color.GRAY
	
	# Sidewalk base
	for x in range(32):
		for y in range(32):
			image.set_pixel(x, y, light_gray)
	
	# Crack lines
	for x in range(0, 32, 8):
		image.set_pixel(x, 16, gray)
	for y in range(0, 32, 8):
		image.set_pixel(16, y, gray)

static func _draw_grass_tile(image: Image):
	var green = Color.GREEN
	var dark_green = Color(0, 0.4, 0, 1)
	
	# Grass base
	for x in range(32):
		for y in range(32):
			image.set_pixel(x, y, green)
	
	# Grass texture
	for x in range(0, 32, 3):
		for y in range(0, 32, 3):
			if (x + y) % 6 == 0:
				image.set_pixel(x, y, dark_green)

static func _draw_building_tile(image: Image):
	var brown = Color(0.4, 0.3, 0.2, 1)
	var dark_brown = Color(0.2, 0.15, 0.1, 1)
	var window_color = Color.CYAN
	
	# Building wall
	for x in range(32):
		for y in range(32):
			image.set_pixel(x, y, brown)
	
	# Brick lines
	for y in range(0, 32, 4):
		for x in range(32):
			image.set_pixel(x, y, dark_brown)
	
	# Windows
	for x in range(4, 32, 8):
		for y in range(6, 32, 8):
			image.set_pixel(x, y, window_color)
			image.set_pixel(x+1, y, window_color)
			image.set_pixel(x, y+1, window_color)
			image.set_pixel(x+1, y+1, window_color)