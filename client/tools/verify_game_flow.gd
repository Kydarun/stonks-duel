extends SceneTree

var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return false
	_ran = true

	var gs := root.get_node_or_null("GameStateManager")
	if gs == null:
		printerr("FAIL: GameStateManager missing")
		quit(1)
		return true

	gs.reset_match_assets()
	var cv_bull: float = gs.compute_cv([0.22, 0.62, 0.16, 0.78, 0.36])
	var cv_flat: float = gs.compute_cv([0.50, 0.50, 0.50, 0.50, 0.50])
	assert(cv_bull >= 0.05, "BULL RUN CV should be >= 0.05")
	assert(cv_flat < 0.05, "FLAT CV should be < 0.05")

	gs.set_allocation(100)
	var trade_res: Dictionary = gs.execute_local_trade("BUY")
	assert(bool(trade_res.get("ok", false)), "BUY trade should succeed")
	assert(str(trade_res.get("type", "")) == "BUY", "BUY order type mismatch")

	gs.advance_local_turn()
	var sell_res: Dictionary = gs.execute_local_trade("SHORT")
	assert(bool(sell_res.get("ok", false)), "SELL close should succeed even at 0 cash")
	assert(str(sell_res.get("type", "")) == "SELL", "Closing long should emit SELL")
	assert(absf(float(gs.assets_state[0]["position_qty"])) < 0.0001, "Position should be flat after full SELL")
	assert(absf(float(gs.assets_state[0]["pnl"])) < 0.0001, "PnL should reset to 0 after full SELL")

	var finished := false
	for _t in range(25):
		if gs.advance_local_turn():
			finished = true
			break
	assert(finished, "Match should finish by turn max_turns")
	assert(gs.current_turn == gs.max_turns, "Should stop at max_turns")
	assert(gs.last_scorecard.has("p1_pts"), "Scorecard should be generated")

	print("FLOW TEST PASSED: cv_bull=%.3f cv_flat=%.3f final_nav=%.2f score=%d-%d" % [
		cv_bull, cv_flat, gs.p1_nav, int(gs.last_scorecard["p1_pts"]), int(gs.last_scorecard["p2_pts"])
	])
	quit(0)
	return true
