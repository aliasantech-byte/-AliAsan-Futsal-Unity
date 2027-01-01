extends Control

var game := GameState.new()
var page: VBoxContainer
var scroll: ScrollContainer
var board_status: Label
var stats_labels: Dictionary = {}
var log_view: RichTextLabel
var dice_label: Label
var roll_button: Button
var market_container: VBoxContainer
var assets_container: VBoxContainer
var board_grid: GridContainer
var job_page := true
var showcase_objects: Array[Node3D] = []
var showcase_time := 0.0
var showcase_pawn: Node3D
var showcase_die: Node3D
var showcase_is_ready := false
var showcase_turn_animating := false

const BG := Color("#081321")
const PANEL := Color("#14263D")
const PANEL_ALT := Color("#1C3551")
const PANEL_RAISED := Color("#24415F")
const GOLD := Color("#FFD166")
const TEXT := Color("#F2F6FC")
const MUTED := Color("#A9BBD0")
const GREEN := Color("#43D69A")
const BLUE := Color("#72C7FF")
const RED := Color("#FF8585")
const PURPLE := Color("#B9A1FF")

func _ready() -> void:
	set_process(true)
	_apply_theme()
	_build_shell()
	_show_job_selection()

func _process(delta: float) -> void:
	showcase_time += delta
	if showcase_turn_animating:
		return
	for i in range(showcase_objects.size()):
		var object := showcase_objects[i]
		if is_instance_valid(object):
			object.rotation.y += delta * (0.42 if i == 0 else -0.32)
			object.rotation.x = sin(showcase_time * 0.8 + float(i)) * 0.12

func _apply_theme() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	mouse_filter = Control.MOUSE_FILTER_STOP

func _build_shell() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var glow_top := Panel.new()
	glow_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	glow_top.custom_minimum_size.y = 5
	glow_top.add_theme_stylebox_override("panel", _flat_style(GOLD, 0, 0, Color.TRANSPARENT))
	glow_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow_top)

	scroll = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 0
	scroll.offset_right = 0
	scroll.offset_top = 5
	scroll.offset_bottom = 0
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.follow_focus = false
	scroll.scroll_deadzone = 18
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 28)
	scroll.add_child(margin)

	page = VBoxContainer.new()
	page.layout_direction = Control.LAYOUT_DIRECTION_RTL
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 20)
	margin.add_child(page)

	var scrollbar := StyleBoxFlat.new()
	scroll.add_theme_stylebox_override("scroll", _flat_style(Color("#0B1726"), 8, 0, Color.TRANSPARENT))
	scroll.add_theme_stylebox_override("grabber", _flat_style(Color("#6685A5"), 8, 0, Color.TRANSPARENT))
	scroll.add_theme_stylebox_override("grabber_highlight", _flat_style(BLUE, 8, 0, Color.TRANSPARENT))
	scroll.add_theme_stylebox_override("grabber_pressed", _flat_style(GOLD, 8, 0, Color.TRANSPARENT))

func _clear_page() -> void:
	stats_labels.clear()
	showcase_objects.clear()
	showcase_pawn = null
	showcase_die = null
	showcase_is_ready = false
	for child in page.get_children():
		child.queue_free()
	if is_instance_valid(scroll):
		scroll.scroll_vertical = 0

func _heading(title: String, subtitle: String = "") -> void:
	var hero := PanelContainer.new()
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.add_theme_stylebox_override("panel", _panel_style(Color("#1A3551"), 22, GOLD))
	page.add_child(hero)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 7)
	hero.add_child(inner)

	var brand := Label.new()
	brand.text = "✦  ALI ASAN  •  بازی آموزشی"
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", BLUE)
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	inner.add_child(brand)

	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 38)
	title_label.add_theme_color_override("font_color", GOLD)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	inner.add_child(title_label)

	_add_3d_showcase()
	if not subtitle.is_empty():
		var sub := Label.new()
		sub.text = subtitle
		sub.add_theme_font_size_override("font_size", 17)
		sub.add_theme_color_override("font_color", MUTED)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		inner.add_child(sub)


