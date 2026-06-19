extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(0.95, 0.55, 1.0))

func _process(delta):
	text = "WAVE  %s" % HUDStyle.format_wave(GameManager.current_wave)
