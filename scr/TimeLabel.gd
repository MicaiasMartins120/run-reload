extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(0.7, 0.85, 1.0))

func _process(delta):
	text = "TIME  %s" % HUDStyle.format_time(GameManager.survival_time)
