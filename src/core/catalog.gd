extends Node
## Cosmetics. Coins only — never money. Everything is earned by playing.
## Costs are small so a child sees progress inside a session, never a grind.

signal changed

const ITEMS := [
	{"id": "hat_none", "kind": "hat", "name": "No hat", "cost": 0, "accent": "#f5d9a8", "shape": "none"},
	{"id": "hat_beanie", "kind": "hat", "name": "Wobbly Beanie", "cost": 15, "accent": "#7ee0c2", "shape": "beanie"},
	{"id": "hat_shades", "kind": "hat", "name": "Cool Shades", "cost": 20, "accent": "#1d1b2a", "shape": "shades"},
	{"id": "hat_crown", "kind": "hat", "name": "Cardboard Crown", "cost": 30, "accent": "#ffd166", "shape": "crown"},
	{"id": "hat_antennae", "kind": "hat", "name": "Bendy Antennae", "cost": 25, "accent": "#ff8fb1", "shape": "antennae"},
	{"id": "hat_cone", "kind": "hat", "name": "Party Cone", "cost": 18, "accent": "#9fc7ff", "shape": "cone"},
	{"id": "skin_ghost", "kind": "skin", "name": "Marshmallow", "cost": 0, "accent": "#f7f1ff", "shape": "ghost"},
	{"id": "skin_mint", "kind": "skin", "name": "Mint Puff", "cost": 10, "accent": "#a8f0d6", "shape": "ghost"},
	{"id": "skin_pumpkin", "kind": "skin", "name": "Pumpkin", "cost": 20, "accent": "#ffb057", "shape": "ghost"},
	{"id": "skin_berry", "kind": "skin", "name": "Berry", "cost": 20, "accent": "#c49bff", "shape": "ghost"},
	{"id": "skin_lime", "kind": "skin", "name": "Zombie Lime", "cost": 25, "accent": "#c9f26b", "shape": "ghost"},
	{"id": "room_cozy", "kind": "room", "name": "Cozy Nook", "cost": 0, "accent": "#ffd9c0", "shape": "cozy"},
	{"id": "room_garden", "kind": "room", "name": "Little Garden", "cost": 35, "accent": "#9ee493", "shape": "garden"},
	{"id": "room_spooky", "kind": "room", "name": "Softly Spooky", "cost": 45, "accent": "#8b6cf0", "shape": "spooky"},
	{"id": "room_moon", "kind": "room", "name": "Moon Base", "cost": 40, "accent": "#9fc7ff", "shape": "moon"},
	{"id": "room_kitchen", "kind": "room", "name": "Tiny Kitchen", "cost": 35, "accent": "#ffc2c2", "shape": "kitchen"},
]

func items() -> Array:
	return ITEMS

func by_kind(kind: String) -> Array:
	var out: Array = []
	for item: Dictionary in ITEMS:
		if String(item["kind"]) == kind:
			out.append(item)
	return out

func find(id: String) -> Dictionary:
	for item: Dictionary in ITEMS:
		if String(item["id"]) == id:
			return item
	return {}

func owned_ids() -> Array:
	return Saves.data.get("owned", [])

func is_owned(id: String) -> bool:
	return owned_ids().has(id)

func buy(id: String) -> bool:
	var item := find(id)
	if item.is_empty() or is_owned(id):
		return false
	var cost := int(item["cost"])
	if not Wallet.spend(cost, "cosmetic:%s" % id):
		return false
	var owned: Array = Saves.data["owned"]
	owned.append(id)
	Saves.mark_dirty()
	Audio.play_sfx("success")
	changed.emit()
	return true

func equip(id: String) -> void:
	var item := find(id)
	if item.is_empty() or not is_owned(id):
		return
	var kind := String(item["kind"])
	var worn: Dictionary = Saves.data["worn"]
	worn[kind] = id
	Saves.mark_dirty()
	Audio.play_sfx("pop")
	changed.emit()

func worn_id(kind: String) -> String:
	var worn: Dictionary = Saves.data.get("worn", {})
	return String(worn.get(kind, ""))

func worn(kind: String) -> Dictionary:
	var id := worn_id(kind)
	if id.is_empty():
		var list := by_kind(kind)
		return list[0] if not list.is_empty() else {}
	return find(id)

func color_of(id: String, fallback := Color.WHITE) -> Color:
	var item := find(id)
	if item.is_empty():
		return fallback
	return Color.from_string(String(item["accent"]), fallback)

func skin_color() -> Color:
	return color_of(worn_id("skin"), Color("#f7f1ff"))
