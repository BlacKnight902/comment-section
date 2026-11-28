# Comment Section — theme clock (v2)
# Pure rules: no nodes, no rendering (see docs/02_TECH_SPEC.md).
# Tracks the light/dark theme cycle from docs/01_GAME_OVERVIEW.md:
# the clock always runs, factions can hold or hasten the next flip,
# and a cooldown locks the clock at the start of every cycle.
# Influence costs and the Toggle discount live elsewhere; this class
# only answers "is this allowed?" and applies the change.
class_name ThemeClock
extends RefCounted

enum PageTheme { LIGHT, DARK }

const BASE_CYCLE_TURNS := 12  # Every cycle starts at this length.
const MAX_CYCLE_TURNS := 16   # Holds can stretch a cycle up to this.
const MIN_CYCLE_TURNS := 8    # Hastes can shrink a cycle down to this.
const COOLDOWN_TURNS := 2     # No hold or haste in a cycle's first turns.

var theme: PageTheme = PageTheme.LIGHT
var cycle_length: int = BASE_CYCLE_TURNS
var turns_elapsed_in_cycle: int = 0
var cycles_completed: int = 0


func turns_until_flip() -> int:
	return cycle_length - turns_elapsed_in_cycle


func is_locked() -> bool:
	return turns_elapsed_in_cycle < COOLDOWN_TURNS


func can_hold(turns: int) -> bool:
	return not is_locked() and turns > 0 and cycle_length + turns <= MAX_CYCLE_TURNS


func can_hasten(turns: int) -> bool:
	if is_locked() or turns <= 0:
		return false
	var new_length := cycle_length - turns
	# At least one turn must remain, so a haste never flips the theme instantly.
	return new_length >= MIN_CYCLE_TURNS and new_length > turns_elapsed_in_cycle


## Delays the next flip. Returns false (and changes nothing) if not allowed.
func hold(turns: int) -> bool:
	if not can_hold(turns):
		return false
	cycle_length += turns
	return true


## Brings the next flip sooner. Returns false (and changes nothing) if not allowed.
func hasten(turns: int) -> bool:
	if not can_hasten(turns):
		return false
	cycle_length -= turns
	return true


## Call once at the end of every game turn. Returns true if the theme flipped.
func advance_turn() -> bool:
	turns_elapsed_in_cycle += 1
	if turns_elapsed_in_cycle < cycle_length:
		return false
	theme = PageTheme.DARK if theme == PageTheme.LIGHT else PageTheme.LIGHT
	cycles_completed += 1
	turns_elapsed_in_cycle = 0
	cycle_length = BASE_CYCLE_TURNS
	return true
