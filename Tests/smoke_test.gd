extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	var state: GameState = GameState.new()
	state.start_game("employee")
	_check(state.cash == 0, "New game must start with zero cash.")
	_check(state.salary == 25000000, "Selected job salary was not loaded.")
	_check(state.monthly_expenses == 18000000, "Monthly expenses were not loaded.")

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

	var turn_result: Dictionary = restored.next_turn()
	_check(bool(turn_result.get("ok", false)), "Turn processing failed.")
	_check(restored.month == state.month + 1, "Month did not advance.")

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
