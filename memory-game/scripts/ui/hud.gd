class_name HUD
extends CanvasLayer

const LOG_LINE_COUNT := 4
const HUD_DIR := "res://assets/ui/hud/"
const PANEL_PLAYER := HUD_DIR + "panel-player-ninepatch.png"
const SIDEBAR_RAIL := HUD_DIR + "sidebar-rail.png"
const ICON_GOLD := HUD_DIR + "icon-gold.png"
const BAR_TRACK := HUD_DIR + "bar-track.png"
const BAR_HP := HUD_DIR + "bar-hp-fill.png"
const BAR_MANA := HUD_DIR + "bar-mana-fill.png"
const NINE_PATCH_MARGIN := 32

const COLOR_INK := Color(0.118, 0.102, 0.094)
const HP_FILL := Color(0.82, 0.165, 0.165)
const MANA_FILL := Color(0.357, 0.435, 0.91)

@export var enemy_row_scene: PackedScene = preload("res://scenes/ui/enemy_hud_row.tscn")

@onready var _sidebar: PanelContainer = $Sidebar
@onready var _player_block: PanelContainer = $Sidebar/VBox/PlayerBlock
@onready var _player_hp_label: Label = $Sidebar/VBox/PlayerBlock/PlayerInner/PlayerHPLabel
@onready var _player_hp_bar: ProgressBar = $Sidebar/VBox/PlayerBlock/PlayerInner/PlayerHPBar
@onready var _gold_icon: TextureRect = $Sidebar/VBox/PlayerBlock/PlayerInner/MoneyRow/GoldIcon
@onready var _money_label: Label = $Sidebar/VBox/PlayerBlock/PlayerInner/MoneyRow/MoneyLabel
@onready var _enemy_list: VBoxContainer = $Sidebar/VBox/EnemyList

@onready var _slow_label: Label = $Sidebar/VBox/BuffRow/SlowLabel
@onready var _speed_label: Label = $Sidebar/VBox/BuffRow/SpeedLabel
@onready var _attack_label: Label = $Sidebar/VBox/BuffRow/AttackLabel
@onready var _log_label: Label = $Sidebar/VBox/LogLabel

@onready var _end_overlay: Control = $EndOverlay
@onready var _end_label: Label = $EndOverlay/CenterContainer/VBoxContainer/EndLabel

@onready var _mana_bar: ProgressBar = $Sidebar/VBox/ManaBlock/ManaProgressBar

var _combat: Combat
var _selector: Selector
var _enemy_rows: Array[EnemyHudRow] = []
var _log_lines: Array[String] = []


func setup(combat: Combat, selector: Selector) -> void:
	_combat = combat
	_selector = selector
	_apply_chrome()
	_player_hp_bar.max_value = combat.player_max_hp
	_mana_bar.max_value = Combat.MANA_MAX
	_rebuild_enemy_rows()
	refresh_hp()
	set_money(combat.money)


func _apply_chrome() -> void:
	var rail := _make_ninepatch(SIDEBAR_RAIL, 10, 10)
	if rail != null:
		_sidebar.add_theme_stylebox_override("panel", rail)
	var player_panel := _make_ninepatch(PANEL_PLAYER, 8, 6)
	if player_panel != null:
		_player_block.add_theme_stylebox_override("panel", player_panel)

	var track := _make_bar_style(BAR_TRACK, Color(0.85, 0.8, 0.72))
	var hp_fill := _make_bar_style(BAR_HP, HP_FILL)
	var mana_fill := _make_bar_style(BAR_MANA, MANA_FILL)
	_player_hp_bar.add_theme_stylebox_override("background", track)
	_player_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	_mana_bar.add_theme_stylebox_override("background", track)
	_mana_bar.add_theme_stylebox_override("fill", mana_fill)

	_gold_icon.texture = _texture_from_png(ICON_GOLD)
	_gold_icon.visible = _gold_icon.texture != null


func _make_ninepatch(path: String, margin_h: int, margin_v: int) -> StyleBoxTexture:
	var tex := _texture_from_png(path)
	if tex == null:
		return null
	var style := StyleBoxTexture.new()
	style.texture = tex
	style.texture_margin_left = NINE_PATCH_MARGIN
	style.texture_margin_top = NINE_PATCH_MARGIN
	style.texture_margin_right = NINE_PATCH_MARGIN
	style.texture_margin_bottom = NINE_PATCH_MARGIN
	style.content_margin_left = margin_h
	style.content_margin_top = margin_v
	style.content_margin_right = margin_h
	style.content_margin_bottom = margin_v
	return style


func _make_bar_style(path: String, fallback: Color) -> StyleBox:
	var tex := _texture_from_png(path)
	if tex != null:
		var style := StyleBoxTexture.new()
		style.texture = tex
		style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		return style
	var flat := StyleBoxFlat.new()
	flat.bg_color = fallback
	flat.set_corner_radius_all(3)
	return flat


func _texture_from_png(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load(path) != OK:
		return null
	return ImageTexture.create_from_image(image)


func _rebuild_enemy_rows() -> void:
	_enemy_rows.clear()
	while _enemy_list.get_child_count() > 0:
		var child := _enemy_list.get_child(0)
		_enemy_list.remove_child(child)
		child.free()

	for enemy in _combat.enemies:
		var row: EnemyHudRow = enemy_row_scene.instantiate()
		_enemy_list.add_child(row)
		row.setup(enemy)
		_enemy_rows.append(row)


func refresh_hp() -> void:
	if _combat == null:
		return
	_player_hp_label.text = "Player  %d / %d" % [_combat.player_hp, _combat.player_max_hp]
	_player_hp_label.add_theme_color_override("font_color", COLOR_INK)
	_player_hp_bar.value = _combat.player_hp
	for row in _enemy_rows:
		row.refresh_hp()


func update_mana(mana: float, _maximum: float) -> void:
	_mana_bar.value = mana


func set_money(money: int) -> void:
	_money_label.text = "%d" % money


## Newest line at the bottom. Several events in one frame all stay readable.
func add_log_line(description: String) -> void:
	_log_lines.append(description)
	if _log_lines.size() > LOG_LINE_COUNT:
		_log_lines.pop_front()
	_log_label.text = "\n".join(_log_lines)


func show_battle_end(message: String) -> void:
	_end_label.text = message
	_end_overlay.visible = true
	for row in _enemy_rows:
		row.clear_attack_bar()
	set_process(false)


func _process(_delta: float) -> void:
	if _combat == null:
		return
	var slow_mult := _combat.get_slow_multiplier()
	var target := _combat.get_default_target()
	for row in _enemy_rows:
		row.set_is_target(row.tracks(target))
		row.update_attack_progress(slow_mult)
	_slow_label.text = "Slow: %d" % _combat.get_slow_stacks()
	_speed_label.text = "Speed: %d" % _selector.get_speed_stacks()
	_attack_label.text = "Attack: %d" % _combat.get_player_attack_damage()
