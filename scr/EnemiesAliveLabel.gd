extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(1.0, 0.55, 0.35))

func _process(delta):
	var manager = get_tree().get_root().find_node(
			"EnemyManager",
			true,
			false
		)

	if manager:
		text = "ENEMIES  %d" % manager.enemies_alive