func _add_3d_showcase() -> void:
	# Keep the preview lightweight for mobile devices and skip rendering in CI.
	showcase_objects.clear()
	showcase_pawn = null
	showcase_die = null
	showcase_is_ready = false
	showcase_turn_animating = false
	if DisplayServer.get_name() == "headless":
		return
	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.custom_minimum_size.y = 500
	frame.add_theme_stylebox_override("panel", _panel_style(Color("#10243A"), 18, Color("#52799D")))
	page.add_child(frame)
	var viewport_box := SubViewportContainer.new()
	viewport_box.stretch = true
	viewport_box.custom_minimum_size = Vector2(0, 500)
	viewport_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.add_child(viewport_box)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 500)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.world_3d = World3D.new()
	viewport_box.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#0B1C2D")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8BAFC8")
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_energy = 0.68
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	env.tonemap_exposure = 1.12
	environment.environment = env
	world.add_child(environment)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 10.5, 13.0)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 43.0
	world.add_child(camera)
	camera.look_at(Vector3(0, 0.62, -0.10), Vector3.UP)
	camera.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, -12)
	sun.light_energy = 1.55
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 22.0
	world.add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-4.0, 4.2, 4.5)
	fill.light_color = Color("#75CFFF")
	fill.light_energy = 0.55
	fill.omni_range = 14.0
	world.add_child(fill)
	var warm := OmniLight3D.new()
	warm.position = Vector3(4.0, 3.2, -3.0)
	warm.light_color = Color("#FFD166")
	warm.light_energy = 0.55
	warm.omni_range = 12.0
	world.add_child(warm)

	# Raised diorama foundation, central road and sidewalks.
	_add_showcase_box(world, Vector3(0, -0.38, 0), Vector3(11.6, 0.48, 6.4), Color("#153748"))
	_add_showcase_box(world, Vector3(0, -0.105, 0), Vector3(11.2, 0.12, 6.0), Color("#416B65"))
	_add_showcase_box(world, Vector3(0, -0.025, 0.55), Vector3(10.7, 0.08, 1.65), Color("#26394B"))
	for i in range(13):
		var stripe := _add_showcase_box(world, Vector3(-4.95 + float(i) * 0.82, 0.025, 0.55), Vector3(0.42, 0.018, 0.055), Color("#E7E8D8"))
		stripe.rotation.y = 0.0
	_add_showcase_box(world, Vector3(0, 0.02, -1.65), Vector3(10.5, 0.10, 1.55), Color("#56836F"))

	# A complete compact board route with colored, raised spaces.
	var tile_colors: Array[Color] = [
		Color("#F2C45B"), Color("#58B99A"), Color("#5B9FD2"), Color("#B59AE8"),
		Color("#E58A72"), Color("#58B99A"), Color("#F2C45B"), Color("#5B9FD2"),
		Color("#B59AE8"), Color("#E58A72"), Color("#58B99A"), Color("#F2C45B")
	]
	var tile_positions: Array[Vector3] = []
	for i in range(4):
		tile_positions.append(Vector3(-4.35 + float(i) * 2.9, 0.16, 2.35))
	for i in range(4):
		tile_positions.append(Vector3(4.35, 0.16, 1.65 - float(i) * 1.15))
	for i in range(4):
		tile_positions.append(Vector3(4.35 - float(i) * 2.9, 0.16, -2.35))
	for i in range(tile_positions.size()):
		var tile_pos: Vector3 = tile_positions[i]
		_add_showcase_box(world, tile_pos + Vector3(0, -0.015, 0), Vector3(1.05, 0.28, 0.82), Color("#13283B"))
		_add_showcase_box(world, tile_pos + Vector3(0, 0.145, 0), Vector3(0.96, 0.12, 0.73), tile_colors[i])
		_add_showcase_box(world, tile_pos + Vector3(0, 0.215, 0), Vector3(0.76, 0.025, 0.53), Color("#F4EBD8"))

	# Detailed low-poly buildings, storefronts, windows and street furniture.
	_add_showcase_building(world, Vector3(-4.15, 0.0, -1.55), Vector3(1.35, 1.75, 1.15), Color("#397FA4"), Color("#F2C45B"))
	_add_showcase_building(world, Vector3(-1.95, 0.0, -1.55), Vector3(1.35, 2.45, 1.15), Color("#3E9B7C"), Color("#EAF3F7"))
	_add_showcase_building(world, Vector3(0.25, 0.0, -1.55), Vector3(1.35, 1.65, 1.15), Color("#8A70B8"), Color("#F2C45B"))
	_add_showcase_building(world, Vector3(2.45, 0.0, -1.55), Vector3(1.35, 2.15, 1.15), Color("#C8755F"), Color("#EAF3F7"))
	_add_showcase_building(world, Vector3(4.45, 0.0, -1.55), Vector3(1.15, 1.45, 1.05), Color("#397FA4"), Color("#F2C45B"))
	_add_showcase_tree(world, Vector3(-4.9, 0.0, 0.65))
	_add_showcase_tree(world, Vector3(4.9, 0.0, 0.65))
	_add_showcase_lamp(world, Vector3(-3.2, 0.0, 0.35))
	_add_showcase_lamp(world, Vector3(3.2, 0.0, 0.35))

	# Premium city presentation: plaza, skyline silhouettes and illuminated landmarks.
	_add_showcase_box(world, Vector3(0, -0.02, -2.85), Vector3(10.8, 0.10, 0.48), Color("#274A5B"))
	for i in range(7):
		var x := -4.6 + float(i) * 1.52
		var h := 1.2 + float((i * 7) % 4) * 0.38
		var tower_color := [Color("#24445B"), Color("#2B5368"), Color("#315D70")][i % 3]
		_add_showcase_building(world, Vector3(x, 0.0, -2.72), Vector3(0.72, h, 0.48), tower_color, Color("#4E8192"))
		for row in range(3):
			_add_showcase_box(world, Vector3(x, 0.35 + float(row) * 0.32, -2.455), Vector3(0.12, 0.16, 0.025), Color("#A9E4F5"))
	# Landmark fountain and landscaped islands.
	_add_showcase_cylinder(world, Vector3(0, 0.10, 0.45), 0.62, 0.16, Color("#4B8FA8"))
	_add_showcase_cylinder(world, Vector3(0, 0.20, 0.45), 0.42, 0.10, Color("#69C8E2"))
	_add_showcase_sphere(world, Vector3(0, 0.48, 0.45), 0.14, Color("#A9EDFF"))
	for x in [-2.2, 2.2]:
		_add_showcase_box(world, Vector3(x, 0.07, 0.42), Vector3(0.95, 0.12, 0.72), Color("#356C5B"))
		_add_showcase_tree(world, Vector3(x, 0.13, 0.42))

	# Articulated stylized player: torso, head, arms and legs.
	var pawn := Node3D.new()
	pawn.position = Vector3(-4.35, 0.30, 2.35)
	showcase_pawn = pawn
	showcase_is_ready = true
	world.add_child(pawn)
	_add_showcase_capsule(pawn, Vector3(0, 0.73, 0), 0.25, 0.72, Color("#2F8FD0"))
	_add_showcase_sphere(pawn, Vector3(0, 1.30, 0), 0.235, Color("#F4C69B"))
	_add_showcase_sphere(pawn, Vector3(0, 1.43, -0.035), 0.24, Color("#24354B"))
	_add_showcase_capsule(pawn, Vector3(-0.31, 0.73, 0), 0.085, 0.48, Color("#F4C69B"))
	_add_showcase_capsule(pawn, Vector3(0.31, 0.73, 0), 0.085, 0.48, Color("#F4C69B"))
	_add_showcase_capsule(pawn, Vector3(-0.13, 0.25, 0), 0.105, 0.48, Color("#263B58"))
	_add_showcase_capsule(pawn, Vector3(0.13, 0.25, 0), 0.105, 0.48, Color("#263B58"))
	_add_showcase_box(pawn, Vector3(-0.13, 0.055, 0.055), Vector3(0.22, 0.10, 0.34), Color("#F4F6FA"))
	_add_showcase_box(pawn, Vector3(0.13, 0.055, 0.055), Vector3(0.22, 0.10, 0.34), Color("#F4F6FA"))
	showcase_objects.append(pawn)

	var die := Node3D.new()
	die.position = Vector3(4.35, 0.72, 2.35)
	showcase_die = die
	world.add_child(die)
	var die_mesh_instance := MeshInstance3D.new()
	var die_mesh := BoxMesh.new()
	die_mesh.size = Vector3(0.78, 0.78, 0.78)
	die_mesh_instance.mesh = die_mesh
	die_mesh_instance.material_override = _metal_material(Color("#F5F7FB"), 0.08)
	die.add_child(die_mesh_instance)
	for pip in [Vector3(-0.18, 0.0, 0.402), Vector3(0.18, 0.0, 0.402), Vector3(0.0, 0.0, 0.402)]:
		_add_showcase_sphere(die, pip, 0.055, Color("#21364C"))
	showcase_objects.append(die)

