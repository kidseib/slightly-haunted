class_name Confirm
## A two-big-button question. Never a text input, never a tiny target.

static func ask(parent: Control, text: String, on_yes: Callable) -> void:
	if parent == null:
		return
	var layer := ColorRect.new()
	layer.color = Color(0.13, 0.1, 0.18, 0.55)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.z_index = 300
	Router.open_overlay(layer)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Kit.box(Palette.PAPER, 30))
	panel.custom_minimum_size = Vector2(420, 0) * Settings.ui_scale()
	layer.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	panel.add_child(column)
	var label := Kit.label(text, int(26 * Settings.ui_scale()), Palette.INK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var no := Kit.big_button("Nope", Palette.CREAM)
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect(func() -> void:
		Audio.play_sfx("tap")
		Router.dismiss_overlay()
	)
	row.add_child(no)
	var yes := Kit.big_button("Yes", Palette.candy(2))
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(func() -> void:
		Audio.play_sfx("success")
		Router.dismiss_overlay()
		on_yes.call()
	)
	row.add_child(yes)
	column.add_child(row)
	panel.position = Vector2.ZERO
	await layer.get_tree().process_frame
	if is_instance_valid(layer):
		panel.position = (Router.host.size - panel.size) * 0.5
