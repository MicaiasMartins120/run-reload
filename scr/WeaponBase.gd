extends Spatial

class_name WeaponBase

export(String) var weapon_name = "Weapon"
export(int) var damage = 10
export(int) var max_ammo = 30
export(float) var fire_rate = 0.12
export(bool) var automatic = true
export(float) var recoil_strength = 0.1

var ammo = 0
var fire_timer = 0.0

var recoil = 0.0
var bob_time = 0.0

var ray = null
var current_weapon_id = "ar1"
var weapon_states = {}
var base_damage = 10
var base_fire_rate = 0.12
var damage_multiplier = 1.0
var fire_rate_multiplier = 1.0
var damage_buff_remaining = 0.0
var fire_rate_buff_remaining = 0.0

const WEAPON_PROFILES = {
	"ar1": {
		"display_name": "AR1",
		"model_node": "AR_1",
		"damage": 10,
		"max_ammo": 30,
		"fire_rate": 0.12,
		"automatic": true,
		"recoil_strength": 0.1
	},
	"smg": {
		"display_name": "SMG",
		"model_node": "SMG_1",
		"damage": 7,
		"max_ammo": 40,
		"fire_rate": 0.06,
		"automatic": true,
		"recoil_strength": 0.06
	},
	"shotgun": {
		"display_name": "Shotgun",
		"model_node": "Pistol_1",
		"damage": 22,
		"max_ammo": 12,
		"fire_rate": 0.45,
		"automatic": false,
		"recoil_strength": 0.18
	},
	"sniper": {
		"display_name": "Sniper",
		"model_node": "Sniper_1",
		"damage": 60,
		"max_ammo": 8,
		"fire_rate": 1.0,
		"automatic": false,
		"recoil_strength": 0.35
	}
}

const WEAPON_ORDER = ["ar1", "smg", "shotgun", "sniper"]

onready var light = $Muzzle/OmniLight
onready var empty_sound = $EmptySound

onready var hit_sounds = [
	$Hit1,
	$Hit2,
	$Hit3
]

onready var shoot_sounds = [
	$Shoot1,
	$Shoot2,
	$Shoot3
]

var current_sound = 0
var current_hit_sound = 0

func _ready():
	randomize()
	_initialize_weapon_states()
	apply_weapon_profile(current_weapon_id, true)

func _process(delta):
	fire_timer -= delta
	damage_buff_remaining = max(0.0, damage_buff_remaining - delta)
	fire_rate_buff_remaining = max(0.0, fire_rate_buff_remaining - delta)

	if damage_buff_remaining <= 0.0:
		damage_multiplier = 1.0

	if fire_rate_buff_remaining <= 0.0:
		fire_rate_multiplier = 1.0

	update_recoil(delta)
	_recalculate_effective_stats()

func handle_input():
	if automatic:
		if Input.is_action_pressed("shoot"):
			try_shoot()
	else:
		if Input.is_action_just_pressed("shoot"):
			try_shoot()

func try_shoot():
	if fire_timer > 0:
		return
	if ammo <= 0:
		on_empty()
		return

	shoot()

	fire_timer = fire_rate

func shoot():
	ammo -= 1
	_store_weapon_state()
	recoil = recoil_strength

	play_shot_sound()
	muzzle_flash()
	hit_scan()

func hit_scan():
	var target = ray.get_collider()

	if not target:
		return

	var enemy = target

	while enemy:
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage)
			on_hit(enemy)
			return
		enemy = enemy.get_parent()

func on_hit(enemy):
	play_hit_sound()

func on_empty():
	if empty_sound and !empty_sound.playing:
		empty_sound.play()

func add_ammo(amount):
	ammo = min(
		ammo + amount,
		max_ammo
	)
	_store_weapon_state()

func remove_ammo(amount):
	ammo = max(
		0,
		ammo - amount
	)
	_store_weapon_state()

func _initialize_weapon_states():
	for weapon_id in WEAPON_ORDER:
		if weapon_states.has(weapon_id):
			continue

		weapon_states[weapon_id] = {
			"ammo": WEAPON_PROFILES[weapon_id]["max_ammo"]
		}

func _store_weapon_state():
	if !weapon_states.has(current_weapon_id):
		return

	weapon_states[current_weapon_id]["ammo"] = ammo

