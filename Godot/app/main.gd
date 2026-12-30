extends Control

const Board := preload("res://core/board.gd")
const Wins := preload("res://core/wins.gd")
const ICONS := ["moon", "bolt", "cloud", "trees", "plant", "books", "clock",
		"flame", "music", "gamepad", "palette", "hourglass", "flag", "backpack"]
const COLORS := ["ffd26a", "fba254", "62cfff", "58c898", "a8dc58", "ca96ff", "6ab2ff",
		"ff765a", "ef81b5", "9a99ff", "ffae80", "66ddd0", "ff687f", "da88ea"]
const TROPHY := preload("res://assets/night/trophy.png")
const CARD := preload("res://app/card.gdshader")
const BACK := -1
const HALF_FLIP := 0.15

var board := Board.new()
var wins := Wins.new()
var cards: Array[TextureButton] = []
var animations: Array[Tween] = []
var frames: Dictionary[int, Texture2D] = {}
var origin: Vector2
var unit: float


func _ready() -> void:
	frames[BACK] = preload("res://assets/night/star.png")
	for rank in Board.PAIRS:
		frames[rank] = load("res://assets/night/%s.png" % ICONS[rank])
	$Sky.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	$Sky.draw.connect(_draw_sky)
	for index in Board.COLUMNS * Board.ROWS:
		var card := TextureButton.new()
		var paint := ShaderMaterial.new()
		paint.shader = CARD
		card.material = paint
		card.ignore_texture_size = true
		card.stretch_mode = TextureButton.STRETCH_SCALE
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.pressed.connect(_pick.bind(index))
		add_child(card)
		cards.append(card)
	$NewGame.pressed.connect(_deal)
	resized.connect(_layout)
	_layout()
	wins.load_total()
	_show_wins(wins.readable)
	_deal()


func _show_wins(saved: bool) -> void:
	var total := wins.imported + wins.earned
	$Wins.add_theme_font_size_override("font_size", 50 if saved and total < 1000 else 26)
	$Wins.text = str(total) if saved else "Save error"


func _layout() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area():
			area = area.intersection(get_screen_transform().affine_inverse() * safe)
	unit = minf(area.size.x / 392.0, area.size.y / 800.0)
	origin = area.get_center() - Vector2(180, 400) * unit
	_place($Title, Rect2(39, 0, 225, 72))
	_place($Wins, Rect2(301, 0, 55, 72))
	_place($Pairs, Rect2(0, 736, 160, 36))
	_place($NewGame, Rect2(194, 736, 166, 55))
	for index in cards.size():
		var card := cards[index]
		card.size = Vector2.ONE * 84 * unit
		card.pivot_offset = card.size / 2
		card.position = origin + Vector2(index % 4 * 92, 82 + floori(index / 4.0) * 92) * unit
	$Sky.queue_redraw()


func _place(control: Control, rect: Rect2) -> void:
	control.position = origin + rect.position * unit
	control.size = rect.size * 2.7
	control.scale = Vector2.ONE * unit / 2.7


func _draw_sky() -> void:
	var sky := $Sky as TextureRect
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	sky.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * unit)
	for i in 180:
		var point := Vector2(rng.randf(), rng.randf()) * size / unit
		var tint := Color(0.72, 0.71, 1, rng.randf_range(0.25, 0.65))
		sky.draw_rect(Rect2(point, Vector2(1.5, 1.5)), tint)
		if i % 5 == 0:
			sky.draw_rect(Rect2(point - Vector2(2,0), Vector2(5.5,1.5)), tint)
			sky.draw_rect(Rect2(point - Vector2(0,2), Vector2(1.5,5.5)), tint)
	sky.draw_set_transform(origin, 0, Vector2.ONE * unit)
	sky.draw_texture_rect(frames[0], Rect2(0,21,30,30), false, Color("ffe285"))
	sky.draw_style_box(_pill("353265", 12), Rect2(265,16,95,40))
	sky.draw_texture_rect(TROPHY, Rect2(275,24,24,24), false, Color("ffcf59"))
	sky.draw_style_box(_pill("141435", 4), Rect2(0,777,155,9))
	if not board.matched.is_empty():
		var width := 155.0 * board.matched.size() / cards.size()
		sky.draw_style_box(_pill("68e9d1", 4), Rect2(0,777,width,9))


func _pill(color: String, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.set_corner_radius_all(radius)
	return box


func _progress() -> void:
	$Pairs.text = "%d / %d pairs" % [board.matched.size() / 2, Board.PAIRS]
	$Title.text = "You win!" if board.won() else "Card Match"
	$NewGame.text = "Play again" if board.won() else "New game"
	$Sky.queue_redraw()


func _picture(card: TextureButton, rank: int) -> void:
	card.texture_normal = frames[rank]
	card.material.set_shader_parameter("hidden", rank == BACK)
	card.material.set_shader_parameter("matched", false)
	if rank != BACK:
		card.material.set_shader_parameter("ink", Color(COLORS[rank]))


func _deal() -> void:
	for tween in animations:
		if tween and tween.is_valid():
			tween.kill()
	animations.clear()
	animations.resize(cards.size())
	$Victory.stop()
	board.deal()
	_progress()
	for card in cards:
		card.disabled = false
		_picture(card, BACK)
		card.scale = Vector2.ONE


func _pick(index: int) -> void:
	if animations[index] and animations[index].is_running():
		return
	if not board.select(index):
		return
	$Flip.play()
	var tween := _flip(index, board.faces[index])
	if board.selected.size() == 2:
		# Keep both pictures visible before turning a mismatch back over.
		if board.faces[board.selected[0]] != board.faces[index]:
			tween.tween_interval(0.52)
		tween.tween_callback(_evaluate)


func _flip(index: int, frame: int) -> Tween:
	var card := cards[index]
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	animations[index] = tween
	tween.tween_property(card, "scale:x", 0.0, HALF_FLIP).set_ease(Tween.EASE_IN)
	tween.tween_callback(_picture.bind(card, frame))
	tween.tween_property(card, "scale:x", 1.0, HALF_FLIP).set_ease(Tween.EASE_OUT)
	return tween


func _evaluate() -> void:
	var pair := board.selected.duplicate()
	if not board.resolve():
		for index in pair:
			_flip(index, BACK)
		return
	for index in pair:
		cards[index].disabled = true
		cards[index].material.set_shader_parameter("matched", true)
	_progress()
	if board.won():
		_show_wins(wins.award())
		$Victory.play()
