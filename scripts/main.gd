extends Node3D

const PlayerController = preload("res://scripts/player_controller.gd")
const RaiderController = preload("res://scripts/raider_controller.gd")
const MobileHUD = preload("res://scripts/mobile_hud.gd")

const CLUE_POSITION := Vector3(0, 0.0, -32.0)
const REQUIRED_RAIDERS := 3

var player: CharacterBody3D
var raiders_defeated := 0
var raiders_cleared := false
var clue_found := false
var saved_chapter_complete := false
var objective_label: Label
var message_label: Label
var mobile_hud
var clue_marker: MeshInstance3D
var camp_fire_light: OmniLight3D
var camp_flame: MeshInstance3D
var ambience_time := 0.0
var message_timer := 0.0
var title_overlay: Control
var title_layer: CanvasLayer
var hud_layer: CanvasLayer

func _ready() -> void:
	_build_atmosphere()
	_build_landscape()
	_build_ruins_and_camp()
	player = PlayerController.new()
	player.name = "Rostam"
	player.position = Vector3(0, 0.15, 13)
	add_child(player)
	player.connect("attack_hit", Callable(self, "_on_player_attack_hit"))
	_spawn_raiders()
	_build_hud()
	_build_title_screen()
	var saved_progress := ConfigFile.new()
	if saved_progress.load("user://progress.cfg") == OK:
		saved_chapter_complete = bool(saved_progress.get_value("story", "chapter_1_complete", false))
	if saved_chapter_complete:
		_show_message("پیشرفت فصل نخست از بازی قبلی ذخیره شده است؛ می‌توانی برای تمرین دوباره این فصل را بازی کنی.")
	else:
		_show_message("گذرگاه گرگ‌سنگ | پیام‌رسان کاروان ناپدید شده است")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_title_screen() -> void:
	# Keep the world visible as a cinematic backdrop, but do not start combat until Play is tapped.
	player.set_physics_process(false)
	for enemy in get_tree().get_nodes_in_group("raider"):
		enemy.set_physics_process(false)
	mobile_hud.visible = false
	_set_hud_visible(false)
	title_layer = CanvasLayer.new()
	title_layer.layer = 100
	add_child(title_layer)
	title_overlay = Control.new()
	title_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	title_layer.add_child(title_overlay)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.025, 0.035, 0.055, 0.78)
	title_overlay.add_child(shade)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-260, -170)
	panel.size = Vector2(520, 340)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.075, 0.09, 0.11, 0.96)
	panel_style.border_color = Color(0.68, 0.43, 0.19, 0.95)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 24
	panel_style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", panel_style)
	title_overlay.add_child(panel)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 18)
	panel.add_child(column)
	var title := Label.new()
	title.text = "رُستَم و سُهراب"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color(0.96, 0.78, 0.46))
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "گذرگاه گرگ‌سنگ  |  فصل نخست"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 21)
	subtitle.add_theme_color_override("font_color", Color(0.88, 0.84, 0.76))
	column.add_child(subtitle)
	var description := Label.new()
	description.text = "در نقش رستم، راه گذرگاه را از دست راهزنان آزاد کن و سرنخ پهلوان جوان را بیاب."
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 17)
	description.add_theme_color_override("font_color", Color(0.76, 0.77, 0.76))
	column.add_child(description)
	var start_button := Button.new()
	start_button.text = "شروع ماجراجویی"
	start_button.custom_minimum_size = Vector2(250, 58)
	start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_button.add_theme_font_size_override("font_size", 22)
	start_button.pressed.connect(_start_game)
	column.add_child(start_button)
	var hint := Label.new()
	hint.text = "حرکت، مبارزه و کشف رازهای شاهنامه"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.65, 0.64, 0.60))
	column.add_child(hint)

func _start_game() -> void:
	if is_instance_valid(title_layer):
		title_layer.queue_free()
	_set_hud_visible(true)
	player.set_physics_process(true)
	for enemy in get_tree().get_nodes_in_group("raider"):
		enemy.set_physics_process(true)
	mobile_hud.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _set_hud_visible(value: bool) -> void:
	if is_instance_valid(hud_layer):
		hud_layer.visible = value

