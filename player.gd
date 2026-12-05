extends CharacterBody3D

const LANES = [-3.5, 0.0, 3.5]
var current_lane = 1

var coins = 50
var lvl_paddle = 1
var lvl_hull = 1
var lvl_turbo = 0
var has_ram = false

var speed = 16.0
var max_hp = 100
var current_hp = 100
var turbo_fuel = 0.0
var is_turbo = false
var is_in_garage = false

var chapter = 1
var distance = 0.0
var chapter_targets = [500.0, 1200.0, 2500.0]
var chapter_titles = [
	"ГЛАВА 1: Деревенская речка — Доплыть до плота",
	"ГЛАВА 2: Лесные пороги — Прорваться к пристани",
	"ГЛАВА 3: Бурный каньон — Успеть к внуку!"
]

var swipe_start = Vector2.ZERO
var paddle_pivot: Node3D

var chapter_label: Label
var dist_bar: ProgressBar
var hp_bar: ProgressBar
var hp_text: Label
var turbo_bar: ProgressBar
var coins_label: Label
var garage_panel: Panel
var garage_info_label: Label
var ram_mesh: MeshInstance3D
var turbo_mesh: MeshInstance3D

func _ready():
	load_game()
	build_babushka_visuals()
	ram_mesh.visible = has_ram
	turbo_mesh.visible = lvl_turbo > 0
	build_ui()
	start_run()

func build_babushka_visuals():
	if has_node("MeshInstance3D"):
		var boat = get_node("MeshInstance3D")
		var cm = CapsuleMesh.new()
		cm.radius = 0.55
		cm.height = 3.2
		boat.mesh = cm
		boat.rotation_degrees = Vector3(90, 0, 0)
		boat.scale = Vector3(1.1, 1.0, 0.55)
		var bmat = StandardMaterial3D.new()
		bmat.albedo_color = Color(0.95, 0.32, 0.05)
		bmat.roughness = 0.35
		boat.material_override = bmat

	var body_mesh = MeshInstance3D.new()
	var bm = CylinderMesh.new()
	bm.top_radius = 0.24
	bm.bottom_radius = 0.34
	bm.height = 0.55
	var cmat = StandardMaterial3D.new()
	cmat.albedo_color = Color(0.55, 0.15, 0.65)
	body_mesh.mesh = bm
	body_mesh.material_override = cmat
	body_mesh.position = Vector3(0, 0.42, 0.1)
	add_child(body_mesh)

	var head = MeshInstance3D.new()
	var s = SphereMesh.new()
	s.radius = 0.26
	s.height = 0.52
	var skin = StandardMaterial3D.new()
	skin.albedo_color = Color(1.0, 0.82, 0.7)
	head.mesh = s
	head.material_override = skin
	head.position = Vector3(0, 0.92, 0.08)
	add_child(head)

	var hmat = StandardMaterial3D.new()
	hmat.albedo_color = Color(0.84, 0.84, 0.88)
	for offset in [Vector3(0, 0.96, 0.22), Vector3(-0.24, 0.9, 0.08), Vector3(0.24, 0.9, 0.08)]:
		var hair_part = MeshInstance3D.new()
		var cap = CapsuleMesh.new()
		cap.radius = 0.14
		cap.height = 0.52
		hair_part.mesh = cap
		hair_part.material_override = hmat
		hair_part.position = offset
		add_child(hair_part)

	paddle_pivot = Node3D.new()
	paddle_pivot.position = Vector3(0, 0.58, -0.15)
	add_child(paddle_pivot)

	var shaft = MeshInstance3D.new()
	var sm = CylinderMesh.new()
	sm.top_radius = 0.03
	sm.bottom_radius = 0.03
	sm.height = 2.6
	var smat = StandardMaterial3D.new()
	smat.albedo_color = Color(0.65, 0.42, 0.18)
	shaft.mesh = sm
	shaft.material_override = smat
	shaft.rotation_degrees = Vector3(0, 0, 90)
	paddle_pivot.add_child(shaft)

	for side in [-1, 1]:
		var blade = MeshInstance3D.new()
		var blm = BoxMesh.new()
		blm.size = Vector3(0.45, 0.03, 0.18)
		var blmat = StandardMaterial3D.new()
		blmat.albedo_color = Color(1.0, 0.8, 0.1)
		blade.mesh = blm
		blade.material_override = blmat
		blade.position = Vector3(side * 1.25, 0, 0)
		paddle_pivot.add_child(blade)

	ram_mesh = MeshInstance3D.new()
	var rm = PrismMesh.new()
	rm.size = Vector3(1.2, 1.2, 0.8)
	var rmat = StandardMaterial3D.new()
	rmat.albedo_color = Color(0.85, 0.1, 0.1)
	ram_mesh.mesh = rm
	ram_mesh.material_override = rmat
	ram_mesh.rotation_degrees = Vector3(-90, 0, 0)
	ram_mesh.position = Vector3(0, 0.25, -1.65)
	ram_mesh.visible = false
	add_child(ram_mesh)

	turbo_mesh = MeshInstance3D.new()
	var tm = CylinderMesh.new()
	tm.top_radius = 0.22
	tm.bottom_radius = 0.22
	tm.height = 0.6
	var tmat = StandardMaterial3D.new()
	tmat.albedo_color = Color(1.0, 0.78, 0.1)
	turbo_mesh.mesh = tm
	turbo_mesh.material_override = tmat
	turbo_mesh.position = Vector3(0, 0.55, 1.2)
	turbo_mesh.visible = false
	add_child(turbo_mesh)
