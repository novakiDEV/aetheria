extends Node3D
class_name KiritoAvatar

## Kirito XR Avatar: maps headset/controllers to skeleton bones.
## Works with any humanoid rig by searching for common bone names.

@export var skeleton: Skeleton3D
@export var xr_origin: XROrigin3D
@export var xr_camera: XRCamera3D
@export var left_hand: XRController3D
@export var right_hand: XRController3D

# Bone name candidates (ordered by priority)
const HEAD_BONES = ["Head", "head", "Head_JNT", "Neck", "neck"]
const LEFT_ARM_BONES = ["LeftArm", "left_arm", "LeftArm_JNT", "L_Arm", "LArm"]
const RIGHT_ARM_BONES = ["RightArm", "right_arm", "RightArm_JNT", "R_Arm", "RArm"]
const LEFT_FOREARM_BONES = ["LeftForeArm", "left_forearm", "LeftForeArm_JNT", "L_Forearm", "LForearm"]
const RIGHT_FOREARM_BONES = ["RightForeArm", "right_forearm", "RightForeArm_JNT", "R_Forearm", "RForearm"]
const LEFT_HAND_BONES = ["LeftHand", "left_hand", "LeftHand_JNT", "L_Hand", "LHand"]
const RIGHT_HAND_BONES = ["RightHand", "right_hand", "RightHand_JNT", "R_Hand", "RHand"]
const LEFT_HAND_IK_BONES = ["LeftHandIK", "left_hand_ik", "L_HandIK", "LeftWrist", "left_wrist"]
const RIGHT_HAND_IK_BONES = ["RightHandIK", "right_hand_ik", "R_HandIK", "RightWrist", "right_wrist"]

var head_bone_idx: int = -1
var left_arm_bone_idx: int = -1
var right_arm_bone_idx: int = -1
var left_forearm_bone_idx: int = -1
var right_forearm_bone_idx: int = -1
var left_hand_bone_idx: int = -1
var right_hand_bone_idx: int = -1
var left_hand_ik_bone_idx: int = -1
var right_hand_ik_bone_idx: int = -1

var _bone_rest_poses: Dictionary = {}
var _initialized: bool = false


func _ready() -> void:
	if not skeleton:
		# Search recursively in case skeleton is nested in instanced FBX scene
		skeleton = find_child("Skeleton3D", true) as Skeleton3D
	if not xr_origin:
		xr_origin = get_parent() as XROrigin3D
	if xr_origin:
		if not xr_camera:
			xr_camera = xr_origin.find_child("XRCamera3D") as XRCamera3D
		if not left_hand:
			left_hand = xr_origin.find_child("LeftHand") as XRController3D
		if not right_hand:
			right_hand = xr_origin.find_child("RightHand") as XRController3D
	
	_init_bones()


func _init_bones() -> void:
	if not skeleton:
		push_error("KiritoAvatar: No Skeleton3D found!")
		return
	
	head_bone_idx = _find_bone(HEAD_BONES)
	left_arm_bone_idx = _find_bone(LEFT_ARM_BONES)
	right_arm_bone_idx = _find_bone(RIGHT_ARM_BONES)
	left_forearm_bone_idx = _find_bone(LEFT_FOREARM_BONES)
	right_forearm_bone_idx = _find_bone(RIGHT_FOREARM_BONES)
	left_hand_bone_idx = _find_bone(LEFT_HAND_BONES)
	right_hand_bone_idx = _find_bone(RIGHT_HAND_BONES)
	left_hand_ik_bone_idx = _find_bone(LEFT_HAND_IK_BONES)
	right_hand_ik_bone_idx = _find_bone(RIGHT_HAND_IK_BONES)
	
	# Store rest poses for offset calculations
	for i in range(skeleton.get_bone_count()):
		_bone_rest_poses[i] = skeleton.get_bone_rest(i)
	
	_initialized = true
	print("KiritoAvatar: Initialized bone mapping")
	print("  Head: %d, LArm: %d, RArm: %d, LForearm: %d, RForearm: %d" % [
		head_bone_idx, left_arm_bone_idx, right_arm_bone_idx,
		left_forearm_bone_idx, right_forearm_bone_idx
	])
	print("  LHand: %d, RHand: %d, LHandIK: %d, RHandIK: %d" % [
		left_hand_bone_idx, right_hand_bone_idx,
		left_hand_ik_bone_idx, right_hand_ik_bone_idx
	])


