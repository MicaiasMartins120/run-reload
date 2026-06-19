extends Node

class_name HUDStyle

static func apply(label, color, outline_color = Color(0, 0, 0, 0.85)):
	label.add_color_override("font_color", color)
	label.add_color_override("font_color_shadow", outline_color)
	label.add_constant_override("shadow_offset_x", 2)
	label.add_constant_override("shadow_offset_y", 2)

static func format_time(seconds_value):
	var seconds = max(0, int(seconds_value))
	var minutes = int(seconds / 60)
	var remaining = seconds % 60

	return "%02d:%02d" % [minutes, remaining]

static func format_score(score):
	return "%06d" % max(0, int(score))

static func format_wave(wave):
	return "%02d" % max(0, int(wave))
