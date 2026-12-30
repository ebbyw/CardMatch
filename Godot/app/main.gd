extends Control

const Board := preload("res://core/board.gd")
const Wins := preload("res://core/wins.gd")
const SHEET := preload("res://assets/cards.png")
const BACK := 27
const HALF_FLIP := 0.15

var board := Board.new()
var wins := Wins.new()
var cards: Array[TextureButton] = []
var animations: Array[Tween] = []
var frames: Dictionary[int, AtlasTexture] = {}


func _ready() -> void:
	# Unity's shader mirrors the atlas vertically for faces, selecting spades.
	for frame in range(42, 56) + [BACK]:
		var tile := AtlasTexture.new()
		tile.atlas = SHEET
		tile.region = Rect2(frame % 14 * 64, floori(frame / 14.0) * 64, 64, 64)
		frames[frame] = tile
	for index in Board.COLUMNS * Board.ROWS:
		var card := TextureButton.new()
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
	$Wins.add_theme_font_size_override("font_size", 52 if total < 10000 else 34)
	$Wins.text = "Wins: %d" % total if saved else "Save error"


func _layout() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area():
			area = area.intersection(get_screen_transform().affine_inverse() * safe)
	var cell := minf(area.size.x / 4.35, area.size.y / 8.9)
	var center := area.get_center()
	var top := center.y - cell * 4.32
	$NewGame.size = Vector2(452, 122)
	$NewGame.scale = Vector2.ONE * cell / 230.0
	$NewGame.position = Vector2(center.x - 1.94 * cell, top)
	$Wins.size = Vector2(440, 122)
	$Wins.scale = $NewGame.scale
	$Wins.position = Vector2(center.x + 0.04 * cell, top)
	for index in cards.size():
		var card := cards[index]
		card.size = Vector2.ONE * cell
		card.pivot_offset = card.size / 2
		card.position = Vector2(center.x + (index % 4 - 2) * cell,
				top + (1.05 + floori(index / 4.0) * 1.1) * cell)


func _deal() -> void:
	for tween in animations:
		if tween and tween.is_valid():
			tween.kill()
	animations.clear()
	animations.resize(cards.size())
	$Victory.stop()
	board.deal()
	for card in cards:
		card.disabled = false
		card.texture_normal = frames[BACK]
		card.scale = Vector2.ONE


func _pick(index: int) -> void:
	if animations[index] and animations[index].is_running():
		return
	if not board.select(index):
		return
	$Flip.play()
	var tween := _flip(index, 42 + board.faces[index])
	if board.selected.size() == 2:
		tween.tween_callback(_evaluate)


func _flip(index: int, frame: int) -> Tween:
	var card := cards[index]
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	animations[index] = tween
	tween.tween_property(card, "scale:x", 0.0, HALF_FLIP).set_ease(Tween.EASE_IN)
	tween.tween_callback(card.set_texture_normal.bind(frames[frame]))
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
	if board.won():
		_show_wins(wins.award())
		$Victory.play()
