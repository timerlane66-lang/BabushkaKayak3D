extends Node3D

const LANES = [-3.5, 0.0, 3.5]
var spawn_timer = 0.0
var decor_timer = 0.0
var player: CharacterBody3D
var finish_spawned = false

func _ready():
	player = get_parent().get_node("Player")
	build_banks()

func build_banks():
	for side in [-1, 1]:
		var bank = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(25.0, 1.2, 220.0)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.48, 0.16)
		bank.mesh = box
		bank.material_override = mat
		bank.position = Vector3(side * 18.5, 0.4, -40.0)
		get_parent().add_child.call_deferred(bank)

func _process(delta):
	if not player or player.is_in_garage:
		return

	decor_timer -= delta * (player.speed / 15.0)
	if decor_timer <= 0:
		decor_timer = 0.35
		spawn_trees()

	var goal = player.chapter_targets[min(player.chapter - 1, player.chapter_targets.size() - 1)]
	var remaining = goal - player.distance
	if remaining <= 85.0:
		if not finish_spawned:
			finish_spawned = true
			spawn_finish_raft(remaining)
		return

	spawn_timer -= delta * (player.speed / 15.0)
	if spawn_timer <= 0:
		spawn_timer = 0.85
		spawn_row()

func spawn_trees():
	for side in [-1, 1]:
		var tree = Node3D.new()
		tree.position = Vector3(side * randf_range(7.5, 16.0), 1.0, -90.0)
		tree.set_meta("type", "decor")
		tree.set_meta("hit", true)

		var trunk = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = 0.25
		cm.bottom_radius = 0.35
		cm.height = 1.6
		var tmat = StandardMaterial3D.new()
		tmat.albedo_color = Color(0.38, 0.22, 0.1)
		trunk.mesh = cm
		trunk.material_override = tmat
		trunk.position.y = 0.8
		tree.add_child(trunk)

		var crown = MeshInstance3D.new()
		var cone = CylinderMesh.new()
		cone.top_radius = 0.05
		cone.bottom_radius = 1.4
		cone.height = 3.2
		var cmat = StandardMaterial3D.new()
		cmat.albedo_color = Color(0.1, 0.35, 0.12)
		crown.mesh = cone
		crown.material_override = cmat
		crown.position.y = 2.8
		tree.add_child(crown)

		add_child(tree)

func spawn_row():
	var lane = LANES[randi() % 3]
	var roll = randf()

	if roll < 0.35:
		create_log(lane)
	elif roll < 0.65:
		create_rock(lane)
	elif roll < 0.80:
		create_current(lane)
	else:
		create_coin(lane)

func create_log(x_pos: float):
	var obj = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.42
	cyl.height = 2.5
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.23, 0.08)
	mat.roughness = 0.9
	obj.mesh = cyl
	obj.material_override = mat
	obj.rotation_degrees = Vector3(0, 0, 90)
	obj.position = Vector3(x_pos, 0.35, -85.0)
	obj.set_meta("type", "log")
	obj.set_meta("hit", false)
	add_child(obj)

func create_rock(x_pos: float):
	var obj = MeshInstance3D.new()
	var sph = SphereMesh.new()
	sph.radius = 0.95
	sph.height = 1.4
	sph.radial_segments = 7
	sph.rings = 4
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.47, 0.52)
	mat.roughness = 0.95
	obj.mesh = sph
	obj.material_override = mat
	obj.position = Vector3(x_pos, 0.45, -85.0)
	obj.set_meta("type", "rock")
	obj.set_meta("hit", false)
	add_child(obj)

func create_current(x_pos: float):
	var obj = MeshInstance3D.new()
	var plane = BoxMesh.new()
	plane.size = Vector3(2.8, 0.08, 6.5)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.9, 1.0, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	obj.mesh = plane
	obj.material_override = mat
	obj.position = Vector3(x_pos, 0.06, -85.0)
	obj.set_meta("type", "current")
	obj.set_meta("hit", false)
	add_child(obj)

func create_coin(x_pos: float):
	var obj = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.55
	cyl.bottom_radius = 0.55
	cyl.height = 0.16
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.84, 0.0)
	mat.metallic = 0.85
	mat.roughness = 0.2
	obj.mesh = cyl
	obj.material_override = mat
	obj.rotation_degrees = Vector3(90, 0, 0)
	obj.position = Vector3(x_pos, 0.75, -85.0)
	obj.set_meta("type", "coin")
	obj.set_meta("hit", false)
	add_child(obj)

func spawn_finish_raft(dist_ahead: float):
	var raft = Node3D.new()
	raft.position = Vector3(0.0, 0.25, -dist_ahead)
	raft.set_meta("type", "finish_raft")
	raft.set_meta("hit", true)

	var log_mat = StandardMaterial3D.new()
	log_mat.albedo_color = Color(0.45, 0.26, 0.1)
	for i in range(-3, 4):
		var log_mesh = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = 0.35
		cyl.bottom_radius = 0.35
		cyl.height = 11.8
		log_mesh.mesh = cyl
		log_mesh.material_override = log_mat
		log_mesh.rotation_degrees = Vector3(0, 0, 90)
		log_mesh.position = Vector3(0, 0, i * 0.75)
		raft.add_child(log_mesh)

	var deck = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(11.6, 0.2, 5.2)
	var deck_mat = StandardMaterial3D.new()
	deck_mat.albedo_color = Color(0.68, 0.45, 0.22)
	deck.mesh = box
	deck.material_override = deck_mat
	deck.position = Vector3(0, 0.35, 0)
	raft.add_child(deck)

	var flag_mat = StandardMaterial3D.new()
	flag_mat.albedo_color = Color(0.95, 0.15, 0.15)
	for side in [-4.5, 4.5]:
		var pole = MeshInstance3D.new()
		var pm = CylinderMesh.new()
		pm.top_radius = 0.12
		pm.bottom_radius = 0.12
		pm.height = 3.5
		pole.mesh = pm
		pole.material_override = log_mat
		pole.position = Vector3(side, 2.0, 0)
		raft.add_child(pole)

		var flag = MeshInstance3D.new()
		var fm = BoxMesh.new()
		fm.size = Vector3(1.6, 0.9, 0.1)
		flag.mesh = fm
		flag.material_override = flag_mat
		flag.position = Vector3(side + (0.8 if side < 0 else -0.8), 3.2, 0)
		raft.add_child(flag)

	add_child(raft)

func _physics_process(delta):
	if not player or player.is_in_garage:
		return
	var move_speed = player.get_current_speed()
	for child in get_children():
		child.position.z += move_speed * delta
		var type = child.get_meta("type")
		if type == "coin":
			child.rotate_y(3.5 * delta)

		if not child.get_meta("hit"):
			var dx = abs(child.position.x - player.position.x)
			var dz = abs(child.position.z - player.position.z)
			var z_range = 3.2 if type == "current" else 1.4
			if dx < 1.3 and dz < z_range:
				child.set_meta("hit", true)
				player.on_hit(type)
				if type != "current":
					child.queue_free()
					continue

		if child.position.z > 18.0:
			child.queue_free()