func _add_showcase_box(parent: Node3D, at: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	item.mesh = mesh
	item.position = at
	item.material_override = _metal_material(tint, 0.03)
	parent.add_child(item)
	return item

func _add_showcase_sphere(parent: Node3D, at: Vector3, radius: float, tint: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	item.mesh = mesh
	item.position = at
	item.material_override = _metal_material(tint, 0.02)
	parent.add_child(item)
	return item

func _add_showcase_capsule(parent: Node3D, at: Vector3, radius: float, height: float, tint: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	item.mesh = mesh
	item.position = at
	item.material_override = _metal_material(tint, 0.02)
	parent.add_child(item)
	return item

func _add_showcase_building(parent: Node3D, at: Vector3, dimensions: Vector3, wall: Color, roof: Color) -> void:
	_add_showcase_box(parent, at + Vector3(0, dimensions.y * 0.5, 0), dimensions, wall)
	_add_showcase_box(parent, at + Vector3(0, dimensions.y + 0.10, 0), Vector3(dimensions.x * 1.10, 0.20, dimensions.z * 1.10), roof)
	for side in [-1.0, 1.0]:
		for level in range(2):
			for column in range(2):
				var x := (float(column) - 0.5) * dimensions.x * 0.48
				var window_y := 0.42 + float(level) * minf(0.55, dimensions.y * 0.30)
				_add_showcase_window(parent, at + Vector3(x, window_y, side * dimensions.z * 0.505), Color("#BDEBFA"))
	# A contrasting ground-floor shop front and canopy.
	_add_showcase_box(parent, at + Vector3(0, 0.30, dimensions.z * 0.515), Vector3(dimensions.x * 0.72, 0.38, 0.045), Color("#17344C"))
	_add_showcase_box(parent, at + Vector3(0, 0.55, dimensions.z * 0.57), Vector3(dimensions.x * 0.84, 0.09, 0.18), roof)

func _add_showcase_cylinder(parent: Node3D, at: Vector3, radius: float, height: float, tint: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	item.mesh = mesh
	item.position = at
	item.material_override = _metal_material(tint, 0.18)
	parent.add_child(item)
	return item

func _add_showcase_window(parent: Node3D, at: Vector3, tint: Color) -> MeshInstance3D:
	var window := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.20, 0.25, 0.035)
	window.mesh = mesh
	window.position = at
	window.material_override = _metal_material(tint, 0.12)
	parent.add_child(window)
	return window

func _add_showcase_tree(parent: Node3D, at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.075
	trunk_mesh.bottom_radius = 0.12
	trunk_mesh.height = 0.62
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 0.31, 0)
	trunk.material_override = _metal_material(Color("#8B654B"), 0.0)
	parent.add_child(trunk)
	_add_showcase_sphere(parent, at + Vector3(0, 0.92, 0), 0.40, Color("#39A879"))
	_add_showcase_sphere(parent, at + Vector3(-0.22, 0.80, 0.08), 0.27, Color("#45B985"))

func _add_showcase_lamp(parent: Node3D, at: Vector3) -> void:
	_add_showcase_box(parent, at + Vector3(0, 0.72, 0), Vector3(0.07, 1.44, 0.07), Color("#293B50"))
	_add_showcase_box(parent, at + Vector3(0.13, 1.40, 0), Vector3(0.34, 0.08, 0.12), Color("#293B50"))
	_add_showcase_sphere(parent, at + Vector3(0.28, 1.34, 0), 0.10, Color("#FFE29A"))

func _metal_material(tint: Color, metallic_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = metallic_value
	material.roughness = 0.42
	return material


func _panel(title: String) -> VBoxContainer:
	var outer := PanelContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.add_theme_stylebox_override("panel", _panel_style(PANEL, 18))
	page.add_child(outer)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 12)
	outer.add_child(inner)
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", GOLD)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	inner.add_child(label)
	return inner

func _add_learning_academy() -> void:
	var academy := _panel("🎓 آکادمی گردش پول | آموزش مرحله‌به‌مرحله")
	academy.add_child(_body_label("قبل از شروع، چهار مفهوم کلیدی را یاد بگیر. هر درس کوتاه است و در جریان بازی کاربرد دارد."))
	var lessons := [
		{"title":"۱. جریان نقدی چیست؟","body":"پولی که در یک ماه وارد می‌شود منهای هزینه‌ها و قسط‌ها. مثبت بودن آن یعنی در این شبیه‌ساز، دخل ماهانه از خرج بیشتر است."},
		{"title":"۲. دارایی و بدهی","body":"دارایی چیزی است که ارزش اقتصادی دارد؛ بدهی تعهد پرداخت است. ارزش خالص از جمع پول نقد و ارزش دارایی‌ها، پس از کسر بدهی به دست می‌آید."},
		{"title":"۳. درآمد فعال و غیرفعال","body":"درآمد فعال با انجام کار به دست می‌آید. درآمد غیرفعال در بازی از بعضی دارایی‌های فرضی ایجاد می‌شود؛ اما ممکن است هزینه و ریسک هم داشته باشد."},
		{"title":"۴. ریسک و تنوع","body":"قیمت‌های بازار بازی تغییر می‌کنند و هیچ نتیجه‌ای تضمین‌شده نیست. پخش کردن منابع میان گزینه‌های مختلف، مفهوم تنوع را آموزش می‌دهد؛ نه تضمین سود."}
	]
	for lesson in lessons:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _panel_style(Color("#19334D"), 15, Color("#5A83A5")))
		academy.add_child(card)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 6)
		card.add_child(content)
		var title_label := Label.new()
		title_label.text = str(lesson["title"])
		title_label.add_theme_font_size_override("font_size", 19)
		title_label.add_theme_color_override("font_color", GOLD)
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		content.add_child(title_label)
		var body_label := _body_label(str(lesson["body"]))
		body_label.add_theme_font_size_override("font_size", 16)
		content.add_child(body_label)
	var note := _body_label("نکته: این یک بازی آموزشی با تومان و دارایی‌های کاملاً فرضی است؛ قیمت‌ها و بازدهی‌ها توصیه مالی یا پیش‌بینی بازار واقعی نیستند.")
	note.add_theme_color_override("font_color", Color("#FFDFA0"))
	academy.add_child(note)

func _show_job_selection() -> void:
	job_page = true
	_clear_page()
	_heading("گردش پول", "از صفر شروع کن؛ مهارت مدیریت پولت را در یک دنیای شبیه‌سازی‌شده بساز.")
	var intro := _panel("🎯 مسیر یادگیری تو")
	var explain := _body_label("در این بازی با موجودی صفر تومان شروع می‌کنی. شغل انتخاب کن، دخل‌وخرج را مدیریت کن و با ساخت دارایی‌های مجازی، جریان نقدی خودت را بهتر بشناس.")
	intro.add_child(explain)
	_add_learning_academy()
	for job_id in BoardData.JOBS.keys():
		var job: Dictionary = BoardData.JOBS[job_id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(PANEL_ALT, 15, Color("#385776")))
		intro.add_child(card)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 8)
		card.add_child(col)
		var name_label := Label.new()
		name_label.text = str(job["title"])
		name_label.add_theme_font_size_override("font_size", 22)
		name_label.add_theme_color_override("font_color", TEXT)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		col.add_child(name_label)
		var details := Label.new()
		details.text = "حقوق ماهانه: %s   •   هزینه: %s" % [game.money(int(job["salary"])), game.money(int(job["expenses"]))]
		details.add_theme_font_size_override("font_size", 16)
		details.add_theme_color_override("font_color", MUTED)
		details.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(details)
		var choose := _button("انتخاب این شغل  ←", GREEN)
		choose.pressed.connect(_start_game.bind(job_id))
		col.add_child(choose)
	var load_panel := _panel("💾 ادامه مسیر")
	var load_button := _button("بارگذاری آخرین ذخیره", BLUE)
	load_button.disabled = not SaveManager.has_save()
	load_button.pressed.connect(_load_game)
	load_panel.add_child(load_button)
	_add_footer()

