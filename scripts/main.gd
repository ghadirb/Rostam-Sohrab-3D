extends Node3D

const PlayerController = preload("res://scripts/player_controller.gd")
const RaiderController = preload("res://scripts/raider_controller.gd")
const MobileHUD = preload("res://scripts/mobile_hud.gd")

var player: CharacterBody3D
var raiders_defeated := 0
var objective_complete := false
var objective_label: Label
var message_label: Label

func _ready() -> void:
	_build_atmosphere()
	_build_landscape()
	_build_ruins_and_camp()
	player = PlayerController.new()
	player.name = "Rostam"
	player.position = Vector3(0, 0.15, 13)
	add_child(player)
	player.attack_hit.connect(_on_player_attack_hit)
	_spawn_raiders()
	_build_hud()
	_show_message("گذرگاه گرگ‌سنگ | پیام‌رسان کاروان ناپدید شده است")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_atmosphere() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.10, 0.17, 0.25)
	sky_mat.sky_horizon_color = Color(0.72, 0.48, 0.31)
	sky_mat.ground_bottom_color = Color(0.10, 0.09, 0.08)
	sky_mat.ground_horizon_color = Color(0.38, 0.28, 0.20)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.47, 0.43)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_color = Color(1.0, 0.76, 0.55)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, collision := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	parent.add_child(instance)
	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
		add_child(body)
	return instance

func _build_landscape() -> void:
	var earth := _mat(Color(0.31, 0.24, 0.17))
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(100, 100)
	var ground := MeshInstance3D.new()
	ground.mesh = ground_mesh
	ground.material_override = earth
	ground.position.y = -0.12
	add_child(ground)
	var ground_body := StaticBody3D.new()
	ground_body.position.y = -0.18
	var ground_shape := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(100, 0.3, 100)
	ground_shape.shape = floor_shape
	ground_body.add_child(ground_shape)
	add_child(ground_body)

	var rock_mat := _mat(Color(0.36, 0.34, 0.30))
	var ridge_mat := _mat(Color(0.24, 0.23, 0.22))
	for i in range(13):
		var side := -1.0 if i % 2 == 0 else 1.0
		var rock := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = randf_range(2.2, 4.8)
		mesh.height = mesh.radius * 1.2
		rock.mesh = mesh
		rock.material_override = ridge_mat if i % 3 == 0 else rock_mat
		rock.position = Vector3(side * randf_range(13, 23), randf_range(0.0, 1.0), -22 + i * 4.0)
		rock.scale = Vector3(randf_range(0.8, 1.8), randf_range(1.0, 2.0), randf_range(0.8, 1.4))
		add_child(rock)

	var scrub_mat := _mat(Color(0.19, 0.23, 0.13))
	for i in range(34):
		var shrub := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.55
		sm.height = 0.8
		shrub.mesh = sm
		shrub.material_override = scrub_mat
		shrub.position = Vector3(randf_range(-18, 18), 0.15, randf_range(-30, 20))
		shrub.scale = Vector3(randf_range(0.7, 1.5), randf_range(0.5, 1.1), randf_range(0.7, 1.4))
		add_child(shrub)

func _build_ruins_and_camp() -> void:
	var stone := _mat(Color(0.48, 0.39, 0.29))
	var dark_stone := _mat(Color(0.26, 0.23, 0.20))
	var cloth := _mat(Color(0.42, 0.12, 0.075))
	# Broken gate framing the route.
	_box(self, Vector3(1.0, 5.2, 1.0), Vector3(-5.0, 2.5, -12.0), stone)
	_box(self, Vector3(1.0, 5.2, 1.0), Vector3(5.0, 2.5, -12.0), stone)
	_box(self, Vector3(11.0, 0.9, 1.2), Vector3(0, 5.0, -12.0), dark_stone)
	_box(self, Vector3(0.6, 2.8, 0.5), Vector3(0, 1.2, -11.2), cloth)
	# Distant camp, lit by a warm fire.
	for x in [-7.0, 7.0]:
		_box(self, Vector3(4.0, 0.18, 3.2), Vector3(x, 0.15, -29.0), cloth)
		var pole := _box(self, Vector3(0.12, 2.8, 0.12), Vector3(x, 1.4, -29.0), dark_stone)
		pole.rotation.z = 0.04
	var fire := OmniLight3D.new()
	fire.position = Vector3(0, 1.2, -26)
	fire.light_color = Color(1.0, 0.34, 0.08)
	fire.light_energy = 2.4
	fire.omni_range = 9
	add_child(fire)
	var flame := MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.42
	flame.mesh = fm
	flame.material_override = _mat(Color(1.0, 0.30, 0.035), 0.4)
	flame.position = Vector3(0, 0.5, -26)
	add_child(flame)
	# A marker for the missing courier's last known position.
	var marker := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.48
	torus.outer_radius = 0.62
	marker.mesh = torus
	marker.material_override = _mat(Color(0.95, 0.68, 0.24), 0.3)
	marker.position = Vector3(0, 0.12, -32)
	marker.rotation.x = PI / 2
	add_child(marker)

func _spawn_raiders() -> void:
	for i in range(3):
		var raider := RaiderController.new()
		raider.position = Vector3(-5.0 + i * 5.0, 0.1, -4.0 - (i % 2) * 4.0)
		raider.target = player
		raider.name = "Raider_%d" % i
		add_child(raider)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)

	objective_label = Label.new()
	objective_label.text = "هدف: گذر از دروازه و پاک‌سازی راهزنان  |  ۰/۳"
	objective_label.position = Vector2(22, 18)
	objective_label.add_theme_font_size_override("font_size", 22)
	objective_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.72))
	root.add_child(objective_label)

	message_label = Label.new()
	message_label.position = Vector2(22, 55)
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.48))
	root.add_child(message_label)

	var help := Label.new()
	help.text = "WASD حرکت  •  کلیک راست + حرکت ماوس: چرخش دوربین  •  F: ضربه  •  Space: پرش  •  Shift: جاخالی"
	help.position = Vector2(22, 86)
	help.add_theme_font_size_override("font_size", 14)
	help.add_theme_color_override("font_color", Color(0.88, 0.84, 0.75))
	root.add_child(help)

	var hud := MobileHUD.new()
	layer.add_child(hud)
	hud.attack_pressed.connect(func(): Input.action_press("attack"); await get_tree().create_timer(0.16).timeout; Input.action_release("attack"))
	hud.jump_pressed.connect(func(): Input.action_press("jump"); await get_tree().create_timer(0.12).timeout; Input.action_release("jump"))
	hud.dodge_pressed.connect(func(): Input.action_press("dodge"); await get_tree().create_timer(0.22).timeout; Input.action_release("dodge"))

func _on_player_attack_hit(enemy: Node) -> void:
	if enemy.is_in_group("raider") and not enemy.is_queued_for_deletion():
		enemy.take_damage(1)
		if enemy.is_queued_for_deletion():
			raiders_defeated += 1
			objective_label.text = "هدف: پاک‌سازی گذرگاه  |  %d/3" % raiders_defeated
			if raiders_defeated >= 3:
				objective_complete = true
				_show_message("گذرگاه امن شد. ردّی از سهراب در اردوگاه پیدا می‌شود...")
				objective_label.text = "مرحلهٔ نخست تکمیل شد  |  به نشان طلایی اردوگاه نزدیک شو"

func _show_message(value: String) -> void:
	if message_label:
		message_label.text = value
	else:
		call_deferred("_show_message", value)
