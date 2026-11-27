extends SceneTree

func _init() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.12, 0.14, 0.18)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = env
	get_root().add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -30, 0)
	sun.light_energy = 1.6
	get_root().add_child(sun)

	var scene: PackedScene = load("res://kirito.fbx")
	var model := scene.instantiate()
	var s := 1.72 / 72.32
	model.scale = Vector3.ONE * s
	get_root().add_child(model)

	var cam := Camera3D.new()
	cam.fov = 45.0
	get_root().add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.0, 2.6), Vector3(0, 0.9, 0), Vector3.UP)
	cam.current = true

	await process_frame
	await process_frame
	var img := get_root().get_texture().get_image()
	img.save_png("res://preview_front.png")

	model.rotation_degrees.y = 180.0
	await process_frame
	await process_frame
	img = get_root().get_texture().get_image()
	img.save_png("res://preview_back.png")

	print("saved previews")
	quit()
