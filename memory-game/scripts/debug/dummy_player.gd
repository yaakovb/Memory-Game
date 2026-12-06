class_name DummyPlayer
extends Node

## Perfect-memory bot. Finish known true pairs; otherwise explore unknowns.

var _board: Board
var _enabled := false
## grid_pos -> Vector2i(effect, color) for tiles we have seen this deal.
var _memory: Dictionary = {}
var _think_cooldown := 0.0
var _think_interval := 0.05


func setup(board: Board, think_interval: float = 0.05) -> void:
	_board = board
	_think_interval = think_interval
	_memory.clear()
	if not _board.board_dealt.is_connected(_on_board_dealt):
		_board.board_dealt.connect(_on_board_dealt)
	_enabled = true
	set_process(true)


func shutdown() -> void:
	_enabled = false
	set_process(false)
	if _board != null and is_instance_valid(_board):
		if _board.board_dealt.is_connected(_on_board_dealt):
			_board.board_dealt.disconnect(_on_board_dealt)
	_board = null
	_memory.clear()


func _on_board_dealt() -> void:
	_memory.clear()


func _process(delta: float) -> void:
	if not _enabled or _board == null:
		return
	if _board.is_battle_ended():
		return

	_think_cooldown = maxf(_think_cooldown - delta, 0.0)
	if _think_cooldown > 0.0:
		return

	_prune_memory()
	var target := _choose_reveal_target()
	if target.x < 0:
		return

	# try_reveal_at can finish the battle synchronously (last kill → Main.shutdown),
	# which nulls _board before we return here.
	var board := _board
	if not board.try_reveal_at(target):
		return
	if not _enabled or _board == null:
		return
	var tile := _board.get_tile_at(target)
	if tile != null and not tile.is_empty():
		_memory[target] = Vector2i(tile.pair_effect_id, tile.pair_color_id)
	_think_cooldown = _think_interval


func _prune_memory() -> void:
	var stale: Array[Vector2i] = []
	for pos in _memory.keys():
		var tile: Tile = _board.get_tile_at(pos)
		if tile == null or tile.is_empty():
			stale.append(pos)
	for pos in stale:
		_memory.erase(pos)


func _choose_reveal_target() -> Vector2i:
	var state := _board.get_selection_state()

	if state == Board.SelectionState.ONE_SELECTED:
		var first_pos := _board.get_first_selected_grid_pos()
		var first_sig: Vector2i = _memory.get(first_pos, Vector2i(-1, -1))
		if first_sig.x >= 0:
			var mate := _find_hidden_mate(first_pos, first_sig)
			if mate.x >= 0:
				return mate
		var explore := _pick_unknown_hidden(first_pos)
		if explore.x >= 0:
			return explore
		return _pick_any_hidden(first_pos)

	var known_pair := _find_known_pair_opener()
	if known_pair.x >= 0:
		return known_pair
	return _pick_unknown_hidden(Vector2i(-1, -1))


func _find_known_pair_opener() -> Vector2i:
	for pos in _memory.keys():
		var tile: Tile = _board.get_tile_at(pos)
		if tile == null or not tile.is_hidden():
			continue
		var sig: Vector2i = _memory[pos]
		var mate := _find_hidden_mate(pos, sig)
		if mate.x >= 0:
			return pos
	return Vector2i(-1, -1)


func _find_hidden_mate(except_pos: Vector2i, sig: Vector2i) -> Vector2i:
	for pos in _memory.keys():
		if pos == except_pos:
			continue
		if _memory[pos] != sig:
			continue
		var tile: Tile = _board.get_tile_at(pos)
		if tile != null and tile.is_hidden():
			return pos
	return Vector2i(-1, -1)


func _pick_unknown_hidden(except_pos: Vector2i) -> Vector2i:
	var candidates: Array[Vector2i] = []
	for y in Board.GRID_SIZE:
		for x in Board.GRID_SIZE:
			var pos := Vector2i(x, y)
			if pos == except_pos:
				continue
			if _memory.has(pos):
				continue
			var tile := _board.get_tile_at(pos)
			if tile != null and tile.is_hidden():
				candidates.append(pos)
	if candidates.is_empty():
		return Vector2i(-1, -1)
	return candidates[randi() % candidates.size()]


func _pick_any_hidden(except_pos: Vector2i) -> Vector2i:
	var candidates: Array[Vector2i] = []
	for y in Board.GRID_SIZE:
		for x in Board.GRID_SIZE:
			var pos := Vector2i(x, y)
			if pos == except_pos:
				continue
			var tile := _board.get_tile_at(pos)
			if tile != null and tile.is_hidden():
				candidates.append(pos)
	if candidates.is_empty():
		return Vector2i(-1, -1)
	return candidates[randi() % candidates.size()]
