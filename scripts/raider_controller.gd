extends CharacterBody3D

const MOVE_SPEED := 2.5
const ATTACK_DISTANCE := 1.7
const ATTACK_INTERVAL := 1.8
const ATTACK_DAMAGE := 12

var target: Node3D
var health := 2
var attack_cooldown := 0.8
var body_mesh: MeshInstance3D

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
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position.y = 1.78
	head.material_override = mat
	add_child(head)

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

func _attack_target() -> void:
	var tween := create_tween()
	tween.tween_property(body_mesh, "position:z", 0.28, 0.12)
	tween.tween_property(body_mesh, "position:z", 0.0, 0.18)
	await get_tree().create_timer(0.22).timeout
	if is_instance_valid(target) and global_position.distance_to(target.global_position) <= ATTACK_DISTANCE + 0.35:
		target.call("take_damage", ATTACK_DAMAGE)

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
