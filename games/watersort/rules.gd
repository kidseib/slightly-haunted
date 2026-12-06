class_name SortRules
## The pure water-sort rules, kept apart from the screen so they can be tested
## headlessly.

const CAPACITY := 4

static func can_pour(tubes: Array, from_index: int, to_index: int) -> bool:
	if from_index == to_index:
		return false
	if from_index < 0 or to_index < 0 or from_index >= tubes.size() or to_index >= tubes.size():
		return false
	var from: Array = tubes[from_index]
	var to: Array = tubes[to_index]
	if from.is_empty() or to.size() >= CAPACITY:
		return false
	if to.is_empty():
		return true
	return int(to[to.size() - 1]) == int(from[from.size() - 1])

static func run_length(tube: Array) -> int:
	if tube.is_empty():
		return 0
	var color := int(tube[tube.size() - 1])
	var count := 0
	for i in range(tube.size() - 1, -1, -1):
		if int(tube[i]) == color:
			count += 1
		else:
			break
	return count

## Moves as many as fit, and returns how many moved.
static func pour(tubes: Array, from_index: int, to_index: int) -> int:
	if not can_pour(tubes, from_index, to_index):
		return 0
	var from: Array = tubes[from_index]
	var to: Array = tubes[to_index]
	var color := int(from[from.size() - 1])
	var space: int = CAPACITY - to.size()
	var amount := mini(run_length(from), space)
	for i in amount:
		from.pop_back()
		to.append(color)
	return amount

static func solved(tubes: Array) -> bool:
	for tube: Array in tubes:
		if tube.is_empty():
			continue
		if tube.size() != CAPACITY:
			return false
		var first := int(tube[0])
		for value: Variant in tube:
			if int(value) != first:
				return false
	return true

static func units(tubes: Array) -> Dictionary:
	var counts := {}
	for tube: Array in tubes:
		for value: Variant in tube:
			var key := int(value)
			counts[key] = int(counts.get(key, 0)) + 1
	return counts

static func legal_moves(tubes: Array) -> Array:
	var moves: Array = []
	for i in tubes.size():
		if (tubes[i] as Array).is_empty():
			continue
		for j in tubes.size():
			if not can_pour(tubes, i, j):
				continue
			if (tubes[j] as Array).is_empty() and run_length(tubes[i]) == (tubes[i] as Array).size():
				continue
			moves.append([i, j])
	return moves

static func key_of(tubes: Array) -> String:
	var parts: Array = []
	for tube: Array in tubes:
		var text := ""
		for value: Variant in tube:
			text += char(48 + int(value))
		parts.append(text)
	return "|".join(parts)

## A bounded depth-first search. Used by the level generator and by the tests;
## the shipped levels are already proved solvable, so play never needs this.
static func solvable(start: Array, budget := 40000) -> bool:
	var seen := {}
	var stack: Array = []
	stack.append(start.duplicate(true))
	var explored := 0
	while not stack.is_empty():
		explored += 1
		if explored > budget:
			return false
		var state: Array = stack.pop_back()
		if solved(state):
			return true
		var key := key_of(state)
		if seen.has(key):
			continue
		seen[key] = true
		for move: Array in legal_moves(state):
			var next := state.duplicate(true)
			pour(next, int(move[0]), int(move[1]))
			stack.append(next)
	return false
