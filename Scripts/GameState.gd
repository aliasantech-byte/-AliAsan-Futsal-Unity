class_name GameState
extends RefCounted

var month: int = 0
var cash: int = 0
var job_id: String = ""
var salary: int = 0
var income_this_month: int = 0
var monthly_expenses: int = 0
var passive_income: int = 0
var debt: int = 0
var debt_payment: int = 0
var board_position: int = 0
var fast_track_unlocked: bool = false
var on_fast_track: bool = false
var assets: Array[Dictionary] = []
var market_prices: Dictionary = {}
var loans: Array[Dictionary] = []
var logs: Array[String] = []
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize()

func start_game(selected_job: String) -> void:
	if not BoardData.JOBS.has(selected_job):
		add_log("شغل انتخاب‌شده معتبر نیست.")
		return
	var job: Dictionary = BoardData.JOBS[selected_job]
	job_id = selected_job
	salary = int(job["salary"])
	income_this_month = salary
	monthly_expenses = int(job["expenses"])
	cash = 0
	month = 1
	debt = 0
	debt_payment = 0
	passive_income = 0
	board_position = 0
	fast_track_unlocked = false
	on_fast_track = false
	assets.clear()
	market_prices.clear()
	for asset_id in BoardData.ASSETS.keys():
		market_prices[asset_id] = int(BoardData.ASSETS[asset_id]["price"])
	loans.clear()
	logs.clear()
	add_log("بازی با شغل «%s» و موجودی صفر تومان آغاز شد." % job["title"])

func next_turn() -> Dictionary:
	if job_id.is_empty():
		return {"ok": false, "message": "ابتدا شغل خود را انتخاب کن."}
	month += 1
	var before: int = cash
	var earned_salary: int = salary
	if job_id == "freelancer":
		earned_salary = rng.randi_range(int(salary * 0.7), int(salary * 1.3))
	income_this_month = earned_salary
	var earned: int = income_this_month + passive_income
	cash += earned - monthly_expenses - debt_payment
	var dice := rng.randi_range(1, 6)
	var board_size := BoardData.BOARD.size() if not on_fast_track else 12
	board_position = (board_position + dice) % board_size
	var tile: Dictionary
	if on_fast_track:
		tile = _fast_tile(board_position)
	else:
		tile = BoardData.BOARD[board_position]
	var event_message := _resolve_tile(tile)
	_update_market()
	_update_loans()
	_check_fast_track()
	var result := "ماه %s | درآمد %s | تاس %s | خانه: %s | %s" % [_fa(str(month)), money(income_this_month), _fa(str(dice)), tile["title"], event_message]
	add_log(result)
	return {"ok": true, "dice": dice, "tile": tile, "message": result, "salary_income": income_this_month, "cash_delta": cash - before}

func _resolve_tile(tile: Dictionary) -> String:
	match tile["type"]:
		"salary":
			return "حقوق و درآمد ماهانه محاسبه شد."
		"opportunity":
			return "فرصت خرید در دسترس است؛ از بخش بازار بررسی کن."
		"expense":
			var amount: int = rng.randi_range(1000000, 4500000)
			cash -= amount
			return "هزینه غیرمنتظره %s پرداخت شد." % money(amount)
		"market":
			return "قیمت دارایی‌ها به‌روزرسانی شد."
		"charity":
			return "در صورت تمایل از بخش کمک اجتماعی مشارکت کن."
		"event":
			var event_id: int = rng.randi_range(0, 3)
			match event_id:
				0:
					var bonus := 3000000
					cash += bonus
					return "پاداش پروژه جانبی %s دریافت شد." % money(bonus)
				1:
					var cost := 2000000
					cash -= cost
					return "هزینه خدمات %s پرداخت شد." % money(cost)
				2:
					monthly_expenses += 500000
					return "هزینه ماهانه در بازی ۵۰۰ هزار تومان افزایش یافت."
				_:
					return "این ماه اتفاق ویژه‌ای رخ نداد."
	return "خانه بازی انجام شد."

func _fast_tile(position: int) -> Dictionary:
	var tiles := [
		{"type":"opportunity","title":"سرمایه‌گذاری بزرگ","description":"فرصت‌های مرحله توسعه."},
		{"type":"event","title":"رشد کسب‌وکار","description":"اتفاق ویژه مرحله دوم."},
		{"type":"market","title":"بازار بزرگ","description":"به‌روزرسانی بازار."},
		{"type":"charity","title":"اثر اجتماعی","description":"کمک اجتماعی اختیاری."},
		{"type":"expense","title":"هزینه توسعه","description":"هزینه مرحله توسعه."},
		{"type":"opportunity","title":"فرصت تجاری","description":"فرصت سرمایه‌گذاری بزرگ."},
		{"type":"event","title":"قرارداد تازه","description":"اتفاق مرحله دوم."},
		{"type":"market","title":"بازار بزرگ","description":"به‌روزرسانی بازار."},
		{"type":"salary","title":"درآمد دارایی‌ها","description":"درآمد ماهانه."},
		{"type":"opportunity","title":"طرح توسعه","description":"فرصت جدید."},
		{"type":"charity","title":"اثر اجتماعی","description":"کمک اجتماعی اختیاری."},
		{"type":"event","title":"اتفاق ویژه","description":"اتفاق مرحله دوم."}
	]
	return tiles[position % tiles.size()]

