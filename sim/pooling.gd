# Comment Section — lookalike pooling (v3)
# Pure rules: no nodes, no rendering (see docs/02_TECH_SPEC.md).
# The All the same layer from docs/01_GAME_OVERVIEW.md: when two factions
# look alike in the current theme and neither paid to stand out this turn,
# the page can't tell them apart. Their text is counted as one block, the
# block wins seats as one, and those seats are split by each side's influence
# (by cells if neither has any influence).
# A faction that looks like Default text (Commands, by day) blends in with
# the public it touches: unless it stands out, public cells sharing an edge
# with its text count toward its seats (PageGrid.count_public_touching).
# Otherwise public cells, like empty ones, count for nobody.
class_name Pooling
extends RefCounted


## pairs: Array of {"a": int, "b": int, "theme": ThemeClock.PageTheme}, using faction indices.
## standing_out: one bool per faction, true if it paid to stand out this turn.
## public_pairs: Array of {"faction": int, "theme": int} for factions that look like Default text.
## public_cells: public (Default text) cells touching that faction's text.
static func seats(cell_counts: PackedInt32Array, influence: PackedInt32Array,
		theme: int, pairs: Array, standing_out: Array,
		public_pairs: Array = [], public_cells: int = 0) -> PackedInt32Array:
	var n := cell_counts.size()
	var group_of := PackedInt32Array()
	group_of.resize(n)
	for i in n:
		group_of[i] = i
	var partner := PackedInt32Array()
	partner.resize(n)
	partner.fill(-1)

	for pair in pairs:
		var a: int = pair.a
		var b: int = pair.b
		if pair.theme != theme or a < 0 or b < 0 or a >= n or b >= n:
			continue
		if _flag(standing_out, a) or _flag(standing_out, b):
			continue
		if partner[a] != -1 or partner[b] != -1:
			continue  # A faction joins at most one pool per turn.
		partner[a] = b
		partner[b] = a
		group_of[maxi(a, b)] = mini(a, b)

	# Count each pool (keyed by its lower member) as one voice.
	var group_cells := PackedInt32Array()
	group_cells.resize(n)
	group_cells.fill(0)
	var group_influence := PackedInt32Array()
	group_influence.resize(n)
	group_influence.fill(0)
	for i in n:
		group_cells[group_of[i]] += cell_counts[i]
		group_influence[group_of[i]] += _at(influence, i)
	# The public lends its text to the first faction that blends in with it.
	for pp in public_pairs:
		var f: int = pp.faction
		if pp.theme == theme and f >= 0 and f < n and not _flag(standing_out, f):
			group_cells[group_of[f]] += public_cells
			break
	var group_seats := SeatCount.allocate(group_cells, group_influence)

	var result := PackedInt32Array()
	result.resize(n)
	result.fill(0)
	for i in n:
		if group_of[i] != i:
			continue
		var p := partner[i]
		if p == -1:
			result[i] = group_seats[i]
			continue
		var wa := _at(influence, i)
		var wb := _at(influence, p)
		if wa + wb == 0:
			wa = cell_counts[i]
			wb = cell_counts[p]
		result[i] = _share(group_seats[i], wa, wa + wb)
		result[p] = group_seats[i] - result[i]
	return result


## a's share of s seats by weight wa out of w; an exact half seat goes to a (the lower index).
static func _share(s: int, wa: int, w: int) -> int:
	if w == 0:
		return 0
	var base := s * wa / w
	var rem := s * wa % w
	return base + (1 if rem * 2 >= w and rem > 0 else 0)


static func _flag(values: Array, i: int) -> bool:
	return i < values.size() and values[i]


static func _at(values: PackedInt32Array, i: int) -> int:
	return values[i] if i < values.size() else 0
