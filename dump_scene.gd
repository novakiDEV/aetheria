extends SceneTree

func _init() -> void:
	print("=== kirito.fbx scene tree ===")
	var scene: PackedScene = load("res://kirito.fbx")
	if scene == null:
		print("FAILED TO LOAD kirito.fbx")
	else:
		var root := scene.instantiate()
		_dump(root, 0)
		root.free()

	print("=== main.tscn load check ===")
	var main: PackedScene = load("res://main.tscn")
	if main == null:
		print("FAILED TO LOAD main.tscn")
	else:
		var main_root := main.instantiate()
		print("main.tscn instantiated OK: " + main_root.name)
		_dump(main_root, 0)
		main_root.free()

	quit()

func _dump(node: Node, depth: int) -> void:
	var indent := "  ".repeat(depth)
	var line := indent + str(node.name) + " (" + node.get_class() + ")"
	if node is Node3D:
		var t := (node as Node3D).transform
		line += " pos=" + str(t.origin)
	print(line)
	if node is Skeleton3D:
		var skel := node as Skeleton3D
		for i in skel.get_bone_count():
			print(indent + "  bone %d: %s parent=%d" % [i, skel.get_bone_name(i), skel.get_bone_parent(i)])
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh:
			print(indent + "  mesh AABB: " + str(mi.mesh.get_aabb()))
		else:
			print(indent + "  mesh: null")
	for child in node.get_children():
		_dump(child, depth + 1)
