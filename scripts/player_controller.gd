extends CharacterBody3D

signal attack_hit(enemy: Node)

const SPEED := 6.2
const RUN_SPEED := 9.0
const JUMP_VELOCITY := 5.2
const ATTACK_RANGE := 2.8
const ATTACK_COOLDOWN := 0.62
const MAX_HEALTH := 100
const DODGE_INVULNERABILITY := 0.34

var health := MAX_HEALTH
var camera_pivot: Node3D
var camera: Camera3D
var model_root: Node3D
var weapon: MeshInstance3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var animation_time := 0.0
var health_label: Label
var health_bar: ProgressBar
var attack_timer := 0.0
var dodge_timer := 0.0
var invulnerability_timer := 0.0
var look_sensitivity := 0.004
var spawn_position := Vector3(0, 0.15, 13)

func _ready() -> void:
	add_to_group("player")
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.85
	collision.shape = capsule
	collision.position.y = 0.92
	add_child(collision)
	_build_character()
	_build_camera()
	_build_health_hud()
	floor_snap_length = 0.25

func _build_character() -> void:
	model_root = Node3D.new()
	model_root.position.y = 0.0
	add_child(model_root)
	var armor := _material(Color(0.24, 0.27, 0.28), 0.52, 0.7)
	var leather := _material(Color(0.25, 0.105, 0.055))
	var skin := _material(Color(0.56, 0.36, 0.24))
	var bronze := _material(Color(0.58, 0.36, 0.13), 0.4, 0.65)
	var steel := _material(Color(0.62, 0.68, 0.70), 0.28, 0.82)
	var crimson := _material(Color(0.36, 0.055, 0.035), 0.82)
	_add_capsule(model_root, 0.43, 1.0, Vector3(0, 1.05, 0), armor)
	_add_capsule(model_root, 0.13, 0.24, Vector3(0, 1.62, 0), leather)
	_add_sphere(model_root, 0.25, Vector3(0, 1.82, 0), skin)
	# Sculpted beard, moustache and facial features facing the camera direction (-Z).
	var beard := _add_sphere(model_root, 0.19, Vector3(0, 1.69, -0.16), _material(Color(0.105, 0.065, 0.045)))
	beard.scale = Vector3(1.0, 0.72, 0.78)
	_add_sphere(model_root, 0.055, Vector3(-0.095, 1.86, -0.205), _material(Color(0.10, 0.065, 0.045)))
	_add_sphere(model_root, 0.055, Vector3(0.095, 1.86, -0.205), _material(Color(0.10, 0.065, 0.045)))
	_add_sphere(model_root, 0.027, Vector3(-0.095, 1.86, -0.25), steel)
	_add_sphere(model_root, 0.027, Vector3(0.095, 1.86, -0.25), steel)
	_add_box(model_root, Vector3(0.12, 0.045, 0.045), Vector3(-0.095, 1.93, -0.22), leather)
	_add_box(model_root, Vector3(0.12, 0.045, 0.045), Vector3(0.095, 1.93, -0.22), leather)
	_add_sphere(model_root, 0.055, Vector3(0, 1.79, -0.25), skin)
	_add_sphere(model_root, 0.17, Vector3(0, 1.68, -0.17), _material(Color(0.12, 0.075, 0.055)))
	var helmet := _add_sphere(model_root, 0.29, Vector3(0, 2.00, 0.015), bronze)
	helmet.scale = Vector3(1.08, 0.72, 1.12)
	var crest := _add_capsule(model_root, 0.055, 0.52, Vector3(0, 2.27, 0.08), crimson)
	crest.rotation.z = -0.22
	_add_box(model_root, Vector3(0.72, 0.13, 0.42), Vector3(0, 1.58, 0), bronze)
	_add_box(model_root, Vector3(0.62, 0.48, 0.08), Vector3(0, 1.18, -0.34), bronze)
	# Layered Persian-inspired cuirass, engraved-looking chest bands and waist armor.
	var chest_plate := _add_sphere(model_root, 0.37, Vector3(0, 1.28, -0.37), steel)
	chest_plate.scale = Vector3(1.0, 0.72, 0.22)
	_add_box(model_root, Vector3(0.60, 0.055, 0.055), Vector3(0, 1.42, -0.405), bronze)
	_add_box(model_root, Vector3(0.54, 0.045, 0.06), Vector3(0, 1.12, -0.405), bronze)
	_add_sphere(model_root, 0.09, Vector3(0, 1.22, -0.43), bronze)
	_add_box(model_root, Vector3(0.16, 0.30, 0.10), Vector3(-0.29, 0.88, -0.02), bronze)
	_add_box(model_root, Vector3(0.16, 0.30, 0.10), Vector3(0.29, 0.88, -0.02), bronze)
	_add_box(model_root, Vector3(0.20, 0.16, 0.12), Vector3(-0.22, 0.16, -0.04), bronze)
	_add_box(model_root, Vector3(0.20, 0.16, 0.12), Vector3(0.22, 0.16, -0.04), bronze)
	_add_box(model_root, Vector3(0.08, 0.62, 0.06), Vector3(0, 1.18, -0.40), steel)
	var shoulder_left := _add_sphere(model_root, 0.22, Vector3(-0.49, 1.48, 0), bronze)
	shoulder_left.scale = Vector3(1.25, 0.72, 1.0)
	var shoulder_right := _add_sphere(model_root, 0.22, Vector3(0.49, 1.48, 0), bronze)
	shoulder_right.scale = Vector3(1.25, 0.72, 1.0)
	_add_box(model_root, Vector3(0.72, 0.82, 0.07), Vector3(0, 1.08, 0.39), crimson)
	left_arm_pivot = _make_pivot(model_root, Vector3(-0.49, 1.43, 0))
	right_arm_pivot = _make_pivot(model_root, Vector3(0.49, 1.43, 0))
	_add_box(left_arm_pivot, Vector3(0.22, 0.7, 0.18), Vector3(0, -0.30, 0), leather)
	_add_box(left_arm_pivot, Vector3(0.27, 0.24, 0.22), Vector3(0, -0.58, -0.015), bronze)
	_add_box(right_arm_pivot, Vector3(0.22, 0.7, 0.18), Vector3(0, -0.30, 0), leather)
	_add_box(right_arm_pivot, Vector3(0.27, 0.24, 0.22), Vector3(0, -0.58, -0.015), bronze)
	left_leg_pivot = _make_pivot(model_root, Vector3(-0.22, 0.82, 0))
	right_leg_pivot = _make_pivot(model_root, Vector3(0.22, 0.82, 0))
	_add_box(left_leg_pivot, Vector3(0.26, 0.82, 0.28), Vector3(0, -0.20, 0), leather)
	_add_box(right_leg_pivot, Vector3(0.26, 0.82, 0.28), Vector3(0, -0.20, 0), leather)
	_add_cylinder(left_arm_pivot, 0.35, 0.10, Vector3(-0.08, -0.22, -0.23), bronze, Vector3(PI / 2.0, 0, 0))
	_add_cylinder(left_arm_pivot, 0.27, 0.115, Vector3(-0.08, -0.22, -0.29), crimson, Vector3(PI / 2.0, 0, 0))
	weapon = _add_box(right_arm_pivot, Vector3(0.065, 0.92, 0.045), Vector3(0.12, -0.58, -0.05), steel)
	weapon.rotation.z = -0.18
	_add_box(right_arm_pivot, Vector3(0.24, 0.07, 0.07), Vector3(0.12, -0.61, -0.05), bronze)
	_add_box(right_arm_pivot, Vector3(0.075, 0.22, 0.075), Vector3(0.12, -1.12, -0.05), leather)

