extends Spatial

export (PackedScene) var enemy_scene

var enemies_remaining = 0
var enemies_alive = 0

onready var timer = $SpawnTimer
onready var spawn_points = get_parent().get_node("SpawnPoints").get_children()

func _ready():
	randomize()
	refresh_spawn_points()
	start_next_wave()

func refresh_spawn_points():
	var points = get_parent()\
		.get_node("SpawnPoints")\
		.get_children()
	
	spawn_points.clear()
	
	for p in points:
		if is_instance_valid(p):
			spawn_points.append(p)

func start_next_wave():
	GameManager.current_wave += 1
	
	enemies_remaining = 2 + int(ceil(GameManager.current_wave * 1.5))
	
	print("Wave", GameManager.current_wave)
	
	$SpawnTimer.start()

func _on_SpawnTimer_timeout():
	refresh_spawn_points()
	
	if enemies_remaining <= 0:
		$SpawnTimer.stop()
		return
	
	if spawn_points.size() == 0:
		push_error("Nenhum spawn point encontrado!")
		return
	
	var enemy = enemy_scene.instance()
	
	enemy.enemy_type = choose_enemy_type()
	
	enemy.setup_for_wave(
		GameManager.current_wave
	)
	
	enemy.connect(
		"enemy_died",
		self,
		"_on_enemy_died"
	)
	
	var spawn = spawn_points[
		randi() % spawn_points.size()
	]
	
	enemy.translation = spawn.global_transform.origin
	
	get_parent().add_child(enemy)
	
	enemies_remaining -= 1
	enemies_alive += 1

func _on_enemy_died():
	enemies_alive -= 1
	
	if enemies_alive <= 0 and enemies_remaining <= 0:
		start_next_wave()

func get_alive_count():
	return enemies_alive

func choose_enemy_type():
	if GameManager.current_wave <= 3:
		return "stan"
	elif GameManager.current_wave <= 6:
		var enemies = [
			"stan",
			"stan",
			"stan",
			"mike"
		]
		return enemies[
			randi() % enemies.size()
		]
	elif GameManager.current_wave <= 10:
		var enemies = [
			"stan",
			"stan",
			"mike",
			"mike",
			"george"
		]
		return enemies[
			randi() % enemies.size()
		]
	else:
		var enemies = [
			"stan",
			"stan",
			"stan",
			"mike",
			"mike",
			"george",
			"leela"
		]
		return enemies[
			randi() % enemies.size()
		]
