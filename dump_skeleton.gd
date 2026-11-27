extends SceneTree

func _init() -> void:
	var scene: PackedScene = load("res://kirito.fbx")
	if scene == null:
		print("FAILED TO LOAD")
		quit()
		return
	var root := scene.instantiate()
	var skel: Skeleton3D = _find_skel(root)
	if skel == null:
		print("NO SKELETON FOUND")
		root.free()
		quit()
		return

	print("skeleton global transform: ", skel.global_transform)
	print("bone count: ", skel.get_bone_count())

	# pose vs rest convention
	for i in [0, 1, 2]:
		if i < skel.get_bone_count():
			print("bone %d %s" % [i, skel.get_bone_name(i)])
			print("  rest:  ", skel.get_bone_rest(i))
			print("  pose:  ", skel.get_bone_pose(i))
			print("  grest: ", skel.get_bone_global_rest(i))
			print("  gpose: ", skel.get_bone_global_pose(i))

	# find head/hand bones by keyword
	for i in skel.get_bone_count():
		var n := skel.get_bone_name(i).to_lower()
		if n.contains("head") or n.contains("hand") or n.contains("arm"):
			print("candidate bone %d: %s (parent %d)" % [i, skel.get_bone_name(i), skel.get_bone_parent(i)])

	# Test: set head bone pose to a known global transform and read back
	var head_idx := -1
	for i in skel.get_bone_count():
		if skel.get_bone_name(i).to_lower().contains("head"):
			head_idx = i
			break
	if head_idx >= 0:
		var parent_idx := skel.get_bone_parent(head_idx)
		var parent_global := Transform3D.IDENTITY
		if parent_idx >= 0:
			parent_global = skel.get_bone_global_pose(parent_idx)
		var target := Transform3D(Basis(), Vector3(0, 1.7, 0))
		var local := parent_global.affine_inverse() * target
		skel.set_bone_pose_position(head_idx, local.origin)
		skel.set_bone_pose_rotation(head_idx, local.basis.get_rotation_quaternion())
		print("head test: target=", target.origin, " got gpose=", skel.get_bone_global_pose(head_idx).origin)

	root.free()
	quit()

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var r := _find_skel(c)
		if r:
			return r
	return null