func _start_game(job_id: String) -> void:
	game.start_game(job_id)
	_show_game()
	_autosave_game()

func _show_game() -> void:
	job_page = false
	_clear_page()
	var job: Dictionary = BoardData.JOBS.get(game.job_id, BoardData.JOBS["employee"])
	_heading("گردش پول", "%s  •  ماه %s  •  %s" % [job["title"], game._fa(str(game.month)), "مرحله توسعه" if game.on_fast_track else "مسیر اصلی"])
	_build_stats()
	_build_board()
	_build_controls()
	_build_market()
	_build_assets()
	_build_log()
	_add_footer()
	_refresh_game()

func _build_stats() -> void:
	var heading := Label.new()
	heading.text = "نمای کلی وضعیت مالی"
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override("font_color", TEXT)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	page.add_child(heading)
	var stats := GridContainer.new()
	stats.columns = 2
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_theme_constant_override("h_separation", 9)
	stats.add_theme_constant_override("v_separation", 9)
	page.add_child(stats)
	_add_stat(stats, "💰 پول نقد", "cash", GREEN)
	_add_stat(stats, "💼 حقوق این ماه", "salary", BLUE)
	_add_stat(stats, "♻ درآمد غیرفعال", "passive", BLUE)
	_add_stat(stats, "↗ جریان نقدی", "flow", GOLD)
	_add_stat(stats, "◆ ارزش خالص", "net", TEXT)
	_add_stat(stats, "🏠 ارزش دارایی‌ها", "asset_value", GOLD)
	_add_stat(stats, "▣ بدهی باقی‌مانده", "debt", RED)
	_add_stat(stats, "⌁ هزینه ماهانه", "expenses", MUTED)

