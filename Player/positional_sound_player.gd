extends AudioStreamPlayer3D


@onready var player : Player = $".."


func play_footstep_sound() -> void:
	var colliding_object : Object
	for i in player.get_slide_collision_count():
		var collision := player.get_slide_collision(i)
		if collision.get_normal() == player.get_floor_normal():
			colliding_object = collision.get_collider()
			if colliding_object is WorldMaterial:
				stream = (colliding_object as WorldMaterial).footstep_sound
				play()
				break
