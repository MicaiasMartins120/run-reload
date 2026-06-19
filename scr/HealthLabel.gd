extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(0.4, 1.0, 0.45))

func _process(delta):
	var players = get_tree().get_nodes_in_group(
		"player"
	)
	
	if players.size() == 0:
		return

	var player = players[0]
	var health_ratio = 0.0

	if player.max_health > 0:
		health_ratio = float(player.health) / float(player.max_health)

	if health_ratio <= 0.25:
		HUDStyle.apply(self, Color(1.0, 0.35, 0.35))
	elif health_ratio <= 0.5:
		HUDStyle.apply(self, Color(1.0, 0.75, 0.3))
	else:
		HUDStyle.apply(self, Color(0.4, 1.0, 0.45))

	text = "HP  %d/%d" % [
		player.health,
		player.max_health
	]
