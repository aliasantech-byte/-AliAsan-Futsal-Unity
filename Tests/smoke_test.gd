extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	var invalid_job: GameState = GameState.new()
	invalid_job.start_game("not-a-real-job")
	_check(invalid_job.job_id.is_empty(), "Unknown jobs must not start a game.")

	var state: GameState = GameState.new()
	state.start_game("employee")
	_check(state.income_this_month == state.salary, "Initial monthly income should match the selected salary.")
	_check(state.cash == 0, "New game must start with zero cash.")
	_check(state.salary == 25000000, "Selected job salary was not loaded.")
	_check(state.monthly_expenses == 18000000, "Monthly expenses were not loaded.")
	_check(state.monthly_cashflow() == 7000000, "Initial monthly cashflow is incorrect.")
	state.market_prices["gold"] = -500
	_check(state.market_price("gold") == 100000, "Market prices must respect the minimum safe price.")
	state.market_prices["gold"] = int(BoardData.ASSETS["gold"]["price"])

	state.cash = 200000000
	var purchase: Dictionary = state.buy_asset("property")
	_check(bool(purchase.get("ok", false)), "Property purchase should succeed with enough cash.")
	_check(state.assets.size() == 1, "Purchased asset was not added.")
	_check(state.passive_income == 9000000, "Passive income was not recalculated.")

	var sale: Dictionary = state.sell_asset(0)
	_check(bool(sale.get("ok", false)), "Asset sale should succeed.")
	_check(state.assets.is_empty(), "Sold asset was not removed.")
	_check(state.passive_income == 0, "Passive income should reset after sale.")

	for i in range(4):
		var shop_purchase: Dictionary = state.buy_asset("shop")
		_check(bool(shop_purchase.get("ok", false)), "Shop purchase %s should succeed." % str(i + 1))
	_check(state.fast_track_unlocked, "Fast Track should unlock immediately when passive income reaches expenses.")

	var loan: Dictionary = state.take_loan(5000000)
	_check(bool(loan.get("ok", false)), "Valid educational loan should succeed.")
	_check(state.debt == 5000000, "Loan balance was not recorded.")
	_check(state.debt_payment > 0, "Loan repayment was not calculated.")

	var saved_path := "user://smoke_test_save.cfg"
	_check(state.save_to(saved_path), "Save operation failed.")
	var restored: GameState = GameState.new()
	_check(restored.load_from(saved_path), "Load operation failed.")
	_check(restored.debt == state.debt, "Loaded debt does not match saved debt.")
	_check(restored.job_id == state.job_id, "Loaded job does not match saved job.")
	_check(restored.fast_track_unlocked, "Fast Track state was not preserved.")
	_check(restored.income_this_month == state.income_this_month, "Monthly income was not preserved by save/load.")
	_check(restored.assets.size() == state.assets.size(), "Owned assets were not preserved by save/load.")
	_check(restored.passive_income == state.passive_income, "Passive income must be recalculated from validated saved assets.")

	var replay_a: GameState = GameState.new()
	var replay_b: GameState = GameState.new()
	_check(replay_a.load_from(saved_path), "First deterministic replay load failed.")
	_check(replay_b.load_from(saved_path), "Second deterministic replay load failed.")
	var replay_turn_a: Dictionary = replay_a.next_turn()
	var replay_turn_b: Dictionary = replay_b.next_turn()
	_check(int(replay_turn_a.get("dice", 0)) == int(replay_turn_b.get("dice", -1)), "Saved random state must reproduce the same next dice roll.")
	_check(replay_a.cash == replay_b.cash, "Saved random state must reproduce the same next-turn financial result.")

	var invalid_save_path := "user://invalid_smoke_save.cfg"
	var invalid_config := ConfigFile.new()
	invalid_config.set_value("game", "job_id", "unknown_job")
	invalid_config.set_value("game", "month", 1)
	_check(invalid_config.save(invalid_save_path) == OK, "Could not create invalid save fixture.")
	var invalid_restore: GameState = GameState.new()
	_check(not invalid_restore.load_from(invalid_save_path), "Corrupt or unknown-job saves must be rejected.")

	var turn_result: Dictionary = restored.next_turn()
	_check(bool(turn_result.get("ok", false)), "Turn processing failed.")
	_check(restored.month == state.month + 1, "Month did not advance.")
	_check(int(turn_result.get("salary_income", 0)) == restored.salary, "Fixed-salary job should receive its exact salary.")
	_check(restored.monthly_cashflow() == restored.income_this_month + restored.passive_income - restored.monthly_expenses - restored.debt_payment, "Monthly cashflow calculation is inconsistent.")

	var freelancer: GameState = GameState.new()
	freelancer.start_game("freelancer")
	var freelancer_turn: Dictionary = freelancer.next_turn()
	var freelance_income: int = int(freelancer_turn.get("salary_income", 0))
	_check(freelance_income >= int(freelancer.salary * 0.7) and freelance_income <= int(freelancer.salary * 1.3), "Freelancer income must vary within the defined range.")
	_check(freelancer.income_this_month == freelance_income, "Freelancer monthly income was not stored.")
	_check(not bool(freelancer.buy_asset("unknown_asset").get("ok", false)), "Unknown assets must not be purchasable.")
	_check(not bool(freelancer.sell_asset(99).get("ok", false)), "Invalid asset indexes must not be sellable.")
	_check(not bool(freelancer.take_loan(-100).get("ok", false)), "Invalid loan amounts must be rejected.")
	freelancer.cash = 0
	_check(not bool(freelancer.donate(1000000).get("ok", false)), "Donation above available cash must be rejected.")

	if failures.is_empty():
		print("GAME CORE SMOKE TESTS: PASS")
		quit(0)
	else:
		for failure in failures:
			push_error("SMOKE TEST FAILED: " + failure)
		quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
