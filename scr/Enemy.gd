extends KinematicBody

signal enemy_died

const EnemyProjectileScene = preload("res://scenes/EnemyProjectile.tscn")

var health
var max_health
var speed
var attack_damage
var points

var attack_cooldown = 1.0
var attack_timer = 0.0

export(
	String,
	"george",
	"stan",
	"mike",
	"leela"
) var enemy_type = "stan"

var player = null
var attacking = false
var dead = false
var hit_reacting = false
var hit_reaction_lock = 0.0

var attack_type = "melee"
var attack_animation = "Punch"
var attack_range = 3.0
var attack_hit_delay = 0.3
var attack_wait_animation = true
var attack_move_during_attack = false

onready var death_sound = $DeathSound
var animation_player

func _ready():
	setup_enemy_type()
	
	var players = get_tree().get_nodes_in_group(
		"player"
	)
	
	if players.size() > 0:
		player = players[0]
	
	animation_player.play("Idle")

func _physics_process(delta):
	if dead:
		return

	attack_timer += delta
	hit_reaction_lock = max(0.0, hit_reaction_lock - delta)

	if player == null:
		return

	var direction = (
		player.global_transform.origin
		- global_transform.origin
	).normalized()

	if !attacking and !hit_reacting:
		if animation_player.current_animation != "Run":
			animation_player.play("Run")

	look_at(
		player.global_transform.origin,
		Vector3.UP
	)

	if !attacking or attack_move_during_attack:
		move_and_slide(
			direction * speed,
			Vector3.UP
		)
	else:
		move_and_slide(
			Vector3.ZERO,
			Vector3.UP
		)

	if attack_timer >= attack_cooldown:
		var distance = (
			global_transform.origin.distance_to(
				player.global_transform.origin
			)
		)

		if distance <= attack_range:
			if !attacking:
				perform_attack()


func perform_attack():
	attacking = true

	animation_player.play(
		attack_animation
	)

	yield(
		get_tree().create_timer(
			attack_hit_delay
		),
		"timeout"
	)

	apply_attack_damage()

	if attack_wait_animation:
		yield(
			animation_player,
			"animation_finished"
		)

	attacking = false
	attack_timer = 0


func apply_attack_damage():
	if dead:
		return

	if player == null:
		return

	match attack_type:
		"melee":
			var distance = (
				global_transform.origin.distance_to(
					player.global_transform.origin
				)
			)

			if distance <= attack_range:
				player.take_damage(
					attack_damage
				)

		"shoot":
			spawn_projectile()

		"special":

			# Implementaremos depois
			pass

func spawn_projectile():
	if player == null:
		return

	var projectile = EnemyProjectileScene.instance()
	var target_position = player.global_transform.origin + Vector3.UP * 1.2
	var spawn_position = global_transform.origin + Vector3.UP * 1.4
	spawn_position += -global_transform.basis.z * 2.0

	projectile.damage = attack_damage
	projectile.speed = 18.0

	var current_scene = get_tree().current_scene
	if current_scene:
		current_scene.add_child(projectile)
		projectile.global_transform.origin = spawn_position
		projectile.look_at(target_position, Vector3.UP)


func play_hit_reaction():
	if dead:
		return

	if attacking:
		if randf() > 0.01:
			return

	if hit_reaction_lock > 0.0:
		return

	hit_reacting = true
	hit_reaction_lock = 0.24

	if randi() % 2 == 0:
		animation_player.play("HitRecieve_1")
	else:
		animation_player.play("HitRecieve_2")

	yield(
		get_tree().create_timer(0.15),
		"timeout"
	)

	hit_reacting = false

func take_damage(amount):
	if dead:
		return
	
	play_hit_reaction()
	
	health -= amount

	print(
		"HP:",
		health
	)

	if health <= 0:
		die()


func die():
	if dead:
		return

	dead = true

	animation_player.play(
		"Death"
	)

	GameManager.add_score(
		points
	)

	spawn_loot()

	emit_signal(
		"enemy_died"
	)

	$CollisionShape.disabled = true
	death_sound.play()

	yield(
		animation_player,
		"animation_finished"
	)

	queue_free()

func spawn_loot():
	var loot_manager = get_tree().get_root().find_node(
		"LootManager",
		true,
		false
	)

	if loot_manager:
		loot_manager.spawn_for_enemy(
			enemy_type,
			global_transform.origin,
			points
		)


func setup_for_wave(wave):
	if max_health == null:
		setup_enemy_type()
	
	max_health += int(pow(wave, 1.1) * 3)
	health = max_health
	attack_damage += int(wave * 0.35)
	points += wave * 8


func setup_enemy_type():
	$Models/George.visible = false
	$Models/Stan.visible = false
	$Models/Mike.visible = false
	$Models/Leela.visible = false

	match enemy_type:
		"george":
			$Models/George.visible = true
			animation_player = $Models/George/AnimationPlayer
			max_health = 95
			speed = 2.1
			attack_damage = 20
			attack_animation = "Kick"
			attack_type = "melee"
			attack_range = 4
			attack_hit_delay = 0.45
			attack_cooldown = 1.25
			points = 220
		"stan":
			$Models/Stan.visible = true
			animation_player = $Models/Stan/AnimationPlayer
			max_health = 45
			speed = 3.5
			attack_damage = 8
			attack_animation = "Punch"
			attack_type = "melee"
			attack_range = 3
			attack_hit_delay = 0.3
			attack_cooldown = 0.95
			points = 90
		"mike":
			$Models/Mike.visible = true
			animation_player = $Models/Mike/AnimationPlayer
			max_health = 65
			speed = 4.5
			attack_damage = 12
			attack_animation = "Punch"
			attack_type = "melee"
			attack_range = 3
			attack_hit_delay = 0.25
			attack_cooldown = 0.85
			points = 130
		"leela":
			$Models/Leela.visible = true
			animation_player = $Models/Leela/AnimationPlayer
			max_health = 30
			speed = 3.1
			attack_damage = 6
			attack_animation = "Shoot"
			attack_type = "shoot"
			attack_range = 20
			attack_hit_delay = 0.22
			attack_cooldown = 1.4
			points = 170
