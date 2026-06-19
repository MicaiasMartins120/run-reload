extends Spatial

export(PackedScene) var loot_scene
export(float) var base_drop_chance = 0.45

func spawn_for_enemy(enemy_type, position, points):
	if loot_scene == null:
		return

	if randf() > _get_drop_chance(enemy_type, points):
		return

	var loot = loot_scene.instance()
	var loot_data = _choose_loot(enemy_type, points)

	loot.loot_type = loot_data["loot_type"]
	loot.amount = loot_data["amount"]
	loot.weapon_id = loot_data["weapon_id"]
	loot.buff_kind = loot_data["buff_kind"]
	loot.buff_value = loot_data["buff_value"]
	loot.buff_duration = loot_data["buff_duration"]

	get_parent().add_child(loot)
	loot.translation = position + Vector3.UP * 0.8

func _get_drop_chance(enemy_type, points):
	var chance = base_drop_chance

	match enemy_type:
		"stan":
			chance += 0.02
		"mike":
			chance += 0.05
		"george":
			chance += 0.08
		"leela":
			chance += 0.12

	chance += clamp(float(points) / 2000.0, 0.0, 0.18)

	return clamp(chance, 0.25, 0.85)

func _choose_loot(enemy_type, points):
	var roll = randf()
	var ammo_amount = _ammo_amount_for_enemy(enemy_type, points)

	if roll < 0.4:
		return {
			"loot_type": "ammo",
			"amount": ammo_amount,
			"weapon_id": "",
			"buff_kind": "",
			"buff_value": 1.0,
			"buff_duration": 0.0
		}

	if roll < 0.65:
		return {
			"loot_type": "health",
			"amount": _health_amount_for_enemy(enemy_type),
			"weapon_id": "",
			"buff_kind": "",
			"buff_value": 1.0,
			"buff_duration": 0.0
		}

	if roll < 0.85:
		return {
			"loot_type": "weapon",
			"amount": 0,
			"weapon_id": _choose_weapon_drop(),
			"buff_kind": "",
			"buff_value": 1.0,
			"buff_duration": 0.0
		}

	return {
		"loot_type": "buff",
		"amount": 0,
		"weapon_id": "",
		"buff_kind": _choose_buff_kind(),
		"buff_value": _choose_buff_value(enemy_type),
		"buff_duration": _choose_buff_duration(enemy_type)
	}

func _ammo_amount_for_enemy(enemy_type, points):
	match enemy_type:
		"stan":
			return 8
		"mike":
			return 12
		"george":
			return 15
		"leela":
			return 14

	return 10 + int(points / 100)

func _health_amount_for_enemy(enemy_type):
	match enemy_type:
		"stan":
			return 15
		"mike":
			return 20
		"george":
			return 25
		"leela":
			return 12

	return 15

func _choose_weapon_drop():
	var weapons = ["ar1", "smg", "shotgun", "sniper"]
	return weapons[randi() % weapons.size()]

func _choose_buff_kind():
	if randi() % 2 == 0:
		return "damage"
	return "fire_rate"

func _choose_buff_value(enemy_type):
	match enemy_type:
		"george":
			return 1.3
		"leela":
			return 1.35

	return 1.25

func _choose_buff_duration(enemy_type):
	match enemy_type:
		"george":
			return 12.0
		"leela":
			return 14.0

	return 10.0
