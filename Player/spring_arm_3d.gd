class_name CameraRig extends SpringArm3D


const VERTICAL_CLAMP := Vector2(-60.0, 45.0)
#const CLAMP_HORIZONTAL := { "left": -160.0, "right": 160.0 }

@export var turn_rate : float #:= 150.0
@export var mouse_sensitivity : float #:= 0.07

var mouse_input := Vector2.ZERO
var look_input := Vector2.ZERO
var camera_rig_height := position.y

@onready var player : CharacterBody3D = get_parent()


#func _ready() -> void:
	#spring_length = ($Camera3D as Camera3D).position.z


func _physics_process(delta : float) -> void:
	position = player.position + Vector3(0, camera_rig_height, 0)
	look_input = Input.get_vector(&"view_left", &"view_right", &"view_up", &"view_down")
	look_input *= turn_rate * delta
	look_input += mouse_input
	rotation_degrees.x += look_input.y
	rotation_degrees.y += look_input.x
	rotation_degrees.x = clampf(rotation_degrees.x, VERTICAL_CLAMP.x, VERTICAL_CLAMP.y)
	#rotation_degrees.y = clampf(rotation_degrees.y, CLAMP_HORIZONTAL.left, CLAMP_HORIZONTAL.right)
	mouse_input = Vector2.ZERO
	look_input = Vector2.ZERO


func _unhandled_input(event : InputEvent) -> void:
	if (event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED):
		mouse_input = -1 * mouse_sensitivity * (event as InputEventMouseMotion).relative
