extends KinematicBody

export(float) var speed = 18.0
export(int) var damage = 8
export(float) var lifetime = 4.0

var velocity = Vector3()

func _physics_process(delta):
	lifetime -= delta

	if lifetime <= 0:
		queue_free()
		return

	velocity = -global_transform.basis.z * speed

	var collision = move_and_collide(velocity * delta)

	if collision:
		var target = collision.collider

		if target and target.has_method("take_damage"):
			target.take_damage(damage)

		queue_free()
