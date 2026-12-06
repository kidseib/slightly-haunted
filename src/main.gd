extends Control
## The single host node. Everything else is built in code and swapped by Router.

func _ready() -> void:
	Router.attach(self)
	Router.home()

## Android's back button. Close the layer on top first, then step back to the
## hub, and only let the device close the app from the hub itself. Games store
## their work on back and on pause, so nothing is lost either way.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if Router.overlay != null:
		Router.dismiss_overlay()
		return
	if Router.current_id != "hub":
		Router.home()
		return
	get_tree().quit()
