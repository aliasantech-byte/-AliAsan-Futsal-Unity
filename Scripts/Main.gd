extends Control

var game := GameState.new()
var page: VBoxContainer
var board_status: Label
var stats_labels: Dictionary = {}
var log_view: RichTextLabel
var dice_label: Label
var roll_button: Button
var market_container: VBoxContainer
var assets_container: VBoxContainer
var board_grid: GridContainer
var job_page := true

const BG := Color("#0D1728")
const PANEL := Color("#172943")
const PANEL_ALT := Color("#203650")
const GOLD := Color("#F5C451")
const TEXT := Color("#EAF1FA")
const MUTED := Color("#A9B8CC")
const GREEN := Color("#35D18A")
const BLUE := Color("#65BDF4")
const RED := Color("#FF8C86")

func _ready() -> void:
	_build_shell()
	_show_job_selection()

func _build_shell() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 20)
	scroll.add_child(margin)
	page = VBoxContainer.new()
	page.layout_direction = Control.LAYOUT_DIRECTION_RTL
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 14)
	margin.add_child(page)

func _clear_page() -> void:
	for child in page.get_children():
		child.queue_free()

func _heading(title: String, subtitle: String = "") -> void:
	var top := VBoxContainer.new()
	top.add_theme_constant_override("separation", 4)
	page.add_child(top)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 31)
	title_label.add_theme_color_override("font_color", GOLD)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(title_label)
	if not subtitle.is_empty():
		var sub := Label.new()
		sub.text = subtitle
		sub.add_theme_font_size_override("font_size", 14)
		sub.add_theme_color_override("font_color", MUTED)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		top.add_child(sub)

func _panel(title: String) -> VBoxContainer:
	var outer := PanelContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.add_theme_stylebox_override("panel", _panel_style(PANEL, 16))
	page.add_child(outer)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	outer.add_child(inner)
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", GOLD)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	inner.add_child(label)
	return inner

func _show_job_selection() -> void:
	job_page = true
	_clear_page()
	_heading("گردش پول", "بازی آموزشی مدیریت پول | علی آسان")
	var intro := _panel("از صفر شروع کن")
	var explain := Label.new()
	explain.text = "در این بازی موجودی اولیه تو صفر تومان است. شغل خودت را انتخاب کن، درآمد و هزینه‌ها را مدیریت کن و با تصمیم‌های سنجیده به درآمد غیرفعال برس."
	explain.add_theme_color_override("font_color", TEXT)
	explain.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_child(explain)
	for job_id in BoardData.JOBS.keys():
		var job: Dictionary = BoardData.JOBS[job_id]
		var button := _button("%s\nحقوق %s | هزینه %s\n%s" % [job["title"], game.money(int(job["salary"])), game.money(int(job["expenses"])), job["description"]], GREEN)
		button.custom_minimum_size.y = 92
		button.pressed.connect(_start_game.bind(job_id))
		intro.add_child(button)
	var load_panel := _panel("ادامه بازی")
	var load_button := _button("بارگذاری آخرین ذخیره", BLUE)
	load_button.disabled = not SaveManager.has_save()
	load_button.pressed.connect(_load_game)
	load_panel.add_child(load_button)
	_add_footer()

func _start_game(job_id: String) -> void:
	game.start_game(job_id)
	_show_game()

func _show_game() -> void:
	job_page = false
	_clear_page()
	var job: Dictionary = BoardData.JOBS.get(game.job_id, BoardData.JOBS["employee"])
	_heading("گردش پول", "%s | ماه %s" % [job["title"], game._fa(str(game.month))])
	_build_stats()
	_build_board()
	_build_controls()
	_build_market()
	_build_assets()
	_build_log()
	_add_footer()
	_refresh_game()

