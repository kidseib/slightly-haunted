class_name CrewRules
## Boo Crew is one endless lane runner: swipe to change lane, tap a lane to
## fire a boo down it. A grump that is bopped (or that tickles you) joins the
## parade behind you, so the crew only ever grows. Nothing can end the run, there
## is no timer, and every rule here is deterministic and testable.

const LANES := 3
const MAX_ARMY := 99
const DRAG := 52.0
const MILESTONE := 5

static func clamp_lane(lane: int) -> int:
	return clampi(lane, 0, LANES - 1)

static func lane_for_drag(lane: int, dx: float, threshold := DRAG) -> int:
	if absf(dx) < threshold:
		return lane
	return clamp_lane(lane + (1 if dx > 0.0 else -1))

## Every 6 crew in the parade adds one more boo per shot, up to three lanes.
static func bullets(army: int) -> int:
	return clampi(1 + army / 6, 1, 3)

static func shot_interval(army: int) -> float:
	return maxf(0.28, 0.60 - float(army) * 0.012)

static func march_speed(elapsed: float) -> float:
	return minf(340.0, 90.0 + elapsed * 5.5)

static func spawn_interval(elapsed: float) -> float:
	return maxf(0.34, 0.98 - elapsed * 0.012)

static func hit(center: Vector2, at: Vector2, radius: float) -> bool:
	return center.distance_to(at) <= radius

static func pop_gain(kind: String) -> int:
	match kind:
		"sock":
			return 2
		"big":
			return 3
		_:
			return 1

## Bigger grumps take more boos, so the parade has a reason to get long.
static func hit_points(kind: String) -> int:
	if kind == "big" or kind == "gate":
		return 2
	return 1

static func army_after_pop(army: int, kind: String) -> int:
	return mini(MAX_ARMY, army + pop_gain(kind))

static func army_after_rescue(army: int, kind: String) -> int:
	return mini(MAX_ARMY, army + pop_gain(kind))

static func milestone(army: int) -> int:
	return (army / MILESTONE) * MILESTONE

## Kid-safe, memeable, and never at a child's expense.
static func milestone_line(army: int) -> String:
	match army:
		5:
			return "certified spooky."
		10:
			return "six boos in a trench coat."
		15:
			return "emotional support ghost."
		20:
			return "no thoughts, just boo."
		25:
			return "this is fine."
		30:
			return "bonk delivery."
		35:
			return "the group chat is haunted."
		40:
			return "built different, politely."
	if army >= 45:
		return "the parade is ungovernable."
	return ""
