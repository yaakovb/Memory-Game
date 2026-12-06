extends Node

## Always-on battle telemetry. Autoload so session totals survive scene reload.

var game_version: String = "0.0.0"

var session_wins := 0
var session_losses := 0
var session_battles := 0
var session_batch_active := false
## After a dummy batch ends, block auto-start until Main turns dummy off once.
var suppress_dummy_until_disabled := false

var _battle_active := false
var _true_pairs := 0
var _color_matches := 0
var _icon_only := 0
var _misses := 0
var _damage_dealt := 0
var _damage_taken := 0
var _heals := 0
var _bonus_attacks := 0
var _kills := 0
var _roster_line := ""
var _killed_names: PackedStringArray = []
var _engine_elapsed_s := 0.0
var _wall_start_usec := 0

var _board: Board
var _combat: Combat


func _ready() -> void:
	game_version = str(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	print(prefix(), " DebugLog ready")


func _process(delta: float) -> void:
	if _battle_active:
		_engine_elapsed_s += delta


func prefix() -> String:
	return "[MemoryArena %s]" % game_version


func bind_battle(board: Board, combat: Combat) -> void:
	_unbind()
	_board = board
	_combat = combat
	_board.pair_matched.connect(_on_pair_matched)
	_board.color_matched.connect(_on_color_matched)
	_board.icon_only_matched.connect(_on_icon_only)
	_board.pair_mismatched.connect(_on_miss)
	_combat.player_damaged.connect(_on_player_damaged)
	_combat.player_healed.connect(_on_player_healed)
	_combat.enemy_damaged.connect(_on_enemy_damaged)
	_combat.enemy_defeated.connect(_on_enemy_defeated)
	_combat.bonus_attack_fired.connect(_on_bonus_attack)
	begin_battle()


func _unbind() -> void:
	if _board != null and is_instance_valid(_board):
		_disconnect_signal(_board.pair_matched, _on_pair_matched)
		_disconnect_signal(_board.color_matched, _on_color_matched)
		_disconnect_signal(_board.icon_only_matched, _on_icon_only)
		_disconnect_signal(_board.pair_mismatched, _on_miss)
	if _combat != null and is_instance_valid(_combat):
		_disconnect_signal(_combat.player_damaged, _on_player_damaged)
		_disconnect_signal(_combat.player_healed, _on_player_healed)
		_disconnect_signal(_combat.enemy_damaged, _on_enemy_damaged)
		_disconnect_signal(_combat.enemy_defeated, _on_enemy_defeated)
		_disconnect_signal(_combat.bonus_attack_fired, _on_bonus_attack)
	_board = null
	_combat = null


func _disconnect_signal(sig: Signal, callable: Callable) -> void:
	if sig.is_connected(callable):
		sig.disconnect(callable)


func reset_session() -> void:
	session_wins = 0
	session_losses = 0
	session_battles = 0
	session_batch_active = false


func begin_battle() -> void:
	_battle_active = true
	_true_pairs = 0
	_color_matches = 0
	_icon_only = 0
	_misses = 0
	_damage_dealt = 0
	_damage_taken = 0
	_heals = 0
	_bonus_attacks = 0
	_kills = 0
	_killed_names = PackedStringArray()
	_engine_elapsed_s = 0.0
	_wall_start_usec = Time.get_ticks_usec()
	_roster_line = ",".join(_combat.get_roster_names()) if _combat != null else "?"
	print("%s BATTLE START — enemies=%s" % [prefix(), _roster_line])


func end_battle(won: bool) -> void:
	if not _battle_active:
		return
	_battle_active = false
	session_battles += 1
	if won:
		session_wins += 1
	else:
		session_losses += 1

	var wall_s := (Time.get_ticks_usec() - _wall_start_usec) / 1_000_000.0
	var result := "WIN" if won else "LOSE"
	var killed_line := ",".join(_killed_names) if not _killed_names.is_empty() else "-"
	print("%s BATTLE END — %s" % [prefix(), result])
	print("  enemies=%s" % _roster_line)
	print("  killed=%s" % killed_line)
	# One "flip" = one completed two-tile resolve (any of the four outcomes).
	var flips := _true_pairs + _color_matches + _icon_only + _misses
	print(
		"  pairs=%d color=%d icon_only=%d miss=%d flips=%d"
		% [_true_pairs, _color_matches, _icon_only, _misses, flips]
	)
	print(
		"  dmg_dealt=%d dmg_taken=%d heals=%d bonus=%d kills=%d"
		% [_damage_dealt, _damage_taken, _heals, _bonus_attacks, _kills]
	)
	print("  engine_s=%.1f wall_s=%.1f" % [_engine_elapsed_s, wall_s])
	print_session_line()


func print_session_line() -> void:
	print(
		"%s SESSION %dW / %dL (%d battles)"
		% [prefix(), session_wins, session_losses, session_battles]
	)


func print_batch_finished() -> void:
	session_batch_active = false
	suppress_dummy_until_disabled = true
	print("%s BATCH FINISHED — restoring time_scale=1" % prefix())
	print("%s Turn off dummy_player_enabled on Main before starting another batch" % prefix())
	print_session_line()


func _on_pair_matched(_effect_id: int) -> void:
	_true_pairs += 1


func _on_color_matched(_color_id: int) -> void:
	_color_matches += 1


func _on_icon_only() -> void:
	_icon_only += 1


func _on_miss() -> void:
	_misses += 1


func _on_player_damaged(amount: int) -> void:
	_damage_taken += amount


func _on_player_healed(amount: int) -> void:
	_heals += amount


func _on_enemy_damaged(amount: int) -> void:
	if _battle_active:
		_damage_dealt += amount


func _on_enemy_defeated(enemy: Enemy) -> void:
	_kills += 1
	if enemy != null:
		_killed_names.append(enemy.display_name)


func _on_bonus_attack(_damage: int) -> void:
	_bonus_attacks += 1