func _build_stats() -> void:
	var stats := GridContainer.new()
	stats.columns = 2
	stats.add_theme_constant_override("h_separation", 8)
	stats.add_theme_constant_override("v_separation", 8)
	page.add_child(stats)
	_add_stat(stats, "پول نقد", "cash", GREEN)
	_add_stat(stats, "حقوق این ماه", "salary", BLUE)
	_add_stat(stats, "درآمد غیرفعال", "passive", BLUE)
	_add_stat(stats, "جریان نقدی ماهانه", "flow", GOLD)
	_add_stat(stats, "ارزش خالص", "net", TEXT)
	_add_stat(stats, "ارزش دارایی‌ها", "asset_value", GOLD)
	_add_stat(stats, "بدهی باقی‌مانده", "debt", RED)
	_add_stat(stats, "هزینه ماهانه", "expenses", MUTED)

func _add_stat(parent: Control, title: String, key: String, accent: Color) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _panel_style(PANEL_ALT, 12))
	parent.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	card.add_child(col)
	var name_label := Label.new()
	name_label.text = title
	name_label.add_theme_color_override("font_color", MUTED)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	col.add_child(name_label)
	var value_label := Label.new()
	value_label.text = "۰"
	value_label.add_theme_font_size_override("font_size", 17)
	value_label.add_theme_color_override("font_color", accent)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(value_label)
	stats_labels[key] = value_label

func _build_board() -> void:
	var box := _panel("صفحه بازی")
	board_status = Label.new()
	board_status.add_theme_color_override("font_color", TEXT)
	board_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(board_status)
	board_grid = GridContainer.new()
	board_grid.columns = 3
	board_grid.add_theme_constant_override("h_separation", 6)
	board_grid.add_theme_constant_override("v_separation", 6)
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
		tile_button.text = ("● " if is_here else "") + str(tile["title"])
		tile_button.custom_minimum_size = Vector2(0, 62)
		tile_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile_button.add_theme_font_size_override("font_size", 12)
		tile_button.add_theme_color_override("font_color", Color("#102033") if is_here else TEXT)
		var tile_color := GOLD if is_here else _tile_color(str(tile["type"]))
		tile_button.add_theme_stylebox_override("normal", _panel_style(tile_color, 9))
		tile_button.add_theme_stylebox_override("disabled", _panel_style(tile_color, 9))
		tile_button.disabled = true
		board_grid.add_child(tile_button)
	board_status.text = "مهره روی خانه %s از %s قرار دارد. %s" % [game._fa(str(game.board_position + 1)), game._fa(str(tiles.size())), "مرحله توسعه" if game.on_fast_track else "مسیر اصلی"]

func _build_controls() -> void:
	var box := _panel("نوبت و مدیریت")
	dice_label = Label.new()
	dice_label.text = "🎲 برای شروع نوبت تاس بینداز."
	dice_label.add_theme_font_size_override("font_size", 18)
	dice_label.add_theme_color_override("font_color", TEXT)
	dice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(dice_label)
	roll_button = _button("🎲 انداختن تاس و رفتن به ماه بعد", GOLD)
	roll_button.pressed.connect(_roll_dice)
	box.add_child(roll_button)
	var actions := GridContainer.new()
	actions.columns = 2
	actions.add_theme_constant_override("h_separation", 8)
	box.add_child(actions)
	var save_button := _button("ذخیره بازی", BLUE)
	save_button.pressed.connect(_save_game)
	actions.add_child(save_button)
	var loan_button := _button("دریافت وام آموزشی", BLUE)
	loan_button.pressed.connect(_take_loan)
	actions.add_child(loan_button)
	var charity_button := _button("کمک خیریه ۱ میلیون", GREEN)
	charity_button.pressed.connect(_donate)
	actions.add_child(charity_button)
	if game.fast_track_unlocked:
		var fast_button := _button("ورود به مرحله دوم" if not game.on_fast_track else "بازگشت به مسیر اصلی", GOLD)
		fast_button.pressed.connect(_toggle_fast_track)
		actions.add_child(fast_button)