func _process(delta: float) -> void:
	ambience_time += delta
	if is_instance_valid(camp_fire_light):
		camp_fire_light.light_energy = 2.15 + sin(ambience_time * 8.0) * 0.22 + sin(ambience_time * 13.0) * 0.09
	if is_instance_valid(camp_flame):
		camp_flame.scale = Vector3(1.0, 1.0 + sin(ambience_time * 9.0) * 0.10, 1.0)
	if message_timer > 0.0:
		message_timer = maxf(0.0, message_timer - delta)
		if message_timer == 0.0 and is_instance_valid(message_label) and not clue_found:
			message_label.text = ""
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if clue_found and Input.is_action_just_pressed("restart"):
		_restart_chapter()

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

func _mat(color: Color, roughness := 0.9, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	parent.add_child(instance)
	return instance

func _build_landscape() -> void:
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(100, 100)
	var ground := MeshInstance3D.new()
	ground.mesh = ground_mesh
	ground.material_override = _mat(Color(0.31, 0.24, 0.17))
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
		var shrub_mesh := SphereMesh.new()
		shrub_mesh.radius = 0.55
		shrub_mesh.height = 0.8
		shrub.mesh = shrub_mesh
		shrub.material_override = scrub_mat
		shrub.position = Vector3(randf_range(-18, 18), 0.15, randf_range(-30, 20))
		shrub.scale = Vector3(randf_range(0.7, 1.5), randf_range(0.5, 1.1), randf_range(0.7, 1.4))
		add_child(shrub)

func _build_ruins_and_camp() -> void:
	var stone := _mat(Color(0.48, 0.39, 0.29))
	var dark_stone := _mat(Color(0.26, 0.23, 0.20))
	var cloth := _mat(Color(0.42, 0.12, 0.075))
	_box(self, Vector3(1.0, 5.2, 1.0), Vector3(-5.0, 2.5, -12.0), stone)
	_box(self, Vector3(1.0, 5.2, 1.0), Vector3(5.0, 2.5, -12.0), stone)
	_box(self, Vector3(11.0, 0.9, 1.2), Vector3(0, 5.0, -12.0), dark_stone)
	_box(self, Vector3(0.6, 2.8, 0.5), Vector3(0, 1.2, -11.2), cloth)
	for x in [-7.0, 7.0]:
		_box(self, Vector3(4.0, 0.18, 3.2), Vector3(x, 0.15, -29.0), cloth)
		var pole := _box(self, Vector3(0.12, 2.8, 0.12), Vector3(x, 1.4, -29.0), dark_stone)
		pole.rotation.z = 0.04

	camp_fire_light = OmniLight3D.new()
	camp_fire_light.position = Vector3(0, 1.2, -26)
	camp_fire_light.light_color = Color(1.0, 0.34, 0.08)
	camp_fire_light.light_energy = 2.4
	camp_fire_light.omni_range = 9
	add_child(camp_fire_light)
	camp_flame = MeshInstance3D.new()
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.42
	camp_flame.mesh = flame_mesh
	camp_flame.material_override = _mat(Color(1.0, 0.30, 0.035), 0.4)
	camp_flame.position = Vector3(0, 0.5, -26)
	add_child(camp_flame)

	clue_marker = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.48
	torus.outer_radius = 0.62
	clue_marker.mesh = torus
	var marker_material := _mat(Color(0.38, 0.32, 0.19), 0.3, 0.5)
	clue_marker.material_override = marker_material
	clue_marker.position = CLUE_POSITION + Vector3(0, 0.12, 0)
	clue_marker.rotation.x = PI / 2.0
	clue_marker.visible = false
	add_child(clue_marker)

func _spawn_raiders() -> void:
	for i in range(REQUIRED_RAIDERS):
		var raider := RaiderController.new()
		raider.position = Vector3(-5.0 + i * 5.0, 0.1, -4.0 - (i % 2) * 4.0)
		raider.target = player
		raider.name = "Raider_%d" % i
		add_child(raider)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	hud_layer = layer
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	objective_label = Label.new()
	objective_label.text = "هدف: گذر از دروازه و پاک‌سازی راهزنان  |  ۰/۳"
	objective_label.position = Vector2(22, 18)
	objective_label.add_theme_font_size_override("font_size", 22)
	objective_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.72))
	root.add_child(objective_label)

	message_label = Label.new()
	message_label.position = Vector2(22, 55)
	message_label.size = Vector2(900, 64)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.48))
	root.add_child(message_label)

	var help := Label.new()
	help.text = "WASD حرکت  •  راست‌کلیک + حرکت ماوس: دوربین  •  F ضربه  •  Space پرش  •  Shift جاخالی  •  E بررسی"
	help.position = Vector2(22, 92)
	help.size = Vector2(900, 28)
	help.add_theme_font_size_override("font_size", 14)
	help.add_theme_color_override("font_color", Color(0.88, 0.84, 0.75))
	root.add_child(help)

	mobile_hud = MobileHUD.new()
	layer.add_child(mobile_hud)
	mobile_hud.attack_pressed.connect(func(): _pulse_action("attack", 0.16))
	mobile_hud.jump_pressed.connect(func(): _pulse_action("jump", 0.12))
	mobile_hud.dodge_pressed.connect(func(): _pulse_action("dodge", 0.22))
	mobile_hud.interact_pressed.connect(_try_interact)
	mobile_hud.restart_pressed.connect(_restart_chapter)
	mobile_hud.set_interact_visible(false)
	mobile_hud.set_restart_visible(false)

