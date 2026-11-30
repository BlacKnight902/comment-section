# Comment Section — batch simulator (v3)
# Plays many AI-only games with the real rules in sim/ and prints a summary.
#   godot --headless --path . -s tools/simulate.gd -- --games 1000
# Options: --games N  --seed S  --size small|standard|large  --public 0.20
#          --no-public-blend (Commands never absorb the public)  --cycles N  --no-majority
#
# PLACEHOLDER RULES (not yet designed; the simulator needs something):
# - Spread: each faction claims up to SPREAD_PER_TURN empty or public cells
#   next to its own text each turn (+1 in its home theme, Q-23; neutral
#   factions get the +1 in both themes on every other turn, Q-26b).
#   No one can take another faction's cells.
# - AI: holds the clock in its home theme and hastens it otherwise, while it
#   has at least AI_RESERVE influence; stands out of a pool only if that
#   wins it more seats than it pays for.
extends SceneTree

const SPREAD_PER_TURN := 3
const HOME_THEME_BONUS := 1
const SPREAD_ATTEMPTS := 40
const AI_RESERVE := 6
const START_CELLS := 3
const NAMES := ["Comments", "Variables", "Commands", "Strings"]
const HOME := [-1, ThemeClock.PageTheme.LIGHT, ThemeClock.PageTheme.DARK, -1]
const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const N := 4

var opt := {"games": 1000, "seed": 1, "size": "standard", "public": 0.20,
		"blend": true, "cycles": Victory.DEFAULT_CYCLES, "majority": true}


func _init() -> void:
	_parse_args()
	var t0 := Time.get_ticks_msec()
	var stats := _new_stats()
	for g in opt.games:
		_play_game(opt.seed + g, stats)
	_report(stats, Time.get_ticks_msec() - t0)
	quit(0)


func _parse_args() -> void:
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size():
		match a[i]:
			"--games": opt.games = int(a[i + 1]); i += 1
			"--seed": opt.seed = int(a[i + 1]); i += 1
			"--size": opt.size = a[i + 1]; i += 1
			"--public": opt.public = float(a[i + 1]); i += 1
			"--cycles": opt.cycles = int(a[i + 1]); i += 1
			"--no-public-blend": opt.blend = false
			"--no-majority": opt.majority = false
		i += 1


func _new_stats() -> Dictionary:
	return {"wins": [0, 0, 0, 0], "majority_wins": [0, 0, 0, 0], "turns": [],
		"final_seats": [0, 0, 0, 0], "day_seats": [0, 0, 0, 0], "night_seats": [0, 0, 0, 0],
		"day_turns": 0, "night_turns": 0, "holds": [0, 0, 0, 0], "hastens": [0, 0, 0, 0],
		"stand_outs": [0, 0, 0, 0], "full_turn": [], "never_filled": 0, "lead_changes": 0,
		"leader_at_half": 0, "cycle_lengths": []}