func apply_weapon_profile(weapon_id, reset_ammo = false):
	if !WEAPON_PROFILES.has(weapon_id):
		return

	_store_weapon_state()

	current_weapon_id = weapon_id

	var profile = WEAPON_PROFILES[weapon_id]

	weapon_name = profile["display_name"]
	base_damage = profile["damage"]
	max_ammo = profile["max_ammo"]
	base_fire_rate = profile["fire_rate"]
	automatic = profile["automatic"]
	recoil_strength = profile["recoil_strength"]

	_initialize_weapon_states()
	_recalculate_effective_stats()

	if reset_ammo:
		weapon_states[weapon_id]["ammo"] = max_ammo

	ammo = clamp(
		int(weapon_states[weapon_id]["ammo"]),
		0,
		max_ammo
	)

	_show_weapon_model(profile["model_node"])

func _recalculate_effective_stats():
	damage = max(1, int(round(base_damage * damage_multiplier)))
	fire_rate = max(0.03, base_fire_rate / fire_rate_multiplier)

func apply_damage_multiplier(multiplier, duration):
	damage_multiplier = multiplier
	damage_buff_remaining = duration
	_recalculate_effective_stats()

func apply_fire_rate_multiplier(multiplier, duration):
	fire_rate_multiplier = multiplier
	fire_rate_buff_remaining = duration
	_recalculate_effective_stats()

func get_buff_status_text():
	var parts = []

	if damage_buff_remaining > 0.0:
		parts.append(
			"DMG x%.2f %ss" % [
				damage_multiplier,
				_format_buff_time(damage_buff_remaining)
			]
		)

	if fire_rate_buff_remaining > 0.0:
		parts.append(
			"ROF x%.2f %ss" % [
				fire_rate_multiplier,
				_format_buff_time(fire_rate_buff_remaining)
			]
		)

	if parts.size() == 0:
		return "BUFF  None"
	
	var result = ""

	for i in range(parts.size()):
		result += parts[i]
		
		if i < parts.size() - 1:
			result += " | "
	
	return "BUFF  " + result

func get_buff_status_color():
	if damage_buff_remaining > 0.0 and fire_rate_buff_remaining > 0.0:
		return Color(0.85, 0.45, 1.0)
	if damage_buff_remaining > 0.0:
		return Color(1.0, 0.78, 0.22)
	if fire_rate_buff_remaining > 0.0:
		return Color(0.35, 0.85, 1.0)
	return Color(0.82, 0.82, 0.82)

func _format_buff_time(time_left):
	return str(max(0, int(ceil(time_left))))

func switch_weapon(step):
	var current_index = WEAPON_ORDER.find(current_weapon_id)

	if current_index < 0:
		current_index = 0

	var next_index = current_index + step

	while next_index < 0:
		next_index += WEAPON_ORDER.size()

	next_index = next_index % WEAPON_ORDER.size()

	apply_weapon_profile(WEAPON_ORDER[next_index])

	return current_weapon_id

func select_weapon(slot_index):
	if slot_index < 0 or slot_index >= WEAPON_ORDER.size():
		return current_weapon_id

	apply_weapon_profile(WEAPON_ORDER[slot_index])

	return current_weapon_id

func _show_weapon_model(model_node_name):
	if !has_node("Model"):
		return

	for weapon_id in WEAPON_ORDER:
		var node_name = WEAPON_PROFILES[weapon_id]["model_node"]

		if has_node("Model/" + node_name):
			get_node("Model/" + node_name).visible = false

	if has_node("Model/" + model_node_name):
		get_node("Model/" + model_node_name).visible = true

func update_recoil(delta):
	translation.z = lerp(
		translation.z,
		-0.7,
		10 * delta
	)

	if recoil > 0:
		translation.z += recoil
		recoil *= 0.7

func update_bob(delta, horizontal_speed):
	if horizontal_speed > 0.1:
		bob_time += delta * 8
		translation.y = -0.3 + sin(bob_time) * 0.02
	else:
		translation.y = lerp(
			translation.y,
			-0.3,
			5 * delta
		)

func muzzle_flash():
	light.visible = true
	
	yield(
		get_tree().create_timer(0.03),
		"timeout"
	)

	light.visible = false

func play_shot_sound():
	if shoot_sounds.size() == 0:
		return

	var player = shoot_sounds[current_sound]

	player.pitch_scale = rand_range(
		0.97,
		1.03
	)

	player.play()

	current_sound = (current_sound + 1) % shoot_sounds.size()

func play_hit_sound():
	var player = hit_sounds[current_hit_sound]
	
	player.play()
	
	current_hit_sound = (current_hit_sound + 1)	% hit_sounds.size()

func setup(raycast):
	ray = raycast

func equip():
	visible = true

func unequip():
	visible = false
