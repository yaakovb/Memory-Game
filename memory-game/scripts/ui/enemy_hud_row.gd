class_name EnemyHudRow
extends PanelContainer

## One enemy threat card in the battle sidebar. Display only — Combat owns rules.

const PORTRAIT_DIR := "res://assets/ui/battle/"
const BADGE_ARMOR := "res://assets/ui/battle/badge-armor.png"
const BADGE_TARGET := "res://assets/ui/battle/badge-target.png"

## Art palette tokens (docs/battle-ui-art-direction.md).
const COLOR_PAPER := Color(0.953, 0.929, 0.878) # #F3EDE0
const COLOR_INK := Color(0.118, 0.102, 0.094) # #1E1A18
const COLOR_RIM := Color(0.227, 0.208, 0.188) # #3A3530
const COLOR_TARGET := Color(0.961, 0.824, 0.227) # #F5D23A
const COLOR_DEAD_BORDER := Color(0.35, 0.33, 0.32)

const ATTACK_FILL := Color(0.929, 0.549, 0.122) # #ED8C1F
const SPECIAL_FILL := Color(0.247, 0.478, 0.949) # #3F7AF2

@onready var _portrait: TextureRect = $Body/TopRow/PortraitStack/Portrait
@onready var _target_badge: TextureRect = $Body/TopRow/PortraitStack/TargetBadge
@onready var _armor_badge: TextureRect = $Body/TopRow/PortraitStack/ArmorBadge
@onready var _name_label: Label = $Body/TopRow/Info/HeaderRow/NameLabel
@onready var _hp_value: Label = $Body/TopRow/Info/HPRow/HPValue
@onready var _hp_bar: ProgressBar = $Body/TopRow/Info/HPRow/HPBar
@onready var _attack_label: Label = $Body/AttackRow/AttackLabel
@onready var _attack_bar: ProgressBar = $Body/AttackRow/AttackBar
@onready var _special_label: Label = $Body/SpecialRow/SpecialLabel
@onready var _special_bar: ProgressBar = $Body/SpecialRow/SpecialBar

var _enemy: Enemy
var _is_target := false
var _panel_style: StyleBoxFlat
var _attack_style: StyleBoxFlat
var _special_style: StyleBoxFlat


func setup(enemy: Enemy) -> void:
	_enemy = enemy
	if is_node_ready():
		_apply_setup()
	else:
		# setup() may run before @onready if called before entering the tree.
		ready.connect(_apply_setup, CONNECT_ONE_SHOT)


func _apply_setup() -> void:
	if _enemy == null:
		return
	_ensure_styles()
	_hp_bar.max_value = _enemy.max_hp
	_attack_bar.max_value = 100.0
	_attack_bar.value = 0.0
	_special_bar.max_value = 100.0
	_special_bar.value = 0.0
	_name_label.text = _enemy.display_name
	_load_portrait()
	_load_badges()
	_apply_chrome()
	refresh_hp()


func _ensure_styles() -> void:
	if _panel_style == null:
		var base := get_theme_stylebox("panel")
		if base is StyleBoxFlat:
			_panel_style = (base as StyleBoxFlat).duplicate() as StyleBoxFlat
		else:
			_panel_style = StyleBoxFlat.new()
			_panel_style.content_margin_left = 10
			_panel_style.content_margin_top = 8
			_panel_style.content_margin_right = 10
			_panel_style.content_margin_bottom = 8
			_panel_style.set_corner_radius_all(10)
		_panel_style.set_border_width_all(3)
		add_theme_stylebox_override("panel", _panel_style)

	if _attack_style == null:
		_attack_style = StyleBoxFlat.new()
		_attack_style.bg_color = ATTACK_FILL
		_attack_style.set_corner_radius_all(3)
	if _special_style == null:
		_special_style = StyleBoxFlat.new()
		_special_style.bg_color = SPECIAL_FILL
		_special_style.set_corner_radius_all(3)


func _portrait_key() -> String:
	return _enemy.display_name.strip_edges().to_lower()


func _load_portrait() -> void:
	var path := PORTRAIT_DIR + "portrait-%s.png" % _portrait_key()
	var texture := _texture_from_png(path)
	_portrait.texture = texture
	_portrait.modulate = Color.WHITE if texture != null else Color(0.7, 0.65, 0.55)


func _load_badges() -> void:
	_armor_badge.texture = _texture_from_png(BADGE_ARMOR)
	_target_badge.texture = _texture_from_png(BADGE_TARGET)
	_armor_badge.visible = false
	_target_badge.visible = false


func _texture_from_png(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load(path) != OK:
		return null
	return ImageTexture.create_from_image(image)


func refresh_hp() -> void:
	if _enemy == null or not is_node_ready():
		return
	_hp_value.text = "%d / %d" % [_enemy.hp, _enemy.max_hp]
	_hp_bar.value = _enemy.hp
	_apply_chrome()


func tracks(enemy: Enemy) -> bool:
	return _enemy == enemy


func set_is_target(is_target: bool) -> void:
	if _is_target == is_target:
		return
	_is_target = is_target
	if is_node_ready():
		_apply_chrome()


func update_attack_progress(slow_multiplier: float) -> void:
	if _enemy == null or not is_node_ready():
		return
	if not _enemy.is_alive():
		_attack_bar.value = 0.0
		_special_bar.value = 0.0
		_attack_label.text = "Defeated"
		_special_label.text = ""
		_armor_badge.visible = false
		_apply_chrome()
		return

	var progress := _enemy.get_attack_progress(slow_multiplier)
	var remaining := _enemy.get_attack_interval(slow_multiplier) * (1.0 - progress)
	var filling_special := _enemy.is_charging_special()

	_attack_bar.add_theme_stylebox_override("fill", _attack_style)
	_special_bar.add_theme_stylebox_override("fill", _special_style)

	if filling_special:
		_attack_bar.value = 0.0
		_special_bar.value = progress * 100.0
		_attack_label.text = "Attack"
		var special := _enemy.special_name()
		_special_label.text = "%s · %.1fs" % [special if special != "" else "Special", remaining]
	else:
		_attack_bar.value = progress * 100.0
		_special_bar.value = 0.0
		_attack_label.text = "Attack · %.1fs" % remaining
		if _enemy.special_name() == "":
			_special_label.text = ""
		else:
			_special_label.text = "%s after %d" % [_enemy.special_name(), _enemy.attacks_before_special()]

	_armor_badge.visible = _enemy.is_armored()
	_apply_chrome()


func clear_attack_bar() -> void:
	if is_node_ready():
		_attack_bar.value = 0.0
		_special_bar.value = 0.0


func _apply_chrome() -> void:
	_ensure_styles()
	var alive := _enemy != null and _enemy.is_alive()

	if not alive:
		_panel_style.bg_color = Color(0.55, 0.52, 0.48, 0.85)
		_panel_style.border_color = COLOR_DEAD_BORDER
		modulate = Color(1, 1, 1, 0.45)
		_target_badge.visible = false
		_portrait.modulate = Color(0.55, 0.55, 0.55)
	elif _is_target:
		_panel_style.bg_color = COLOR_PAPER
		_panel_style.border_color = COLOR_TARGET
		modulate = Color.WHITE
		_target_badge.visible = true
		_portrait.modulate = Color.WHITE
	else:
		_panel_style.bg_color = COLOR_PAPER
		_panel_style.border_color = COLOR_RIM
		modulate = Color.WHITE
		_target_badge.visible = false
		_portrait.modulate = Color.WHITE

	_name_label.add_theme_color_override("font_color", COLOR_INK if alive else Color(0.35, 0.33, 0.32))
