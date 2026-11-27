extends Node3D
## Aetheria: a skybox, a huge plain, and thumbstick locomotion for Meta Quest.
## Left thumbstick: smooth movement relative to where you look.
## Right thumbstick: 45 degree snap turn.
## Kirito avatar: headset -> head bone, controllers -> arm/hand bones.

const MOVE_SPEED := 4.0
const SNAP_ANGLE := 45.0
const DEADZONE := 0.25
const SNAP_RESET := 0.5

@onready var xr_origin: XROrigin3D = $XROrigin3D
@onready var xr_camera: XRCamera3D = $XROrigin3D/XRCamera3D
@onready var left_hand: XRController3D = $XROrigin3D/LeftHand
@onready var right_hand: XRController3D = $XROrigin3D/RightHand
@onready var sun: DirectionalLight3D = $Sun
@onready var kirito_avatar: Node3D = $XROrigin3D/KiritoAvatar

var _snap_ready := true


func _ready() -> void:
	sun.rotation_degrees = Vector3(-35.0, -30.0, 0.0)

	var xr_interface := XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("Aetheria: OpenXR initialized")
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		get_viewport().use_xr = true
	else:
		push_warning("Aetheria: OpenXR not initialized")
	
	# Initialize Kirito avatar with XR devices
	if kirito_avatar and kirito_avatar.has_method("_init_bones"):
		# The avatar script will auto-find skeleton and XR devices from parent
		# But we can also explicitly set them if needed
		pass
	
	# Debug: print bone names after a frame
	call_deferred("_debug_print_bones")


func _debug_print_bones() -> void:
	if kirito_avatar and kirito_avatar.has_method("print_bone_names"):
		kirito_avatar.print_bone_names()


func _physics_process(delta: float) -> void:
	_smooth_move(delta)
	_snap_turn()


func _smooth_move(delta: float) -> void:
	var input := left_hand.get_vector2("primary")
	if input.length() < DEADZONE:
		return

	var head_basis := xr_camera.global_transform.basis
	var forward := -head_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := head_basis.x
	right.y = 0.0
	right = right.normalized()

	xr_origin.global_position += (forward * input.y + right * input.x) * MOVE_SPEED * delta


func _snap_turn() -> void:
	var x := right_hand.get_vector2("primary").x
	if absf(x) < SNAP_RESET:
		_snap_ready = true
		return
	if not _snap_ready:
		return
	_snap_ready = false

	var angle := deg_to_rad(-signf(x) * SNAP_ANGLE)
	# Rotate the play space around the player's head so they turn in place.
	var pivot := xr_camera.global_position
	var rotation := Transform3D(Basis(Vector3.UP, angle), Vector3.ZERO)
	var around_head := Transform3D(Basis(), pivot) * rotation * Transform3D(Basis(), -pivot)
	xr_origin.global_transform = around_head * xr_origin.global_transform