func _pulse_action(action: String, duration: float) -> void:
	Input.action_press(action)
	await get_tree().create_timer(duration).timeout
	Input.action_release(action)

func _on_player_attack_hit(enemy: Node) -> void:
	if not is_instance_valid(enemy) or not enemy.is_in_group("raider") or enemy.is_queued_for_deletion():
		return
	if enemy.has_method("take_damage"):
		enemy.call("take_damage", 1)
	if enemy.is_queued_for_deletion():
		raiders_defeated += 1
		objective_label.text = "هدف: پاک‌سازی گذرگاه  |  %d/%d" % [raiders_defeated, REQUIRED_RAIDERS]
		if raiders_defeated >= REQUIRED_RAIDERS:
			raiders_cleared = true
			clue_marker.visible = true
			var marker_material := clue_marker.material_override as StandardMaterial3D
			marker_material.emission_enabled = true
			marker_material.emission = Color(0.9, 0.48, 0.12)
			marker_material.emission_energy_multiplier = 1.8
			objective_label.text = "هدف: نشان طلایی اردوگاه را بررسی کن"
			mobile_hud.set_interact_visible(true)
			_show_message("راهزنان شکست خوردند. به نشان درخشان کنار آتش برو و آن را بررسی کن.")

func _try_interact() -> void:
	if clue_found:
		return
	if not raiders_cleared:
		_show_message("ابتدا باید راهزنان گذرگاه را شکست بدهی.")
		return
	var player_position := Vector2(player.global_position.x, player.global_position.z)
	var clue_position := Vector2(CLUE_POSITION.x, CLUE_POSITION.z)
	if player_position.distance_to(clue_position) > 3.8:
		_show_message("به نشان طلایی کنار آتش نزدیک‌تر شو.")
		return
	clue_found = true
	var progress := ConfigFile.new()
	progress.set_value("story", "chapter_1_complete", true)
	progress.set_value("story", "last_discovered_clue", "sohrab_token")
	progress.save("user://progress.cfg")
	objective_label.text = "فصل اول تکمیل شد  |  نشان سهراب پیدا شد"
	mobile_hud.set_interact_visible(false)
	mobile_hud.set_restart_visible(true)
	_show_message("در میان خاکسترها، نشان پهلوانی جوان را یافتی. پشت آن نامی حک شده بود: سهراب. این سرنخ، آغاز سفری دشوار است.")
	var marker_material := clue_marker.material_override as StandardMaterial3D
	marker_material.emission_energy_multiplier = 0.0
	clue_marker.visible = false

func _restart_chapter() -> void:
	get_tree().reload_current_scene()

func _show_message(value: String) -> void:
	if is_instance_valid(message_label):
		message_label.text = value
		message_timer = 7.0
	else:
		call_deferred("_show_message", value)