func make_bar_style(bg_col: Color, fill_col: Color) -> Array:
	var bg = StyleBoxFlat.new()
	bg.bg_color = bg_col
	bg.set_corner_radius_all(8)
	var fill = StyleBoxFlat.new()
	fill.bg_color = fill_col
	fill.set_corner_radius_all(8)
	return [bg, fill]

func build_ui():
	var canvas = CanvasLayer.new()
	add_child(canvas)

	var top_panel = Panel.new()
	top_panel.position = Vector2(20, 15)
	top_panel.size = Vector2(1110, 95)
	var pstyle = StyleBoxFlat.new()
	pstyle.bg_color = Color(0.08, 0.1, 0.14, 0.75)
	pstyle.set_corner_radius_all(12)
	top_panel.add_theme_stylebox_override("panel", pstyle)
	canvas.add_child(top_panel)

	chapter_label = Label.new()
	chapter_label.position = Vector2(20, 10)
	chapter_label.add_theme_font_size_override("font_size", 20)
	chapter_label.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	top_panel.add_child(chapter_label)

	dist_bar = ProgressBar.new()
	dist_bar.position = Vector2(20, 42)
	dist_bar.size = Vector2(520, 18)
	dist_bar.show_percentage = false
	var d_styles = make_bar_style(Color(0.15, 0.2, 0.25), Color(0.2, 0.85, 0.45))
	dist_bar.add_theme_stylebox_override("background", d_styles[0])
	dist_bar.add_theme_stylebox_override("fill", d_styles[1])
	top_panel.add_child(dist_bar)

	hp_bar = ProgressBar.new()
	hp_bar.position = Vector2(20, 66)
	hp_bar.size = Vector2(250, 20)
	hp_bar.show_percentage = false
	var h_styles = make_bar_style(Color(0.25, 0.1, 0.1), Color(0.95, 0.2, 0.25))
	hp_bar.add_theme_stylebox_override("background", h_styles[0])
	hp_bar.add_theme_stylebox_override("fill", h_styles[1])
	top_panel.add_child(hp_bar)

	hp_text = Label.new()
	hp_text.position = Vector2(85, 64)
	hp_text.add_theme_font_size_override("font_size", 15)
	top_panel.add_child(hp_text)

	turbo_bar = ProgressBar.new()
	turbo_bar.position = Vector2(290, 66)
	turbo_bar.size = Vector2(250, 20)
	turbo_bar.show_percentage = false
	var t_styles = make_bar_style(Color(0.25, 0.18, 0.05), Color(1.0, 0.65, 0.0))
	turbo_bar.add_theme_stylebox_override("background", t_styles[0])
	turbo_bar.add_theme_stylebox_override("fill", t_styles[1])
	top_panel.add_child(turbo_bar)

	var t_lbl = Label.new()
	t_lbl.text = "САМОВАР (W / Свайп вверх)"
	t_lbl.position = Vector2(325, 64)
	t_lbl.add_theme_font_size_override("font_size", 14)
	top_panel.add_child(t_lbl)

	coins_label = Label.new()
	coins_label.position = Vector2(840, 25)
	coins_label.add_theme_font_size_override("font_size", 30)
	coins_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.1))
	top_panel.add_child(coins_label)

	garage_panel = Panel.new()
	garage_panel.size = Vector2(580, 450)
	garage_panel.position = Vector2(285, 130)
	garage_panel.visible = false
	var gstyle = StyleBoxFlat.new()
	gstyle.bg_color = Color(0.1, 0.12, 0.16, 0.95)
	gstyle.border_color = Color(1.0, 0.75, 0.1)
	gstyle.set_border_width_all(3)
	gstyle.set_corner_radius_all(16)
	garage_panel.add_theme_stylebox_override("panel", gstyle)
	canvas.add_child(garage_panel)

	var vbox = VBoxContainer.new()
	vbox.position = Vector2(25, 20)
	vbox.size = Vector2(530, 410)
	vbox.add_theme_constant_override("separation", 10)
	garage_panel.add_child(vbox)

	garage_info_label = Label.new()
	garage_info_label.add_theme_font_size_override("font_size", 20)
	garage_info_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	vbox.add_child(garage_info_label)

	add_upgrade_btn(vbox, "Улучшить весло (+скорость и манёвр) — 50 монет", func():
		if coins >= 50:
			coins -= 50
			lvl_paddle += 1
			save_game()
			update_garage_text("Весло улучшено!")
	)
	add_upgrade_btn(vbox, "Укрепить корпус (+50 прочности HP) — 50 монет", func():
		if coins >= 50:
			coins -= 50
			lvl_hull += 1
			save_game()
			update_garage_text("Корпус укреплён!")
	)
	add_upgrade_btn(vbox, "Установить ТАРАН (крушит брёвна!) — 100 монет", func():
		if coins >= 100 and not has_ram:
			coins -= 100
			has_ram = true
			ram_mesh.visible = true
			save_game()
			update_garage_text("Таран установлен на нос!")
	)
	add_upgrade_btn(vbox, "Прокачать ТУРБО-САМОВАР (запас тяги) — 80 монет", func():
		if coins >= 80:
			coins -= 80
			lvl_turbo += 1
			turbo_mesh.visible = true
			save_game()
			update_garage_text("Турбо-самовар усилен!")
	)

	var go_btn = Button.new()
	go_btn.text = ">>> В ЗАПЛЫВ! <<<"
	go_btn.custom_minimum_size = Vector2(0, 60)
	go_btn.pressed.connect(start_run)
	vbox.add_child(go_btn)

