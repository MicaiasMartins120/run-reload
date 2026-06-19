extends Label

const HUDStyle = preload("res://scr/HUDStyle.gd")

func _ready():
	HUDStyle.apply(self, Color(0.35, 0.9, 1.0))

func _process(delta):
	var player = get_tree().get_nodes_in_group(
		"player"
	)
	
	if player.size() == 0:
		return

	var weapon = player[0].weapon
	var ammo_ratio = 0.0

	if weapon.max_ammo > 0:
		ammo_ratio = float(weapon.ammo) / float(weapon.max_ammo)

	if ammo_ratio <= 0.25:
		HUDStyle.apply(self, Color(1.0, 0.5, 0.3))
	elif ammo_ratio <= 0.5:
		HUDStyle.apply(self, Color(1.0, 0.8, 0.35))
	else:
		HUDStyle.apply(self, Color(0.35, 0.9, 1.0))

	text = "%s  %d/%d" % [
		weapon.weapon_name,
		weapon.ammo,
		weapon.max_ammo
	]
