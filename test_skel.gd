extends SceneTree

func _init() -> void:
	# --- skeleton convention test ---
	var skel := Skeleton3D.new()
	get_root().add_child(skel)
	skel.add_bone("root")
	skel.set_bone_rest(0, Transform3D(Basis(), Vector3(0, 5, 0)))
	print("pose default: ", skel.get_bone_pose(0))
	print("gpose default: ", skel.get_bone_global_pose(0))
	print("grest: ", skel.get_bone_global_rest(0))
	skel.reset_bone_pose(0)
	print("pose after reset: ", skel.get_bone_pose(0))
	print("gpose after reset: ", skel.get_bone_global_pose(0))

	# --- mesh format test ---
	var scene: PackedScene = load("res://kirito.fbx")
	var root := scene.instantiate()
	get_root().add_child(root)
	var mi := root.find_child("Body", true, false) as MeshInstance3D
	if mi and mi.mesh:
		var arrays := mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		print("Body verts: ", verts.size())
		print("has bones: ", arrays[Mesh.ARRAY_BONES] != null)
		print("has weights: ", arrays[Mesh.ARRAY_WEIGHTS] != null)
		print("has normals: ", arrays[Mesh.ARRAY_NORMAL] != null)
		print("has tangents: ", arrays[Mesh.ARRAY_TANGENT] != null)
		print("has uv: ", arrays[Mesh.ARRAY_TEX_UV] != null)
		print("index count: ", arrays[Mesh.ARRAY_INDEX].size() if arrays[Mesh.ARRAY_INDEX] != null else 0)
	quit()