func buy_asset(asset_id: String) -> Dictionary:
	if not BoardData.ASSETS.has(asset_id):
		return {"ok": false, "message": "این دارایی تعریف نشده است."}
	var data: Dictionary = BoardData.ASSETS[asset_id]
	if asset_id in ["fast_business", "commercial"] and not fast_track_unlocked:
		return {"ok": false, "message": "این فرصت پس از ورود به مرحله دوم باز می‌شود."}
	var price := market_price(asset_id)
	if cash < price:
		return {"ok": false, "message": "موجودی برای این خرید کافی نیست."}
	cash -= price
	assets.append({"id":asset_id, "title":data["title"], "category":data["category"], "value":price, "income":int(data["income"]), "volatility":float(data["volatility"])})
	_recalculate_passive()
	_check_fast_track()
	add_log("دارایی «%s» به مبلغ %s خریداری شد." % [data["title"], money(price)])
	return {"ok": true, "message": "خرید انجام شد."}

func sell_asset(index: int) -> Dictionary:
	if index < 0 or index >= assets.size():
		return {"ok": false, "message": "دارایی انتخاب‌شده پیدا نشد."}
	var asset: Dictionary = assets[index]
	var proceeds := int(asset["value"])
	cash += proceeds
	assets.remove_at(index)
	_recalculate_passive()
	add_log("دارایی «%s» به مبلغ %s فروخته شد." % [asset["title"], money(proceeds)])
	return {"ok": true, "message": "فروش انجام شد."}

func take_loan(amount: int) -> Dictionary:
	if amount <= 0 or amount > max(1000000, salary * 2):
		return {"ok": false, "message": "مبلغ وام باید مثبت و حداکثر دو برابر حقوق ماهانه باشد."}
	cash += amount
	var payment := int(ceil(float(amount) * 0.12))
	loans.append({"balance":amount, "payment":payment})
	debt += amount
	debt_payment += payment
	add_log("وام آموزشی %s ثبت شد؛ قسط ماهانه %s." % [money(amount), money(payment)])
	return {"ok": true, "message": "وام ثبت شد."}

func donate(amount: int) -> Dictionary:
	if amount <= 0 or cash < amount:
		return {"ok": false, "message": "موجودی برای این کمک کافی نیست."}
	cash -= amount
	add_log("کمک اجتماعی اختیاری به مبلغ %s ثبت شد." % money(amount))
	return {"ok": true, "message": "کمک ثبت شد."}

func _update_market() -> void:
	for asset_id in BoardData.ASSETS.keys():
		var data: Dictionary = BoardData.ASSETS[asset_id]
		var volatility := float(data["volatility"])
		var current := int(market_prices.get(asset_id, int(data["price"])))
		var change := rng.randf_range(-volatility, volatility)
		market_prices[asset_id] = maxi(100000, int(round(float(current) * (1.0 + change))))
	for i in range(assets.size()):
		var asset: Dictionary = assets[i]
		asset["value"] = market_price(str(asset["id"]))
		assets[i] = asset

func market_price(asset_id: String) -> int:
	if not BoardData.ASSETS.has(asset_id):
		return 0
	var data: Dictionary = BoardData.ASSETS[asset_id]
	var base_price: int = int(data["price"])
	return maxi(100000, int(market_prices.get(asset_id, base_price)))

func _update_loans() -> void:
	debt_payment = 0
	for i in range(loans.size()):
		var loan: Dictionary = loans[i]
		var balance := int(loan["balance"])
		var payment := int(loan["payment"])
		if balance > 0:
			var paid: int = mini(balance, payment)
			loan["balance"] = balance - paid
			debt = maxi(0, debt - paid)
			loans[i] = loan
	var remaining: Array[Dictionary] = []
	for loan in loans:
		if int(loan["balance"]) > 0:
			remaining.append(loan)
			debt_payment += mini(int(loan["payment"]), int(loan["balance"]))
	loans = remaining

func _recalculate_passive() -> void:
	passive_income = 0
	for asset in assets:
		passive_income += int(asset["income"])

func _check_fast_track() -> void:
	if not fast_track_unlocked and passive_income >= monthly_expenses:
		fast_track_unlocked = true
		add_log("مرحله دوم باز شد؛ درآمد غیرفعال به هزینه ماهانه رسیده است.")

func net_worth() -> int:
	var total := cash - debt
	for asset in assets:
		total += int(asset["value"])
	return total

func monthly_cashflow() -> int:
	return income_this_month + passive_income - monthly_expenses - debt_payment

