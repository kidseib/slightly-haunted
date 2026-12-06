class_name GrownUps
extends Control
## The only text-first screen in the app, and it is for a parent, behind a long
## press. Credits, how it works, and local backups of the child's saves.

signal closed

func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color(0.13, 0.1, 0.18, 0.6)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(back)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Kit.box(Palette.PAPER, 28))
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(560, 0) * Settings.ui_scale()
	add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	var title := Kit.label("For grown-ups", int(28 * Settings.ui_scale()), Palette.INK)
	column.add_child(title)

	var body := Label.new()
	body.add_theme_font_size_override("font_size", int(17 * Settings.ui_scale()))
	body.add_theme_color_override("font_color", Palette.INK_SOFT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(520, 0) * Settings.ui_scale()
	body.text = ("Slightly Haunted is a free, offline play app for children. " \
		+ "There are no ads, no purchases, no accounts, no tracking and it never " \
		+ "needs the internet. Nothing is locked behind waiting or lives.\n\n" \
		+ "Everything a child makes is kept on this device, and updates keep it. " \
		+ "Make a backup here before updating or moving to a new phone.\n\n" \
		+ "Version %s. Art, music and characters are original and generated " \
		+ "inside the app.") % _version()
	column.add_child(body)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var backup := Kit.big_button("Make a backup", Palette.candy(2))
	backup.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	backup.pressed.connect(func() -> void:
		var path := Saves.make_backup()
		Audio.play_sfx("success")
		body.text = "Backup made: %s\n\n" % path.get_file() + body.text
	)
	row.add_child(backup)

	var restore := Kit.big_button("Restore last backup", Palette.candy(1))
	restore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	restore.pressed.connect(_restore)
	row.add_child(restore)
	column.add_child(row)

	var close := Kit.big_button("Close", Palette.SOFT)
	close.pressed.connect(func() -> void:
		Audio.play_sfx("tap")
		closed.emit()
	)
	column.add_child(close)

	await get_tree().process_frame
	panel.position = (size - panel.size) * 0.5

func _restore() -> void:
	Confirm.ask(self, "Replace everything with the last backup?", func() -> void:
		if Saves.restore_latest():
			Audio.play_sfx("success")
			Router.home()
	)

func _version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", "0.1.0"))
