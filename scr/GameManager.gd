extends Node

var score = 0
var survival_time = 0

var current_wave = 0

func add_score(points):
	score += points
	
	print("Score:", score)

func _process(delta):
	survival_time += delta

func reset():
	score = 0
	survival_time = 0
	current_wave = 0