func _play_game(seed_value: int, st: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var size: PageGrid.Size = {"small": PageGrid.Size.SMALL, "large": PageGrid.Size.LARGE}.get(opt.size, PageGrid.Size.STANDARD)
	var grid := PageGrid.new(size)
	var clock := ThemeClock.new()
	var victory := Victory.new(opt.cycles, opt.majority)
	var inf := Influence.new(N)
	var owned := []  # cell indices per faction
	var counts := PackedInt32Array([0, 0, 0, 0])
	for f in N:
		owned.append([])
	var cells := grid.cell_count()
	# Public text scattered across the page.
	var public := 0
	for c in cells:
		if rng.randf() < opt.public:
			grid.set_owner(c % grid.width, c / grid.width, PageGrid.PUBLIC)
			public += 1
	# Each faction starts as a small seed of text at a random spot.
	for f in N:
		var placed := 0
		while placed < START_CELLS:
			var c := rng.randi_range(0, cells - 1)
			if grid.get_owner(c % grid.width, c / grid.width) < 0:
				if grid.get_owner(c % grid.width, c / grid.width) == PageGrid.PUBLIC:
					public -= 1
				grid.set_owner(c % grid.width, c / grid.width, f)
				owned[f].append(c)
				counts[f] += 1
				placed += 1
	var pairs := [{"a": 0, "b": 1, "theme": ThemeClock.PageTheme.DARK}]
	var public_pairs := [{"faction": 2, "theme": ThemeClock.PageTheme.LIGHT}] if opt.blend else []
	var seats := PackedInt32Array([25, 25, 25, 25])
	var winner := Victory.NO_WINNER
	var turn := 0
	var filled_at := -1
	var last_leader := -1
	var cycle_start := 0
	var half_leader := -1
	while winner == Victory.NO_WINNER and turn < 1000:
		turn += 1
		# 1. Spread, in rotating order.
		for k in N:
			var f := (turn + k) % N
			var claimed := 0
			var tries := 0
			var limit := SPREAD_PER_TURN + (HOME_THEME_BONUS if clock.theme == HOME[f] else 0)
			if HOME[f] == -1 and turn % 2 == 0:
				limit += HOME_THEME_BONUS
			while claimed < limit and tries < SPREAD_ATTEMPTS and owned[f].size() > 0:
				tries += 1
				var c: int = owned[f][rng.randi_range(0, owned[f].size() - 1)]
				var p: Vector2i = Vector2i(c % grid.width, c / grid.width) + DIRS[rng.randi_range(0, 3)]
				var o := grid.get_owner(p.x, p.y)
				if grid.in_bounds(p.x, p.y) and o < 0:
					if o == PageGrid.PUBLIC:
						public -= 1
					grid.set_owner(p.x, p.y, f)
					owned[f].append(p.y * grid.width + p.x)
					counts[f] += 1
					claimed += 1
		# 2. Spend on the clock.
		for f in N:
			if HOME[f] == -1 or inf.balances[f] < AI_RESERVE:
				continue
			if clock.theme == HOME[f]:
				if clock.can_hold(1) and inf.spend(f, Influence.HOLD_COST_PER_TURN):
					clock.hold(1)
					st.holds[f] += 1
			elif clock.can_hasten(1) and inf.spend(f, Influence.HASTEN_COST_PER_TURN):
				clock.hasten(1)
				st.hastens[f] += 1
		# 3. Decide who stands out, then count seats.
		var touching := grid.count_public_touching(2) if opt.blend else 0
		var base := Pooling.seats(counts, inf.balances, clock.theme, pairs, [], public_pairs, touching)
		var standing := [false, false, false, false]
		for f in N:
			var alone := [false, false, false, false]
			alone[f] = true
			var s_alone := Pooling.seats(counts, inf.balances, clock.theme, pairs, alone, public_pairs, touching)
			if s_alone[f] > base[f] and inf.can_spend(f, Influence.STAND_OUT_COST):
				standing[f] = true
		for f in N:
			if standing[f]:
				inf.spend(f, Influence.STAND_OUT_COST)
				st.stand_outs[f] += 1
		seats = Pooling.seats(counts, inf.balances, clock.theme, pairs, standing, public_pairs, touching)
		inf.earn(seats)
		for f in N:
			if clock.theme == ThemeClock.PageTheme.LIGHT:
				st.day_seats[f] += seats[f]
			else:
				st.night_seats[f] += seats[f]
		if clock.theme == ThemeClock.PageTheme.LIGHT:
			st.day_turns += 1
		else:
			st.night_turns += 1
		var leader := Victory.leader(seats, counts, inf.balances)
		if last_leader != -1 and leader != last_leader:
			st.lead_changes += 1
		last_leader = leader
		if filled_at == -1 and public == 0 and counts[0] + counts[1] + counts[2] + counts[3] == cells:
			filled_at = turn
		# 4. Advance the clock and check for a winner.
		var flipped := clock.advance_turn()
		if flipped:
			st.cycle_lengths.append(turn - cycle_start)
			cycle_start = turn
			if clock.cycles_completed == opt.cycles / 2:
				half_leader = leader
		winner = victory.check(seats, counts, inf.balances, clock, flipped)
	st.wins[winner] += 1
	if clock.cycles_completed < opt.cycles:
		st.majority_wins[winner] += 1
	st.turns.append(turn)
	for f in N:
		st.final_seats[f] += seats[f]
	if filled_at == -1:
		st.never_filled += 1
	else:
		st.full_turn.append(filled_at)
	if half_leader == winner:
		st.leader_at_half += 1


func _report(st: Dictionary, ms: int) -> void:
	var g: int = opt.games
	print("== %d games | size %s | public %.0f%% | public blend %s | %d cycles | majority %s | %.1fs ==" % [
		g, opt.size, opt.public * 100.0, "on" if opt.blend else "off", opt.cycles, "on" if opt.majority else "off", ms / 1000.0])
	print("faction    wins   by-majority  avg-final-seats  avg-day-seats  avg-night-seats  holds/g  hastens/g  standouts/g")
	for f in N:
		print("%-10s %5.1f%%  %5.1f%%       %6.1f           %6.1f         %6.1f           %5.1f    %5.1f      %5.1f" % [
			NAMES[f], 100.0 * st.wins[f] / g, 100.0 * st.majority_wins[f] / g, float(st.final_seats[f]) / g,
			float(st.day_seats[f]) / max(1, st.day_turns), float(st.night_seats[f]) / max(1, st.night_turns),
			float(st.holds[f]) / g, float(st.hastens[f]) / g, float(st.stand_outs[f]) / g])
	var turns: Array = st.turns
	turns.sort()
	var total_majority := 0
	for f in N:
		total_majority += st.majority_wins[f]
	print("game length: median %d, min %d, max %d turns | majority ended %.1f%% of games" % [
		turns[turns.size() / 2], turns[0], turns[-1], 100.0 * total_majority / g])
	var cl: Array = st.cycle_lengths
	var cl_sum := 0
	for x in cl:
		cl_sum += x
	print("avg cycle length %.1f turns | lead changes %.1f per game | half-time leader went on to win %.1f%%" % [
		float(cl_sum) / max(1, cl.size()), float(st.lead_changes) / g, 100.0 * st.leader_at_half / g])
	var ft: Array = st.full_turn
	ft.sort()
	if ft.size() > 0:
		print("page completely filled by turn: median %d (in %d of %d games); after that nothing can change but pooling" % [ft[ft.size() / 2], ft.size(), g])
	else:
		print("page never completely filled in any game")
