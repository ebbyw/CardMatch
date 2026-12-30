extends RefCounted

const COLUMNS := 4
const ROWS := 7
const PAIRS := 14

var faces: Array[int] = []
var selected: Array[int] = []
var matched: Dictionary[int, bool] = {}


func deal() -> void:
	selected.clear()
	matched.clear()
	faces.clear()
	for rank in PAIRS:
		faces.append(rank)
		faces.append(rank)
	faces.shuffle()


func select(index: int) -> bool:
	if selected.size() == 2 or index in selected or matched.has(index):
		return false
	selected.append(index)
	return true


func resolve() -> bool:
	var same := faces[selected[0]] == faces[selected[1]]
	if same:
		for index in selected:
			matched[index] = true
	selected.clear()
	return same


func won() -> bool:
	return matched.size() == PAIRS * 2
