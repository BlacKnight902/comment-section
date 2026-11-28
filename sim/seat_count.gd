# Comment Section — seat count (v1)
# Pure rules: no nodes, no rendering (see docs/02_TECH_SPEC.md).
# Turns each faction's share of the page's text into seats, using the
# largest-remainder method: everyone gets the whole seats their share earns,
# then leftover seats go to the biggest fractions. Ties for a leftover seat
# go to higher influence, then to the lower faction index.
# Only text counts: empty background cells are nobody's voice.
# Lookalike pooling (the All the same layer) is applied before this, later.
class_name SeatCount
extends RefCounted

const TOTAL_SEATS := 100


static func allocate(cell_counts: PackedInt32Array, influence: PackedInt32Array) -> PackedInt32Array:
	var n := cell_counts.size()
	var seats := PackedInt32Array()
	seats.resize(n)
	seats.fill(0)
	var total_cells := 0
	for c in cell_counts:
		total_cells += c
	if total_cells == 0:
		return seats

	var remainders: Array = []
	var given := 0
	for i in n:
		var exact := cell_counts[i] * TOTAL_SEATS
		seats[i] = exact / total_cells
		given += seats[i]
		remainders.append({"i": i, "rem": exact % total_cells, "inf": _at(influence, i)})

	remainders.sort_custom(func(a, b):
		if a.rem != b.rem:
			return a.rem > b.rem
		if a.inf != b.inf:
			return a.inf > b.inf
		return a.i < b.i)
	for k in TOTAL_SEATS - given:
		seats[remainders[k].i] += 1
	return seats


static func _at(values: PackedInt32Array, i: int) -> int:
	return values[i] if i < values.size() else 0
