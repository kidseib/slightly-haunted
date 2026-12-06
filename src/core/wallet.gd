extends Node
## Shared coins. Earned in any game, spent in any game. Never bought, never
## waiting, never a daily streak, never a limited life.

signal coins_changed(total: int, delta: int, reason: String)

const MAX_TOTAL := 999_999
const STARTING_COINS := 0

func total() -> int:
	return int(Saves.data.get("coins", 0))

func add(amount: int, reason: String = "") -> void:
	if amount <= 0:
		return
	var next := mini(MAX_TOTAL, total() + amount)
	Saves.data["coins"] = next
	Saves.mark_dirty()
	coins_changed.emit(next, amount, reason)

func spend(amount: int, reason: String = "") -> bool:
	if amount <= 0:
		return true
	var current := total()
	if current < amount:
		return false
	Saves.data["coins"] = current - amount
	Saves.mark_dirty()
	coins_changed.emit(current - amount, -amount, reason)
	return true

func can_afford(amount: int) -> bool:
	return total() >= amount