func add_upgrade_btn(parent: Control, text: String, callback: Callable):
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 48)
	btn.pressed.connect(callback)
	parent.add_child(btn)

func update_garage_text(status: String):
	coins_label.text = "МОНЕТЫ: %d" % coins
	garage_info_label.text = "%s\nВесло ур.%d | Корпус ур.%d | Самовар ур.%d" % [status, lvl_paddle, lvl_hull, lvl_turbo]

func start_run():
	save_game()
	is_in_garage = false
	garage_panel.visible = false
	current_lane = 1
	position.x = 0.0
	distance = 0.0
	speed = 15.0 + (lvl_paddle - 1) * 3.5
	max_hp = 100 + (lvl_hull - 1) * 50
	current_hp = max_hp
	turbo_fuel = lvl_turbo * 50.0
	is_turbo = false
	if get_parent().has_node("Spawner"):
		get_parent().get_node("Spawner").finish_spawned = false

func open_garage(msg: String):
	is_in_garage = true
	garage_panel.visible = true
	for child in get_parent().get_node("Spawner").get_children():
		child.queue_free()
	update_garage_text(msg)
	save_game()

func _input(event):
	if is_in_garage:
		return
	if event.is_action_pressed("ui_left"):
		current_lane = clamp(current_lane - 1, 0, 2)
	elif event.is_action_pressed("ui_right"):
		current_lane = clamp(current_lane + 1, 0, 2)
	elif event.is_action_pressed("ui_up") and turbo_fuel > 5.0:
		is_turbo = true

	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
		else:
			var swipe = event.position - swipe_start
			if abs(swipe.x) > 50 and abs(swipe.x) > abs(swipe.y):
				current_lane = clamp(current_lane + (1 if swipe.x > 0 else -1), 0, 2)
			elif swipe.y < -50 and turbo_fuel > 5.0:
				is_turbo = true

