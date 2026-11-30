# Comment Section — influence (v1)
# Pure rules: no nodes, no rendering (see docs/02_TECH_SPEC.md).
# Influence is each faction's currency. It is earned every turn from seats
# and spent on holding or hastening the theme flip and on standing out of
# a lookalike pool. Balances never go below zero.
class_name Influence
extends RefCounted

const BASE_INCOME := 1          # Every faction earns this each turn, even with no seats.
const SEATS_PER_BONUS := 10     # Plus 1 influence for every 10 seats held.
const HOLD_COST_PER_TURN := 3   # Cost to delay the flip by one turn.
const HASTEN_COST_PER_TURN := 3 # Cost to bring the flip one turn sooner.
const STAND_OUT_COST := 2       # Cost per turn to be counted outside a lookalike pool.

var balances: PackedInt32Array


func _init(faction_count: int) -> void:
	balances = PackedInt32Array()
	balances.resize(faction_count)
	balances.fill(0)


static func income_for(seats: int) -> int:
	return BASE_INCOME + seats / SEATS_PER_BONUS


## Adds each faction's income for the turn just counted.
func earn(seats: PackedInt32Array) -> void:
	for i in balances.size():
		balances[i] += income_for(seats[i] if i < seats.size() else 0)


func can_spend(faction: int, amount: int) -> bool:
	return faction >= 0 and faction < balances.size() and amount >= 0 and balances[faction] >= amount


## Spends influence. Returns false (and changes nothing) if the faction can't afford it.
func spend(faction: int, amount: int) -> bool:
	if not can_spend(faction, amount):
		return false
	balances[faction] -= amount
	return true
