class_name EnemyHudRow
extends PanelContainer

## One enemy threat card in the battle sidebar. Display only — Combat owns rules.
## Art: res://assets/ui/enemies/ + res://assets/ui/hud/ (see assets/ui/README.md).

const ENEMIES_DIR := "res://assets/ui/enemies/"
const HUD_DIR := "res://assets/ui/hud/"
const PANEL_ENEMY := HUD_DIR + "panel-enemy-ninepatch.png"
const BADGE_ARMOR := HUD_DIR + "badge-armor.png"
const BAR_TRACK := HUD_DIR + "bar-track.png"
const BAR_HP := HUD_DIR + "bar-hp-fill.png"
const BAR_ATTACK := HUD_DIR + "bar-attack-fill.png"
const BAR_SPECIAL := HUD_DIR + "bar-special-fill.png"

const COLOR_INK := Color(0.118, 0.102, 0.094) # #1E1A18
const COLOR_MUTED := Color(0.35, 0.33, 0.32)
const COLOR_TARGET := Color(0.961, 0.824, 0.227) # #F5D23A
const NINE_PATCH_MARGIN := 32

## Flat fallbacks if a texture is missing.
const ATTACK_FILL := Color(0.929, 0.549, 0.122) # #ED8C1F
const SPECIAL_FILL := Color(0.247, 0.478, 0.949) # #3F7AF2
const HP_FILL := Color(0.82, 0.165, 0.165) # #D12A2A

@onready var _target_frame: Panel = $TargetFrame
@onready var _portrait: TextureRect = $Body/TopRow/PortraitStack/Portrait
@onready var _armor_badge: TextureRect = $Body/TopRow/PortraitStack/ArmorBadge
@onready var _name_label: Label = $Body/TopRow/Info/HeaderRow/NameLabel
@onready var _hp_value: Label = $Body/TopRow/Info/HPRow/HPValue
@onready var _hp_bar: ProgressBar = $Body/TopRow/Info/HPRow/HPBar
@onready var _attack_label: Label = $Body/AttackRow/AttackLabel
@onready var _attack_bar: ProgressBar = $Body/AttackRow/AttackBar
@onready var _special_label: Label = $Body/SpecialRow/Header/SpecialLabel
@onready var _special_badge: TextureRect = $Body/SpecialRow/Header/SpecialBadge
@onready var _special_bar: ProgressBar = $Body/SpecialRow/SpecialBar

var _enemy: Enemy
var _is_target := false
var _idle_portrait: Texture2D
var _hurt_portrait: Texture2D
var _dead_portrait: Texture2D
var _panel_idle: StyleBox
var _panel_target: StyleBox
var _track_style: StyleBox
var _hp_fill: StyleBox
var _attack_fill: StyleBox
var _special_fill: StyleBox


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
	_cache_portraits()
	_load_badges()
	_apply_bar_styles()
	_apply_chrome()
	refresh_hp()


func _ensure_styles() -> void:
	if _panel_idle == null:
		_panel_idle = _make_ninepatch(PANEL_ENEMY, 10, 8)
		if _panel_idle == null:
			var flat := StyleBoxFlat.new()
			flat.content_margin_left = 10
			flat.content_margin_top = 8
			flat.content_margin_right = 10
			flat.content_margin_bottom = 8
			flat.bg_color = Color(0.953, 0.929, 0.878)
			flat.set_border_width_all(3)
			flat.border_color = Color(0.227, 0.208, 0.188)
			flat.set_corner_radius_all(10)
			_panel_idle = flat
		_panel_target = _make_target_panel(_panel_idle)
		_ensure_target_frame()

	if _track_style == null:
		_track_style = _make_bar_style(BAR_TRACK, Color(0.85, 0.8, 0.72))
	if _hp_fill == null:
		_hp_fill = _make_bar_style(BAR_HP, HP_FILL)
	if _attack_fill == null:
		_attack_fill = _make_bar_style(BAR_ATTACK, ATTACK_FILL)
	if _special_fill == null:
		_special_fill = _make_bar_style(BAR_SPECIAL, SPECIAL_FILL)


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