func _build_market() -> void:
	market_container = _panel("بازار و فرصت‌های آموزشی")
	var intro := Label.new()
	intro.text = "قیمت‌ها و درآمدها فرضی‌اند و فقط برای تمرین تصمیم‌گیری در بازی استفاده می‌شوند."
	intro.add_theme_color_override("font_color", MUTED)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	market_container.add_child(intro)
	var ids := ["gold", "currency", "fund", "shop", "property", "fast_business", "commercial"]
	for asset_id in ids:
		var data: Dictionary = BoardData.ASSETS[asset_id]
		var locked: bool = asset_id in ["fast_business", "commercial"] and not game.fast_track_unlocked
		var button := _button("%s | %s | درآمد ماهانه %s" % [data["title"], game.money(game.market_price(asset_id)), game.money(int(data["income"]))], BLUE)
		button.disabled = locked or game.cash < game.market_price(asset_id)
		button.pressed.connect(_buy_asset.bind(asset_id))
		market_container.add_child(button)

func _build_assets() -> void:
	assets_container = _panel("دارایی‌های من")
	if game.assets.is_empty():
		var empty := Label.new()
		empty.text = "هنوز دارایی‌ای نخریده‌ای. فرصت‌های بازار را بررسی کن."
		empty.add_theme_color_override("font_color", MUTED)
		assets_container.add_child(empty)
		return
	for i in range(game.assets.size()):
		var asset: Dictionary = game.assets[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		assets_container.add_child(row)
		var info := Label.new()
		info.text = "%s\nارزش بازار: %s | درآمد ماهانه: %s" % [asset["title"], game.money(int(asset["value"])), game.money(int(asset["income"]))]
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_color_override("font_color", TEXT)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		var sell := _button("فروش", RED)
		sell.pressed.connect(_sell_asset.bind(i))
		row.add_child(sell)

func _build_log() -> void:
	var box := _panel("گزارش اتفاقات")
	log_view = RichTextLabel.new()
	log_view.bbcode_enabled = false
	log_view.fit_content = true
	log_view.custom_minimum_size.y = 110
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
	_show_game()
	if result.get("ok", false):
		dice_label.text = "🎲 تاس: %s | %s" % [game._fa(str(result["dice"])), result["message"]]

func _buy_asset(asset_id: String) -> void:
	var result := game.buy_asset(asset_id)
	if not result["ok"]:
		game.add_log(result["message"])
	_show_game()

func _sell_asset(index: int) -> void:
	var result: Dictionary = game.sell_asset(index)
	if not bool(result.get("ok", false)):
		game.add_log(str(result.get("message", "فروش انجام نشد.")))
	_show_game()

func _take_loan() -> void:
	var amount: int = maxi(1000000, int(game.salary / 2))
	var result := game.take_loan(amount)
	if not result["ok"]:
		game.add_log(result["message"])
	_show_game()

func _donate() -> void:
	var result := game.donate(1000000)
	if not result["ok"]:
		game.add_log(result["message"])
	_show_game()

func _toggle_fast_track() -> void:
	game.on_fast_track = not game.on_fast_track
	game.board_position = 0
	game.add_log("به %s منتقل شدی." % ("مرحله توسعه" if game.on_fast_track else "مسیر اصلی"))
	_show_game()

func _save_game() -> void:
	game.add_log("ذخیره بازی انجام شد.")
	if not SaveManager.save_game(game):
		game.add_log("ذخیره بازی ناموفق بود.")
	_show_game()

func _load_game() -> void:
	if SaveManager.load_game(game):
		_show_game()
	else:
		game.add_log("بارگذاری ذخیره ناموفق بود یا فایل ذخیره معتبر نیست.")
		_show_job_selection()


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
			return PANEL_ALT

func _button(caption: String, accent: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 48
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", TEXT if accent != GOLD else Color("#102033"))
	button.add_theme_stylebox_override("normal", _panel_style(accent if accent == GOLD else PANEL_ALT, 10))
	button.add_theme_stylebox_override("hover", _panel_style(accent.lightened(0.12) if accent == GOLD else Color("#304A68"), 10))
	return button

func _panel_style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_color = Color("#354B67")
	style.set_border_width_all(1)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _add_footer() -> void:
	var footer := Label.new()
	footer.text = "علی آسان | آموزش آسان تکنولوژی — شبیه‌ساز آموزشی؛ بدون معامله یا پول واقعی."
	footer.add_theme_color_override("font_color", MUTED)
	footer.add_theme_font_size_override("font_size", 12)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(footer)
