class_name GameManifest
extends Resource
## One game's manifest. A game is a folder under res://games/ containing this
## file and the script it points at. Adding a game touches no other game and no
## hub code.

@export var id := ""
@export var title := ""
@export var subtitle := ""
@export var accent := Color.WHITE
## Procedural glyph name, see src/ui/glyphs.gd
@export var icon := "ghost"
## Lower numbers appear first in the hub.
@export var order := 100
## Path to the Control script that starts this game.
@export var scene_path := ""
## "sensor", "portrait" or "landscape". Honoured on Android only.
@export var orientation := "sensor"
