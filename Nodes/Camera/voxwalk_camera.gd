extends Camera3D
class_name VoxwalkCamera

const CAMERA_MOVE_SPEED : float = 10.0
const CAMERA_TURN_SPEED : float = 5.0
const CAMERA_MOUSE_SENSITIVITY : float = 0.5

const CAMERA_DEFAULT_POSITION : Vector3 = Vector3(2.5, 2.0, 1.5)
const CAMERA_DEFAULT_ROTATION : Vector3 = Vector3(deg_to_rad(-30.0), deg_to_rad(45.0), deg_to_rad(0.0))


@export var invert_x_looking : bool = true
@export var invert_y_looking : bool = false

var mouse_rotating : bool = false
var previous_mouse_position : Vector2
var next_mouse_position : Vector2


func _process(delta: float) -> void:
	_check_xz_movement(delta)
	_check_y_movement(delta)
	_check_looking(delta)
	
	if (Input.is_action_just_pressed("Camera Alternative Control")):
		mouse_rotating = true
		previous_mouse_position = get_viewport().get_mouse_position()
	if (Input.is_action_just_released("Camera Alternative Control")):
		mouse_rotating = false
	
	if mouse_rotating:
		_check_mouse_looking(delta)


func _check_mouse_looking(delta : float) -> void:
	# Code adapted from https://youtu.be/fMC9JWg4BMk?si=3k6JFYgAyv0tx9bK
	next_mouse_position = get_viewport().get_mouse_position()
	rotate_y(
		(next_mouse_position.x - previous_mouse_position.x)
		* CAMERA_MOUSE_SENSITIVITY
		* delta
	)
	rotate_z(
		-
		(next_mouse_position.y - previous_mouse_position.y)
		* CAMERA_MOUSE_SENSITIVITY
		* delta
	)
	previous_mouse_position = next_mouse_position
	


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if Input.is_action_pressed("Reset Camera"):
			_reset_camera()
		
		if Input.is_action_just_pressed("Camera Snap to X"):
			_snap_to_axis("x")
		
		if Input.is_action_just_pressed("Camera Snap to Y"):
			_snap_to_axis("y")
		
		if Input.is_action_just_pressed("Camera Snap to Z"):
			_snap_to_axis("z")


func _snap_to_axis(axis : String):
	# X-Axis
	if axis == "x":
		if rotation.x == deg_to_rad(90):
			rotation.x = deg_to_rad(180)
		else:
			rotation.x = deg_to_rad(90)
	
	# Y-Axis
	elif axis == "y":
		if rotation.y == deg_to_rad(90):
			rotation.y = deg_to_rad(180)
		else:
			rotation.y = deg_to_rad(90)
	
	# Z-Axis
	elif axis == "z":
		if rotation.z == deg_to_rad(90):
			rotation.z = deg_to_rad(180)
		else:
			rotation.z = deg_to_rad(90)


func _reset_camera() -> void:
	position = CAMERA_DEFAULT_POSITION
	rotation = CAMERA_DEFAULT_ROTATION


func _check_looking(delta : float) -> void:
	var invert_x : float = 1
	if invert_x_looking:
		invert_x = -1
	
	var invert_y : float = 1
	if invert_y_looking:
		invert_y = -1
	
	var new_direction : Vector2 = Input.get_vector("Camera Look Left", "Camera Look Right", "Camera Look Up", "Camera Look Down")
	
	self.rotation.x += new_direction.y * CAMERA_TURN_SPEED * delta * invert_x
	self.rotation.y -= new_direction.x * CAMERA_TURN_SPEED * delta * invert_y


func _check_y_movement(delta : float) -> void:
	if Input.is_action_pressed("Camera Move Y Up"):
		position.y += CAMERA_MOVE_SPEED * delta
	
	if Input.is_action_pressed("Camera Move Y Down"):
		position.y -= CAMERA_MOVE_SPEED * delta


func _check_xz_movement(delta : float) -> void:
	var new_direction : Vector2 = Input.get_vector("Camera Move Left", "Camera Move Right", "Camera Move Forward", "Camera Move Backwards")
	
	self.position.x += new_direction.x * CAMERA_MOVE_SPEED * delta
	self.position.z += new_direction.y * CAMERA_MOVE_SPEED * delta
