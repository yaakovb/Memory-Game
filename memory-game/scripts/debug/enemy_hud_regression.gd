extends SceneTree

## Headless checks for Enemy helpers the battle HUD / sidebar depends on.
## Does not open scenes or touch art — safe to run while UI redesign is in flight.
##
## Run from the Godot project root (`memory-game/`):
##   godot --headless --path . --script res://scripts/debug/enemy_hud_regression.gd
## Exit code 0 = pass, 1 = fail.

var _failures := 0


func _init() -> void:
	_run()
	quit(1 if _failures > 0 else 0)


func _run() -> void:
	print("[enemy_hud_regression] start")
	_test_special_names_and_countdown()
	_test_special_charge_disables_normal_swing()
	_test_armor_halving_and_label_flag()
	_test_assassin_strike_damage()
	_test_cleric_heal_action()
	_test_attack_progress_for_bars()
	_test_dead_enemy_stops_advance()
	if _failures == 0:
		print("[enemy_hud_regression] PASS")
	else:
		print("[enemy_hud_regression] FAIL (%d)" % _failures)


func _expect(cond: bool, message: String) -> void:
	if cond:
		return
	_failures += 1
	printerr("  FAIL: %s" % message)


func _make_tank() -> Enemy:
	var enemy := Enemy.new("Tank", 16, 1, 5.0)
	enemy.special = Enemy.Special.ARMOR
	enemy.attacks_until_special = 4
	enemy.armor_duration = 6.0
	return enemy


func _make_cleric() -> Enemy:
	var enemy := Enemy.new("Cleric", 10, 1, 5.5)
	enemy.special = Enemy.Special.HEAL
	enemy.attacks_until_special = 3
	enemy.heal_amount = 3
	return enemy


func _make_assassin() -> Enemy:
	var enemy := Enemy.new("Assassin", 8, 1, 4.0)
	enemy.special = Enemy.Special.STRIKE
	enemy.attacks_until_special = 5
	enemy.special_damage = 4
	return enemy


func _swing(enemy: Enemy, interval: float) -> Enemy.Action:
	return enemy.advance(interval, 1.0)


func _test_special_names_and_countdown() -> void:
	var tank := _make_tank()
	_expect(tank.special_name() == "Armor", "Tank special_name should be Armor")
	_expect(tank.attacks_before_special() == 4, "Tank starts with Armor after 4")
	_swing(tank, 5.0)
	_expect(tank.attacks_before_special() == 3, "Tank countdown decrements after a swing")
	_expect(not tank.is_charging_special(), "Tank should not charge special after first swing")

	var cleric := _make_cleric()
	_expect(cleric.special_name() == "Heal", "Cleric special_name should be Heal")
	_expect(cleric.attacks_before_special() == 3, "Cleric starts with Heal after 3")

	var assassin := _make_assassin()
	_expect(assassin.special_name() == "Strike", "Assassin special_name should be Strike")
	_expect(assassin.attacks_before_special() == 5, "Assassin starts with Strike after 5")


func _test_special_charge_disables_normal_swing() -> void:
	var tank := _make_tank()
	for _i in 4:
		var swing := _swing(tank, 5.0)
		_expect(swing.attack, "Tank pre-special beats should be normal attacks")
		_expect(swing.armor == false, "Tank should not raise armor on normal beats")
	_expect(tank.is_charging_special(), "Tank should charge Armor after 4 swings")
	_expect(tank.attacks_before_special() == 0, "Countdown is 0 while charging")

	var charge := _swing(tank, 5.0)
	_expect(not charge.attack, "Special beat must not also deal a normal attack")
	_expect(charge.armor, "Tank special should raise armor")
	_expect(tank.is_armored(), "Tank is_armored() true after Armor fires")
	_expect(not tank.is_charging_special(), "Charge clears after special fires")


func _test_armor_halving_and_label_flag() -> void:
	var tank := _make_tank()
	tank.armor_timer = 6.0
	_expect(tank.is_armored(), "Armor label flag follows armor_timer > 0")
	var dealt := tank.take_damage(3)
	_expect(dealt == 1, "Armored Tank: 3 damage becomes 1 (halve int, min 1)")
	_expect(tank.hp == 15, "Tank HP should be 15 after armored hit")


func _test_assassin_strike_damage() -> void:
	var assassin := _make_assassin()
	for _i in 5:
		_swing(assassin, 4.0)
	_expect(assassin.is_charging_special(), "Assassin charges Strike after 5 swings")
	var strike := _swing(assassin, 4.0)
	_expect(not strike.attack, "Strike beat is not a normal attack")
	_expect(strike.special_damage == 4, "Strike deals special_damage 4")


func _test_cleric_heal_action() -> void:
	var cleric := _make_cleric()
	for _i in 3:
		_swing(cleric, 5.5)
	_expect(cleric.is_charging_special(), "Cleric charges Heal after 3 swings")
	var heal := _swing(cleric, 5.5)
	_expect(not heal.attack, "Heal beat is not a normal attack")
	_expect(heal.heal == 3, "Cleric special heal amount is 3")


func _test_attack_progress_for_bars() -> void:
	var assassin := _make_assassin()
	assassin.timer = 2.0
	var progress := assassin.get_attack_progress(1.0)
	_expect(is_equal_approx(progress, 0.5), "Attack bar progress should be timer/interval (2/4=0.5)")
	assassin.timer = 4.0
	_expect(is_equal_approx(assassin.get_attack_progress(1.0), 1.0), "Progress clamps at 1.0")


func _test_dead_enemy_stops_advance() -> void:
	var tank := _make_tank()
	tank.hp = 0
	var action := _swing(tank, 5.0)
	_expect(not action.attack, "Dead enemy must not attack")
	_expect(not tank.is_charging_special(), "Dead enemy must not enter special charge")
	_expect(tank.get_attack_progress(1.0) >= 0.0, "Progress helper stays safe when dead")