func save_to(path: String = "user://game_save.cfg") -> bool:
	if job_id.is_empty() or not BoardData.JOBS.has(job_id):
		return false
	var config := ConfigFile.new()
	config.set_value("meta", "schema_version", 2)
	config.set_value("game", "month", month)
	config.set_value("game", "cash", cash)
	config.set_value("game", "job_id", job_id)
	config.set_value("game", "salary", salary)
	config.set_value("game", "income_this_month", income_this_month)
	config.set_value("game", "monthly_expenses", monthly_expenses)
	config.set_value("game", "passive_income", passive_income)
	config.set_value("game", "debt", debt)
	config.set_value("game", "debt_payment", debt_payment)
	config.set_value("game", "board_position", board_position)
	config.set_value("game", "fast_track_unlocked", fast_track_unlocked)
	config.set_value("game", "on_fast_track", on_fast_track)
	config.set_value("game", "assets", assets)
	config.set_value("game", "market_prices", market_prices)
	config.set_value("game", "loans", loans)
	config.set_value("game", "logs", logs)
	config.set_value("game", "rng_state", rng.state)
	return config.save(path) == OK

func load_from(path: String = "user://game_save.cfg") -> bool:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return false
	var schema_version := int(config.get_value("meta", "schema_version", 1))
	if schema_version < 1 or schema_version > 2:
		return false
	var loaded_job_id := str(config.get_value("game", "job_id", ""))
	if not BoardData.JOBS.has(loaded_job_id):
		return false
	var loaded_month := int(config.get_value("game", "month", 0))
	var loaded_expenses := int(config.get_value("game", "monthly_expenses", -1))
	var loaded_cash := int(config.get_value("game", "cash", 0))
	if loaded_month < 1 or loaded_month > 1000000 or loaded_expenses < 0:
		return false
	if abs(loaded_cash) > 900000000000000:
		return false
	var job: Dictionary = BoardData.JOBS[loaded_job_id]
	var loaded_assets: Array = config.get_value("game", "assets", [])
	var loaded_loans: Array = config.get_value("game", "loans", [])
	var loaded_market: Variant = config.get_value("game", "market_prices", {})
	if loaded_assets.size() > 100 or loaded_loans.size() > 100 or not loaded_market is Dictionary:
		return false
	var clean_assets: Array[Dictionary] = []
	for item in loaded_assets:
		if not item is Dictionary:
			return false
		var asset_id := str(item.get("id", ""))
		if not BoardData.ASSETS.has(asset_id):
			return false
		var definition: Dictionary = BoardData.ASSETS[asset_id]
		clean_assets.append({
			"id": asset_id,
			"title": str(definition["title"]),
			"category": str(definition["category"]),
			"value": maxi(100000, int(item.get("value", definition["price"]))),
			"income": int(definition["income"]),
			"volatility": float(definition["volatility"])
		})
	var clean_loans: Array[Dictionary] = []
	var calculated_debt := 0
	var calculated_payment := 0
	for item in loaded_loans:
		if not item is Dictionary:
			return false
		var balance := int(item.get("balance", -1))
		var payment := int(item.get("payment", -1))
		if balance < 0 or payment < 0 or balance > 900000000000000:
			return false
		if balance > 0:
			clean_loans.append({"balance": balance, "payment": payment})
			calculated_debt += balance
			calculated_payment += mini(balance, payment)
	month = loaded_month
	cash = loaded_cash
	job_id = loaded_job_id
	salary = int(job["salary"])
	income_this_month = clampi(int(config.get_value("game", "income_this_month", salary)), 0, 900000000000000)
	monthly_expenses = loaded_expenses
	assets = clean_assets
	loans = clean_loans
	debt = calculated_debt
	debt_payment = calculated_payment
	board_position = posmod(int(config.get_value("game", "board_position", 0)), 12 if bool(config.get_value("game", "on_fast_track", false)) else BoardData.BOARD.size())
	fast_track_unlocked = bool(config.get_value("game", "fast_track_unlocked", false))
	on_fast_track = bool(config.get_value("game", "on_fast_track", false)) and fast_track_unlocked
	if not on_fast_track:
		board_position = posmod(board_position, BoardData.BOARD.size())
	market_prices.clear()
	for asset_id in BoardData.ASSETS.keys():
		var fallback := int(BoardData.ASSETS[asset_id]["price"])
		market_prices[asset_id] = maxi(100000, int(loaded_market.get(asset_id, fallback)))
	_recalculate_passive()
	logs.clear()
	var loaded_logs: Array = config.get_value("game", "logs", [])
	for item in loaded_logs.slice(0, 12):
		logs.append(str(item).left(500))
	if logs.is_empty():
		add_log("بازی ذخیره‌شده بارگذاری شد.")
	if config.has_section_key("game", "rng_state"):
		var saved_rng_state := int(config.get_value("game", "rng_state", 0))
		if saved_rng_state > 0:
			rng.state = saved_rng_state
	return true

func add_log(message: String) -> void:
	logs.push_front(message)
	if logs.size() > 12:
		logs.resize(12)

func money(amount: int) -> String:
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
