# Comment Section — victory (v2)
# Pure rules: no nodes, no rendering (see docs/02_TECH_SPEC.md).
# Two win conditions from docs/01_GAME_OVERVIEW.md:
# - Seat count (always on): most seats when the last chosen cycle ends;
#   ties go to cells held, then total influence, then the lower faction index.
# - Majority (optional): more than half the seats at the end of every turn
#   of one full theme cycle wins at once.
class_name Victory
extends RefCounted

const NO_WINNER := -1
const MIN_CYCLES := 4
const MAX_CYCLES := 12
const DEFAULT_CYCLES := 6

var cycles_to_play: int
var majority_enabled: bool
var _majority_holder: int = NO_WINNER
var _held_whole_cycle: bool = false


func _init(cycles: int = DEFAULT_CYCLES, majority: bool = true) -> void:
	cycles_to_play = clampi(cycles, MIN_CYCLES, MAX_CYCLES)
	majority_enabled = majority


## Call at the end of every turn, after seats are counted and the clock has advanced.
## Returns the winning faction index, or NO_WINNER if the game goes on.
func check(seats: PackedInt32Array, cells: PackedInt32Array, influence: PackedInt32Array, clock: ThemeClock, flipped: bool) -> int:
	if majority_enabled:
		var holder := _majority_of(seats)
		if flipped:
			# This was the cycle's last turn: did one faction hold a majority all cycle?
			if _held_whole_cycle and holder == _majority_holder and holder != NO_WINNER:
				return holder
		elif clock.turns_elapsed_in_cycle == 1:
			# The first turn of a new cycle sets who must keep the majority.
			_majority_holder = holder
			_held_whole_cycle = holder != NO_WINNER
		elif holder != _majority_holder:
			_held_whole_cycle = false
	if clock.cycles_completed >= cycles_to_play:
		return leader(seats, cells, influence)
	return NO_WINNER


## The faction with the most seats; ties go to cells held, then influence, then the lower index.
static func leader(seats: PackedInt32Array, cells: PackedInt32Array, influence: PackedInt32Array) -> int:
	var best := NO_WINNER
	for i in seats.size():
		if best == NO_WINNER or _ranks_above(i, best, seats, cells, influence):
			best = i
	return best


static func _ranks_above(i: int, j: int, seats: PackedInt32Array, cells: PackedInt32Array, influence: PackedInt32Array) -> bool:
	if seats[i] != seats[j]:
		return seats[i] > seats[j]
	if _at(cells, i) != _at(cells, j):
		return _at(cells, i) > _at(cells, j)
	return _at(influence, i) > _at(influence, j)


static func _majority_of(seats: PackedInt32Array) -> int:
	var total := 0
	for s in seats:
		total += s
	for i in seats.size():
		if seats[i] * 2 > total:
			return i
	return NO_WINNER


static func _at(values: PackedInt32Array, i: int) -> int:
	return values[i] if i < values.size() else 0
