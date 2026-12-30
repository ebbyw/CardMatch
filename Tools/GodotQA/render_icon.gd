# From the repository root, run Godot --path Godot --script ../Tools/GodotQA/render_icon.gd
extends SceneTree

const Game := preload("res://app/main.gd")
const UNITY := "res://../Assets/Images/GooglePlayStoreImages/"
const CENTER := Vector2(256, 256)
var viewport := SubViewport.new()
var sky := Node2D.new()
var pair := Node2D.new()


func _initialize() -> void:
	render.call_deferred()


func card(rank: int, offset: Vector2, angle: float) -> void:
	var tile := Sprite2D.new()
	var paint := ShaderMaterial.new()
	paint.shader = Game.CARD
	paint.set_shader_parameter("hidden", rank == Game.BACK)
	paint.set_shader_parameter("matched", rank != Game.BACK)
	var icon := "star"
	if rank != Game.BACK:
		icon = Game.ICONS[rank]
		paint.set_shader_parameter("ink", Color(Game.COLORS[rank]))
	tile.texture = load("res://assets/night/%s.png" % icon)
	tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tile.material = paint
	tile.scale = Vector2.ONE * 15
	tile.position = offset
	tile.rotation_degrees = angle
	pair.add_child(tile)


func spark(x: int, y: int, step: int, tint: Color) -> void:
	for span in [Vector2(5, 1), Vector2(1, 5), Vector2(3, 3)]:
		var block := ColorRect.new()
		block.size = span * step if span.x != 3 else span * step * 0.68
		block.position = Vector2(x, y) - block.size * 0.5
		block.color = tint
		sky.add_child(block)


func capture() -> Image:
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	return viewport.get_texture().get_image()


func save(source: Image, width: int, path: String) -> void:
	var image := source.duplicate() as Image
	image.resize(width, width, Image.INTERPOLATE_LANCZOS)
	if image.save_png(path) != OK:
		push_error("Could not write " + path)
		quit(1)


func render() -> void:
	viewport.size = Vector2i(2048, 2048)
	viewport.transparent_bg = true
	root.add_child(viewport)
	viewport.canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE * 4)
	viewport.add_child(sky)
	viewport.add_child(pair)
	var background := TextureRect.new()
	var scene := (load("res://app/main.tscn") as PackedScene).instantiate()
	background.texture = scene.get_node("Sky").texture
	scene.free()
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.size = CENTER * 2
	sky.add_child(background)
	spark(108, 63, 8, Color("ffe59b"))
	spark(200, 40, 4, Color("acaafc"))
	spark(352, 90, 12, Color("fff5c2"))
	spark(412, 125, 5, Color("afa8ff"))
	spark(96, 392, 6, Color("b2b8ff"))
	spark(166, 429, 10, Color("ffe59b"))
	spark(272, 467, 4, Color("b2b8ff"))
	pair.position = CENTER
	card(0, Vector2(-90, -46), -12)
	card(Game.BACK, Vector2(90, 46), 11)
	var icon := await capture()
	for width in [36, 48, 72, 96, 144, 192, 512]:
		save(icon, width, UNITY + "AppStoreIcon_%d.png" % width)
	save(icon, 512, "res://assets/icon.png")

	# Android masks the central 72dp of the 108dp adaptive canvas.
	pair.scale = Vector2.ONE * 0.60
	sky.hide()
	var foreground := await capture()
	pair.hide()
	sky.show()
	for child in sky.get_children():
		if child != background:
			child.position = CENTER + (child.position - CENTER) * 0.60
			child.scale = Vector2.ONE * 0.60
	var backdrop := await capture()
	for directory in ["res://assets/", UNITY]:
		save(foreground, 432, directory + "cards_foreground.png")
		save(backdrop, 432, directory + "cards_background.png")

	# Preserve the silhouette and cut the symbols out for themed launchers.
	foreground.resize(864, 864, Image.INTERPOLATE_LANCZOS)
	for y in foreground.get_height():
		for x in foreground.get_width():
			var pixel := foreground.get_pixel(x, y)
			if pixel.a > 0.5:
				var symbol := pixel.b < 0.32 or pixel.r > 0.91
				foreground.set_pixel(x, y, Color.TRANSPARENT if symbol else Color.WHITE)
			else:
				foreground.set_pixel(x, y, Color.TRANSPARENT)
	save(foreground, 432, "res://assets/cards_monochrome.png")
	viewport.queue_free()
	await process_frame
	quit()