func _add_stat(parent: Control, title: String, key: String, accent: Color) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _panel_style(PANEL_ALT, 15, accent))
	parent.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	card.add_child(col)
	var name_label := Label.new()
	name_label.text = title
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.add_theme_color_override("font_color", MUTED)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(name_label)
	var value_label := Label.new()
	value_label.text = "۰"
	value_label.add_theme_font_size_override("font_size", 21)
	value_label.add_theme_color_override("font_color", accent)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(value_label)
	stats_labels[key] = value_label

func _build_board() -> void:
	var box := _panel("🎲 صفحه بازی")
	board_status = _body_label("")
	box.add_child(board_status)
	board_grid = GridContainer.new()
	board_grid.columns = 3
	board_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_grid.add_theme_constant_override("h_separation", 7)
	board_grid.add_theme_constant_override("v_separation", 7)
	box.add_child(board_grid)
	_refresh_board()

func _refresh_board() -> void:
	if not is_instance_valid(board_grid):
		return
	for child in board_grid.get_children():
		child.queue_free()
	var tiles: Array = BoardData.BOARD
	if game.on_fast_track:
		tiles = [
			{"title":"سرمایه‌گذاری بزرگ","type":"opportunity"},{"title":"رشد کسب‌وکار","type":"event"},{"title":"بازار بزرگ","type":"market"},{"title":"اثر اجتماعی","type":"charity"},
			{"title":"هزینه توسعه","type":"expense"},{"title":"فرصت تجاری","type":"opportunity"},{"title":"قرارداد تازه","type":"event"},{"title":"بازار بزرگ","type":"market"},
			{"title":"درآمد دارایی‌ها","type":"salary"},{"title":"طرح توسعه","type":"opportunity"},{"title":"اثر اجتماعی","type":"charity"},{"title":"اتفاق ویژه","type":"event"}
		]
	for i in range(tiles.size()):
		var tile: Dictionary = tiles[i]
		var is_here := i == game.board_position
		var tile_button := Button.new()
		tile_button.text = ("●  " if is_here else "") + str(tile["title"])
		tile_button.custom_minimum_size = Vector2(0, 82)
		tile_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile_button.add_theme_font_size_override("font_size", 15)
		tile_button.add_theme_color_override("font_color", Color("#102033") if is_here else TEXT)
		var tile_color := GOLD if is_here else _tile_color(str(tile["type"]))
		tile_button.add_theme_stylebox_override("normal", _panel_style(tile_color, 12, Color("#FFFFFF") if is_here else Color("#38516C")))
		tile_button.add_theme_stylebox_override("disabled", _panel_style(tile_color, 12, Color("#FFFFFF") if is_here else Color("#38516C")))
		tile_button.disabled = true
		board_grid.add_child(tile_button)
	board_status.text = "مهره روی خانه %s از %s قرار دارد. %s" % [game._fa(str(game.board_position + 1)), game._fa(str(tiles.size())), "مرحله توسعه" if game.on_fast_track else "مسیر اصلی"]

