extends Control
## The single host node. Everything else is built in code and swapped by Router.

func _ready() -> void:
	Router.attach(self)
	Router.home()
