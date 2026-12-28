extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var state := GameState.new()
	state.start_game("employee")
	assert(state.cash == 0, "New game must start with zero cash.")
	assert(state.salary == 25000000, "Selected job salary was not loaded.")
	assert(state.monthly_expenses == 18000000, "Monthly expenses were not loaded.")

	state.cash = 100000000
	var purchase := state.buy_asset("property")
	assert(purchase["ok"], "Property purchase should succeed with enough cash.")
	assert(state.assets.size() == 1, "Purchased asset was not added.")
	assert(state.passive_income == 9000000, "Passive income was not recalculated.")

	var sale := state.sell_asset(0)
	assert(sale["ok"], "Asset sale should succeed.")
	assert(state.assets.is_empty(), "Sold asset was not removed.")
	assert(state.passive_income == 0, "Passive income should reset after sale.")

	var loan := state.take_loan(5000000)
	assert(loan["ok"], "Valid educational loan should succeed.")
	assert(state.debt == 5000000, "Loan balance was not recorded.")
	assert(state.debt_payment > 0, "Loan repayment was not calculated.")

	var saved_path := "user://smoke_test_save.cfg"
	assert(state.save_to(saved_path), "Save operation failed.")
	var restored := GameState.new()
	assert(restored.load_from(saved_path), "Load operation failed.")
	assert(restored.debt == state.debt, "Loaded debt does not match saved debt.")
	assert(restored.job_id == state.job_id, "Loaded job does not match saved job.")

	var turn_result := restored.next_turn()
	assert(turn_result["ok"], "Turn processing failed.")
	assert(restored.month == state.month + 1, "Month did not advance.")

	print("GAME CORE SMOKE TESTS: PASS")
	quit(0)