func _build_controls() -> void:
	var box := _panel("⚡ نوبت و مدیریت")
	var help_button := _button("🎓 راهنمای بازی و مفاهیم مالی", PURPLE)
	help_button.pressed.connect(_show_learning_dialog)
	box.add_child(help_button)
	dice_label = _body_label("برای شروع نوبت، تاس بینداز.")
	dice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dice_label.add_theme_font_size_override("font_size", 19)
	box.add_child(dice_label)
	roll_button = _button("🎲  انداختن تاس و رفتن به ماه بعد", GOLD)
	roll_button.custom_minimum_size.y = 68
	roll_button.pressed.connect(_roll_dice)
	box.add_child(roll_button)
	var actions := GridContainer.new()
	actions.columns = 2
	actions.add_theme_constant_override("h_separation", 9)
	actions.add_theme_constant_override("v_separation", 8)
	box.add_child(actions)
	var save_button := _button("💾 ذخیره بازی", BLUE)
	save_button.pressed.connect(_save_game)
	actions.add_child(save_button)
	var loan_button := _button("وام آموزشی", PURPLE)
	loan_button.pressed.connect(_take_loan)
	actions.add_child(loan_button)
	var charity_button := _button("کمک اجتماعی", GREEN)
	charity_button.pressed.connect(_donate)
	actions.add_child(charity_button)
	var restart_button := _button("شروع بازی تازه", RED)
	restart_button.pressed.connect(_confirm_new_game)
	actions.add_child(restart_button)
	if game.fast_track_unlocked:
		var fast_button := _button("مرحله دوم" if not game.on_fast_track else "مسیر اصلی", GOLD)
		fast_button.pressed.connect(_toggle_fast_track)
		actions.add_child(fast_button)

func _build_market() -> void:
	market_container = _panel("🛍 بازار فرصت‌های آموزشی")
	market_container.add_child(_body_label("قیمت‌ها و درآمدها کاملاً فرضی‌اند و فقط برای تمرین تصمیم‌گیری در بازی هستند."))
	var ids := ["gold", "currency", "fund", "shop", "property", "fast_business", "commercial"]
	for asset_id in ids:
		var data: Dictionary = BoardData.ASSETS[asset_id]
		var locked: bool = asset_id in ["fast_business", "commercial"] and not game.fast_track_unlocked
		var row := PanelContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_stylebox_override("panel", _panel_style(PANEL_ALT, 13, Color("#385776")))
		market_container.add_child(row)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 7)
		row.add_child(content)
		var name_label := Label.new()
		name_label.text = str(data["title"])
		name_label.add_theme_font_size_override("font_size", 19)
		name_label.add_theme_color_override("font_color", TEXT)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		content.add_child(name_label)
		var details := Label.new()
		details.text = "قیمت: %s   •   درآمد ماهانه: %s" % [game.money(game.market_price(asset_id)), game.money(int(data["income"]))]
		details.add_theme_font_size_override("font_size", 15)
		details.add_theme_color_override("font_color", MUTED)
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		content.add_child(details)
		var button := _button("خرید دارایی", BLUE)
		button.disabled = locked or game.cash < game.market_price(asset_id)
		button.pressed.connect(_buy_asset.bind(asset_id))
		content.add_child(button)

func _build_assets() -> void:
	assets_container = _panel("🏆 دارایی‌های من")
	if game.assets.is_empty():
		assets_container.add_child(_body_label("هنوز دارایی‌ای نخریده‌ای. فرصت‌های بازار را بررسی کن."))
		return
	for i in range(game.assets.size()):
		var asset: Dictionary = game.assets[i]
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _panel_style(PANEL_ALT, 13, GOLD))
		assets_container.add_child(row)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 8)
		row.add_child(content)
		var info := Label.new()
		info.text = "%s\nارزش بازار: %s\nدرآمد ماهانه: %s" % [asset["title"], game.money(int(asset["value"])), game.money(int(asset["income"]))]
		info.add_theme_font_size_override("font_size", 17)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_color_override("font_color", TEXT)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		content.add_child(info)
		var sell := _button("فروش دارایی", RED)
		sell.pressed.connect(_sell_asset.bind(i))
		content.add_child(sell)

