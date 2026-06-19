extends KinematicBody

var speed = 5.0
var sprint_speed = 8.0
var gravity = -20.0
var jump_force = 8.0
var velocity = Vector3()

var ammo_timer = 0.0
var idle_timer = 0.0
var ammo_decay_progress = 0.0

var max_health = 100
var health = 100

var dead = false

var mouse_sensitivity = 0.003

onready var camera = $Camera
onready var weapon = $Camera/WeaponHolder/AR
onready var footstep_sounds = [
	$Footstep1,
	$Footstep2,
	$Footstep3
]

var current_footstep = 0
var footstep_timer = 0.0

func _ready():
	add_to_group("player")
	
	weapon.setup($Camera/RayCast)
	
	Input.set_mouse_mode(
		Input.MOUSE_MODE_CAPTURED
	)

func _input(event):
	if dead:
		return

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(
			camera.rotation.x,
			deg2rad(-80),
			deg2rad(80)
		)

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == BUTTON_WHEEL_UP:
			weapon.switch_weapon(-1)
		elif event.button_index == BUTTON_WHEEL_DOWN:
			weapon.switch_weapon(1)

	if event is InputEventKey and event.pressed and !event.echo:
		match event.scancode:
			KEY_1:
				weapon.select_weapon(0)
			KEY_2:
				weapon.select_weapon(1)
			KEY_3:
				weapon.select_weapon(2)
			KEY_4:
				weapon.select_weapon(3)

func _physics_process(delta):
	if Input.is_action_just_pressed("restart"):
		GameManager.reset()
		get_tree().paused = false
		get_tree().reload_current_scene()

	if dead:
		return

	handle_movement(delta)
	handle_weapon(delta)
	update_ammo(delta)
	update_ammo_decay(delta)
	update_footsteps(delta)

func handle_movement(delta):
	var direction = Vector3()

	if Input.is_action_pressed("move_forward"):
		direction -= transform.basis.z

	if Input.is_action_pressed("move_back"):
		direction += transform.basis.z

	if Input.is_action_pressed("move_left"):
		direction -= transform.basis.x

	if Input.is_action_pressed("move_right"):
		direction += transform.basis.x

	direction = direction.normalized()

	var current_speed = speed

	if Input.is_action_pressed("sprint"):
		current_speed = sprint_speed

	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	velocity.y += gravity * delta

	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_force

	velocity = move_and_slide(
		velocity,
		Vector3.UP
	)

func handle_weapon(delta):
	weapon.handle_input()

	var horizontal_speed = Vector2(
		velocity.x,
		velocity.z
	).length()

	weapon.update_bob(
		delta,
		horizontal_speed
	)

func update_ammo(delta):
	ammo_timer += delta

	if ammo_timer < 1.0:
		return

	var horizontal_speed = Vector2(
		velocity.x,
		velocity.z
	).length()

	if horizontal_speed > 7:
		weapon.add_ammo(3)
	elif horizontal_speed > 0.5:
		weapon.add_ammo(1)

	ammo_timer = 0.0

func update_ammo_decay(delta):
	var horizontal_speed = Vector2(
		velocity.x,
		velocity.z
	).length()

	if horizontal_speed > 0.1:
		idle_timer = 0.0
		ammo_decay_progress = 0.0
		return

	idle_timer += delta

	if idle_timer < 3.0:
		return

	if weapon.ammo <= 0:
		return

	var decay_rate = pow(
		(idle_timer - 3.0) / 5.0,
		2.0
	)

	ammo_decay_progress += decay_rate * delta

	while ammo_decay_progress >= 1.0:
		weapon.remove_ammo(1)
		ammo_decay_progress -= 1.0

func take_damage(amount):
	if dead:
		return

	health -= amount

	print("Vida:", health)

	if health <= 0:
		die()

func heal(amount):
	if dead:
		return

	health = min(
		max_health,
		health + amount
	)

func apply_loot(loot_type, amount = 0, weapon_id = "", buff_kind = "", buff_value = 1.0, buff_duration = 0.0):
	match loot_type:
		"ammo":
			weapon.add_ammo(amount)
		"health":
			heal(amount)
		"weapon":
			if weapon_id != "":
				weapon.apply_weapon_profile(weapon_id, true)
		"buff":
			if buff_kind == "damage":
				weapon.apply_damage_multiplier(buff_value, buff_duration)
			elif buff_kind == "fire_rate":
				weapon.apply_fire_rate_multiplier(buff_value, buff_duration)

func die():
	if dead:
		return

	dead = true

	var game_over = get_tree().get_root().find_node(
		"GameOverLabel",
		true,
		false
	)
	
	if game_over:
		game_over.visible = true
	
	get_tree().paused = true

func _process(delta):
	if Input.is_key_pressed(KEY_ESCAPE):
		Input.set_mouse_mode(
			Input.MOUSE_MODE_VISIBLE
		)

func play_footstep():
	var sound = footstep_sounds[current_footstep]
	sound.pitch_scale = rand_range(0.95, 1.05)
	sound.play()
	current_footstep = (current_footstep + 1) % footstep_sounds.size()

func update_footsteps(delta):
	if !is_on_floor():
		return
	
	var horizontal_speed = Vector2(
		velocity.x,
		velocity.z
	).length()

	if horizontal_speed <= 0.5:
		footstep_timer = 0
		return

	footstep_timer += delta

	var interval = lerp(
		0.5,
		0.25,
		clamp(horizontal_speed / sprint_speed, 0, 1)
	)

	if footstep_timer >= interval:
		play_footstep()
		footstep_timer = 0
