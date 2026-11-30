# Comment Section — page grid (v2)
# Pure rules: no nodes, no rendering (see docs/02_TECH_SPEC.md).
# The page is a grid of character cells. Each cell is empty (background),
# public (Default text: the unaligned public, waiting to be won over),
# or owned by one faction, stored as that faction's index in the game's
# faction list (the order of "factions" in data/factions.json).
class_name PageGrid
extends RefCounted

enum Size { SMALL, STANDARD, LARGE }

const EMPTY := -1
const PUBLIC := -2
const DIMENSIONS := {
	Size.SMALL: Vector2i(40, 24),
	Size.STANDARD: Vector2i(80, 24),
	Size.LARGE: Vector2i(120, 30),
}

var width: int
var height: int
var _cells: PackedInt32Array


func _init(size: Size = Size.STANDARD) -> void:
	var dims: Vector2i = DIMENSIONS[size]
	width = dims.x
	height = dims.y
	_cells = PackedInt32Array()
	_cells.resize(width * height)
	_cells.fill(EMPTY)


func cell_count() -> int:
	return width * height


func in_bounds(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < width and y < height


func get_owner(x: int, y: int) -> int:
	if not in_bounds(x, y):
		return EMPTY
	return _cells[y * width + x]


## Sets a cell's owner (EMPTY clears it, PUBLIC makes it Default text). Returns false if out of bounds.
func set_owner(x: int, y: int, faction: int) -> bool:
	if not in_bounds(x, y) or faction < PUBLIC:
		return false
	_cells[y * width + x] = faction
	return true


## Cells owned per faction index, for faction_count factions. Empty cells are not counted.
func count_by_faction(faction_count: int) -> PackedInt32Array:
	var counts := PackedInt32Array()
	counts.resize(faction_count)
	counts.fill(0)
	for owner in _cells:
		if owner >= 0 and owner < faction_count:
			counts[owner] += 1
	return counts


func count_public() -> int:
	return _cells.count(PUBLIC)


## Public cells sharing an edge with the faction's text: the public it blends in with.
func count_public_touching(faction: int) -> int:
	var total := 0
	for i in _cells.size():
		if _cells[i] != PUBLIC:
			continue
		var x := i % width
		var y := i / width
		if get_owner(x + 1, y) == faction or get_owner(x - 1, y) == faction \
				or get_owner(x, y + 1) == faction or get_owner(x, y - 1) == faction:
			total += 1
	return total