func _build_log() -> void:
	var box := _panel("📜 گزارش اتفاقات")
	log_view = RichTextLabel.new()
	log_view.bbcode_enabled = false
	log_view.fit_content = true
	log_view.scroll_active = false
	log_view.custom_minimum_size.y = 140
	log_view.add_theme_font_size_override("normal_font_size", 16)
	log_view.add_theme_color_override("default_color", TEXT)
	box.add_child(log_view)

func _refresh_game() -> void:
	if job_page:
		return
	stats_labels["cash"].text = game.money(game.cash)
	stats_labels["salary"].text = game.money(game.income_this_month)
	stats_labels["passive"].text = game.money(game.passive_income)
	stats_labels["flow"].text = game.money(game.monthly_cashflow())
	stats_labels["net"].text = game.money(game.net_worth())
	stats_labels["asset_value"].text = game.money(_total_asset_value())
	stats_labels["debt"].text = game.money(game.debt)
	stats_labels["expenses"].text = game.money(game.monthly_expenses)
	_refresh_board()
	if is_instance_valid(log_view):
		log_view.clear()
		for line in game.logs:
			log_view.append_text("• " + line + "\n")
	if is_instance_valid(roll_button):
		roll_button.disabled = game.job_id.is_empty()

func _roll_dice() -> void:
	var result := game.next_turn()
	if not bool(result.get("ok", false)):
		return
	var dice_value := int(result.get("dice", 1))
	_show_game()
	_animate_showcase_turn(dice_value)
	dice_label.text = "🎲 تاس: %s\n%s" % [game._fa(str(dice_value)), str(result.get("message", "نوبت انجام شد."))]
	_autosave_game()

func _buy_asset(asset_id: String) -> void:
	var result := game.buy_asset(asset_id)
	if not bool(result.get("ok", false)):
		game.add_log(str(result.get("message", "خرید انجام نشد.")))
	_show_game()
	_autosave_game()

func _sell_asset(index: int) -> void:
	var result: Dictionary = game.sell_asset(index)
	if not bool(result.get("ok", false)):
		game.add_log(str(result.get("message", "فروش انجام نشد.")))
	_show_game()
	_autosave_game()

func _take_loan() -> void:
	var amount: int = maxi(1000000, int(game.salary / 2))
	var result := game.take_loan(amount)
	if not result["ok"]:
		game.add_log(result["message"])
	_show_game()
	_autosave_game()

func _donate() -> void:
	var result := game.donate(1000000)
	if not result["ok"]:
		game.add_log(result["message"])
	_show_game()
	_autosave_game()

func _toggle_fast_track() -> void:
	game.on_fast_track = not game.on_fast_track
	game.board_position = 0
	game.add_log("به %s منتقل شدی." % ("مرحله توسعه" if game.on_fast_track else "مسیر اصلی"))
	_show_game()
	_autosave_game()

func _save_game() -> void:
	if SaveManager.save_game(game):
		game.add_log("ذخیره بازی با موفقیت انجام شد.")
	else:
		game.add_log("ذخیره بازی ناموفق بود.")
	_show_game()

func _load_game() -> void:
	if SaveManager.load_game(game):
		_show_game()
	else:
		game.add_log("بارگذاری ذخیره ناموفق بود یا فایل ذخیره معتبر نیست.")
		_show_job_selection()

func _autosave_game() -> void:
	if not game.job_id.is_empty():
		SaveManager.save_game(game)

func _confirm_new_game() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "شروع مسیر تازه"
	dialog.dialog_text = "بازی فعلی ذخیره شده است. با شروع بازی تازه، مسیر فعلی جایگزین ذخیره خودکار خواهد شد. ادامه می‌دهی؟"
	dialog.ok_button_text = "شروع بازی تازه"
	dialog.cancel_button_text = "ادامه بازی فعلی"
	add_child(dialog)
	dialog.confirmed.connect(func():
		game = GameState.new()
		_show_job_selection()
		dialog.queue_free()
	)
	dialog.canceled.connect(func(): dialog.queue_free())
	dialog.popup_centered()

func _show_learning_dialog() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "راهنمای گردش پول"
	dialog.dialog_text = "۱) هر نوبت تاس بینداز تا ماه و خانه بازی جلو برود.\n\n۲) جریان نقدی را بررسی کن: درآمد فعال + درآمد دارایی‌ها - هزینه‌ها - اقساط.\n\n۳) قیمت دارایی‌های فرضی با بازار تغییر می‌کند؛ خرید یا فروش بدون ریسک نیست.\n\n۴) وام، بدهی و قسط ایجاد می‌کند. پیش از گرفتن وام اثر قسط را روی جریان نقدی ببین.\n\n۵) ذخیره خودکار پس از عملیات اصلی انجام می‌شود؛ دکمه ذخیره دستی هم در دسترس است.\n\nاین بازی صرفاً آموزشی است و قیمت‌ها یا درآمدها پیش‌بینی و توصیه مالی واقعی نیستند."
	dialog.min_size = Vector2i(560, 520)
	add_child(dialog)
	dialog.popup_centered()
	dialog.confirmed.connect(func(): dialog.queue_free())

