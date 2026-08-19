class_name Player extends CharacterBody3D


const JUMP_VELOCITY := 8.5
const MAX_IDLE_SPEED := 0.1
const MAX_WALK_SPEED := 3.5
const SPEED := 5.0

@onready var animation_tree : AnimationTree = $AnimationTree
@onready var camera_rig : SpringArm3D = $CameraRig
@onready var positional_sound_player : AudioStreamPlayer3D = $PositionalSoundPlayer


func _ready() -> void:
	State.player = self


func _physics_process(delta : float) -> void:
	State.check()
	State.update(delta)


class State:
	static var state := State
	static var player : Player
	static var direction : Vector3
	static var current_speed : float
	static var lean := 0.0

	static func check() -> void:
		calculate_velocity()
		current_speed = player.velocity.length()  # aka. magnitude
		if not player.is_on_floor():
			state = Falling
		elif Input.is_action_just_pressed(&"move_jump"):
			state = Jumping
		elif current_speed > MAX_WALK_SPEED:
			state = Running
		elif current_speed > MAX_IDLE_SPEED:
			state = Walking
		else:
			state = Idling

	static func calculate_velocity() -> void:
		var input2d := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
		direction = player.camera_rig.global_transform.basis * Vector3(input2d.x, 0, input2d.y)
		direction = Vector3(direction.x, 0, direction.z).normalized() * input2d.length()
		if direction:
			player.velocity.x = direction.x * SPEED
			player.velocity.z = direction.z * SPEED
			rotate_player()
		else:
			player.velocity.x = move_toward(player.velocity.x, 0, SPEED)
			player.velocity.z = move_toward(player.velocity.z, 0, SPEED)

	static func rotate_player() -> void:
		if direction.length() > 0:
			var yaw := atan2(-direction.x, -direction.z)
			yaw = lerp_angle(player.rotation.y, yaw, 0.25)
			player.rotation.y = yaw

	static func update(delta : float) -> void:
		state.update(delta)
		player.move_and_slide()


class Falling extends State:
	static func update(delta : float) -> void:
		player.velocity += player.get_gravity() * delta
		player.animation_tree.set(&"parameters/movement/transition_request", &"fall")


class Idling extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"idle")


class Jumping extends State:
	static func update(delta : float) -> void:
		player.velocity.y = JUMP_VELOCITY
		player.get_viewport().set_input_as_handled()


class Running extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"run")
		var new_lean := direction.dot(player.global_basis.x * 2.0)
		lean = lerpf(lean, new_lean, 0.3)
		player.animation_tree.set(&"parameters/run_lean/add_amount", lean)


class Walking extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"walk")
		var walk_speed := lerpf(0.19, 1.75, current_speed / MAX_WALK_SPEED)
		player.animation_tree.set(&"parameters/walk_speed/scale", walk_speed)
