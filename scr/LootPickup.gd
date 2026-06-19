extends Area

export(String, "ammo", "health", "weapon", "buff") var loot_type = "ammo"
export(int) var amount = 10
export(String) var weapon_id = "ar1"
export(String, "damage", "fire_rate") var buff_kind = "damage"
export(float) var buff_value = 1.25
export(float) var buff_duration = 10.0

var bob_time = 0.0
var start_height = 0.0

onready var mesh = $MeshInstance
onready var light = $OmniLight

func _ready():
	connect(
		"body_entered",
		self,
		"_on_body_entered"
	)

	start_height = translation.y
	_apply_visual_style()

func _process(delta):
	bob_time += delta
	rotation_degrees.y += 90 * delta
	translation.y = start_height + sin(bob_time * 3.0) * 0.12

func _on_body_entered(body):
	if body == null:
		return

	if !body.has_method("apply_loot"):
		return

	body.apply_loot(
		loot_type,
		amount,
		weapon_id,
		buff_kind,
		buff_value,
		buff_duration
	)

	queue_free()

func _apply_visual_style():
	var material = SpatialMaterial.new()
	material.flags_unshaded = true
	material.flags_use_point_size = true

	match loot_type:
		"ammo":
			material.albedo_color = Color(0.25, 0.85, 1.0)
			light.light_color = Color(0.25, 0.85, 1.0)
		"health":
			material.albedo_color = Color(0.3, 1.0, 0.35)
			light.light_color = Color(0.3, 1.0, 0.35)
		"weapon":
			material.albedo_color = Color(1.0, 0.78, 0.2)
			light.light_color = Color(1.0, 0.78, 0.2)
		"buff":
			material.albedo_color = Color(0.95, 0.35, 1.0)
			light.light_color = Color(0.95, 0.35, 1.0)

	mesh.material_override = material
