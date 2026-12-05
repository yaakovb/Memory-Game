class_name EffectResolver
extends Node

const HEAL_AMOUNT := 4
const ATTACK_BONUS := 1

signal effect_applied(description: String)

var _combat: Combat
var _selector: Selector


func setup(combat: Combat, selector: Selector) -> void:
	_combat = combat
	_selector = selector


func apply(effect_id: int) -> void:
	match effect_id:
		Tile.Effect.ATTACK:
			# Combat logs the hit itself, because only it knows what armor let through.
			_combat.damage_enemy(_combat.get_player_attack_damage())
		Tile.Effect.HEAL:
			_combat.heal_player(HEAL_AMOUNT)
			effect_applied.emit("Heal +%d" % HEAL_AMOUNT)
		Tile.Effect.SLOW:
			_combat.apply_slow()
			effect_applied.emit("Slow")
		Tile.Effect.SPEED:
			_selector.apply_speed()
			effect_applied.emit("Speed")
		Tile.Effect.UPGRADE:
			_combat.add_attack_bonus(ATTACK_BONUS)
			effect_applied.emit("Upgrade +%d" % ATTACK_BONUS)
