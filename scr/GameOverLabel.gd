extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(1.0, 0.25, 0.25))
	text = "GAME OVER\nPRESS R TO RESTART"
	align = ALIGN_CENTER
	valign = VALIGN_CENTER
	autowrap = true
	set("custom_colors/font_color_shadow", Color(0, 0, 0, 0.95))