func _find_bone(names: Array[String]) -> int:
	if not skeleton:
		return -1
	for name in names:
		var idx = skeleton.find_bone(name)
		if idx >= 0:
			return idx
	return -1


func _physics_process(delta: float) -> void:
	if not _initialized:
		return
	
	_update_head()
	_update_arms()


func _update_head() -> void:
	if head_bone_idx < 0 or not xr_camera:
		return
	
	# Get headset transform in world space
	var head_xform = xr_camera.global_transform
	
	# Convert to skeleton local space
	var skel_xform = skeleton.global_transform.affine_inverse() * head_xform
	
	# Apply to head bone (with rest pose offset)
	var rest = _bone_rest_poses[head_bone_idx]
	var pose = rest * skel_xform
	skeleton.set_bone_pose_position(head_bone_idx, pose.origin)
	skeleton.set_bone_pose_rotation(head_bone_idx, pose.basis.get_rotation_quaternion())


func _update_arms() -> void:
	# Left arm/hand
	if left_hand:
		_update_limb(left_hand, left_arm_bone_idx, left_forearm_bone_idx, 
			left_hand_bone_idx, left_hand_ik_bone_idx, true)
	
	# Right arm/hand
	if right_hand:
		_update_limb(right_hand, right_arm_bone_idx, right_forearm_bone_idx,
			right_hand_bone_idx, right_hand_ik_bone_idx, false)


func _update_limb(controller: XRController3D, 
	arm_idx: int, forearm_idx: int, hand_idx: int, hand_ik_idx: int, is_left: bool) -> void:
	
	if arm_idx < 0 and forearm_idx < 0 and hand_idx < 0 and hand_ik_idx < 0:
		return
	
	# Get controller transform in world space
	var ctrl_xform = controller.global_transform
	
	# Convert to skeleton local space
	var skel_xform = skeleton.global_transform.affine_inverse() * ctrl_xform
	
	# For hands, we typically want to drive the hand IK or hand bone directly
	# The arm/forearm can be driven by IK or simple rotation copy
	
	if hand_ik_idx >= 0:
		var rest = _bone_rest_poses[hand_ik_idx]
		var pose = rest * skel_xform
		skeleton.set_bone_pose_position(hand_ik_idx, pose.origin)
		skeleton.set_bone_pose_rotation(hand_ik_idx, pose.basis.get_rotation_quaternion())
	elif hand_idx >= 0:
		var rest = _bone_rest_poses[hand_idx]
		var pose = rest * skel_xform
		skeleton.set_bone_pose_position(hand_idx, pose.origin)
		skeleton.set_bone_pose_rotation(hand_idx, pose.basis.get_rotation_quaternion())
	
	# For forearm/arm, we can do simple rotation tracking
	# This is a simplified approach; full IK would be better
	if forearm_idx >= 0:
		var rest = _bone_rest_poses[forearm_idx]
		# Only apply rotation, keep position from rest
		var rot = skel_xform.basis.get_rotation_quaternion()
		skeleton.set_bone_pose_rotation(forearm_idx, rot)
	
	if arm_idx >= 0:
		var rest = _bone_rest_poses[arm_idx]
		var rot = skel_xform.basis.get_rotation_quaternion()
		skeleton.set_bone_pose_rotation(arm_idx, rot)


# Call this to debug bone names
func print_bone_names() -> void:
	if not skeleton:
		return
	for i in range(skeleton.get_bone_count()):
		print("Bone %d: %s (parent: %d)" % [i, skeleton.get_bone_name(i), skeleton.get_bone_parent(i)])