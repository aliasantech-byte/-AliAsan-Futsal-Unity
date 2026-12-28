extends Control

const JOB_INCOME := 25000000
const MONTHLY_COSTS := 18000000
const GOLD_COST := 12000000
const GOLD_VALUE := 12000000
const SHOP_COST := 30000000
const SHOP_INCOME := 4500000
const PROPERTY_COST := 85000000
const PROPERTY_INCOME := 9000000

var month := 1
var cash := 0
var assets_value := 0
var passive_income := 0
var debt := 0
var gold_units := 0
var owns_shop := false
var owns_property := false
var log_lines: Array[String] = ["به بازی گردش پول خوش آمدی. از صفر تومان شروع می‌کنی."]
var rng := RandomNumberGenerator.new()

var cash_label: Label
var passive_label: Label
var net_label: Label
var month_label: Label
var status_label: Label
var financial_label: Label
var log_label: RichTextLabel
var market_box: VBoxContainer
var roll_button: Button
var gold_button: Button
var shop_button: Button
var property_button: Button
var charity_button: Button

func _ready() -> void:
	rng.randomize()
	_build_ui()
	_refresh()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#101827")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	scroll.add_child(margin)

	var root := VBoxContainer.new()
	root.layout_direction = Control.LAYOUT_DIRECTION_RTL
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 14)
	margin.add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	root.add_child(header)
	var heading := Label.new()
	heading.text = "گردش پول"
	heading.add_theme_font_size_override("font_size", 34)
	heading.add_theme_color_override("font_color", Color("#F5C451"))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	month_label = Label.new()
	month_label.add_theme_font_size_override("font_size", 20)
	month_label.add_theme_color_override("font_color", Color("#D9E4F2"))
	header.add_child(month_label)

	var subtitle := Label.new()
	subtitle.text = "شبیه‌ساز آموزشی سواد مالی | نسخه آزمایشی علی آسان"
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color("#A9B8CC"))
	root.add_child(subtitle)

	var stats := VBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	root.add_child(stats)
	cash_label = _stat_card(stats, "پول نقد", "۰ تومان", Color("#25C878"))
	passive_label = _stat_card(stats, "درآمد غیرفعال", "۰ تومان", Color("#55B7F3"))
	net_label = _stat_card(stats, "جریان نقدی ماهانه", "۰ تومان", Color("#F5C451"))

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 14)
	root.add_child(middle)

	var left_panel := _panel(middle, "دفتر مالی")
	financial_label = Label.new()
	financial_label.name = "FinancialText"
	financial_label.text = "شغل: کارمند اداری\nحقوق ماهانه: ۲۵ میلیون تومان\nهزینه ماهانه: ۱۸ میلیون تومان\nدارایی‌ها: ۰ تومان\nبدهی‌ها: ۰ تومان"
	financial_label.add_theme_font_size_override("font_size", 17)
	financial_label.add_theme_color_override("font_color", Color("#E7EEF8"))
	financial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_panel.add_child(financial_label)
	status_label = Label.new()
	status_label.text = "هدف: درآمد غیرفعال را از هزینه‌های ماهانه بیشتر کن."
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color("#F5C451"))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_panel.add_child(status_label)

	var right_panel := _panel(middle, "فرصت‌های بازار")
	market_box = right_panel
	var intro := Label.new()
	intro.text = "پیشنهادهای آموزشی بازار (قیمت‌ها فرضی‌اند):"
	intro.add_theme_font_size_override("font_size", 14)
	intro.add_theme_color_override("font_color", Color("#A9B8CC"))
	market_box.add_child(intro)

	gold_button = _market_button(market_box, "خرید بسته طلای آموزشی | ۱۲ میلیون تومان", _buy_gold)
	shop_button = _market_button(market_box, "خرید کسب‌وکار کوچک | ۳۰ میلیون تومان", _buy_shop)
	property_button = _market_button(market_box, "خرید ملک اجاره‌ای | ۸۵ میلیون تومان", _buy_property)
	charity_button = _market_button(market_box, "کمک خیریه | ۲ میلیون تومان", _donate)

	var bottom := VBoxContainer.new()
	bottom.add_theme_constant_override("separation", 12)
	root.add_child(bottom)
	roll_button = Button.new()
	roll_button.text = "🎲 انداختن تاس و پایان ماه"
	roll_button.custom_minimum_size = Vector2(0, 58)
	roll_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll_button.add_theme_font_size_override("font_size", 20)
	roll_button.add_theme_color_override("font_color", Color("#102033"))
	roll_button.add_theme_stylebox_override("normal", _style(Color("#F5C451"), 12))
	roll_button.add_theme_stylebox_override("hover", _style(Color("#FFD875"), 12))
	roll_button.pressed.connect(_next_month)
	bottom.add_child(roll_button)

	var log_panel := PanelContainer.new()
	log_panel.add_theme_stylebox_override("panel", _panel_style())
	log_panel.custom_minimum_size.y = 150
	root.add_child(log_panel)
	var log_wrap := VBoxContainer.new()
	log_wrap.add_theme_constant_override("separation", 4)
	log_panel.add_child(log_wrap)
	var log_title := Label.new()
	log_title.text = "گزارش اتفاقات"
	log_title.add_theme_color_override("font_color", Color("#F5C451"))
	log_title.add_theme_font_size_override("font_size", 16)
	log_wrap.add_child(log_title)
	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.fit_content = true
	log_label.custom_minimum_size.y = 95
	log_label.scroll_active = true
	log_label.add_theme_font_size_override("normal_font_size", 14)
	log_label.add_theme_color_override("default_color", Color("#D9E4F2"))
	log_wrap.add_child(log_label)