func _make_target_panel(base: StyleBox) -> StyleBox:
	var highlighted := base.duplicate()
	if highlighted is StyleBoxTexture:
		(highlighted as StyleBoxTexture).modulate_color = Color(1.0, 0.9, 0.42)
		return highlighted
	if highlighted is StyleBoxFlat:
		var flat := highlighted as StyleBoxFlat
		flat.border_color = COLOR_TARGET
		flat.set_border_width_all(4)
		flat.bg_color = Color(1.0, 0.94, 0.7)
		return flat
	return highlighted


func _ensure_target_frame() -> void:
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color(0, 0, 0, 0)
	frame.border_color = COLOR_TARGET
	frame.set_border_width_all(4)
	frame.set_corner_radius_all(10)
	_target_frame.add_theme_stylebox_override("panel", frame)
	_target_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_frame.visible = false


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


func _apply_bar_styles() -> void:
	for bar in [_hp_bar, _attack_bar, _special_bar]:
		bar.add_theme_stylebox_override("background", _track_style)
	_hp_bar.add_theme_stylebox_override("fill", _hp_fill)
	_attack_bar.add_theme_stylebox_override("fill", _attack_fill)
	_special_bar.add_theme_stylebox_override("fill", _special_fill)


func _portrait_key() -> String:
	return _enemy.display_name.strip_edges().to_lower()


func _cache_portraits() -> void:
	var key := _portrait_key()
	_idle_portrait = _texture_from_png(ENEMIES_DIR + "portrait-%s.png" % key)
	_hurt_portrait = _texture_from_png(ENEMIES_DIR + "portrait-%s-hurt.png" % key)
	_dead_portrait = _texture_from_png(ENEMIES_DIR + "portrait-%s-dead.png" % key)
	_special_badge.texture = _texture_from_png(ENEMIES_DIR + "badge-special-%s.png" % key)


func _load_badges() -> void:
	_armor_badge.texture = _texture_from_png(BADGE_ARMOR)
	_armor_badge.visible = false
	_special_badge.visible = false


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
		_special_badge.visible = false
		_apply_chrome()
		return

	var progress := _enemy.get_attack_progress(slow_multiplier)
	var remaining := _enemy.get_attack_interval(slow_multiplier) * (1.0 - progress)
	var filling_special := _enemy.is_charging_special()

	if filling_special:
		_attack_bar.value = 0.0
		_special_bar.value = progress * 100.0
		_attack_label.text = "Attack"
		var special := _enemy.special_name()
		_special_label.text = "%s · %.1fs" % [special if special != "" else "Special", remaining]
		_special_badge.visible = _special_badge.texture != null
	else:
		_attack_bar.value = progress * 100.0
		_special_bar.value = 0.0
		_attack_label.text = "Attack · %.1fs" % remaining
		_special_badge.visible = false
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
		modulate = Color(1, 1, 1, 0.45)
		add_theme_stylebox_override("panel", _panel_idle)
		_target_frame.visible = false
		_portrait.texture = _dead_portrait if _dead_portrait != null else _idle_portrait
		_portrait.modulate = Color(0.75, 0.75, 0.75)
	elif _is_target:
		modulate = Color.WHITE
		add_theme_stylebox_override("panel", _panel_target)
		_target_frame.visible = true
		_portrait.texture = _pick_living_portrait()
		_portrait.modulate = Color.WHITE
	else:
		modulate = Color.WHITE
		add_theme_stylebox_override("panel", _panel_idle)
		_target_frame.visible = false
		_portrait.texture = _pick_living_portrait()
		_portrait.modulate = Color.WHITE

	_name_label.add_theme_color_override("font_color", COLOR_INK if alive else COLOR_MUTED)


func _pick_living_portrait() -> Texture2D:
	if _enemy != null and _enemy.hp < _enemy.max_hp and _hurt_portrait != null:
		return _hurt_portrait
	return _idle_portrait
