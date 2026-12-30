extends SceneTree

const Main := preload("res://app/main.tscn")
var game := Main.instantiate()
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)


func tap(index: int) -> void:
	var card: TextureButton = game.cards[index]
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = card.get_global_rect().get_center()
		event.pressed = pressed
		root.push_input(event, true)


func _run() -> void:
	var path := "user://test-%d.cfg" % OS.get_process_id()
	game.wins.path = path
	root.add_child(game)
	await process_frame
	check(game.frames.size() == 15, "Picture deck and card back")
	check(game.get_node("Pairs").text == "0 / 14 pairs", "Starting progress")
	check(game.cards.size() == 28, "Board size")
	for rank in 14:
		check(game.board.faces.count(rank) == 2, "Rank count")
	var other: int = game.board.faces.find((game.board.faces[0] + 1) % 14)
	tap(0)
	await create_timer(0.4).timeout
	tap(0)
	check(game.board.selected == [0], "Same card selected twice")
	tap(other)
	tap(27 if other != 27 else 26)
	check(game.board.selected == [0, other], "Third tap")
	await create_timer(1.25).timeout
	check(game.board.matched.is_empty(), "Mismatch scored")
	for card in game.cards:
		check(card.texture_normal == game.frames[game.BACK], "Face still exposed")
	tap(0)
	tap(1)
	game.get_node("NewGame").pressed.emit()
	await create_timer(0.45).timeout
	check(game.board.selected.is_empty() and game.board.matched.is_empty(), "Mid-flip reset")
	for rank in 14:
		var first: int = game.board.faces.find(rank)
		tap(first)
		tap(game.board.faces.rfind(rank))
		await create_timer(0.4).timeout
		check(game.get_node("Pairs").text == "%d / 14 pairs" % (rank + 1), "Pair count")
		check(game.cards[first].disabled, "Matched card active")
		tap(first)
		check(game.board.selected.is_empty(), "Matched card selected")
		if rank in [0, 4, 13] and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var file: String = {0: "one-match", 4: "mid-game", 13: "victory"}[rank]
			root.get_texture().get_image().save_png("res://build/%s.png" % file)
	check(game.get_node("NewGame").text == "Play again", "Replay button")
	check(game.board.won() and game.wins.earned == 1, "Victory")
	game.get_node("NewGame").pressed.emit()
	check(not game.board.won(), "New game")
	var saved := preload("res://core/wins.gd").new()
	saved.path = path
	check(saved.load_total() == 1, "Saved win")
	saved.imported = 12
	check(saved.award(), "Second save")
	var reloaded := preload("res://core/wins.gd").new()
	reloaded.path = path
	check(reloaded.load_total() == 14, "Imported and earned wins")
	check(reloaded.load_total() == 14, "Repeated load counted import twice")
	DirAccess.remove_absolute(path)
	game.queue_free()
	await create_timer(0.3).timeout
	print("Card Match failures: ", failures)
	quit(1 if failures else 0)