func _stat_card(parent: HBoxContainer, title: String, value: String, accent: Color) -> Label:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	card.add_child(col)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_color_override("font_color", Color("#A9B8CC"))
	title_label.add_theme_font_size_override("font_size", 14)
	col.add_child(title_label)
	var value_label := Label.new()
	value_label.text = value
	value_label.add_theme_color_override("font_color", accent)
	value_label.add_theme_font_size_override("font_size", 21)
	col.add_child(value_label)
	return value_label

func _panel(parent: Control, title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override("font_color", Color("#F5C451"))
	col.add_child(heading)
	return col

func _market_button(parent: VBoxContainer, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#E7EEF8"))
	button.add_theme_stylebox_override("normal", _style(Color("#263750"), 9))
	button.add_theme_stylebox_override("hover", _style(Color("#344B69"), 9))
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _panel_style() -> StyleBoxFlat:
	var style := _style(Color("#1A2940"), 14)
	style.border_color = Color("#30445F")
	style.set_border_width_all(1)
	return style

func _next_month() -> void:
	month += 1
	var before := cash
	cash += JOB_INCOME - MONTHLY_COSTS - debt
	cash += passive_income
	var dice := rng.randi_range(1, 6)
	var event_text := "تاس: %d | حقوق و درآمدها و هزینه‌های ماهانه محاسبه شد." % dice
	if dice == 1:
		cash -= 3000000
		event_text += " هزینه پیش‌بینی‌نشده: ۳ میلیون تومان."
	elif dice == 2:
		event_text += " پیشنهاد بازار: فرصت خرید دارایی بررسی کن."
	elif dice == 3:
		cash += 2000000
		event_text += " پاداش شغلی: ۲ میلیون تومان."
	elif dice == 4:
		event_text += " بازار آرام است؛ می‌توانی وضعیت دارایی‌ها را بررسی کنی."
	elif dice == 5:
		cash -= 1000000
		event_text += " هزینه تعمیر و نگهداری: ۱ میلیون تومان."
	else:
		cash += 4000000
		event_text += " پروژه جانبی: ۴ میلیون تومان درآمد اضافه."
	_add_log("ماه %s: %s (تغییر پول نقد: %s)" % [_fa(str(month)), event_text, _money(cash - before)])
	_refresh()

func _buy_gold() -> void:
	if cash < GOLD_COST:
		_add_log("برای خرید طلا پول نقد کافی نیست.")
		return
	cash -= GOLD_COST
	gold_units += 1
	assets_value += GOLD_VALUE
	_add_log("یک بسته طلای آموزشی خریدی. ارزش آن در بازار بازی قابل تغییر است.")
	_refresh()

func _buy_shop() -> void:
	if owns_shop:
		_add_log("در نسخه آزمایشی فقط یک کسب‌وکار کوچک قابل خرید است.")
		return
	if cash < SHOP_COST:
		_add_log("برای خرید کسب‌وکار کوچک پول نقد کافی نیست.")
		return
	cash -= SHOP_COST
	assets_value += SHOP_COST
	passive_income += SHOP_INCOME
	owns_shop = true
	_add_log("کسب‌وکار کوچک خریداری شد و ماهانه ۴.۵ میلیون تومان درآمد فرضی ایجاد می‌کند.")
	_refresh()

func _buy_property() -> void:
	if owns_property:
		_add_log("در نسخه آزمایشی فقط یک ملک اجاره‌ای قابل خرید است.")
		return
	if cash < PROPERTY_COST:
		_add_log("برای خرید ملک پول نقد کافی نیست.")
		return
	cash -= PROPERTY_COST
	assets_value += PROPERTY_COST
	passive_income += PROPERTY_INCOME
	owns_property = true
	_add_log("ملک اجاره‌ای خریداری شد و ماهانه ۹ میلیون تومان درآمد فرضی ایجاد می‌کند.")
	_refresh()

func _donate() -> void:
	if cash < 2000000:
		_add_log("برای این کمک خیریه، پول نقد کافی نیست.")
		return
	cash -= 2000000
	_add_log("۲ میلیون تومان از موجودی بازی به بخش خیریه اختصاص دادی.")
	_refresh()

func _refresh() -> void:
	cash_label.text = _money(cash)
	passive_label.text = _money(passive_income)
	net_label.text = _money(JOB_INCOME + passive_income - MONTHLY_COSTS - debt)
	month_label.text = "ماه %s" % _fa(str(month))
	if financial_label:
		financial_label.text = "شغل: کارمند اداری\nحقوق ماهانه: %s\nهزینه ماهانه: %s\nدارایی‌ها: %s\nبدهی‌ها: %s\nدرآمد غیرفعال: %s" % [_money(JOB_INCOME), _money(MONTHLY_COSTS), _money(assets_value), _money(debt), _money(passive_income)]
	if passive_income > MONTHLY_COSTS:
		status_label.text = "تبریک! درآمد غیرفعال از هزینه‌های ماهانه بیشتر شده؛ شرایط ورود به مرحله دوم را داری."
	else:
		status_label.text = "هدف: درآمد غیرفعال را از هزینه‌های ماهانه (%s) بیشتر کن." % _money(MONTHLY_COSTS)
	gold_button.disabled = cash < GOLD_COST
	shop_button.disabled = cash < SHOP_COST or owns_shop
	property_button.disabled = cash < PROPERTY_COST or owns_property
	charity_button.disabled = cash < 2000000
	log_label.clear()
	for line in log_lines:
		log_label.append_text("• " + line + "\n")

func _add_log(message: String) -> void:
	log_lines.push_front(message)
	if log_lines.size() > 8:
		log_lines.resize(8)
	_refresh()

func _money(amount: int) -> String:
	return _fa("%s تومان" % _group_number(amount))

func _group_number(number: int) -> String:
	var raw := str(abs(number))
	var result := ""
	for i in range(raw.length()):
		if i > 0 and (raw.length() - i) % 3 == 0:
			result += "٬"
		result += raw[i]
	return ("-" if number < 0 else "") + result

func _fa(value: String) -> String:
	var western := "0123456789"
	var persian := "۰۱۲۳۴۵۶۷۸۹"
	var output := ""
	for character in value:
		var index := western.find(character)
		output += persian[index] if index >= 0 else character
	return output
