# Comment Section — rule tests (v3)
# Plain Godot script, no add-ons. Run from the project folder:
#   godot --headless --path . -s tests/run_tests.gd
# Exits with the number of failures (0 = all passed).
extends SceneTree

var _failures := 0
var _checks := 0


func _init() -> void:
	_test_theme_clock()
	_test_page_grid()
	_test_seat_count()
	_test_victory()
	_test_influence()
	_test_pooling()
	print("%d checks, %d failures" % [_checks, _failures])
	quit(_failures)


func ok(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		print("FAIL: ", label)


func _test_theme_clock() -> void:
	var c := ThemeClock.new()
	ok(c.theme == ThemeClock.PageTheme.LIGHT and c.turns_until_flip() == 12, "clock starts light, 12 turns")
	ok(c.is_locked() and not c.hold(1) and not c.hasten(1), "cooldown locks the first turns")
	var flips := 0
	for i in 12:
		if c.advance_turn():
			flips += 1
	ok(flips == 1 and c.theme == ThemeClock.PageTheme.DARK and c.cycles_completed == 1, "flips after 12 turns")
	c.advance_turn()
	c.advance_turn()
	ok(not c.is_locked(), "unlocked after cooldown")
	ok(c.hold(4) and c.cycle_length == 16 and not c.hold(1), "hold caps at 16")
	ok(c.hasten(8) and c.cycle_length == 8 and not c.hasten(1), "hasten floors at 8")
	var d := ThemeClock.new()
	for i in 9:
		d.advance_turn()
	ok(not d.hasten(3) and d.cycle_length == 12, "haste can't flip instantly")
	ok(d.hasten(2) and d.turns_until_flip() == 1, "haste leaves at least one turn")


func _test_page_grid() -> void:
	var g := PageGrid.new(PageGrid.Size.SMALL)
	ok(g.width == 40 and g.height == 24 and g.cell_count() == 960, "small page is 40 x 24")
	ok(PageGrid.new().width == 80 and PageGrid.new(PageGrid.Size.LARGE).height == 30, "standard and large sizes")
	ok(not g.set_owner(40, 0, 0) and g.get_owner(-1, 0) == PageGrid.EMPTY, "out of bounds is refused")
	ok(g.set_owner(39, 23, PageGrid.PUBLIC) and g.count_public() == 1, "public cells are counted")
	var h := PageGrid.new(PageGrid.Size.SMALL)
	h.set_owner(5, 5, 3)
	h.set_owner(6, 5, PageGrid.PUBLIC)
	h.set_owner(8, 5, PageGrid.PUBLIC)
	ok(h.count_public_touching(3) == 1, "only public cells touching a faction count")
	for x in 30:
		g.set_owner(x, 0, 0)
	for x in 20:
		g.set_owner(x, 1, 1)
	for x in 10:
		g.set_owner(x, 2, 2)
	ok(g.count_by_faction(4) == PackedInt32Array([30, 20, 10, 0]), "cells counted per faction")


func _test_seat_count() -> void:
	var seats := SeatCount.allocate(PackedInt32Array([30, 20, 10, 0]), PackedInt32Array([0, 0, 0, 0]))
	ok(seats == PackedInt32Array([50, 33, 17, 0]), "30/20/10 cells -> 50/33/17 seats")
	ok(SeatCount.allocate(PackedInt32Array([1, 1, 1]), PackedInt32Array([0, 5, 0])) == PackedInt32Array([33, 34, 33]), "leftover seat goes to influence")
	ok(SeatCount.allocate(PackedInt32Array([0, 0]), PackedInt32Array()) == PackedInt32Array([0, 0]), "empty page gives no seats")


func _test_victory() -> void:
	ok(Victory.leader(PackedInt32Array([40, 40, 20]), PackedInt32Array([50, 70, 9]), PackedInt32Array([9, 1, 0])) == 1, "seat tie goes to cells held")
	ok(Victory.leader(PackedInt32Array([40, 40, 20]), PackedInt32Array([50, 50, 9]), PackedInt32Array([1, 9, 0])) == 1, "then to influence")
	ok(Victory.new(2).cycles_to_play == 4 and Victory.new(99).cycles_to_play == 12, "cycles clamp to 4-12")
	var majority := PackedInt32Array([60, 40])
	var none := PackedInt32Array([0, 0])
	ok(_play(Victory.new(6, true), func(_c): return majority, none) == [0, 12], "majority held all cycle wins at turn 12")
	ok(_play(Victory.new(4, true), func(c): return PackedInt32Array([50, 50]) if c.turns_elapsed_in_cycle == 5 else majority, none) == [0, 48], "broken majority plays to the end")
	ok(_play(Victory.new(4, false), func(_c): return majority, none) == [0, 48], "majority off plays all cycles")


func _play(v: Victory, seats_for: Callable, influence: PackedInt32Array) -> Array:
	var clock := ThemeClock.new()
	for turn in range(1, 300):
		var flipped := clock.advance_turn()
		var winner := v.check(seats_for.call(clock), PackedInt32Array([0, 0]), influence, clock, flipped)
		if winner != Victory.NO_WINNER:
			return [winner, turn]
	return [Victory.NO_WINNER, -1]


func _test_influence() -> void:
	ok(Influence.income_for(0) == 1 and Influence.income_for(35) == 4, "income is 1 + seats/10")
	var inf := Influence.new(2)
	inf.earn(PackedInt32Array([50, 0]))
	ok(inf.balances == PackedInt32Array([6, 1]), "earn adds income")
	ok(not inf.spend(1, 2) and inf.balances[1] == 1, "can't overspend")
	ok(inf.spend(0, Influence.HOLD_COST_PER_TURN) and inf.balances[0] == 3, "spend deducts")


func _test_pooling() -> void:
	var dark := ThemeClock.PageTheme.DARK
	var pair := [{"a": 0, "b": 1, "theme": dark}]
	var cells := PackedInt32Array([30, 30, 40])
	var plain := SeatCount.allocate(cells, PackedInt32Array([0, 0, 0]))
	ok(Pooling.seats(cells, PackedInt32Array([0, 0, 0]), ThemeClock.PageTheme.LIGHT, pair, []) == plain, "no pooling in the wrong theme")
	ok(Pooling.seats(cells, PackedInt32Array([9, 1, 0]), dark, pair, [true, false, false]) == plain, "standing out avoids the pool")
	var pooled := Pooling.seats(cells, PackedInt32Array([9, 1, 0]), dark, pair, [])
	ok(pooled == PackedInt32Array([54, 6, 40]), "pool's 60 seats split 9:1 by influence (got %s)" % [pooled])
	ok(Pooling.seats(cells, PackedInt32Array([0, 0, 0]), dark, pair, []) == PackedInt32Array([30, 30, 40]), "no influence splits by cells")
	var reversed := [{"a": 1, "b": 0, "theme": dark}]
	ok(Pooling.seats(cells, PackedInt32Array([9, 1, 0]), dark, reversed, []) == PackedInt32Array([54, 6, 40]), "pair order doesn't matter")
	var light := ThemeClock.PageTheme.LIGHT
	var blend := [{"faction": 0, "theme": light}]
	var two := PackedInt32Array([20, 20])
	ok(Pooling.seats(two, PackedInt32Array([0, 0]), light, [], [], blend, 60) == PackedInt32Array([80, 20]), "by day the public's text counts toward Commands")
	ok(Pooling.seats(two, PackedInt32Array([0, 0]), light, [], [true, false], blend, 60) == PackedInt32Array([50, 50]), "standing out gives up the public")
	ok(Pooling.seats(two, PackedInt32Array([0, 0]), dark, [], [], blend, 60) == PackedInt32Array([50, 50]), "public counts for nobody at night")
