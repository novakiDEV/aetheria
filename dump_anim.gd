extends SceneTree

func _init() -> void:
	var scene: PackedScene = load("res://kirito.fbx")
	var root := scene.instantiate()
	_walk(root, 0)
	root.free()
	quit()

func _walk(n: Node, d: int) -> void:
	var ind := "  ".repeat(d)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var skin_info := "skin=null"
		if mi.skin:
			skin_info = "skin binds=" + str(mi.skin.get_bind_count())
		print(ind + str(mi.name) + " " + skin_info + " skeleton_path=" + str(mi.skeleton))
		if mi.mesh:
			print(ind + "  surfaces=" + str(mi.mesh.get_surface_count()) + " aabb=" + str(mi.mesh.get_aabb()))
	if n is AnimationPlayer:
		var ap := n as AnimationPlayer
		print(ind + "AnimationPlayer libs=" + str(ap.get_animation_library_list()))
		for lib_name in ap.get_animation_library_list():
			var lib := ap.get_animation_library(lib_name)
			print(ind + "  lib '" + lib_name + "' anims=" + str(lib.get_animation_list()))
		for a in ap.get_animation_list():
			var anim := ap.get_animation(a)
			print(ind + "  anim '" + a + "' tracks=" + str(anim.get_track_count()) + " len=" + str(anim.length) + " loop=" + str(anim.loop_mode))
			for t in range(mini(anim.get_track_count(), 8)):
				print(ind + "    track " + str(t) + ": " + str(anim.track_get_path(t)) + " type=" + str(anim.track_get_type(t)))
	if n is Skeleton3D:
		print(ind + "SKELETON " + str(n.name) + " bones=" + str((n as Skeleton3D).get_bone_count()))
	if n is OmniLight3D or n is SpotLight3D:
		print(ind + str(n.name) + " (" + n.get_class() + ")")
	for c in n.get_children():
		_walk(c, d + 1)
