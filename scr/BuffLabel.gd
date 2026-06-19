extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(0.88, 0.5, 1.0))

func _process(delta):
	var players = get_tree().get_nodes_in_group("player")

	if players.size() == 0:
		HUDStyle.apply(self, Color(0.82, 0.82, 0.82))
		text = "BUFF  None"
		return

	var weapon = players[0].weapon
	text = weapon.get_buff_status_text()
	add_color_override("font_color", weapon.get_buff_status_color())
