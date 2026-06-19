extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(1.0, 0.82, 0.3))

func _process(delta):
	text = "SCORE  %s" % HUDStyle.format_score(GameManager.score)