func _add_cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = mat
	item.position = pos
	item.rotation = rotation
	parent.add_child(item)
	return item

func _make_pivot(parent: Node3D, pos: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	return pivot

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.0, 5.6)
	camera.rotation_degrees.x = -9
	camera.current = true
	camera.fov = 72
	camera_pivot.add_child(camera)

func _build_health_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	health_label = Label.new()
	health_label.position = Vector2(22, 142)
	health_label.add_theme_font_size_override("font_size", 17)
	health_label.add_theme_color_override("font_color", Color(0.95, 0.78, 0.62))
	layer.add_child(health_label)
	health_bar = ProgressBar.new()
	health_bar.position = Vector2(22, 170)
	health_bar.size = Vector2(210, 14)
	health_bar.min_value = 0
	health_bar.max_value = MAX_HEALTH
	health_bar.show_percentage = false
	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color(0.12, 0.10, 0.09, 0.9)
	bar_background.set_corner_radius_all(5)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.68, 0.18, 0.10)
	bar_fill.set_corner_radius_all(5)
	health_bar.add_theme_stylebox_override("background", bar_background)
	health_bar.add_theme_stylebox_override("fill", bar_fill)
	layer.add_child(health_bar)
	_update_health_hud()

func _update_health_hud() -> void:
	if is_instance_valid(health_label):
		health_label.text = "جان رستم: %d / %d" % [health, MAX_HEALTH]
	if is_instance_valid(health_bar):
		health_bar.value = health

