class_name Player extends CharacterBody3D


const JUMP_VELOCITY := 8.5
const MAX_IDLE_SPEED := 0.1
const MAX_WALK_SPEED := 3.5
const SPEED := 5.0

@onready var animation_tree : AnimationTree = $AnimationTree
@onready var camera_rig : SpringArm3D = $CameraRig


func _ready() -> void:
	State.player = self


func _physics_process(delta : float) -> void:
	State.update(delta)


class State:
	static var state := Idling
	static var player : Player
	static var direction : Vector3
	static var horizontal_speed : float
	static var lean := 0.0
	static var timer : SceneTreeTimer

	static func process_input() -> void:
		var input2d := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
		direction = player.camera_rig.global_transform.basis * Vector3(input2d.x, 0, input2d.y)
		direction = Vector3(direction.x, 0, direction.z).normalized() * input2d.length()

	static func move_direction() -> void:
		if direction:
			player.velocity.x = direction.x * SPEED
			player.velocity.z = direction.z * SPEED
			# Rotate player
			#if direction.length() > 0:
			var yaw := atan2(-direction.x, -direction.z)
			yaw = lerp_angle(player.rotation.y, yaw, 0.25)
			player.rotation.y = yaw
		else:
			player.velocity.x = move_toward(player.velocity.x, 0, SPEED)
			player.velocity.z = move_toward(player.velocity.z, 0, SPEED)

		horizontal_speed = Vector2(player.velocity.x, player.velocity.z).length()  # aka. magnitude

	static func update(delta : float) -> void:
		process_input()
		state.update(delta)
		player.move_and_slide()


class Falling extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"fall")
		player.velocity += player.get_gravity() * delta
		if not timer: timer = player.get_tree().create_timer(1.0)
		# Check state
		if player.is_on_floor():
			if not timer.time_left:
				state = Rolling if horizontal_speed > MAX_WALK_SPEED else Landing
			else: state = Idling
			timer = null


class Idling extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"idle")
		move_direction()
		# Check state
		if not player.is_on_floor(): state = Falling
		elif Input.is_action_just_pressed(&"move_jump"): state = Jumping
		elif horizontal_speed > MAX_IDLE_SPEED: state = Walking


class Jumping extends State:
	static func update(delta : float) -> void:
		player.velocity.y = JUMP_VELOCITY
		move_direction()
		# Check state
		if not player.is_on_floor(): state = Falling


class Landing extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"land")
		if not timer: timer = player.get_tree().create_timer(0.7)
		player.velocity = Vector3.ZERO
		# Check state
		if not timer.time_left:
			state = Idling
			timer = null


class Rolling extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"roll")
		if not timer: timer = player.get_tree().create_timer(0.8)
		# Check state
		if not timer.time_left:
			state = Idling
			timer = null


class Running extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"run")
		var new_lean := direction.dot(player.global_basis.x * 2.0)
		lean = lerpf(lean, new_lean, 0.3)
		player.animation_tree.set(&"parameters/run_lean/add_amount", lean)
		move_direction()
		# Check state
		if not player.is_on_floor(): state = Falling
		elif Input.is_action_just_pressed(&"move_jump"): state = Jumping
		elif horizontal_speed <= MAX_WALK_SPEED: state = Walking


class Walking extends State:
	static func update(delta : float) -> void:
		player.animation_tree.set(&"parameters/movement/transition_request", &"walk")
		var walk_speed := lerpf(0.19, 1.75, horizontal_speed / MAX_WALK_SPEED)
		player.animation_tree.set(&"parameters/walk_speed/scale", walk_speed)
		move_direction()
		# Check state
		if not player.is_on_floor(): state = Falling
		elif Input.is_action_just_pressed(&"move_jump"): state = Jumping
		elif horizontal_speed > MAX_WALK_SPEED: state = Running
		elif horizontal_speed <= MAX_IDLE_SPEED: state = Idling
