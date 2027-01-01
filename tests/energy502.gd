extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(375, 667)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u = m.ui
	assert(m.game.demo)
	u.state.volume = 0
	u.Energy.preview(u, 2)
	u = m.ui
	u.open(19)
	var body = u.shop_body
	var rows = body.get_meta("rows")
	var sc = body.get_parent()
	for j in 9:
		await process_frame
	sc.scroll_vertical = 730
	var original = m.game.money.pack()
	u.Energy.explain(u, body, "luck")
	u.Energy.order(u, body, "tap")
	assert(u.state.energy == 5)
	u.popup.get_node("Explanation").queue_free()
	await process_frame
	u.Energy.order(u, body, "start")
	assert(u.state.energy == 3 and m.game.money.pack() == original)
	assert(not rows.luck.buy.get_meta("available") and rows.tap.buy.get_meta("available"))
	assert(body.get_meta("balance").text == "3" and rows.start.pair.before == "0,5 ₽")
	u.Energy.order(u, body, "luck")
	assert(u.state.energy == 3 and not u.state.perks.has("luck"))
	await process_frame
	assert(u.shop_body == body and sc.scroll_vertical == 730)
	u.state.energy = 500
	for j in 10:
		u.Energy.order(u, body, "start")
	assert(
		(
			u.state.perks.start == 10
			and rows.start.pair.before == "5 ₽"
			and rows.start.pair.after == ""
			and not rows.start.buy.get_meta("available")
		)
	)
	print("PASS 5-3, blocked at 4, title, no instant cash, scroll 730, max")
	quit()