func _material(color: Color, roughness := 0.82, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = mat
	item.position = pos
	parent.add_child(item)
	return item

func _add_sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = mat
	item.position = pos
	parent.add_child(item)
	return item

func _add_capsule(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = mat
	item.position = pos
	parent.add_child(item)
	return item

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotation.y -= event.relative.x * look_sensitivity
		camera.rotation.x = clamp(camera.rotation.x - event.relative.y * look_sensitivity, -0.75, 0.12)
	elif event is InputEventScreenDrag and event.position.x > get_viewport().size.x * 0.42:
		camera_pivot.rotation.y -= event.relative.x * look_sensitivity * 1.7
		camera.rotation.x = clamp(camera.rotation.x - event.relative.y * look_sensitivity * 1.2, -0.75, 0.12)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
	if health <= 0:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)
		move_and_slide()
		return
	if not is_on_floor():
		velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var forward := -camera_pivot.global_basis.z
	var right := camera_pivot.global_basis.x
	var direction := (right * input_dir.x + forward * -input_dir.y).normalized()
	var current_speed := RUN_SPEED if Input.is_action_pressed("dodge") else SPEED
	if dodge_timer > 0.0:
		current_speed = RUN_SPEED * 1.7
	if direction.length() > 0.05:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		var target_angle := atan2(-direction.x, -direction.z)
		model_root.rotation.y = lerp_angle(model_root.rotation.y, target_angle, delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	if Input.is_action_just_pressed("dodge"):
		dodge_timer = 0.28
		invulnerability_timer = maxf(invulnerability_timer, DODGE_INVULNERABILITY)
	if Input.is_action_just_pressed("attack"):
		_attack()
	move_and_slide()
	_animate_character(delta, direction.length() > 0.05)

func _animate_character(delta: float, is_moving: bool) -> void:
	animation_time += delta
	var stride := sin(animation_time * 9.0) * 0.48 if is_moving and is_on_floor() else 0.0
	left_leg_pivot.rotation.x = lerp_angle(left_leg_pivot.rotation.x, stride, delta * 12.0)
	right_leg_pivot.rotation.x = lerp_angle(right_leg_pivot.rotation.x, -stride, delta * 12.0)
	left_arm_pivot.rotation.x = lerp_angle(left_arm_pivot.rotation.x, -stride * 0.65, delta * 10.0)
	if dodge_timer > 0.0:
		right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, -0.9, delta * 16.0)
	else:
		right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, stride * 0.65, delta * 10.0)
	model_root.position.y = lerpf(model_root.position.y, 0.045 if is_moving and is_on_floor() else 0.0, delta * 10.0)

func _attack() -> void:
	if attack_timer > 0.0 or health <= 0:
		return
	attack_timer = ATTACK_COOLDOWN
	var original := weapon.rotation.z
	var tween := create_tween()
	tween.tween_property(weapon, "rotation:z", original + 1.75, 0.12)
	tween.tween_property(weapon, "rotation:z", original - 0.25, 0.12)
	tween.tween_property(weapon, "rotation:z", original, 0.18)
	for candidate in get_tree().get_nodes_in_group("raider"):
		var enemy := candidate as Node3D
		if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) <= ATTACK_RANGE:
			var to_enemy := (enemy.global_position - global_position).normalized()
			if Vector3.FORWARD.rotated(Vector3.UP, model_root.global_rotation.y).dot(to_enemy) > -0.2:
				attack_hit.emit(enemy)

func take_damage(amount: int) -> void:
	if health <= 0 or invulnerability_timer > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerability_timer = 0.72
	_update_health_hud()
	if health <= 0:
		_respawn()

func _respawn() -> void:
	await get_tree().create_timer(1.35).timeout
	if not is_inside_tree():
		return
	global_position = spawn_position
	velocity = Vector3.ZERO
	health = MAX_HEALTH
	invulnerability_timer = 1.0
	_update_health_hud()
