extends Node2D

@export var dummy_player_enabled := false
@export var dummy_max_battles := 10
@export var dummy_time_scale := 10.0
## Delay between bot reveal attempts (game seconds; scales with time_scale).
@export var dummy_think_interval := 0.05

var _battle_ended := false
var _dummy: DummyPlayer

@onready var _board: Board = $Board
@onready var _selector: Selector = $Selector
@onready var _combat: Combat = $Combat
@onready var _effect_resolver: EffectResolver = $EffectResolver
@onready var _hud: HUD = $HUD


func _ready() -> void:
	_selector.setup(_board)
	_board.setup(_selector)
	_hud.setup(_combat, _selector)
	_combat.hp_changed.connect(_on_hp_changed)
	_effect_resolver.setup(_combat, _selector)
	_effect_resolver.effect_applied.connect(_on_effect_applied)
	_board.pair_matched.connect(_effect_resolver.apply)
	_board.color_matched.connect(_on_color_matched)
	_combat.player_defeated.connect(_on_player_defeated)
	_combat.all_enemies_defeated.connect(_on_all_enemies_defeated)
	_combat.mana_changed.connect(_hud.update_mana)
	_combat.money_changed.connect(_hud.set_money)
	_combat.combat_log.connect(_hud.add_log_line)
	DebugLog.bind_battle(_board, _combat)
	_on_hp_changed()
	_setup_dummy_if_needed()


func _setup_dummy_if_needed() -> void:
	if not dummy_player_enabled:
		# Clearing the latch so the next time dummy is turned on, a new batch can start.
		DebugLog.suppress_dummy_until_disabled = false
		Engine.time_scale = 1.0
		_board.set_player_input_enabled(true)
		return

	if DebugLog.suppress_dummy_until_disabled:
		Engine.time_scale = 1.0
		_board.set_player_input_enabled(true)
		print(
			"%s Dummy batch already finished — turn off dummy_player_enabled on Main, then on again for a new batch"
			% DebugLog.prefix()
		)
		return

	if not DebugLog.session_batch_active:
		DebugLog.reset_session()
		DebugLog.session_batch_active = true
	Engine.time_scale = dummy_time_scale
	_board.set_player_input_enabled(false)
	_dummy = DummyPlayer.new()
	_dummy.name = "DummyPlayer"
	add_child(_dummy)
	_dummy.setup(_board, dummy_think_interval)
	print(
		"%s DummyPlayer on — time_scale=%.1f max_battles=%d think=%.2f"
		% [DebugLog.prefix(), dummy_time_scale, dummy_max_battles, dummy_think_interval]
	)


func _on_hp_changed() -> void:
	_hud.refresh_hp()


func _on_player_defeated() -> void:
	handle_battle_ended("You Lose", false)


func _on_all_enemies_defeated() -> void:
	handle_battle_ended("You Win Hurray Hurray", true)


func handle_battle_ended(message: String, won: bool) -> void:
	if _battle_ended:
		return

	_board.set_battle_ended(true)
	_combat.set_battle_ended(true)
	_battle_ended = true
	_hud.show_battle_end(message)
	DebugLog.end_battle(won)
	_maybe_continue_dummy_batch()


func _maybe_continue_dummy_batch() -> void:
	if not dummy_player_enabled:
		return
	if DebugLog.suppress_dummy_until_disabled:
		return
	if DebugLog.session_battles < dummy_max_battles:
		# Wall-clock pause so Output can flush; ignore time_scale.
		await get_tree().create_timer(0.15, true, true).timeout
		get_tree().reload_current_scene()
		return

	DebugLog.print_batch_finished()
	Engine.time_scale = 1.0
	# Defer so DummyPlayer._process can finish after the killing reveal.
	if _dummy != null:
		_dummy.shutdown.call_deferred()


func _input(event: InputEvent) -> void:
	if not _battle_ended:
		return
	if (
		dummy_player_enabled
		and not DebugLog.suppress_dummy_until_disabled
		and DebugLog.session_battles < dummy_max_battles
	):
		return
	if event.is_echo():
		return
	if event.is_action_pressed("restart"):
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()


func _on_effect_applied(description: String) -> void:
	_hud.add_log_line(description)


func _on_color_matched(_color_id: int) -> void:
	_combat.hurry_next_attack()
	_hud.add_log_line("Color match +%.0f mana" % Combat.MANA_PER_COLOR_MATCH)
	_combat.add_mana(Combat.MANA_PER_COLOR_MATCH)