func get_current_speed() -> float:
	return speed * (1.7 if is_turbo else 1.0)

func _physics_process(delta):
	if is_in_garage:
		return

	if paddle_pivot:
		paddle_pivot.rotation.y = sin(Time.get_ticks_msec() * 0.008) * 0.55

	var target_x = LANES[current_lane]
	position.x = lerp(position.x, target_x, (10.0 + lvl_paddle * 2.0) * delta)
	rotation.z = lerp(rotation.z, (position.x - target_x) * 0.25, 10.0 * delta)

	if is_turbo:
		turbo_fuel -= 25.0 * delta
		if turbo_fuel <= 0:
			turbo_fuel = 0
			is_turbo = false

	var cur_spd = get_current_speed()
	distance += cur_spd * delta
	var goal = chapter_targets[min(chapter - 1, chapter_targets.size() - 1)]

	chapter_label.text = "%s (%d / %d м)" % [
		chapter_titles[min(chapter - 1, chapter_titles.size() - 1)],
		int(distance), int(goal)
	]
	dist_bar.max_value = goal
	dist_bar.value = distance

	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_text.text = "HP: %d / %d" % [current_hp, max_hp]

	turbo_bar.max_value = max(50.0, lvl_turbo * 50.0)
	turbo_bar.value = turbo_fuel

	coins_label.text = "МОНЕТЫ: %d" % coins

	if distance >= goal:
		var reward = 100 * chapter
		coins += reward
		chapter += 1
		open_garage("ГЛАВА ПРОЙДЕНА! Награда +%d монет!" % reward)

func on_hit(type: String):
	if type == "coin":
		coins += 15
	elif type == "current":
		distance += 25.0
		current_lane = clamp(current_lane + (1 if randf() > 0.5 else -1), 0, 2)
	elif type == "log":
		if has_ram:
			coins += 10
		else:
			take_damage(40)
	elif type == "rock":
		take_damage(60)

func take_damage(dmg: int):
	current_hp -= dmg
	if current_hp <= 0:
		current_hp = 0
		open_garage("БАЙДАРКА РАЗБИТА! Пора в сарай.")

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("progress", "coins", coins)
	cfg.set_value("progress", "chapter", chapter)
	cfg.set_value("upgrades", "paddle", lvl_paddle)
	cfg.set_value("upgrades", "hull", lvl_hull)
	cfg.set_value("upgrades", "turbo", lvl_turbo)
	cfg.set_value("upgrades", "ram", has_ram)
	cfg.save("user://savegame.cfg")

func load_game():
	var cfg = ConfigFile.new()
	if cfg.load("user://savegame.cfg") == OK:
		coins = cfg.get_value("progress", "coins", 50)
		chapter = cfg.get_value("progress", "chapter", 1)
		lvl_paddle = cfg.get_value("upgrades", "paddle", 1)
		lvl_hull = cfg.get_value("upgrades", "hull", 1)
		lvl_turbo = cfg.get_value("upgrades", "turbo", 0)
		has_ram = cfg.get_value("upgrades", "ram", false)
