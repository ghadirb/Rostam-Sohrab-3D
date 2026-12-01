extends CharacterBody3D

const MOVE_SPEED := 2.5
const ATTACK_DISTANCE := 1.7
const ATTACK_INTERVAL := 1.8
const ATTACK_DAMAGE := 12
const ATTACK_WINDUP := 0.34

var target: Node3D
var health := 2
var attack_cooldown := 0.8
var body_mesh: MeshInstance3D
var weapon_mesh: MeshInstance3D
var weapon_material: StandardMaterial3D
var animation_time := 0.0

func _ready() -> void:
	add_to_group("raider")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	add_child(shape)
	body_mesh = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.4
	mesh.height = 1.55
	body_mesh.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.27, 0.12, 0.075)
	mat.roughness = 0.88
	body_mesh.material_override = mat
	body_mesh.position.y = 0.86
	add_child(body_mesh)
	var belt := MeshInstance3D.new()
	var belt_mesh := BoxMesh.new()
	belt_mesh.size = Vector3(0.78, 0.13, 0.44)
	belt.mesh = belt_mesh
	belt.position = Vector3(0, 0.70, -0.01)
	var belt_material := StandardMaterial3D.new()
	belt_material.albedo_color = Color(0.49, 0.25, 0.08)
	belt.material_override = belt_material
	add_child(belt)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position.y = 1.78
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.48, 0.30, 0.20)
	head.material_override = skin
	add_child(head)
	var hood := MeshInstance3D.new()
	var hood_mesh := SphereMesh.new()
	hood_mesh.radius = 0.25
	hood_mesh.height = 0.38
	hood.mesh = hood_mesh
	hood.scale = Vector3(1.1, 0.72, 1.05)
	hood.position = Vector3(0, 1.91, 0.035)
	hood.material_override = mat
	add_child(hood)
	weapon_mesh = MeshInstance3D.new()
	var weapon_shape := BoxMesh.new()
	weapon_shape.size = Vector3(0.07, 0.78, 0.06)
	weapon_mesh.mesh = weapon_shape
	weapon_mesh.position = Vector3(0.52, 1.0, -0.10)
	weapon_mesh.rotation.z = -0.18
	weapon_material = StandardMaterial3D.new()
	weapon_material.albedo_color = Color(0.62, 0.66, 0.68)
	weapon_material.metallic = 0.72
	weapon_material.roughness = 0.32
	weapon_mesh.material_override = weapon_material
	add_child(weapon_mesh)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if not is_instance_valid(target) or health <= 0:
		return
	var offset := target.global_position - global_position
	offset.y = 0
	var distance := offset.length()
	if distance > ATTACK_DISTANCE:
		var direction := offset.normalized()
		velocity.x = direction.x * MOVE_SPEED
		velocity.z = direction.z * MOVE_SPEED
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z))
	else:
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z))
		if attack_cooldown <= 0.0 and target.has_method("take_damage"):
			attack_cooldown = ATTACK_INTERVAL
			_attack_target()
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
	animation_time += delta
	var is_moving := Vector2(velocity.x, velocity.z).length() > 0.2
	body_mesh.rotation.z = lerp_angle(body_mesh.rotation.z, sin(animation_time * 8.0) * 0.06 if is_moving else 0.0, delta * 9.0)

func _attack_target() -> void:
	# A red blade telegraph gives the player a readable dodge window.
	weapon_material.emission_enabled = true
	weapon_material.emission = Color(1.0, 0.10, 0.025)
	weapon_material.emission_energy_multiplier = 1.7
	await get_tree().create_timer(ATTACK_WINDUP).timeout
	if not is_inside_tree() or health <= 0:
		return
	var body_tween := create_tween()
	body_tween.tween_property(body_mesh, "position:z", 0.28, 0.12)
	body_tween.tween_property(body_mesh, "position:z", 0.0, 0.18)
	var weapon_tween := create_tween()
	weapon_tween.tween_property(weapon_mesh, "rotation:z", -0.9, 0.12)
	weapon_tween.tween_property(weapon_mesh, "rotation:z", -0.18, 0.20)
	await get_tree().create_timer(0.16).timeout
	if is_inside_tree() and is_instance_valid(target) and global_position.distance_to(target.global_position) <= ATTACK_DISTANCE + 0.35:
		target.call("take_damage", ATTACK_DAMAGE)
	if is_instance_valid(weapon_material):
		weapon_material.emission_enabled = false

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	if health <= 0:
		queue_free()
		return
	var mat := body_mesh.material_override as StandardMaterial3D
	mat.albedo_color = Color(0.72, 0.2, 0.12)
	await get_tree().create_timer(0.18).timeout
	if is_instance_valid(body_mesh) and health > 0:
		mat.albedo_color = Color(0.27, 0.12, 0.075)