func _animate_showcase_turn(dice_value: int) -> void:
	if not showcase_is_ready or not is_instance_valid(showcase_pawn) or not is_instance_valid(showcase_die):
		return
	showcase_turn_animating = true
	var die_tween := create_tween()
	die_tween.finished.connect(func(): showcase_turn_animating = false)
	die_tween.set_parallel(true)
	die_tween.tween_property(showcase_die, "rotation", showcase_die.rotation + Vector3(PI * 2.0, PI * 3.0, PI * 1.5), 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	die_tween.tween_property(showcase_die, "position:y", 1.25, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	die_tween.chain().tween_property(showcase_die, "position:y", 0.72, 0.30).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	var path: Array[Vector3] = _showcase_board_path()
	var target_index := game.board_position % path.size()
	var target := path[target_index] + Vector3(0, 0.30, 0)
	var pawn_tween := create_tween()
	pawn_tween.tween_property(showcase_pawn, "position", target + Vector3(0, 0.32, 0), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pawn_tween.tween_property(showcase_pawn, "position", target, 0.20).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _showcase_board_path() -> Array[Vector3]:
	return [
		Vector3(-4.35, 0.0, 2.35), Vector3(-1.45, 0.0, 2.35), Vector3(1.45, 0.0, 2.35), Vector3(4.35, 0.0, 2.35),
		Vector3(4.35, 0.0, 1.65), Vector3(4.35, 0.0, 0.50), Vector3(4.35, 0.0, -0.65), Vector3(4.35, 0.0, -1.80),
		Vector3(4.35, 0.0, -2.35), Vector3(1.45, 0.0, -2.35), Vector3(-1.45, 0.0, -2.35), Vector3(-4.35, 0.0, -2.35)
	]

func _total_asset_value() -> int:
	var total := 0
	for asset in game.assets:
		total += int(asset.get("value", 0))
	return total

func _tile_color(tile_type: String) -> Color:
	match tile_type:
		"salary":
			return Color("#285A50")
		"opportunity":
			return Color("#284E70")
		"expense":
			return Color("#70413F")
		"market":
			return Color("#65512B")
		"charity":
			return Color("#4C426D")
		_:
			return PANEL_RAISED

func _body_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", MUTED)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return label

func _button(caption: String, accent: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 64
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color("#142033") if accent == GOLD else TEXT)
	button.add_theme_color_override("font_hover_color", Color("#142033") if accent == GOLD else TEXT)
	button.add_theme_color_override("font_pressed_color", TEXT)
	button.add_theme_color_override("font_disabled_color", Color("#71849A"))
	button.add_theme_constant_override("h_separation", 10)
	button.add_theme_stylebox_override("normal", _button_face(accent if accent == GOLD else PANEL_RAISED, accent, 11, 0, false))
	button.add_theme_stylebox_override("hover", _button_face(accent.lightened(0.12) if accent == GOLD else Color("#315477"), accent.lightened(0.22), 11, 0, true))
	button.add_theme_stylebox_override("pressed", _button_face(Color("#10243A"), accent.darkened(0.12), 11, 5, false))
	button.add_theme_stylebox_override("disabled", _button_face(Color("#18283B"), Color("#34485F"), 11, 0, false))
	button.add_theme_stylebox_override("focus", _button_face(PANEL_RAISED, GOLD, 11, 0, true))
	button.add_theme_constant_override("outline_size", 1)
	return button

func _button_face(fill: Color, accent: Color, radius: int, pressed_depth: int, hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_color = accent
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 4 if pressed_depth == 0 else 1
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	style.shadow_size = 11 if not hovered else 14
	style.shadow_offset = Vector2(0, 5 - pressed_depth)
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.25
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 13 + pressed_depth
	style.content_margin_bottom = 17 - pressed_depth
	return style

func _panel_style(color: Color, radius: int, accent: Color = Color("#38516C")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_color = accent
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.30)
	style.shadow_size = 7
	style.shadow_offset = Vector2(0, 4)
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.2
	style.content_margin_left = 17
	style.content_margin_right = 17
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	return style

func _flat_style(color: Color, radius: int, shadow: int, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_size = shadow
	style.border_color = border
	style.set_border_width_all(0)
	return style

func _add_footer() -> void:
	var footer := Label.new()
	footer.text = "علی آسان | آموزش آسان تکنولوژی\nشبیه‌ساز آموزشی؛ بدون پول یا معامله واقعی."
	footer.add_theme_color_override("font_color", MUTED)
	footer.add_theme_font_size_override("font_size", 14)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(footer)
